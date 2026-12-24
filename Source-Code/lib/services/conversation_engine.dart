import '../models/dialogue_node.dart';
import '../models/practice_session.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Pure Dart conversation engine kept separate from Flutter UI widgets.
/// Validates scenario data, prevents invalid or endless loops, records choices,
/// and supports multiple endings, replay, and safe exit.
class ConversationEngine {
  ConversationEngine({
    required this.scenario,
    required this.nodes,
    this.maxSteps = 12,
  })  : _currentNodeId = scenario.startNodeId {
    if (!nodes.containsKey(scenario.startNodeId)) {
      throw ArgumentError(
        'Scenario "${scenario.id}" is missing start node "${scenario.startNodeId}".',
      );
    }
    _visitedNodeIds.add(scenario.startNodeId);
  }

  final Scenario scenario;
  final Map<String, DialogueNode> nodes;
  final int maxSteps;

  final List<SessionStep> _steps = [];
  final Set<String> _visitedNodeIds = {};
  String _currentNodeId;
  bool _exitedSafely = false;

  DialogueNode? get currentNode => nodes[_currentNodeId];
  List<SessionStep> get steps => List.unmodifiable(_steps);
  bool get exitedSafely => _exitedSafely;

  bool get isComplete =>
      _exitedSafely ||
      (currentNode?.isEnd ?? true) ||
      _steps.length >= maxSteps;

  /// Validates that all option links point to existing nodes.
  List<String> validateGraph() {
    final errors = <String>[];
    for (final node in nodes.values) {
      for (final option in node.options) {
        final target = option.nextNodeId;
        if (target != null && !nodes.containsKey(target)) {
          errors.add(
            'Node "${node.id}" option "${option.id}" points to missing node "$target".',
          );
        }
      }
    }
    return errors;
  }

  /// Advances the conversation by choosing a predefined [ResponseOption].
  DialogueNode? chooseOption(ResponseOption option) {
    final node = currentNode;
    if (node == null || isComplete) return node;

    _steps.add(
      SessionStep(
        nodeId: node.id,
        userText: option.label,
        style: option.style,
        optionId: option.id,
      ),
    );

    _moveTo(option.nextNodeId);
    return currentNode;
  }

  /// Advances the conversation with a custom free-text response.
  DialogueNode? submitFreeText(
    String text, {
    required ResponseStyle style,
    String? nextNodeId,
  }) {
    final node = currentNode;
    if (node == null || isComplete) return node;

    _steps.add(
      SessionStep(
        nodeId: node.id,
        userText: text.trim(),
        style: style,
      ),
    );

    _moveTo(nextNodeId);
    return currentNode;
  }

  void _moveTo(String? targetId) {
    if (targetId == null || !nodes.containsKey(targetId)) {
      _moveToEndIfPresent();
      return;
    }
    // Prevent endless loops by routing repeated non-end nodes to the end.
    final targetNode = nodes[targetId]!;
    if (!targetNode.isEnd && _visitedNodeIds.contains(targetId)) {
      _moveToEndIfPresent();
      return;
    }
    _currentNodeId = targetId;
    _visitedNodeIds.add(targetId);
  }

  void _moveToEndIfPresent() {
    if (nodes.containsKey('end')) {
      _currentNodeId = 'end';
      _visitedNodeIds.add('end');
    } else {
      _exitedSafely = true;
    }
  }

  /// Exits the current conversation cleanly without losing recorded steps.
  void safeExit() {
    _exitedSafely = true;
  }

  /// Resets the conversation back to the scenario's starting node for replay.
  void replay() {
    _steps.clear();
    _visitedNodeIds
      ..clear()
      ..add(scenario.startNodeId);
    _currentNodeId = scenario.startNodeId;
    _exitedSafely = false;
  }
}
