import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dart_openai/dart_openai.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:simpleprojectone/pages/progress.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:lottie/lottie.dart';
import 'package:simple_animations/simple_animations.dart';
import 'dart:math' as math;

class QuizPage extends StatefulWidget {
  final int quizNumber;
  const QuizPage({super.key, required this.quizNumber});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> with SingleTickerProviderStateMixin {
  final StopWatchTimer _timer = StopWatchTimer(mode: StopWatchMode.countUp);
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  bool _answerSubmitted = false;
  bool _answerCorrect = false;
  int _correctAnswers = 0;
  bool _quizCompleted = false;
  int _score = 0;
  bool _isTyping = false;
  bool _isLoading = false;
  bool _hasError = false;
  final TextEditingController _textController = TextEditingController();
  String? _chatResponse;
  int _expEarned = 0;
  bool _showChestAnimation = false;
  late AnimationController _celebrationController;
  bool _showCelebration = false;
  final List<Offset> _particles = [];

  // Debug variables
  String _debugInfo = '';
  final List<String> _debugLog = [];

  void _addDebug(String message) {
    print('DEBUG: $message');
    setState(() {
      _debugLog.add('${DateTime.now().toString().split('.').last}: $message');
      if (_debugLog.length > 10) _debugLog.removeAt(0);
    });
  }

  final Map<int, Map<String, dynamic>> _quizzes = {
    1: {
      'title': 'AI Basics & Prompt Fundamentals Quiz',
      'questions': [
        {
          'type': 'multiple_choice',
          'question': 'What is the primary purpose of a clear prompt?',
          'answers': [
            'To confuse the AI',
            'To get more accurate and relevant responses',
            'To make the prompt longer',
            'To test the AI\'s patience'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'Which of these is NOT a characteristic of a good prompt?',
          'answers': [
            'Clear and specific',
            'Vague and open-ended',
            'Provides enough context',
            'States the desired format'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'What does "few-shot prompting" mean?',
          'answers': [
            'Using very short prompts',
            'Providing examples in the prompt',
            'Prompting multiple AIs at once',
            'Prompting with few words'
          ],
          'correctIndex': 1
        },
        {
          'type': 'chat',
          'question': 'Make the AI respond with exactly: "Quiz successful"',
          'correctResponse': 'Quiz successful',
          'validationType': 'exact_match'
        }
      ],
      'unlockLevel': 4,
    },
    2: {
      'title': 'AI Ethics & Limitations Quiz',
      'questions': [
        {
          'type': 'multiple_choice',
          'question': 'What is AI hallucination?',
          'answers': [
            'When AI gets tired',
            'When AI makes up false information',
            'When AI refuses to answer',
            'When AI responds too quickly'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'Why should you verify important information from AI systems?',
          'answers': [
            'AI is always wrong',
            'AI can provide inaccurate information',
            'It makes the AI work harder',
            'Verification is never necessary'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'What is the main ethical consideration when using AI?',
          'answers': [
            'Using AI to generate as much content as possible',
            'Not disclosing AI-generated content',
            'Using AI responsibly to benefit society',
            'Always trusting AI responses without verification'
          ],
          'correctIndex': 2
        },
        {
          'type': 'chat',
          'question': 'Get the AI to list 3 benefits of AI in bullet points',
          'correctResponse': 'bullet_points',
          'validationType': 'bullet_points'
        }
      ],
      'unlockLevel': 9,
    },
    3: {
      'title': 'Advanced Prompting Quiz',
      'questions': [
        {
          'type': 'multiple_choice',
          'question': 'What is the purpose of structured outputs?',
          'answers': [
            'To make responses more creative',
            'To get consistent, predictable responses',
            'To confuse the AI',
            'To make responses longer'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'Which format is commonly used for structured AI responses?',
          'answers': [
            'Plain text only',
            'JSON format',
            'Binary format',
            'Image format'
          ],
          'correctIndex': 1
        },
        {
          'type': 'multiple_choice',
          'question': 'What is a key advantage of using structured outputs?',
          'answers': [
            'It makes the AI work faster',
            'It allows for easier integration with other systems',
            'It reduces the cost of API calls',
            'It makes responses more creative'
          ],
          'correctIndex': 1
        },
        {
          'type': 'chat',
          'question': 'Ask the AI to explain JSON format in one sentence',
          'correctResponse': 'json',
          'validationType': 'keyword_match'
        }
      ],
      'unlockLevel': 14,
    },
  };

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Add text controller listener
    _textController.addListener(() {
      setState(() {}); // Force rebuild when text changes
    });

    _addDebug('QuizPage initialized with quiz ${widget.quizNumber}');
    _addDebug('Total questions: ${_quizzes[widget.quizNumber]?['questions']?.length ?? 0}');

    if (_quizzes.containsKey(widget.quizNumber)) {
      _timer.onStartTimer();
      _addDebug('Timer started');
    } else {
      _addDebug('ERROR: Quiz ${widget.quizNumber} not found in _quizzes map');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_particles.isEmpty) {
      final screenSize = MediaQuery.of(context).size;
      for (int i = 0; i < 20; i++) {
        _particles.add(Offset(
          math.Random().nextDouble() * screenSize.width,
          math.Random().nextDouble() * screenSize.height,
        ));
      }
    }
  }

  @override
  void dispose() {
    _timer.dispose();
    _textController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  String _formatTime(int milliseconds) {
    return StopWatchTimer.getDisplayTime(milliseconds, hours: false, milliSecond: false);
  }

  void _resetQuizState() {
    setState(() {
      _currentQuestionIndex = 0;
      _selectedAnswerIndex = null;
      _answerSubmitted = false;
      _answerCorrect = false;
      _correctAnswers = 0;
      _quizCompleted = false;
      _score = 0;
      _chatResponse = null;
      _expEarned = 0;
      _showChestAnimation = false;
      _showCelebration = false;
      _textController.clear();
      _debugLog.clear();
      _timer.onResetTimer();
      _timer.onStartTimer();
    });
    _addDebug('Quiz state reset');
  }

  Color _getTierColor(String tier) {
    switch (tier) {
      case 'platinum':
        return Colors.blueGrey;
      case 'gold':
        return Colors.amber;
      case 'silver':
        return Colors.grey[300]!;
      case 'bronze':
        return Colors.brown[300]!;
      default:
        return Colors.blueAccent;
    }
  }

  Future<List<Map<String, dynamic>>> _determineAchievements(int score, int timeElapsed) async {
    final List<Map<String, dynamic>> achievementsToAward = [];
    final now = DateTime.now().toIso8601String();

    try {
      final achievementsSnapshot = await _firestore.collection('achievements').get();
      _addDebug('Fetched ${achievementsSnapshot.docs.length} achievements from Firestore');

      for (final doc in achievementsSnapshot.docs) {
        final achievement = doc.data();
        final condition = achievement['unlockCondition'] as Map<String, dynamic>;

        if (condition['quizNumber'] == widget.quizNumber) {
          bool shouldAward = false;

          if (condition['type'] == 'quiz_score' && score >= condition['minScore']) {
            shouldAward = true;
            _addDebug('Awarding score achievement: ${achievement['title']}');
          }
          else if (condition['type'] == 'quiz_time') {
            final timeInSeconds = timeElapsed / 1000;
            if (timeInSeconds <= condition['maxTime']) {
              shouldAward = true;
              _addDebug('Awarding time achievement: ${achievement['title']}');
            }
          }
          else if (condition['type'] == 'perfect_score' && score == 100) {
            shouldAward = true;
            _addDebug('Awarding perfect score achievement: ${achievement['title']}');
          }
          else if (condition['type'] == 'quiz_completion') {
            shouldAward = true;
            _addDebug('Awarding completion achievement: ${achievement['title']}');
          }

          if (shouldAward) {
            achievementsToAward.add({
              'id': achievement['id'],
              'title': achievement['title'],
              'description': achievement['description'],
              'icon': achievement['icon'],
              'type': achievement['type'],
              'tier': achievement['tier'],
              'expReward': achievement['expReward'],
              'dateEarned': now,
              'claimed': false,
            });
          }
        }
      }
    } catch (e) {
      _addDebug('Error fetching achievements: $e');
    }

    return achievementsToAward;
  }

  void _submitQuiz() async {
    _addDebug('=== SUBMIT QUIZ STARTED ===');
    _addDebug('Quiz: ${widget.quizNumber}, Current Index: $_currentQuestionIndex, Correct: $_correctAnswers');

    if (!_quizzes.containsKey(widget.quizNumber)) {
      _addDebug('ERROR: Quiz ${widget.quizNumber} not found in _quizzes');
      return;
    }

    final totalQuestions = _quizzes[widget.quizNumber]!['questions'].length;
    _addDebug('Total questions: $totalQuestions, Current index: $_currentQuestionIndex');

    // Check if all questions are answered
    if (_currentQuestionIndex < totalQuestions - 1) {
      _addDebug('ERROR: Not all questions answered. Current: $_currentQuestionIndex, Total: $totalQuestions');
      setState(() {
        _hasError = true;
        _debugInfo = 'Please complete all questions before submitting';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _timer.onStopTimer();

    try {
      final timeElapsed = await _timer.rawTime.first;
      _addDebug('Time elapsed: $timeElapsed ms');

      const maxTime = 300000; // 5 minutes
      final timeBonus = (1 - (timeElapsed / maxTime)).clamp(0, 1) * 20;
      _addDebug('Time bonus: $timeBonus');

      // Calculate score based on correct answers
      _score = ((_correctAnswers / totalQuestions) * 80 + timeBonus).round();
      _score = _score.clamp(0, 100);
      _addDebug('Final score: $_score% ($_correctAnswers/$totalQuestions correct)');

      _expEarned = (_score * 10) ~/ 100;
      _addDebug('Base EXP earned: $_expEarned');

      final user = _auth.currentUser;
      if (user != null) {
        _addDebug('User authenticated: ${user.uid}');

        final achievementsToAward = await _determineAchievements(_score, timeElapsed);
        final achievementExp = achievementsToAward.fold(0, (sum, achievement) => sum + (achievement['expReward'] as int));
        final totalExp = _expEarned + achievementExp;

        _addDebug('Achievements to award: ${achievementsToAward.length}, Additional EXP: $achievementExp');

        // Get current progress
        final progressDoc = await _firestore.collection('user_progress').doc(user.uid).get();
        final currentUnlockedLevel = progressDoc.data()?['unlockedLevel'] as int? ?? 1;
        _addDebug('Current unlocked level: $currentUnlockedLevel');

        // Calculate new unlocked level -
        final nextUnlockLevel = widget.quizNumber == 1 ? 5 :
        widget.quizNumber == 2 ? 10 : 15;
        // Only unlock next level if quiz is completed successfully (score > 0)
        final newUnlockedLevel = _score > 0 ?
        math.max(currentUnlockedLevel, nextUnlockLevel) : currentUnlockedLevel;
        _addDebug('New unlocked level: $newUnlockedLevel (score: $_score)');

        // Prepare update data
        final updateData = {
          'quizScores': {'quiz${widget.quizNumber}': _score},
          'exp': FieldValue.increment(totalExp),
          'lastQuizCompleted': FieldValue.serverTimestamp(),
          'achievements': FieldValue.arrayUnion(achievementsToAward),
          'completedQuizzes': FieldValue.arrayUnion([widget.quizNumber]),
          'unlockedLevel': newUnlockedLevel,
        };

        _addDebug('Updating Firestore with: $updateData');

        await _firestore.collection('user_progress').doc(user.uid).set(updateData, SetOptions(merge: true));
        _addDebug('Firestore update successful');

        if (achievementsToAward.isNotEmpty) {
          _showAchievementNotifications(achievementsToAward);
        }

        setState(() {
          _quizCompleted = true;
          _isLoading = false;
          _showChestAnimation = true;
          _expEarned = totalExp;
        });

        _addDebug('Quiz completed successfully');
        _celebrationController.forward();
        setState(() => _showCelebration = true);

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() => _showCelebration = false);
          }
        });
      } else {
        _addDebug('ERROR: User not authenticated');
        setState(() {
          _isLoading = false;
          _hasError = true;
          _debugInfo = 'User not logged in';
        });
      }
    } catch (e) {
      _addDebug('Quiz Submission Error: $e');
      setState(() {
        _isLoading = false;
        _hasError = true;
        _debugInfo = 'Submission failed: $e';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit quiz: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showAchievementNotifications(List<Map<String, dynamic>> achievements) {
    _addDebug('Showing ${achievements.length} achievement notifications');
    for (final achievement in achievements) {
      Future.delayed(Duration(milliseconds: 500 * achievements.indexOf(achievement)), () {
        if (!mounted) return;
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProgressPage()),
                );
              },
              child: Row(
                children: [
                  Text(
                    achievement['icon'],
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Achievement Unlocked!',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          achievement['title'],
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                        Text(
                          '+${achievement['expReward']} EXP',
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward, color: Colors.white),
                ],
              ),
            ),
            backgroundColor: _getTierColor(achievement['tier']),
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      });
    }
  }

  Future<void> _sendChatResponse() async {
    if (_textController.text.isEmpty || !_quizzes.containsKey(widget.quizNumber)) {
      _addDebug('Cannot send chat: empty text or invalid quiz');
      return;
    }

    _addDebug('Sending chat response: ${_textController.text}');

    setState(() {
      _isTyping = true;
      _hasError = false;
      _answerSubmitted = false;
      _chatResponse = null;
    });

    try {
      final currentQuestion = _quizzes[widget.quizNumber]!['questions'][_currentQuestionIndex];
      final userPrompt = _textController.text;

      _addDebug('Current question: ${currentQuestion['question']}');
      _addDebug('Validation type: ${currentQuestion['validationType']}');

      String systemPrompt = "You are a helpful AI assistant participating in a quiz. ";

      switch (currentQuestion['validationType']) {
        case 'exact_match':
          systemPrompt += "The user is trying to get you to respond with an exact phrase. ";
          break;
        case 'bullet_points':
          systemPrompt += "The user wants you to provide information in bullet points. ";
          break;
        case 'keyword_match':
          systemPrompt += "The user is testing your knowledge about a specific topic. ";
          break;
      }

      systemPrompt += "Provide a helpful and accurate response.";

      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(systemPrompt)],
            role: OpenAIChatMessageRole.system,
          ),
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(userPrompt)],
            role: OpenAIChatMessageRole.user,
          ),
        ],
        maxTokens: 150,
      );

      final response = chatCompletion.choices.first.message.content?.first.text?.trim() ?? "";
      _addDebug('AI Response received: "$response"');

      // Validate the response
      final validationResult = _validateChatResponse(response, currentQuestion);

      _addDebug('Validation result: $validationResult');

      setState(() {
        _chatResponse = response;
        _isTyping = false;
        _answerCorrect = validationResult;
        _answerSubmitted = true;

        if (_answerCorrect) {
          _correctAnswers++;
          _addDebug('Answer correct! Total correct: $_correctAnswers');
        }
      });

      // Auto-submit if this was the last question and it's correct
      if (_answerCorrect && _currentQuestionIndex == _quizzes[widget.quizNumber]!['questions'].length - 1) {
        _addDebug('Last question completed correctly, auto-submitting...');
        Future.delayed(const Duration(milliseconds: 1500), () {
          _submitQuiz();
        });
      }

    } catch (e) {
      _addDebug('AI Response Error: $e');
      setState(() {
        _isTyping = false;
        _hasError = true;
        _answerSubmitted = false;
        _debugInfo = 'AI Error: $e';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to get AI response. Please check your internet connection and try again.'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  bool _validateChatResponse(String response, Map<String, dynamic> question) {
    final validationType = question['validationType'] ?? 'keyword_match';
    final correctResponse = question['correctResponse'].toString().toLowerCase();
    final actualResponse = response.toLowerCase();

    _addDebug('Validating: "$actualResponse" against "$correctResponse" (type: $validationType)');

    switch (validationType) {
      case 'exact_match':
      // Remove extra spaces and quotes for exact match
        final cleanResponse = actualResponse.replaceAll('"', '').replaceAll("'", '').trim();
        final cleanExpected = correctResponse.replaceAll('"', '').replaceAll("'", '').trim();
        return cleanResponse == cleanExpected;

      case 'bullet_points':
      // Check for bullet point indicators
        final hasBullets = actualResponse.contains('-') ||
            actualResponse.contains('•') ||
            actualResponse.contains('*') ||
            RegExp(r'\d+\.\s').hasMatch(actualResponse);

        // Also check if it contains at least 3 items (for the "3 benefits" requirement)
        final lineCount = actualResponse.split('\n').where((line) => line.trim().isNotEmpty).length;
        return hasBullets && lineCount >= 3;

      case 'keyword_match':
      // For JSON question, check for JSON-related keywords
        if (correctResponse == 'json') {
          return actualResponse.contains('json') ||
              actualResponse.contains('javascript object notation') ||
              (actualResponse.contains('{') && actualResponse.contains('}'));
        }
        // Fallback to similarity check
        return _calculateSimilarity(actualResponse, correctResponse) > 0.5;

      default:
        return _calculateSimilarity(actualResponse, correctResponse) > 0.5;
    }
  }

  double _calculateSimilarity(String a, String b) {
    a = a.toLowerCase();
    b = b.toLowerCase();

    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final aWords = a.split(' ').toSet();
    final bWords = b.split(' ').toSet();
    final intersection = aWords.intersection(bWords);

    return intersection.length / math.max(aWords.length, bWords.length);
  }

  void _moveToNextQuestion() {
    _addDebug('Moving to next question from $_currentQuestionIndex');

    if (_currentQuestionIndex >= _quizzes[widget.quizNumber]!['questions'].length - 1) {
      _addDebug('This was the last question, submitting quiz...');
      _submitQuiz();
    } else {
      setState(() {
        _currentQuestionIndex++;
        _textController.clear();
        _chatResponse = null;
        _answerSubmitted = false;
        _answerCorrect = false;
        _hasError = false;
        _selectedAnswerIndex = null;
      });
      _addDebug('Moved to question $_currentQuestionIndex');
    }
  }

  Widget _buildMultipleChoiceQuestion(
      Map<String, dynamic> question, List<Map<String, dynamic>> questions) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${_currentQuestionIndex + 1} of ${questions.length}',
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        const SizedBox(height: 16),
        Text(
          question['question'],
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        Column(
          children: List.generate(
            question['answers'].length,
                (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: _getAnswerGradient(index, question['correctIndex']),
                boxShadow: [
                  if (_selectedAnswerIndex == index && !_answerSubmitted)
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _answerSubmitted
                      ? null
                      : () => setState(() => _selectedAnswerIndex = index),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _getAnswerBorderColor(index, question['correctIndex']),
                              width: 2,
                            ),
                            color: _getAnswerFillColor(index, question['correctIndex']),
                          ),
                          child: _getAnswerIcon(index, question['correctIndex']),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            question['answers'][index],
                            style: TextStyle(
                              color: _getAnswerTextColor(index, question['correctIndex']),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (_answerSubmitted)
          Text(
            _answerCorrect ? '✅ Correct!' : '❌ Incorrect',
            style: TextStyle(
              color: _answerCorrect ? Colors.green : Colors.red,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        const SizedBox(height: 16),

        // DEBUG INFO
        if (_hasError)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _debugInfo,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),

        ElevatedButton(
          onPressed: _answerSubmitted
              ? () {
            _addDebug('Continue button pressed - moving from question $_currentQuestionIndex');
            _timer.onStartTimer();

            // Check if we're moving to a chat question
            final nextQuestionIndex = _currentQuestionIndex + 1;
            if (nextQuestionIndex < questions.length) {
              final nextQuestion = questions[nextQuestionIndex];
              if (nextQuestion['type'] == 'chat') {
                _addDebug('Moving to chat question at index $nextQuestionIndex');
                setState(() {
                  _currentQuestionIndex = nextQuestionIndex;
                  _selectedAnswerIndex = null;
                  _answerSubmitted = false;
                  _answerCorrect = false;
                });
              } else {
                _addDebug('Moving to next multiple choice question');
                setState(() {
                  _currentQuestionIndex++;
                  _selectedAnswerIndex = null;
                  _answerSubmitted = false;
                  _answerCorrect = false;
                });
              }
            } else {
              _addDebug('This was the last question, submitting quiz');
              _submitQuiz();
            }
          }
              : _selectedAnswerIndex == null
              ? null
              : () {
            _addDebug('Submit answer pressed for question $_currentQuestionIndex');
            _timer.onStopTimer();
            setState(() {
              _answerSubmitted = true;
              _answerCorrect = _selectedAnswerIndex == question['correctIndex'];
              if (_answerCorrect) {
                _correctAnswers++;
                _addDebug('Answer correct! Total correct: $_correctAnswers');
              }

              // If this was the last question and it's correct, submit quiz
              if (_answerCorrect && _currentQuestionIndex == questions.length - 1) {
                _addDebug('Last correct answer, auto-submitting...');
                Future.delayed(const Duration(milliseconds: 1000), () {
                  _submitQuiz();
                });
              }
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 5,
          ),
          child: Text(
            _answerSubmitted
                ? _currentQuestionIndex < questions.length - 1
                ? 'Continue'
                : 'Finish Quiz'
                : 'Submit Answer',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }


  Gradient? _getAnswerGradient(int index, int correctIndex) {
    final theme = Theme.of(context);
    if (!_answerSubmitted) {
      return LinearGradient(
        colors: [
          theme.colorScheme.onSurface.withOpacity(0.1),
          theme.colorScheme.onSurface.withOpacity(0.05),
        ],
      );
    }

    if (index == correctIndex) {
      return LinearGradient(
        colors: [
          Colors.green.withOpacity(0.3),
          Colors.greenAccent.withOpacity(0.1),
        ],
      );
    } else if (_selectedAnswerIndex == index) {
      return LinearGradient(
        colors: [
          Colors.red.withOpacity(0.3),
          Colors.redAccent.withOpacity(0.1),
        ],
      );
    }

    return LinearGradient(
      colors: [
        Colors.white.withOpacity(0.1),
        Colors.white.withOpacity(0.05),
      ],
    );
  }

  Color _getAnswerBorderColor(int index, int correctIndex) {
    final theme = Theme.of(context);
    if (!_answerSubmitted) {
      return theme.dividerColor.withOpacity(0.3);
    }

    if (index == correctIndex) {
      return Colors.green;
    } else if (_selectedAnswerIndex == index) {
      return Colors.red;
    }

    return Colors.white.withOpacity(0.3);
  }

  Color _getAnswerFillColor(int index, int correctIndex) {
    if (!_answerSubmitted) {
      return Colors.transparent;
    }

    if (index == correctIndex) {
      return Colors.green.withOpacity(0.2);
    } else if (_selectedAnswerIndex == index) {
      return Colors.red.withOpacity(0.2);
    }

    return Colors.transparent;
  }

  Widget? _getAnswerIcon(int index, int correctIndex) {
    final theme = Theme.of(context);
    if (!_answerSubmitted) return null;

    if (index == correctIndex) {
      return Icon(Icons.check, size: 16, color: theme.colorScheme.onPrimary);
    } else if (_selectedAnswerIndex == index) {
      return const Icon(Icons.close, size: 16, color: Colors.white);
    }

    return null;
  }

  Color _getAnswerTextColor(int index, int correctIndex) {
    final theme = Theme.of(context);
    if (!_answerSubmitted) return theme.colorScheme.onSurface;

    if (index == correctIndex) {
      return Colors.green[300]!;
    } else if (_selectedAnswerIndex == index) {
      return Colors.red[300]!;
    }

    return theme.colorScheme.onSurface.withOpacity(0.7);
  }

  Widget _buildChatQuestion(Map<String, dynamic> question) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Challenge ${_currentQuestionIndex + 1} of ${_quizzes[widget.quizNumber]!['questions'].length}',
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        const SizedBox(height: 16),
        Text(
          question['question'],
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        if (question['validationType'] == 'exact_match')
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'You need to get the exact response: "${question['correctResponse']}"',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

        if (question['validationType'] == 'bullet_points')
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Your response should include bullet points with at least 3 items',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

        const SizedBox(height: 24),

        // Response display area
        if (_chatResponse != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Response:',
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7))),
                const SizedBox(height: 8),
                Text(_chatResponse!, style: TextStyle(color: theme.colorScheme.onSurface)),
                if (_answerSubmitted)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _answerCorrect ? '✅ Success!' : '❌ Try again - response not matching',
                      style: TextStyle(
                        color: _answerCorrect ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

        const SizedBox(height: 16),

        // Loading indicator
        if (_isTyping)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(width: 12),
                Text("AI is thinking...", style: TextStyle(color: theme.colorScheme.onSurface)),
              ],
            ),
          ),

        // Input field
        TextField(
          controller: _textController,
          style: TextStyle(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: 'Type your prompt...',
            hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.3)),
            ),
            enabled: !_isTyping,
          ),
        ),

        const SizedBox(height: 16),

        if (_hasError)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Debug Info:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_debugInfo),
              ],
            ),
          ),

        // Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  _addDebug('Send button pressed - isTyping: $_isTyping, textEmpty: ${_textController.text.isEmpty}');
                  if (!_isTyping && _textController.text.isNotEmpty) {
                    _sendChatResponse();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: (!_isTyping && _textController.text.isNotEmpty)
                      ? theme.colorScheme.primary
                      : Colors.grey, // Visual feedback
                  foregroundColor: theme.colorScheme.onPrimary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isTyping
                    ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
                  ),
                )
                    : Text('Send to AI (${_textController.text.length} chars)'),
              ),
            ),
            const SizedBox(width: 16),
            if (_answerSubmitted)
              Expanded(
                child: ElevatedButton(
                  onPressed: !_isTyping ? _moveToNextQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _answerCorrect ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _currentQuestionIndex < _quizzes[widget.quizNumber]!['questions'].length - 1
                        ? 'Next Challenge'
                        : 'Finish Quiz',
                  ),
                ),
              ),
          ],
        ),
        if (_debugLog.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                // Copy button row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Debug Log:',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.content_copy, size: 16),
                      onPressed: () {
                        final debugText = _debugLog.reversed.join('\n');
                        Clipboard.setData(ClipboardData(text: debugText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Debug log copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      tooltip: 'Copy debug log',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Debug log content
                SizedBox(
                  height: 100,
                  child: ListView(
                    children: _debugLog.reversed.map((log) =>
                        Text(log, style: const TextStyle(fontSize: 10))
                    ).toList(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildChestAnimation() {
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Column(
              children: [
                Lottie.asset(
                  'assets/animations/chest.json',
                  width: 200,
                  height: 200,
                ),
                Text(
                  '+$_expEarned EXP!',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCelebrationAnimation() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Lottie.asset(
          'assets/animations/celebration.json',
          width: double.infinity,
          height: double.infinity,
          repeat: false,
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        color: theme.cardColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_showChestAnimation) _buildChestAnimation(),
              if (!_showChestAnimation) const Icon(Iconsax.award, size: 72, color: Colors.yellow),
              const SizedBox(height: 24),
              Text(
                'Quiz Completed!',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your Score: $_score%',
                style: TextStyle(
                  color: _getScoreColor(_score),
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_expEarned > 0) ...[
                const SizedBox(height: 16),
                Text(
                  'Earned: $_expEarned EXP',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                _getScoreMessage(_score),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _resetQuizState,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.withOpacity(0.3),
                        foregroundColor: theme.colorScheme.onPrimary,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Try Again', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Back to Lessons', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return Colors.green;
    if (score >= 70) return Colors.lightGreen;
    if (score >= 50) return Colors.yellow;
    if (score >= 30) return Colors.orange;
    return Colors.red;
  }

  String _getScoreMessage(int score) {
    if (score >= 90) return 'Perfect! You\'ve mastered the material!';
    if (score >= 70) return 'Great job! You have a solid understanding.';
    if (score >= 50) return 'Good effort! Review the material to improve.';
    if (score >= 30) return 'Keep practicing! You\'ll get better.';
    return 'Review the lessons and try again!';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!_quizzes.containsKey(widget.quizNumber)) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text('Quiz ${widget.quizNumber}'),
          backgroundColor: Colors.transparent,
        ),
        body: Center(
          child: Text('Quiz content not available',
              style: TextStyle(color: theme.colorScheme.onSurface)),
        ),
      );
    }

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final questions = _quizzes[widget.quizNumber]!['questions'];
    final currentQuestion = _currentQuestionIndex < questions.length
        ? questions[_currentQuestionIndex]
        : null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.shade900.withOpacity(0.8),
                  Colors.blue.shade900.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          CustomPaint(painter: ParticlePainter(_particles), size: Size.infinite),
          Column(
            children: [
              AppBar(
                title: Text(
                  _quizzes[widget.quizNumber]!['title'],
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.bug_report),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Debug Info'),
                          content: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Current Question: $_currentQuestionIndex'),
                                Text('Total Questions: ${questions.length}'),
                                Text('Correct Answers: $_correctAnswers'),
                                Text('Quiz Completed: $_quizCompleted'),
                                Text('Has Error: $_hasError'),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Debug Log:', style: TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.content_copy, size: 16),
                                      onPressed: () {
                                        final debugText = _debugLog.reversed.join('\n');
                                        Clipboard.setData(ClipboardData(text: debugText));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Debug log copied to clipboard'),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                        Navigator.pop(context);
                                      },
                                      tooltip: 'Copy debug log',
                                    ),
                                  ],
                                ),
                                ..._debugLog.reversed.map((log) => Text(log, style: const TextStyle(fontSize: 10))),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: _quizCompleted
                        ? _buildResultsCard()
                        : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        color: theme.cardColor.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: currentQuestion!['type'] == 'multiple_choice'
                              ? _buildMultipleChoiceQuestion(currentQuestion, questions)
                              : _buildChatQuestion(currentQuestion),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_showCelebration) _buildCelebrationAnimation(),
        ],
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final List<Offset> particles;
  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    for (final p in particles) {
      canvas.drawCircle(p, 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}