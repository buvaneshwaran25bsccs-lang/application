import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/dinosaur_data.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';

class QuizScreen extends StatefulWidget {
  final GameState gameState;

  const QuizScreen({super.key, required this.gameState});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selectedOption;
  bool _finished = false;

  void _selectAnswer(int optionIndex) {
    if (_selectedOption != null) return;
    HapticFeedback.lightImpact();
    final question = DinosaurData.quizQuestions[_index];
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == question.correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_index + 1 < DinosaurData.quizQuestions.length) {
      setState(() {
        _index++;
        _selectedOption = null;
      });
    } else {
      widget.gameState
          .recordQuizResult(_score, DinosaurData.quizQuestions.length);
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selectedOption = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final total = DinosaurData.quizQuestions.length;
      final wrong = total - _score;
      final percent = ((_score / total) * 100).round();
      final stars = _score * 10;
      final String title;
      final String encouragement;
      if (_score == total) {
        title = 'Dino Genius!';
        encouragement =
            'Perfect score! You are a true master paleontologist!';
      } else if (_score >= total - 2) {
        title = 'Awesome Job!';
        encouragement =
            'You know so much about dinosaurs! Keep up the great work!';
      } else {
        title = 'Great Effort!';
        encouragement =
            'Every explorer learns something new—try again to beat your score!';
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.sandyAmber,
                    size: 86,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    encouragement,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedInk,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _QuizResultCard(
                          label: 'Score',
                          value: '$percent%',
                          icon: Icons.percent_rounded,
                          color: AppColors.skyTeal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuizResultCard(
                          label: 'Correct',
                          value: '$_score',
                          icon: Icons.check_circle_rounded,
                          color: AppColors.dinoGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuizResultCard(
                          label: 'Wrong',
                          value: '$wrong',
                          icon: Icons.cancel_rounded,
                          color: AppColors.terracotta,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sandyAmber.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.deepAmber),
                        const SizedBox(width: 6),
                        Text(
                          '+$stars Explorer Stars Earned!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepAmber,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _restart,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Play Again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = DinosaurData.quizQuestions[_index];
    final dino = DinosaurData.byId(question.dinoId);
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == question.correctIndex;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dino Quiz',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.dinoGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Q${_index + 1}/${DinosaurData.quizQuestions.length}',
                    style: const TextStyle(
                      color: AppColors.dinoGreen,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (_index + 1) / DinosaurData.quizQuestions.length,
                minHeight: 8,
                backgroundColor: AppColors.boneCream,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.dinoGreen,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ink.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          DinoIllustration(
                            species: dino.species,
                            color: dino.accentColor,
                            size: 96,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            question.question,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (_index + 1) / DinosaurData.quizQuestions.length,
                minHeight: 8,
                backgroundColor: AppColors.boneCream,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.dinoGreen,
                ),
              ),
            ),
            const SizedBox(height: 14),
                    ...List.generate(question.options.length, (i) {
                      Color bg = AppColors.surface;
                      Color border = AppColors.ink.withValues(alpha: 0.08);
                      Color textColor = AppColors.ink;

                      if (answered) {
                        if (i == question.correctIndex) {
                          bg = AppColors.dinoGreen.withValues(alpha: 0.15);
                          border = AppColors.dinoGreen;
                          textColor = AppColors.dinoGreen;
                        } else if (i == _selectedOption) {
                          bg = AppColors.terracotta.withValues(alpha: 0.15);
                          border = AppColors.terracotta;
                          textColor = AppColors.terracotta;
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: bg,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            onTap: () => _selectAnswer(i),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 15),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: border, width: 2),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: border.withValues(alpha: 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      String.fromCharCode(65 + i),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      question.options[i],
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                  if (answered && i == question.correctIndex)
                                    const Icon(Icons.check_circle_rounded,
                                        color: AppColors.dinoGreen),
                                  if (answered &&
                                      i == _selectedOption &&
                                      i != question.correctIndex)
                                    const Icon(Icons.cancel_rounded,
                                        color: AppColors.terracotta),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (answered) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: (isCorrect
                                  ? AppColors.dinoGreen
                                  : AppColors.sandyAmber)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Text(
                              isCorrect
                                  ? 'Awesome! That\'s right!'
                                  : 'Nice try! Here\'s a fun fact:',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                color: isCorrect
                                    ? AppColors.dinoGreen
                                    : AppColors.deepAmber,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              question.explanation,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (answered) ...[
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _nextQuestion,
                child: Text(
                  _index + 1 < DinosaurData.quizQuestions.length
                      ? 'Next Question'
                      : 'See My Score!',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuizResultCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _QuizResultCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}
