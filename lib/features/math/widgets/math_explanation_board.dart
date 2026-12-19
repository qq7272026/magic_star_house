import 'package:flutter/material.dart';
import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/math_models.dart';

/// 动态数学可视化讲解画板（支持凑十法树状图、破十法树状图、实物点数、多数分步高亮）
class MathExplanationBoard extends StatefulWidget {
  const MathExplanationBoard({
    super.key,
    required this.question,
    required this.explanation,
    required this.onClose,
  });

  final MathQuestion question;
  final MathExplanation explanation;
  final VoidCallback onClose;

  @override
  State<MathExplanationBoard> createState() => _MathExplanationBoardState();
}

class _MathExplanationBoardState extends State<MathExplanationBoard> {
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _speakCurrentStep();
  }

  void _speakCurrentStep() {
    if (_currentStep < widget.explanation.steps.length) {
      VoiceService.instance.speak(widget.explanation.steps[_currentStep].voiceText);
    }
  }

  void _goStep(int next) {
    setState(() {
      _currentStep = next.clamp(0, widget.explanation.steps.length - 1);
    });
    _speakCurrentStep();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.explanation.steps[_currentStep];
    final totalSteps = widget.explanation.steps.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.skyePinkSoft, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppTheme.skyePink.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题栏
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.butterYellowSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '✨ ${widget.explanation.strategyName}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.warmText,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _speakCurrentStep,
                tooltip: '再读一遍',
                icon: const Icon(Icons.volume_up_rounded,
                    color: AppTheme.skyePinkDark, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.explanation.summaryTip,
            style: const TextStyle(
              color: AppTheme.softText,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // 核心可视化图解区
          _buildVisualArea(),
          const SizedBox(height: 16),

          // 当前步骤卡片
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.lavenderSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.warmText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.detail,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: AppTheme.warmText,
                  ),
                ),
                if (step.highlightFormula != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      step.highlightFormula!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.skyePinkDark,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 底部步骤切换按钮
          Row(
            children: [
              if (_currentStep > 0)
                OutlinedButton.icon(
                  onPressed: () => _goStep(_currentStep - 1),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('上一步'),
                ),
              const Spacer(),
              Text(
                '${_currentStep + 1} / $totalSteps',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.softText,
                ),
              ),
              const Spacer(),
              if (_currentStep < totalSteps - 1)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.skyePink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _goStep(_currentStep + 1),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('下一步'),
                )
              else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.mintGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('我听懂啦！'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisualArea() {
    switch (widget.explanation.visualType) {
      case ExplanationVisualType.makeTenTree:
        return _MakeTenDiagram(
          data: widget.explanation.makeTenData!,
          activeStep: _currentStep,
        );
      case ExplanationVisualType.breakTenTree:
        return _BreakTenDiagram(
          data: widget.explanation.breakTenData!,
          activeStep: _currentStep,
        );
      case ExplanationVisualType.multiStepFlow:
        return _MultiStepDiagram(
          snapshots: widget.explanation.multiStepSnapshots,
          activeStep: _currentStep,
        );
      case ExplanationVisualType.compareGroups:
        return _CompareVisual(question: widget.question);
      case ExplanationVisualType.objectCounting:
        return _ObjectCountingVisual(question: widget.question);
    }
  }
}

/// 凑十法树状拆解图
class _MakeTenDiagram extends StatelessWidget {
  const _MakeTenDiagram({required this.data, required this.activeStep});

  final MakeTenVisualData data;
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final leftNum = data.splitSecondOperand ? data.bigNumber : data.smallNumber;
    final rightNum =
        data.splitSecondOperand ? data.smallNumber : data.bigNumber;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.skyePinkSoft.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NumberBubble(
                value: '$leftNum',
                color: data.splitSecondOperand
                    ? AppTheme.skyePink
                    : AppTheme.lavender,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('+',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ),
              _NumberBubble(
                value: '$rightNum',
                color: data.splitSecondOperand
                    ? AppTheme.lavender
                    : AppTheme.skyePink,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('=',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ),
              _NumberBubble(
                value: activeStep >= 2 ? '${data.answer}' : '?',
                color: activeStep >= 2
                    ? AppTheme.mintGreen
                    : AppTheme.butterYellow,
              ),
            ],
          ),
          if (activeStep >= 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '把 ${data.smallNumber} 拆成  ',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                _SmallTag('${data.needToTen}', AppTheme.skyePink),
                const Text('  和  ',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                _SmallTag('${data.remainder}', AppTheme.gentleOrange),
              ],
            ),
          ],
          if (activeStep >= 2) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                _EquationChip(
                    '${data.bigNumber} + ${data.needToTen} = 10',
                    AppTheme.skyePink),
                _EquationChip(
                    '10 + ${data.remainder} = ${data.answer}',
                    AppTheme.mintGreen),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 破十法树状拆解图
class _BreakTenDiagram extends StatelessWidget {
  const _BreakTenDiagram({required this.data, required this.activeStep});

  final BreakTenVisualData data;
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.skyBlueSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NumberBubble(value: '${data.minuend}', color: AppTheme.skyBlue),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('-',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ),
              _NumberBubble(
                  value: '${data.subtrahend}', color: AppTheme.gentleOrange),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('=',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ),
              _NumberBubble(
                value: activeStep >= 2 ? '${data.answer}' : '?',
                color: activeStep >= 2
                    ? AppTheme.mintGreen
                    : AppTheme.butterYellow,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '把 ${data.minuend} 拆成  ',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const _SmallTag('10', AppTheme.skyBlue),
              const Text('  和  ',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              _SmallTag('${data.onesDigit}', AppTheme.lavender),
            ],
          ),
          if (activeStep >= 1) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                _EquationChip(
                  '10 - ${data.subtrahend} = ${data.tenMinusSubtrahend}',
                  AppTheme.skyBlue,
                ),
                if (activeStep >= 2)
                  _EquationChip(
                    '${data.tenMinusSubtrahend} + ${data.onesDigit} = ${data.answer}',
                    AppTheme.mintGreen,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 多数运算从左到右分步流程图
class _MultiStepDiagram extends StatelessWidget {
  const _MultiStepDiagram({required this.snapshots, required this.activeStep});

  final List<MultiStepSnapshot> snapshots;
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(snapshots.length, (index) {
        final snap = snapshots[index];
        final isActive = index == activeStep;
        final isPast = index < activeStep;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.butterYellowSoft
                : isPast
                    ? AppTheme.mintGreenSoft
                    : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? AppTheme.butterYellow : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor:
                    isActive ? AppTheme.skyePink : AppTheme.mintGreen,
                child: Text(
                  '${snap.stepIndex}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '先算 ${snap.left} ${snap.operatorSymbol} ${snap.right} = ${snap.result}   →   变成：${snap.remainingExpression}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    color: AppTheme.warmText,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _ObjectCountingVisual extends StatelessWidget {
  const _ObjectCountingVisual({required this.question});

  final MathQuestion question;

  @override
  Widget build(BuildContext context) {
    final emoji = question.itemEmoji;
    if (question.kind == MathQuestionKind.counting) {
      return _EmojiGroupBox(
        title: '一共有 ${question.correctAnswer} 个',
        count: question.correctAnswer,
        emoji: emoji,
      );
    }

    final a = question.operands[0];
    final b = question.operands[1];
    final isAdd = question.operators.first == '+';

    if (isAdd) {
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          _EmojiGroupBox(title: '$a 个', count: a, emoji: emoji),
          const Text('+',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          _EmojiGroupBox(title: '$b 个', count: b, emoji: emoji),
        ],
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.mintGreenSoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(a, (i) {
            final crossed = i >= a - b;
            return Opacity(
              opacity: crossed ? 0.35 : 1.0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 28)),
                  if (crossed)
                    const Icon(Icons.close_rounded,
                        color: AppTheme.skyePinkDark, size: 30),
                ],
              ),
            );
          }),
        ),
      );
    }
  }
}

class _CompareVisual extends StatelessWidget {
  const _CompareVisual({required this.question});

  final MathQuestion question;

  @override
  Widget build(BuildContext context) {
    final a = question.operands[0];
    final b = question.operands[1];
    return Row(
      children: [
        Expanded(
          child: _EmojiGroupBox(
            title: '$a 个',
            count: a,
            emoji: question.itemEmoji,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text('VS',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.skyePinkDark)),
        ),
        Expanded(
          child: _EmojiGroupBox(
            title: '$b 个',
            count: b,
            emoji: question.itemEmoji,
          ),
        ),
      ],
    );
  }
}

class _EmojiGroupBox extends StatelessWidget {
  const _EmojiGroupBox({
    required this.title,
    required this.count,
    required this.emoji,
  });

  final String title;
  final int count;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.butterYellowSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: List.generate(
              count,
              (_) => Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(height: 6),
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        ],
      ),
    );
  }
}

class _NumberBubble extends StatelessWidget {
  const _NumberBubble({required this.value, required this.color});

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
      ),
    );
  }
}

class _EquationChip extends StatelessWidget {
  const _EquationChip(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 17,
        ),
      ),
    );
  }
}
