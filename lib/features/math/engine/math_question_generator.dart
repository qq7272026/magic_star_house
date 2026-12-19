import 'dart:math';
import '../../../models/math_models.dart';

/// 数学分级随机出题引擎（支持小班认数、中班10以内、大班凑十/破十及多数连加连减混合）
class MathQuestionGenerator {
  MathQuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  static const List<String> _cuteItems = ['🍓', '⭐', '🍬', '🌸', '🎀', '🧁'];

  /// 生成一整关不重复的随机题目
  List<MathQuestion> generateRound({
    required MathTier tier,
    required int count,
    bool allowMultiNumber = true,
  }) {
    final questions = <MathQuestion>[];
    final seenPrompts = <String>{};
    int safety = 0;

    while (questions.length < count && safety < count * 12) {
      safety++;
      final q = generateOne(
        tier: tier,
        allowMultiNumber: allowMultiNumber,
        index: questions.length + 1,
      );
      if (seenPrompts.add(q.promptText)) {
        questions.add(q);
      }
    }
    return questions;
  }

  /// 生成单道随机题目
  MathQuestion generateOne({
    required MathTier tier,
    bool allowMultiNumber = true,
    int index = 1,
  }) {
    final emoji = _cuteItems[_random.nextInt(_cuteItems.length)];
    switch (tier) {
      case MathTier.junior:
        return _random.nextBool()
            ? _generateCounting(index, emoji)
            : _generateCompare(index, emoji);
      case MathTier.middle:
        if (allowMultiNumber && _random.nextDouble() < 0.35) {
          return _generateMultiWithinTen(index, emoji);
        }
        return _generateTwoWithinTen(index, emoji);
      case MathTier.seniorMakeTen:
        return _generateMakeTen(index, emoji);
      case MathTier.seniorBreakTen:
        return _generateBreakTen(index, emoji);
      case MathTier.seniorMixed:
        if (allowMultiNumber && _random.nextDouble() < 0.5) {
          return _generateMultiWithinTwenty(index, emoji);
        }
        return _random.nextBool()
            ? _generateMakeTen(index, emoji, overrideTier: MathTier.seniorMixed)
            : _generateBreakTen(index, emoji,
                overrideTier: MathTier.seniorMixed);
    }
  }

  MathQuestion _generateCounting(int index, String emoji) {
    final count = _random.nextInt(10) + 1; // 1..10
    return MathQuestion(
      id: 'q_${index}_cnt_$count',
      tier: MathTier.junior,
      kind: MathQuestionKind.counting,
      operands: [count],
      operators: const [],
      correctAnswer: count,
      options: _buildOptions(count, minVal: 1, maxVal: 10),
      promptText: '数一数，一共有几个 $emoji ？',
      spokenPrompt: '小朋友，我们来数一数，图里一共有几个呢？',
      itemEmoji: emoji,
    );
  }

  MathQuestion _generateCompare(int index, String emoji) {
    final a = _random.nextInt(10) + 1;
    int b = _random.nextInt(10) + 1;
    while (b == a) {
      b = _random.nextInt(10) + 1;
    }
    final bigger = max(a, b);
    final options = [a, b]..shuffle(_random);
    return MathQuestion(
      id: 'q_${index}_cmp_${a}_$b',
      tier: MathTier.junior,
      kind: MathQuestionKind.compare,
      operands: [a, b],
      operators: const ['vs'],
      correctAnswer: bigger,
      options: options,
      promptText: '$a 和 $b，哪一个数更大？',
      spokenPrompt: '$a 和 $b，哪一个数更大呢？',
      itemEmoji: emoji,
    );
  }

  MathQuestion _generateTwoWithinTen(int index, String emoji) {
    final isAdd = _random.nextBool();
    if (isAdd) {
      final a = _random.nextInt(9) + 1; // 1..9
      final b = _random.nextInt(10 - a) + 1; // 保证 a+b <= 10
      final ans = a + b;
      return MathQuestion(
        id: 'q_${index}_m2a_${a}_$b',
        tier: MathTier.middle,
        kind: MathQuestionKind.arithmetic,
        operands: [a, b],
        operators: const ['+'],
        correctAnswer: ans,
        options: _buildOptions(ans, minVal: 0, maxVal: 10),
        promptText: '$a + $b = ?',
        spokenPrompt: '$a 加 $b 等于几？',
        itemEmoji: emoji,
      );
    } else {
      final a = _random.nextInt(9) + 2; // 2..10
      final b = _random.nextInt(a) + 1; // 1..a
      final ans = a - b;
      return MathQuestion(
        id: 'q_${index}_m2s_${a}_$b',
        tier: MathTier.middle,
        kind: MathQuestionKind.arithmetic,
        operands: [a, b],
        operators: const ['-'],
        correctAnswer: ans,
        options: _buildOptions(ans, minVal: 0, maxVal: 10),
        promptText: '$a - $b = ?',
        spokenPrompt: '$a 减 $b 等于几？',
        itemEmoji: emoji,
      );
    }
  }

  MathQuestion _generateMultiWithinTen(int index, String emoji) {
    final mode = _random.nextInt(3); // 0: 连加, 1: 连减, 2: 加减混合
    int a, b, c;
    List<String> ops;

    if (mode == 0) {
      a = _random.nextInt(4) + 1; // 1..4
      b = _random.nextInt(4) + 1; // 1..4
      c = _random.nextInt(max(1, 10 - a - b)) + 1;
      ops = const ['+', '+'];
    } else if (mode == 1) {
      a = _random.nextInt(4) + 7; // 7..10
      b = _random.nextInt(a - 2) + 1;
      c = _random.nextInt(a - b) + 1;
      ops = const ['-', '-'];
    } else {
      a = _random.nextInt(5) + 3; // 3..7
      b = _random.nextInt(10 - a) + 1; // a+b <= 10
      c = _random.nextInt(a + b - 1) + 1;
      ops = const ['+', '-'];
    }

    final ans = _evalExpression([a, b, c], ops);
    final expr = '$a ${ops[0]} $b ${ops[1]} $c = ?';
    return MathQuestion(
      id: 'q_${index}_m3_${a}_${b}_$c',
      tier: MathTier.middle,
      kind: MathQuestionKind.arithmetic,
      operands: [a, b, c],
      operators: ops,
      correctAnswer: ans,
      options: _buildOptions(ans, minVal: 0, maxVal: 10),
      promptText: expr,
      spokenPrompt: _toSpoken([a, b, c], ops),
      itemEmoji: emoji,
    );
  }

  MathQuestion _generateMakeTen(
    int index,
    String emoji, {
    MathTier overrideTier = MathTier.seniorMakeTen,
  }) {
    // 严格生成 20 以内进位加法（a, b in 2..9 且 a + b >= 11）
    final a = _random.nextInt(8) + 2; // 2..9
    final minB = max(2, 11 - a);
    final b = _random.nextInt(10 - minB) + minB; // minB..9
    final ans = a + b;
    return MathQuestion(
      id: 'q_${index}_mk10_${a}_$b',
      tier: overrideTier,
      kind: MathQuestionKind.arithmetic,
      operands: [a, b],
      operators: const ['+'],
      correctAnswer: ans,
      options: _buildOptions(ans, minVal: 10, maxVal: 20),
      promptText: '$a + $b = ?',
      spokenPrompt: '$a 加 $b 等于几？可以试试凑十法哦！',
      itemEmoji: emoji,
    );
  }

  MathQuestion _generateBreakTen(
    int index,
    String emoji, {
    MathTier overrideTier = MathTier.seniorBreakTen,
  }) {
    // 严格生成 20 以内退位减法（a in 11..18, b in 2..9 且 个位 < b）
    final a = _random.nextInt(8) + 11; // 11..18
    final ones = a % 10;
    final minB = ones + 1; // 保证不够减，触发破十法
    final b = _random.nextInt(10 - minB) + minB; // minB..9
    final ans = a - b;
    return MathQuestion(
      id: 'q_${index}_bk10_${a}_$b',
      tier: overrideTier,
      kind: MathQuestionKind.arithmetic,
      operands: [a, b],
      operators: const ['-'],
      correctAnswer: ans,
      options: _buildOptions(ans, minVal: 1, maxVal: 12),
      promptText: '$a - $b = ?',
      spokenPrompt: '$a 减 $b 等于几？可以试试破十法哦！',
      itemEmoji: emoji,
    );
  }

  MathQuestion _generateMultiWithinTwenty(int index, String emoji) {
    final mode = _random.nextInt(3);
    int a, b, c;
    List<String> ops;

    if (mode == 0) {
      // 连加（先凑十再加第三个数，结果 <= 20）
      a = _random.nextInt(4) + 6; // 6..9
      b = _random.nextInt(4) + 4; // 4..7
      final mid = a + b;
      c = _random.nextInt(max(1, 20 - mid)) + 1;
      ops = const ['+', '+'];
    } else if (mode == 1) {
      // 连减（13..19 连续减两次，保证 >= 0）
      a = _random.nextInt(7) + 13; // 13..19
      b = _random.nextInt(6) + 3; // 3..8
      final mid = a - b;
      c = _random.nextInt(max(1, mid - 1)) + 1;
      ops = const ['-', '-'];
    } else {
      // 加减混合（如 8 + 6 - 5 或 14 - 7 + 5）
      if (_random.nextBool()) {
        a = _random.nextInt(4) + 6; // 6..9
        b = _random.nextInt(5) + 4; // 4..8
        final mid = a + b;
        c = _random.nextInt(min(9, mid - 1)) + 2;
        ops = const ['+', '-'];
      } else {
        a = _random.nextInt(7) + 12; // 12..18
        b = _random.nextInt(6) + 4; // 4..9
        final mid = a - b;
        c = _random.nextInt(min(8, 20 - mid)) + 1;
        ops = const ['-', '+'];
      }
    }

    final ans = _evalExpression([a, b, c], ops);
    return MathQuestion(
      id: 'q_${index}_s3_${a}_${b}_$c',
      tier: MathTier.seniorMixed,
      kind: MathQuestionKind.arithmetic,
      operands: [a, b, c],
      operators: ops,
      correctAnswer: ans,
      options: _buildOptions(ans, minVal: 0, maxVal: 20),
      promptText: '$a ${ops[0]} $b ${ops[1]} $c = ?',
      spokenPrompt: _toSpoken([a, b, c], ops),
      itemEmoji: emoji,
    );
  }

  int _evalExpression(List<int> operands, List<String> operators) {
    int acc = operands.first;
    for (int i = 0; i < operators.length; i++) {
      if (operators[i] == '+') {
        acc += operands[i + 1];
      } else {
        acc -= operands[i + 1];
      }
    }
    return acc;
  }

  String _toSpoken(List<int> operands, List<String> operators) {
    final buffer = StringBuffer('${operands.first}');
    for (int i = 0; i < operators.length; i++) {
      buffer.write(operators[i] == '+' ? ' 加 ' : ' 减 ');
      buffer.write('${operands[i + 1]}');
    }
    buffer.write(' 等于几？');
    return buffer.toString();
  }

  List<int> _buildOptions(
    int correct, {
    required int minVal,
    required int maxVal,
  }) {
    final set = <int>{correct};
    // 优先生成接近正确答案的干扰项（±1, ±2），提高辨析训练价值
    final candidates = <int>[
      correct - 1,
      correct + 1,
      correct - 2,
      correct + 2,
      correct + 3,
      correct - 3,
    ].where((v) => v >= minVal && v <= maxVal).toList()
      ..shuffle(_random);

    for (final c in candidates) {
      if (set.length >= 4) break;
      set.add(c);
    }

    while (set.length < 4) {
      set.add(_random.nextInt(maxVal - minVal + 1) + minVal);
    }

    return set.toList()..shuffle(_random);
  }
}
