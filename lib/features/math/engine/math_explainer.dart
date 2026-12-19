import 'dart:math';
import '../../../models/math_models.dart';

/// 动态数学分步讲解引擎
/// 根据任意随机生成的算式，自动识别算理并生成儿童友好的可视化步骤与语音文案
class MathExplainer {
  const MathExplainer();

  MathExplanation explain(MathQuestion question) {
    switch (question.kind) {
      case MathQuestionKind.counting:
        return _explainCounting(question);
      case MathQuestionKind.compare:
        return _explainCompare(question);
      case MathQuestionKind.arithmetic:
        if (question.isMultiNumber) {
          return _explainMultiStep(question);
        }
        return _explainTwoNumbers(question);
    }
  }

  MathExplanation _explainCounting(MathQuestion q) {
    final n = q.correctAnswer;
    final countSequence = List.generate(n, (i) => '${i + 1}').join('、');
    return MathExplanation(
      visualType: ExplanationVisualType.objectCounting,
      strategyName: '小手指点一点 · 实物点数法',
      summaryTip: '按顺序一个一个数，不重复、不漏掉！',
      steps: [
        ExplanationStep(
          title: '第 1 步：排好队数一数',
          detail: '跟着天天从左到右点一点：$countSequence',
          voiceText: '我们跟着天天从左到右一个一个数：$countSequence。',
          highlightFormula: '一共有 $n 个 ${q.itemEmoji}',
        ),
        ExplanationStep(
          title: '第 2 步：记住最后数到的数字',
          detail: '最后一个数到的是 $n，所以答案就是 $n！',
          voiceText: '最后一个数到的是 $n，所以一共有 $n 个！',
          highlightFormula: '答案 = $n',
        ),
      ],
    );
  }

  MathExplanation _explainCompare(MathQuestion q) {
    final a = q.operands[0];
    final b = q.operands[1];
    final bigger = max(a, b);
    final smaller = min(a, b);
    final diff = bigger - smaller;
    return MathExplanation(
      visualType: ExplanationVisualType.compareGroups,
      strategyName: '排排队比多少',
      summaryTip: '谁的数量排得更长、更多，那个数就更大！',
      steps: [
        ExplanationStep(
          title: '第 1 步：看两组实物',
          detail: '左边有 $a 个 ${q.itemEmoji}，右边有 $b 个 ${q.itemEmoji}。',
          voiceText: '左边有 $a 个，右边有 $b 个。',
          highlightFormula: '$a  vs  $b',
        ),
        ExplanationStep(
          title: '第 2 步：比一比谁更多',
          detail: '$bigger 比 $smaller 多了 $diff 个，所以 $bigger 更大！',
          voiceText: '$bigger 比 $smaller 多了 $diff 个，所以 $bigger 更大哦！',
          highlightFormula: '$bigger > $smaller',
        ),
      ],
    );
  }

  MathExplanation _explainTwoNumbers(MathQuestion q) {
    final a = q.operands[0];
    final b = q.operands[1];
    final op = q.operators[0];

    // 1. 识别 20 以内进位加法 → 凑十法
    if (op == '+' && a < 10 && b < 10 && a + b > 10) {
      final splitSecond = a >= b;
      final big = splitSecond ? a : b;
      final small = splitSecond ? b : a;
      final needToTen = 10 - big;
      final remainder = small - needToTen;
      final ans = a + b;

      return MathExplanation(
        visualType: ExplanationVisualType.makeTenTree,
        strategyName: '大班必杀技 · 凑十法',
        summaryTip: '口诀：看大数，拆小数，凑成十，加剩数！',
        makeTenData: MakeTenVisualData(
          bigNumber: big,
          smallNumber: small,
          needToTen: needToTen,
          remainder: remainder,
          answer: ans,
          splitSecondOperand: splitSecond,
        ),
        steps: [
          ExplanationStep(
            title: '第 1 步：看大数，想好朋友',
            detail: '大数是 $big，$big 和 $needToTen 是凑成 10 的好朋友！',
            voiceText: '先看大数 $big，$big 和 $needToTen 可以凑成 10。',
            highlightFormula: '$big + $needToTen = 10',
          ),
          ExplanationStep(
            title: '第 2 步：拆小数',
            detail: '把小数 $small 拆成 $needToTen 和 $remainder。',
            voiceText: '所以我们把小数 $small 拆成 $needToTen 和 $remainder。',
            highlightFormula: '$small → $needToTen 和 $remainder',
          ),
          ExplanationStep(
            title: '第 3 步：凑成十，加剩数',
            detail: '先算 $big + $needToTen = 10，再用 10 + $remainder = $ans！',
            voiceText: '先算 $big 加 $needToTen 等于 10，再用 10 加剩下的 $remainder，等于 $ans！',
            highlightFormula: '10 + $remainder = $ans',
          ),
        ],
      );
    }

    // 2. 识别 20 以内退位减法 → 破十法
    if (op == '-' && a > 10 && a < 20 && (a % 10) < b) {
      final ones = a % 10;
      final tenMinusB = 10 - b;
      final ans = a - b;

      return MathExplanation(
        visualType: ExplanationVisualType.breakTenTree,
        strategyName: '大班必杀技 · 破十法',
        summaryTip: '口诀：个位不够减，拆成 10 和几，先用 10 来减，结果加个位！',
        breakTenData: BreakTenVisualData(
          minuend: a,
          subtrahend: b,
          onesDigit: ones,
          tenMinusSubtrahend: tenMinusB,
          answer: ans,
        ),
        steps: [
          ExplanationStep(
            title: '第 1 步：拆成 10 和个位',
            detail: '个位 $ones 减 $b 不够减，把 $a 拆成 10 和 $ones。',
            voiceText: '个位 $ones 减 $b 不够减，我们把 $a 拆成 10 和 $ones。',
            highlightFormula: '$a → 10 和 $ones',
          ),
          ExplanationStep(
            title: '第 2 步：先用 10 去减',
            detail: '先算 10 - $b = $tenMinusB。',
            voiceText: '先用 10 减 $b，等于 $tenMinusB。',
            highlightFormula: '10 - $b = $tenMinusB',
          ),
          ExplanationStep(
            title: '第 3 步：加上剩下的个位',
            detail: '再用 $tenMinusB + $ones = $ans！',
            voiceText: '再用 $tenMinusB 加上剩下的 $ones，等于 $ans！',
            highlightFormula: '$tenMinusB + $ones = $ans',
          ),
        ],
      );
    }

    // 3. 常规 10 以内或无进退位两数加减 → 实物合并/划掉法
    final ans = q.correctAnswer;
    if (op == '+') {
      return MathExplanation(
        visualType: ExplanationVisualType.objectCounting,
        strategyName: '合起来数一数 · 加法小魔法',
        summaryTip: '加法就是把两堆宝贝合在一起，越加越多！',
        steps: [
          ExplanationStep(
            title: '第 1 步：摆出两堆小宝贝',
            detail: '先有 $a 个 ${q.itemEmoji}，又来了 $b 个 ${q.itemEmoji}。',
            voiceText: '先有 $a 个，又来了 $b 个。',
            highlightFormula: '$a 个 + $b 个',
          ),
          ExplanationStep(
            title: '第 2 步：接着往后数',
            detail: '从 $a 往后数 $b 个数，一共是 $ans 个！',
            voiceText: '合在一起从 $a 往后数 $b 个，一共是 $ans 个！',
            highlightFormula: '$a + $b = $ans',
          ),
        ],
      );
    } else {
      return MathExplanation(
        visualType: ExplanationVisualType.objectCounting,
        strategyName: '划掉再数一数 · 减法小魔法',
        summaryTip: '减法就是从总数里拿走一部分，看看还剩多少！',
        steps: [
          ExplanationStep(
            title: '第 1 步：摆出全部宝贝',
            detail: '原来一共有 $a 个 ${q.itemEmoji}。',
            voiceText: '原来一共有 $a 个。',
            highlightFormula: '共有 $a 个',
          ),
          ExplanationStep(
            title: '第 2 步：划掉拿走的 $b 个',
            detail: '划掉 $b 个后，数一数还剩下 $ans 个！',
            voiceText: '拿走 $b 个，还剩下 $ans 个！',
            highlightFormula: '$a - $b = $ans',
          ),
        ],
      );
    }
  }

  MathExplanation _explainMultiStep(MathQuestion q) {
    final snapshots = <MultiStepSnapshot>[];
    final steps = <ExplanationStep>[];

    int current = q.operands.first;
    for (int i = 0; i < q.operators.length; i++) {
      final op = q.operators[i];
      final right = q.operands[i + 1];
      final nextVal = op == '+' ? current + right : current - right;

      // 构造剩余化简算式
      final remainingBuf = StringBuffer('$nextVal');
      for (int j = i + 1; j < q.operators.length; j++) {
        remainingBuf.write(' ${q.operators[j]} ${q.operands[j + 1]}');
      }

      // 判断这一小步是否用到了凑十法或破十法
      String? subHint;
      if (op == '+' && current < 10 && right < 10 && nextVal > 10) {
        final big = max(current, right);
        final small = min(current, right);
        subHint = '小提示：这里用凑十法，把 $small 拆成 ${10 - big} 和 ${small - (10 - big)}';
      } else if (op == '-' && current > 10 && current < 20 && (current % 10) < right) {
        subHint = '小提示：这里用破十法，10 - $right = ${10 - right}，再加 ${current % 10}';
      }

      snapshots.add(
        MultiStepSnapshot(
          stepIndex: i + 1,
          left: current,
          operatorSymbol: op,
          right: right,
          result: nextVal,
          remainingExpression: remainingBuf.toString(),
          subStrategyHint: subHint,
        ),
      );

      final opWord = op == '+' ? '加' : '减';
      steps.add(
        ExplanationStep(
          title: '第 ${i + 1} 步：从左到右先算前面两个数',
          detail: '先算 $current $op $right = $nextVal${subHint != null ? '（$subHint）' : ''}',
          voiceText: '第 ${i + 1} 步，先算 $current $opWord $right 等于 $nextVal。',
          highlightFormula: '$current $op $right = $nextVal',
        ),
      );

      current = nextVal;
    }

    return MathExplanation(
      visualType: ExplanationVisualType.multiStepFlow,
      strategyName: '多数运算 · 从左到右接力算',
      summaryTip: '遇到三个数连算别慌张，从左往右一步一步算出中间结果！',
      steps: steps,
      multiStepSnapshots: snapshots,
    );
  }
}
