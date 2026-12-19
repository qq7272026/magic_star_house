/// 数学分级定义（小班 → 中班 → 大班）
enum MathTier {
  junior(
    id: 'junior',
    title: '小班 · 认数启蒙',
    subtitle: '1~10 认数、实物点数与比大小',
    badge: 'L1',
  ),
  middle(
    id: 'middle',
    title: '中班 · 10以内加减',
    subtitle: '10以内两数加减、三数连加连减',
    badge: 'L2',
  ),
  seniorMakeTen(
    id: 'senior_make_ten',
    title: '大班 · 凑十法专练',
    subtitle: '20以内进位加法（看大数、拆小数、凑成十）',
    badge: 'L3+',
  ),
  seniorBreakTen(
    id: 'senior_break_ten',
    title: '大班 · 破十法专练',
    subtitle: '20以内退位减法（拆成10和几、10减再加几）',
    badge: 'L3-',
  ),
  seniorMixed(
    id: 'senior_mixed',
    title: '大班 · 20以内综合',
    subtitle: '20以内两数与多数连加、连减、加减混合',
    badge: 'L3',
  );

  const MathTier({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
}

/// 数学题型
enum MathQuestionKind {
  counting, // 小班数一数实物数量
  compare, // 小班比大小（选更大的数）
  arithmetic, // 两数或多数加减运算
}

/// 算理讲解可视化类型
enum ExplanationVisualType {
  objectCounting, // 实物点数 / 合并 / 划掉
  makeTenTree, // 凑十法树状拆解图
  breakTenTree, // 破十法树状拆解图
  multiStepFlow, // 多数运算从左到右分步高亮
  compareGroups, // 两组实物数量对比
}

/// 单道随机数学题模型
class MathQuestion {
  const MathQuestion({
    required this.id,
    required this.tier,
    required this.kind,
    required this.operands,
    required this.operators,
    required this.correctAnswer,
    required this.options,
    required this.promptText,
    required this.spokenPrompt,
    this.itemEmoji = '🍓',
  });

  final String id;
  final MathTier tier;
  final MathQuestionKind kind;

  /// 参与运算的数字列表（如 [8, 5] 或 [7, 6, 4]）
  final List<int> operands;

  /// 运算符列表（长度为 operands.length - 1，如 ['+'] 或 ['+', '-']）
  final List<String> operators;

  final int correctAnswer;
  final List<int> options;

  /// 展示在界面上的题干表达式，如 "8 + 5 = ?"
  final String promptText;

  /// 朗读给孩子的语音题干
  final String spokenPrompt;

  /// 低龄实物计数图标（草莓、星星、糖果、小花等）
  final String itemEmoji;

  bool get isMultiNumber => operands.length >= 3;
}

/// 分步讲解中的单一步骤
class ExplanationStep {
  const ExplanationStep({
    required this.title,
    required this.detail,
    required this.voiceText,
    this.highlightFormula,
  });

  final String title;
  final String detail;
  final String voiceText;
  final String? highlightFormula;
}

/// 完整的动态讲解数据包
class MathExplanation {
  const MathExplanation({
    required this.visualType,
    required this.strategyName,
    required this.summaryTip,
    required this.steps,
    this.makeTenData,
    this.breakTenData,
    this.multiStepSnapshots = const [],
  });

  final ExplanationVisualType visualType;
  final String strategyName;
  final String summaryTip;
  final List<ExplanationStep> steps;
  final MakeTenVisualData? makeTenData;
  final BreakTenVisualData? breakTenData;
  final List<MultiStepSnapshot> multiStepSnapshots;
}

/// 凑十法树状拆解数据（如 8 + 5 → 把 5 拆成 2 和 3，8+2=10，10+3=13）
class MakeTenVisualData {
  const MakeTenVisualData({
    required this.bigNumber,
    required this.smallNumber,
    required this.needToTen,
    required this.remainder,
    required this.answer,
    required this.splitSecondOperand,
  });

  final int bigNumber;
  final int smallNumber;
  final int needToTen;
  final int remainder;
  final int answer;

  /// true 表示拆右边数字，false 表示拆左边数字
  final bool splitSecondOperand;
}

/// 破十法树状拆解数据（如 13 - 8 → 把 13 拆成 10 和 3，10-8=2，2+3=5）
class BreakTenVisualData {
  const BreakTenVisualData({
    required this.minuend,
    required this.subtrahend,
    required this.onesDigit,
    required this.tenMinusSubtrahend,
    required this.answer,
  });

  final int minuend;
  final int subtrahend;
  final int onesDigit;
  final int tenMinusSubtrahend;
  final int answer;
}

/// 多数运算单步化简快照
class MultiStepSnapshot {
  const MultiStepSnapshot({
    required this.stepIndex,
    required this.left,
    required this.operatorSymbol,
    required this.right,
    required this.result,
    required this.remainingExpression,
    this.subStrategyHint,
  });

  final int stepIndex;
  final int left;
  final String operatorSymbol;
  final int right;
  final int result;
  final String remainingExpression;
  final String? subStrategyHint;
}
