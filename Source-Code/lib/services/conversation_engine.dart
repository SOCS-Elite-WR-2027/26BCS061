import '../models/dialogue_node.dart';
import '../models/practice_session.dart';
import '../models/response_option.dart';
import '../models/scenario.dart';

/// Pure Dart conversation engine kept separate from Flutter UI widgets.
/// Manages stepping through branching [DialogueNode] graphs and replay resets.
class ConversationEngine {
  ConversationEngine({
    required this.scenario,
    required this.nodes,
  }) : _currentNodeId = scenario.startNodeId;

  final Scenario scenario;
  final Map<String, DialogueNode> nodes;
  final List<SessionStep> _steps = [];
  String _currentNodeId;

  DialogueNode? get currentNode => nodes[_currentNodeId];
  List<SessionStep> get steps => List.unmodifiable(_steps);
  bool get isComplete => currentNode?.isEnd ?? true;

  /// Advances the conversation by choosing a predefined [ResponseOption].
  DialogueNode? chooseOption(ResponseOption option) {
    final node = currentNode;
    if (node == null || node.isEnd) return node;

    _steps.add(
      SessionStep(
        nodeId: node.id,
        userText: option.label,
        style: option.style,
        optionId: option.id,
      ),
    );

    if (option.nextNodeId != null && nodes.containsKey(option.nextNodeId)) {
      _currentNodeId = option.nextNodeId!;
    }
    return currentNode;
  }

  /// Advances the conversation with a custom free-text response.
  DialogueNode? submitFreeText(String text, {String? nextNodeId}) {
    final node = currentNode;
    if (node == null || node.isEnd) return node;

    _steps.add(
      SessionStep(
        nodeId: node.id,
        userText: text.trim(),
        style: ResponseStyle.respectful,
      ),
    );

    if (nextNodeId != null && nodes.containsKey(nextNodeId)) {
      _currentNodeId = nextNodeId;
    }
    return currentNode;
  }

  /// Resets the conversation back to the scenario's starting node for replay.
  void replay() {
    _steps.clear();
    _currentNodeId = scenario.startNodeId;
  }
}
