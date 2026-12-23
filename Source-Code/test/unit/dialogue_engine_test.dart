import 'package:boundary_buddy/engine/dialogue_engine.dart';
import 'package:boundary_buddy/models/dialogue_message.dart';
import 'package:boundary_buddy/models/dialogue_node.dart';
import 'package:flutter_test/flutter_test.dart';

DialogueNode _node(
  String id, {
  required String prompt,
  List<DialogueOption> options = const [],
  bool terminal = false,
  String? closing,
}) {
  return DialogueNode(
    id: id,
    speakerName: 'Partner',
    prompt: prompt,
    options: options,
    isTerminal: terminal,
    closingNote: closing,
  );
}

DialogueOption _opt(String id, String next, String label, {String tone = 'calm'}) {
  return DialogueOption(
    id: id,
    label: label,
    nextNodeId: next,
    toneTag: tone,
    feedback: FeedbackItem(
      toneSummary: '$tone summary',
      whatWorked: 'clear and respectful',
      alternativePhrase: 'alternative',
    ),
  );
}

void main() {
  group('DialogueEngine transitions', () {
    test('loads a valid scenario and exposes first active node', () {
      final engine = DialogueEngine();
      engine.loadScenario(nodes: {
        'start': _node('start', prompt: 'Hi', options: [_opt('o1', 'end', 'No thanks')]),
        'end': _node('end', prompt: 'Ok', terminal: true, closing: 'Done'),
      }, startNodeId: 'start');

      expect(engine.status, DialogueEngineStatus.active);
      expect(engine.currentNode?.id, 'start');
      expect(engine.isComplete, isFalse);
      expect(engine.visitedNodes.map((n) => n.id), ['start']);
    });

    test('transitions to selected alternative ending', () {
      final engine = DialogueEngine();
      engine.loadScenario(nodes: {
        'start': _node('start', prompt: 'Can you?', options: [
          _opt('a', 'end_a', 'I can’t tonight', tone: 'clear'),
          _opt('b', 'end_b', 'Maybe later', tone: 'open'),
        ]),
        'end_a': _node('end_a', prompt: 'Thanks', terminal: true, closing: 'Boundary held'),
        'end_b': _node('end_b', prompt: 'Sure', terminal: true, closing: 'Left open'),
      }, startNodeId: 'start');

      final choice = engine.chooseOption('b');

      expect(choice.optionId, 'b');
      expect(choice.toneTag, 'open');
      expect(engine.currentNode?.id, 'end_b');
      expect(engine.status, DialogueEngineStatus.completed);
      expect(engine.isComplete, isTrue);
      expect(engine.endingNote, 'Left open');
      expect(engine.lastFeedback?.toneSummary, 'open summary');
    });

    test('retry last step and retry scenario reset state safely', () {
      final engine = DialogueEngine();
      final nodes = {
        'start': _node('start', prompt: 'Start', options: [_opt('a', 'mid', 'Go')]),
        'mid': _node('mid', prompt: 'Mid', options: [_opt('b', 'end', 'Finish')]),
        'end': _node('end', prompt: 'End', terminal: true, closing: 'Complete'),
      };
      engine.loadScenario(nodes: nodes, startNodeId: 'start');
      engine.chooseOption('a');
      engine.retryLastStep();

      expect(engine.currentNode?.id, 'start');
      expect(engine.recordedChoices, isEmpty);
      expect(engine.status, DialogueEngineStatus.active);

      engine.chooseOption('a');
      engine.chooseOption('b');
      expect(engine.isComplete, isTrue);
      engine.retryScenario();
      expect(engine.currentNode?.id, 'start');
      expect(engine.isComplete, isFalse);
    });
  });

  group('DialogueValidator / safety', () {
    test('rejects invalid graphs', () {
      expect(
        () => DialogueValidator.validate(nodes: {
          'a': _node('a', prompt: 'a', options: [_opt('o', 'b', 'x')]),
        }, startNodeId: 'missing'),
        throwsA(isA<DialogueEngineException>()),
      );
      expect(
        () => DialogueValidator.validate(nodes: {
          'start': _node('start', prompt: 's', options: [_opt('o', 'nope', 'x')]),
        }, startNodeId: 'start'),
        throwsA(isA<DialogueEngineException>()),
      );
      expect(
        () => DialogueValidator.validate(nodes: {
          'start': _node('start', prompt: 's', options: const []),
        }, startNodeId: 'start'),
        throwsA(isA<DialogueEngineException>()),
      );
      expect(
        () => DialogueValidator.validate(nodes: {
          'start': _node('start', prompt: 's', options: [_opt('o', 'start', 'loop')]),
        }, startNodeId: 'start'),
        throwsA(isA<DialogueEngineException>()),
      );
    });

    test('throws for invalid option / inactive and supports safeExit', () {
      final engine = DialogueEngine();
      expect(() => engine.chooseOption('x'), throwsA(isA<DialogueEngineException>()));
      engine.loadScenario(nodes: {
        'start': _node('start', prompt: 'Hi', options: [_opt('o1', 'end', 'No')]),
        'end': _node('end', prompt: 'Ok', terminal: true),
      }, startNodeId: 'start');
      expect(() => engine.chooseOption('bad'), throwsA(isA<DialogueEngineException>()));
      engine.safeExit();
      expect(engine.status, DialogueEngineStatus.exited);
    });
  });
}
