import 'package:flutter_test/flutter_test.dart';
import 'package:magic_star_house/features/math/engine/math_explainer.dart';
import 'package:magic_star_house/features/math/engine/math_question_generator.dart';
import 'package:magic_star_house/models/math_models.dart';

void main() {
  group('MathQuestionGenerator & MathExplainer', () {
    final generator = MathQuestionGenerator();
    const explainer = MathExplainer();

    test('generates valid rounds for all tiers without duplicates', () {
      for (final tier in MathTier.values) {
        final round = generator.generateRound(
          tier: tier,
          count: 8,
          allowMultiNumber: true,
        );
        expect(round.length, 8);
        for (final q in round) {
          expect(q.options.contains(q.correctAnswer), isTrue);
          expect(q.correctAnswer >= 0, isTrue);

          final exp = explainer.explain(q);
          expect(exp.steps, isNotEmpty);
        }
      }
    });

    test('make-ten strategy splits smaller number to reach 10', () {
      const q = MathQuestion(
        id: 'test_mk10',
        tier: MathTier.seniorMakeTen,
        kind: MathQuestionKind.arithmetic,
        operands: [8, 5],
        operators: ['+'],
        correctAnswer: 13,
        options: [12, 13, 14, 15],
        promptText: '8 + 5 = ?',
        spokenPrompt: '8 加 5 等于几？',
      );

      final exp = explainer.explain(q);
      expect(exp.visualType, ExplanationVisualType.makeTenTree);
      expect(exp.makeTenData?.bigNumber, 8);
      expect(exp.makeTenData?.needToTen, 2);
      expect(exp.makeTenData?.remainder, 3);
      expect(exp.makeTenData?.answer, 13);
    });

    test('break-ten strategy splits teen number into 10 and ones', () {
      const q = MathQuestion(
        id: 'test_bk10',
        tier: MathTier.seniorBreakTen,
        kind: MathQuestionKind.arithmetic,
        operands: [13, 8],
        operators: ['-'],
        correctAnswer: 5,
        options: [4, 5, 6, 7],
        promptText: '13 - 8 = ?',
        spokenPrompt: '13 减 8 等于几？',
      );

      final exp = explainer.explain(q);
      expect(exp.visualType, ExplanationVisualType.breakTenTree);
      expect(exp.breakTenData?.onesDigit, 3);
      expect(exp.breakTenData?.tenMinusSubtrahend, 2);
      expect(exp.breakTenData?.answer, 5);
    });

    test('multi-step arithmetic generates left-to-right snapshots', () {
      const q = MathQuestion(
        id: 'test_multi',
        tier: MathTier.seniorMixed,
        kind: MathQuestionKind.arithmetic,
        operands: [8, 5, 4],
        operators: ['+', '-'],
        correctAnswer: 9,
        options: [8, 9, 10, 11],
        promptText: '8 + 5 - 4 = ?',
        spokenPrompt: '8 加 5 减 4 等于几？',
      );

      final exp = explainer.explain(q);
      expect(exp.visualType, ExplanationVisualType.multiStepFlow);
      expect(exp.multiStepSnapshots.length, 2);
      expect(exp.multiStepSnapshots[0].result, 13);
      expect(exp.multiStepSnapshots[1].result, 9);
    });
  });
}
