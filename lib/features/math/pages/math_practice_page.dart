import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/skye_mascot.dart';
import '../../../models/math_models.dart';
import '../engine/math_explainer.dart';
import '../engine/math_question_generator.dart';
import '../widgets/math_explanation_board.dart';

/// 数学互动答题页（安卓平板横屏双栏优先 + 手机竖屏自适应 + 动态分步讲解）
class MathPracticePage extends StatefulWidget {
  const MathPracticePage({
    super.key,
    required this.tier,
    required this.controller,
  });

  final MathTier tier;
  final AppController controller;

  @override
  State<MathPracticePage> createState() => _MathPracticePageState();
}

class _MathPracticePageState extends State<MathPracticePage> {
  final _generator = MathQuestionGenerator();
  final _explainer = const MathExplainer();

  late List<MathQuestion> _questions;
  int _index = 0;
  int _wrongAttempts = 0;
  int _roundStars = 0;
  bool _showExplanation = false;
  bool _roundFinished = false;
  SkyeMood _mood = SkyeMood.happy;
  String _skyeMessage = '准备好了吗？天天陪你一起算！';

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  void _startNewRound() {
    final s = widget.controller.settings;
    _questions = _generator.generateRound(
      tier: widget.tier,
      count: s.questionsPerRound,
      allowMultiNumber: s.allowMultiNumberMath,
    );
    _index = 0;
    _wrongAttempts = 0;
    _roundStars = 0;
    _showExplanation = false;
    _roundFinished = false;
    _mood = SkyeMood.happy;
    _skyeMessage = '选出正确的魔法气泡吧！';
    if (_questions.isNotEmpty) {
      VoiceService.instance.speak(_questions.first.spokenPrompt);
    }
  }

  MathQuestion get _currentQuestion => _questions[_index];

  Future<void> _onSelectOption(int chosen) async {
    if (_roundFinished || _showExplanation) return;
    final q = _currentQuestion;

    if (chosen == q.correctAnswer) {
      _roundStars++;
      await widget.controller.recordMathResult(
        isCorrect: true,
        expression: q.promptText,
      );
      setState(() {
        _mood = SkyeMood.celebrating;
        _skyeMessage = '哇，答对啦！天天给你点大大的赞 ⭐';
      });
      await VoiceService.instance.speak('太棒啦，答对啦！');

      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      if (_index + 1 >= _questions.length) {
        setState(() {
          _roundFinished = true;
          _mood = SkyeMood.celebrating;
          _skyeMessage = '这一关全部通关啦！你一共拿到了 $_roundStars 颗魔法星星！';
        });
        VoiceService.instance.speak('恭喜宝贝全部通关，你真是数学小天才！');
      } else {
        setState(() {
          _index++;
          _wrongAttempts = 0;
          _mood = SkyeMood.happy;
          _skyeMessage = '下一题来啦，加油哦！';
        });
        VoiceService.instance.speak(_currentQuestion.spokenPrompt);
      }
    } else {
      _wrongAttempts++;
      await widget.controller.recordMathResult(
        isCorrect: false,
        expression: q.promptText,
      );

      final autoExplain = widget.controller.settings.autoExplainOnTwoMistakes &&
          _wrongAttempts >= 2;
      setState(() {
        _mood = SkyeMood.encouraging;
        if (autoExplain) {
          _showExplanation = true;
          _skyeMessage = '没关系呀，天天一步一步讲给你听！';
        } else {
          _skyeMessage = '差一点点哦，再数一数，或者点“天天讲一讲”！';
        }
      });
      if (!autoExplain) {
        VoiceService.instance.speak('没关系，再仔细想一想，也可以让天天讲给你听哦！');
      }
    }
  }

  void _openExplanation() {
    setState(() {
      _showExplanation = true;
      _mood = SkyeMood.thinking;
      _skyeMessage = '跟着天天一步一步看，马上就懂啦！';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tier.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.creamBackground,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Chip(
                backgroundColor: AppTheme.butterYellowSoft,
                label: Text(
                  '第 ${_index + 1} / ${_questions.length} 题  ·  ⭐ $_roundStars',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _roundFinished
          ? _buildFinishView()
          : ResponsiveLayout(
              mobile: _buildMobileBody(),
              tablet: _buildTabletBody(),
            ),
    );
  }

  Widget _buildTabletBody() {
    final q = _currentQuestion;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 左侧：天天陪伴区 + 实物/讲解画板
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SkyeMascot(
                    mood: _mood,
                    size: _showExplanation ? 120 : 170,
                    message: _skyeMessage,
                  ),
                  const SizedBox(height: 16),
                  if (_showExplanation)
                    MathExplanationBoard(
                      question: q,
                      explanation: _explainer.explain(q),
                      onClose: () => setState(() {
                        _showExplanation = false;
                        _mood = SkyeMood.happy;
                        _skyeMessage = '听懂啦，现在试着选出答案吧！';
                      }),
                    )
                  else if (q.kind == MathQuestionKind.counting)
                    _CountingItemsCard(
                      count: q.correctAnswer,
                      emoji: q.itemEmoji,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          // 右侧：大号题目与答题区
          Expanded(
            flex: 6,
            child: _buildQuestionPanel(q),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody() {
    final q = _currentQuestion;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SkyeMascot(
            mood: _mood,
            size: 110,
            message: _skyeMessage,
          ),
          const SizedBox(height: 12),
          if (_showExplanation)
            MathExplanationBoard(
              question: q,
              explanation: _explainer.explain(q),
              onClose: () => setState(() => _showExplanation = false),
            )
          else ...[
            if (q.kind == MathQuestionKind.counting) ...[
              _CountingItemsCard(
                count: q.correctAnswer,
                emoji: q.itemEmoji,
              ),
              const SizedBox(height: 12),
            ],
            _buildQuestionPanel(q),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionPanel(MathQuestion q) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.skyePink.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton.filledTonal(
                onPressed: () => VoiceService.instance.speak(q.spokenPrompt),
                icon: const Icon(Icons.volume_up_rounded),
                tooltip: '再读一遍题目',
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _openExplanation,
                icon: const Icon(Icons.lightbulb_outline_rounded,
                    color: AppTheme.skyePinkDark),
                label: const Text('天天讲一讲'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            q.promptText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w900,
              color: AppTheme.warmText,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: q.options.map((opt) {
              return SizedBox(
                width: 120,
                height: 76,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.skyePinkSoft,
                    foregroundColor: AppTheme.warmText,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                      side: const BorderSide(
                          color: AppTheme.skyePink, width: 2),
                    ),
                  ),
                  onPressed: () => _onSelectOption(opt),
                  child: Text(
                    '$opt',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkyeMascot(
              mood: SkyeMood.celebrating,
              size: 190,
              message: _skyeMessage,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.skyePink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => setState(_startNewRound),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('再来一关'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('返回选关'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountingItemsCard extends StatelessWidget {
  const _CountingItemsCard({required this.count, required this.emoji});

  final int count;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.butterYellowSoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: List.generate(
          count,
          (_) => Text(emoji, style: const TextStyle(fontSize: 38)),
        ),
      ),
    );
  }
}
