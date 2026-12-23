import '../models/dialogue_message.dart';
import '../models/dialogue_node.dart';

/// Lifecycle state of the UI-independent [DialogueEngine].
enum DialogueEngineStatus {
  idle,
  active,
  completed,
  exited,
}

/// Thrown when scenario data is invalid or contains a looping branch.
class DialogueEngineException implements Exception {
  const DialogueEngineException(this.message);

  final String message;

  @override
  String toString() => 'DialogueEngineException: $message';
}

/// Immutable record of a single choice made during a role-play session.
class RecordedChoice {
  const RecordedChoice({
    required this.nodeId,
    required this.optionId,
    required this.label,
    required this.toneTag,
    required this.feedback,
  });

  final String nodeId;
  final String optionId;
  final String label;
  final String toneTag;
  final FeedbackItem feedback;
}

/// Validates local dialogue graphs before they are loaded into [DialogueEngine].
abstract final class DialogueValidator {
  /// Throws [DialogueEngineException] if:
  /// - [startNodeId] is missing
  /// - any option references a missing `nextNodeId`
  /// - a non-terminal node has no options
  /// - the graph contains a cycle (looping branch)
  static void validate({
    required Map<String, DialogueNode> nodes,
    required String startNodeId,
  }) {
    if (nodes.isEmpty) {
      throw const DialogueEngineException('Scenario has no dialogue nodes.');
    }
    if (!nodes.containsKey(startNodeId)) {
      throw DialogueEngineException(
        'Start node "$startNodeId" was not found in scenario.',
      );
    }

    for (final entry in nodes.entries) {
      final node = entry.value;
      if (!node.isTerminal && node.options.isEmpty) {
        throw DialogueEngineException(
          'Non-terminal node "${node.id}" must provide at least one option.',
        );
      }
      for (final option in node.options) {
        if (!nodes.containsKey(option.nextNodeId)) {
          throw DialogueEngineException(
            'Option "${option.id}" in node "${node.id}" points to missing node "${option.nextNodeId}".',
          );
        }
      }
    }

    // DFS cycle detection starting from startNodeId.
    final visiting = <String>{};
    final visited = <String>{};

    void checkCycles(String nodeId) {
      if (visiting.contains(nodeId)) {
        throw DialogueEngineException(
          'Looping branch detected at node "$nodeId".',
        );
      }
      if (visited.contains(nodeId)) return;

      visiting.add(nodeId);
      final node = nodes[nodeId]!;
      for (final option in node.options) {
        checkCycles(option.nextNodeId);
      }
      visiting.remove(nodeId);
      visited.add(nodeId);
    }

    checkCycles(startNodeId);
  }
}

/// Pure-Dart state-machine engine for branching BoundaryBuddy role-play.
///
/// Contains zero Flutter UI imports so it can be unit-tested independently.
class DialogueEngine {
  DialogueEngineStatus _status = DialogueEngineStatus.idle;
  Map<String, DialogueNode> _nodes = const {};
  String? _startNodeId;
  DialogueNode? _currentNode;
  final List<DialogueNode> _visitedNodes = [];
  final List<RecordedChoice> _recordedChoices = [];

  DialogueEngineStatus get status => _status;
  DialogueNode? get currentNode => _currentNode;
  List<DialogueNode> get visitedNodes => List.unmodifiable(_visitedNodes);
  List<RecordedChoice> get recordedChoices =>
      List.unmodifiable(_recordedChoices);

  bool get isComplete => _status == DialogueEngineStatus.completed;
  String? get endingNote => isComplete ? _currentNode?.closingNote : null;
  FeedbackItem? get lastFeedback =>
      _recordedChoices.isEmpty ? null : _recordedChoices.last.feedback;

  /// Validates and loads a scenario graph, resetting any previous session.
  void loadScenario({
    required Map<String, DialogueNode> nodes,
    required String startNodeId,
  }) {
    DialogueValidator.validate(nodes: nodes, startNodeId: startNodeId);

    _nodes = Map.unmodifiable(nodes);
    _startNodeId = startNodeId;
    _visitedNodes
      ..clear()
      ..add(_nodes[startNodeId]!);
    _recordedChoices.clear();
    _currentNode = _nodes[startNodeId];
    _status = _currentNode!.isTerminal
        ? DialogueEngineStatus.completed
        : DialogueEngineStatus.active;
  }

  /// Advances the state machine by selecting an option on the current node.
  RecordedChoice chooseOption(String optionId) {
    if (_status != DialogueEngineStatus.active || _currentNode == null) {
      throw const DialogueEngineException(
        'Cannot choose an option when no active dialogue node is loaded.',
      );
    }

    final optionIndex =
        _currentNode!.options.indexWhere((opt) => opt.id == optionId);
    if (optionIndex == -1) {
      throw DialogueEngineException(
        'Option "$optionId" is not valid for node "${_currentNode!.id}".',
      );
    }

    final option = _currentNode!.options[optionIndex];
    final nextNode = _nodes[option.nextNodeId];
    if (nextNode == null) {
      throw DialogueEngineException(
        'Target node "${option.nextNodeId}" is missing.',
      );
    }

    final recorded = RecordedChoice(
      nodeId: _currentNode!.id,
      optionId: option.id,
      label: option.label,
      toneTag: option.toneTag,
      feedback: option.feedback,
    );
    _recordedChoices.add(recorded);
    _visitedNodes.add(nextNode);
    _currentNode = nextNode;

    if (nextNode.isTerminal) {
      _status = DialogueEngineStatus.completed;
    }

    return recorded;
  }

  /// Steps back one choice so the user can retry a different response.
  void retryLastStep() {
    if (_visitedNodes.length <= 1 || _recordedChoices.isEmpty) return;
    _visitedNodes.removeLast();
    _recordedChoices.removeLast();
    _currentNode = _visitedNodes.last;
    _status = DialogueEngineStatus.active;
  }

  /// Restarts the currently loaded scenario from its starting node.
  void retryScenario() {
    if (_startNodeId == null || _nodes.isEmpty) return;
    loadScenario(nodes: _nodes, startNodeId: _startNodeId!);
  }

  /// Safely exits the current session without throwing or corrupting state.
  void safeExit() {
    _status = DialogueEngineStatus.exited;
  }
}
