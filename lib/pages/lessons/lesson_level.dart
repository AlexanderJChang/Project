import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dart_openai/dart_openai.dart';
import 'package:intl/intl.dart';
import 'package:simpleprojectone/utilities/services/theme_options.dart';
import 'package:simpleprojectone/utilities/services/theme_service.dart';
import 'dart:math' as math;
import 'package:lottie/lottie.dart';
import 'package:tiktoken/tiktoken.dart';


class LessonLevelPage extends StatefulWidget {
  final int level;
  const LessonLevelPage({super.key, required this.level});

  @override
  State<LessonLevelPage> createState() => _LessonLevelPageState();
}

class _LessonLevelPageState extends State<LessonLevelPage> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _lessonCompleted = false;
  bool _isLoading = true;
  bool _hasError = false;
  final TextEditingController _textController = TextEditingController();
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  bool _answerSubmitted = false;
  bool _answerCorrect = false;
  bool _showingBetterResponse = false;
  String? _betterResponse;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  final List<Offset> _particles = [];
  bool _showSuccessAnimation = false;
  ThemeMode _currentThemeMode = ThemeMode.system;

  // Techy Helper Variables
  bool _showTechyHelper = false;
  bool _techyIsTyping = false;
  String _techyMessage = '';
  bool _techyMinimized = false;
  late AnimationController _techyAnimationController;
  final List<Map<String, dynamic>> _techyTips = [];
  final TextEditingController _codeAnalysisController = TextEditingController();
  int _techyActiveTab = 0; // 0: Chat, 1: Code, 2: Resources

  // Token Tracking Variables
  int _dailyTokenLimit = 5000;
  int _tokensUsedToday = 0;
  bool _showTokenWarning = false;
  bool _tokenLimitExceeded = false;
  late AnimationController _tokenWarningController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Techy animation controller
    _techyAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Token warning animation controller
    _tokenWarningController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _initializeTheme();
    _initializeLesson();
    _loadTechyTips();
    _initializeTokenTracking();
  }

  Future<void> _initializeTheme() async {
    final isDarkMode = await ThemeService.getThemeMode();
    setState(() {
      _currentThemeMode = ThemeService.getThemeModeFromBool(isDarkMode);
    });
  }

  Future<void> _initializeTokenTracking() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = userDoc.data() ?? {};
      final dailyLimit = data['dailyTokenLimit'] ?? 5000;
      int tokensUsed = data['tokensUsedToday'] ?? 0;
      String lastReset = data['lastResetDate'] ?? '';

      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      if (lastReset != today) {
        tokensUsed = 0;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'tokensUsedToday': 0,
          'lastResetDate': today,
        });
      }

      setState(() {
        _dailyTokenLimit = dailyLimit;
        _tokensUsedToday = tokensUsed;
        _tokenLimitExceeded = _tokensUsedToday >= _dailyTokenLimit;
      });
    } catch (e) {
      print('Error initializing token tracking: $e');
    }
  }

  Future<void> _updateTokenUsage(int tokensUsed) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final newTokenCount = _tokensUsedToday + tokensUsed;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'tokensUsedToday': newTokenCount,
      });

      setState(() {
        _tokensUsedToday = newTokenCount;
        _tokenLimitExceeded = _tokensUsedToday >= _dailyTokenLimit;
      });

      // Show warning if approaching limit
      if (_tokensUsedToday >= _dailyTokenLimit * 0.8 && _tokensUsedToday < _dailyTokenLimit) {
        _showTokenLimitWarning();
      }
    } catch (e) {
      print('Error updating token usage: $e');
    }
  }

  void _showTokenLimitWarning() {
    setState(() {
      _showTokenWarning = true;
    });
    _tokenWarningController.forward().then((_) {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) {
          _tokenWarningController.reverse().then((_) {
            if (mounted) {
              setState(() {
                _showTokenWarning = false;
              });
            }
          });
        }
      });
    });
  }

  void _showTokenLimitExceededMessage() {
    setState(() {
      _techyMessage = "🚫 Token Limit Exceeded!\n\n"
          "You've used $_tokensUsedToday/$_dailyTokenLimit tokens today.\n\n"
          "💡 Tips:\n"
          "• Review your previous interactions\n"
          "• Make each prompt count\n"
          "• Come back tomorrow for more tokens!\n\n"
          "🎯 Pro Tip: Use the 'Prompt Help' feature to optimize your messages!";
      _showTechyHelper = true;
      _techyMinimized = false;
      _techyActiveTab = 0;
    });
  }

  // Estimate token count using tiktoken
  int _estimateTokenCount(String text) {
    try {
      final encoding = encodingForModel("gpt-3.5-turbo");
      return encoding.encode(text).length;
    } catch (e) {
      // Fallback: rough estimate of 1 token ≈ 4 characters
      return (text.length / 4).ceil();
    }
  }

  ThemeData get _currentTheme {
    switch (_currentThemeMode) {
      case ThemeMode.light:
        return AppThemes.lightTheme;
      case ThemeMode.dark:
        return AppThemes.darkTheme;
      default:
        return MediaQuery.of(context).platformBrightness == Brightness.dark
            ? AppThemes.darkTheme
            : AppThemes.lightTheme;
    }
  }

  ColorScheme get _colorScheme => _currentTheme.colorScheme;

  List<Color> get _backgroundGradient {
    if (_currentTheme.brightness == Brightness.dark) {
      return [
        Colors.deepPurple.shade900.withOpacity(0.8),
        Colors.blue.shade900.withOpacity(0.8),
      ];
    } else {
      return [
        Colors.deepPurple.shade100.withOpacity(0.8),
        Colors.blue.shade100.withOpacity(0.8),
      ];
    }
  }

  // Load predefined tips for Techy
  void _loadTechyTips() {
    setState(() {
      _techyTips.addAll([
        {
          'title': '💡 Quick Tip',
          'content': 'Try being more specific in your prompts. Instead of "help me", try "Can you explain how to..."',
          'type': 'general'
        },
        {
          'title': '🚀 Pro Advice',
          'content': 'Use examples in your prompts! AI learns better when you show it what you want.',
          'type': 'prompting'
        },
        {
          'title': '🎯 Strategy',
          'content': 'Break complex tasks into smaller steps. Ask the AI to complete one part at a time.',
          'type': 'strategy'
        },
        {
          'title': '📚 Learning Path',
          'content': 'Check the "AI Fundamentals" course for basic concepts if you\'re stuck.',
          'type': 'resources'
        },
        {
          'title': '⚡ Quick Fix',
          'content': 'If the AI isn\'t understanding, try rephrasing your question differently.',
          'type': 'troubleshooting'
        },
        {
          'title': '💰 Token Saver',
          'content': 'Be concise! Shorter prompts use fewer tokens and often get better results.',
          'type': 'tokens'
        }
      ]);
    });
  }

  // Techy Helper Methods
  void _toggleTechyHelper() {
    setState(() {
      _showTechyHelper = !_showTechyHelper;
      if (_showTechyHelper) {
        _giveRandomTip();
      }
    });
  }

  void _toggleTechyMinimized() {
    setState(() {
      _techyMinimized = !_techyMinimized;
    });
  }

  void _setTechyTab(int index) {
    setState(() {
      _techyActiveTab = index;
    });
  }

  void _giveRandomTip() {
    if (_techyTips.isEmpty) return;

    final randomTip = _techyTips[math.Random().nextInt(_techyTips.length)];
    setState(() {
      _techyMessage = '${randomTip['title']}: ${randomTip['content']}';
      _techyActiveTab = 0;
    });
  }

  void _showTokenUsageInfo() {
    final percentage = (_tokensUsedToday / _dailyTokenLimit * 100).round();
    setState(() {
      _techyMessage = "📊 Token Usage Report:\n\n"
          "• Used today: $_tokensUsedToday tokens\n"
          "• Daily limit: $_dailyTokenLimit tokens\n"
          "• Remaining: ${_dailyTokenLimit - _tokensUsedToday} tokens\n"
          "• Usage: $percentage%\n\n"
          "💡 Tips to save tokens:\n"
          "• Be concise and specific\n"
          "• Use the 'Prompt Help' feature\n"
          "• Review before sending";
      _showTechyHelper = true;
      _techyMinimized = false;
      _techyActiveTab = 0;
    });
  }

  Future<void> _analyzeCodeWithAI() async {
    if (_codeAnalysisController.text.isEmpty) return;

    if (_tokenLimitExceeded) {
      _showTokenLimitExceededMessage();
      return;
    }

    setState(() {
      _techyIsTyping = true;
      _techyMessage = 'Analyzing your code... 🤔';
      _techyActiveTab = 1;
    });

    try {
      final estimatedTokens = _estimateTokenCount(_codeAnalysisController.text) + 200;
      if (_tokensUsedToday + estimatedTokens > _dailyTokenLimit) {
        setState(() {
          _techyMessage = "⚠️ This analysis would exceed your daily token limit!\n\n"
              "Estimated tokens: $estimatedTokens\n"
              "Remaining: ${_dailyTokenLimit - _tokensUsedToday}";
          _techyIsTyping = false;
        });
        return;
      }

      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(
                "You are Techy, a helpful AI programming assistant. Analyze the provided code and give constructive feedback. "
                    "Focus on: 1) What works well, 2) Potential improvements, 3) Best practices, 4) Alternative approaches. "
                    "Keep it friendly and educational. If the user needs fundamental help, suggest checking 'AI Programming' course materials."
            )],
            role: OpenAIChatMessageRole.system,
          ),
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(
                "Please analyze this code and provide feedback:\n\n${_codeAnalysisController.text}"
            )],
            role: OpenAIChatMessageRole.user,
          ),
        ],
        maxTokens: 500,
      );

      final response = chatCompletion.choices.first.message.content?.first.text ?? "I couldn't analyze the code. Please try again!";

      // Update token usage
      await _updateTokenUsage(estimatedTokens);

      setState(() {
        _techyMessage = response;
        _techyIsTyping = false;
        _codeAnalysisController.clear();
      });
    } catch (e) {
      setState(() {
        _techyMessage = "Oops! I couldn't connect to analyze your code. Check your internet connection and try again. 🌐";
        _techyIsTyping = false;
      });
    }
  }

  Future<void> _getAIPromptHelp() async {
    if (_tokenLimitExceeded) {
      _showTokenLimitExceededMessage();
      return;
    }

    setState(() {
      _techyIsTyping = true;
      _techyMessage = 'Thinking of better ways to phrase your prompt... 💭';
      _techyActiveTab = 0;
    });

    try {
      final currentPrompt = _textController.text.isNotEmpty ? _textController.text : "user's current prompt";
      final lesson = _lessons[widget.level]!;

      final estimatedTokens = _estimateTokenCount(currentPrompt) + 150;
      if (_tokensUsedToday + estimatedTokens > _dailyTokenLimit) {
        setState(() {
          _techyMessage = "⚠️ This would exceed your daily token limit!\n\n"
              "Try being more concise or check your token usage.";
          _techyIsTyping = false;
        });
        return;
      }

      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(
                "You are Techy, a prompt engineering expert."
"The user is working on: ${lesson['objective']}."
"First, evaluate the user’s prompt using the following rubric:"
"- Clarity (1–5)"
"- Specificity (1–5)"
"- Context completeness (1–5)"
"- Effectiveness for achieving the stated objective (1–5)"
"Then: 1. Provide an overall quality rating (Poor / Moderate / Excellent). 2. Briefly explain why you gave this rating (2–3 sentences). 3. Provide 2–3 improved alternative versions of the prompt. Keep feedback practical, consistent, and easy to understand."
            )],
            role: OpenAIChatMessageRole.system,
          ),
          OpenAIChatCompletionChoiceMessageModel(
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(currentPrompt)],
            role: OpenAIChatMessageRole.user,
          ),
        ],
        maxTokens: 300,
      );

      final response = chatCompletion.choices.first.message.content?.first.text ?? "Try being more specific and clear in your prompt!";

      // Update token usage
      await _updateTokenUsage(estimatedTokens);

      setState(() {
        _techyMessage = "💡 Prompt Suggestions:\n\n$response";
        _techyIsTyping = false;
      });
    } catch (e) {
      setState(() {
        _techyMessage = "I can't connect right now, but try: 1) Being more specific 2) Adding examples 3) Breaking it into steps 🛠️";
        _techyIsTyping = false;
      });
    }
  }

  void _showResourceSuggestion() {
    final resourceMap = {
      1: 'AI Fundamentals',
      2: 'Prompt Engineering',
      3: 'Prompt Engineering',
      4: 'AI Art Generation',
      5: 'AI Ethics',
      6: 'AI Art Generation',
      7: 'AI Ethics',
      8: 'AI Applications'
    };

    final suggestedCourse = resourceMap[widget.level] ?? 'AI Fundamentals';
    setState(() {
      _techyMessage = "📚 I recommend checking the '$suggestedCourse' course for relevant concepts and examples that might help with this lesson!";
      _techyActiveTab = 2;
    });
  }

  void _explainConcept() {
    final lesson = _lessons[widget.level]!;
    setState(() {
      _techyMessage = "🎯 Current Objective: ${lesson['objective']}\n\n"
          "Key Focus: ${lesson['tips'] ?? 'Try different approaches and learn what works best!'}\n\n"
          "💪 You've got this! Keep experimenting and don't hesitate to try different phrasing.";
      _techyActiveTab = 0;
    });
  }

  Future<void> _sendMessage() async {
    if (_textController.text.isEmpty) return;

    // Check token limit
    if (_tokenLimitExceeded) {
      _showTokenLimitExceededMessage();
      return;
    }

    final userMessage = ChatMessage(text: _textController.text, isUser: true);
    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });

    final userInput = _textController.text;
    _textController.clear();

    try {
      final estimatedTokens = _estimateTokenCount(userInput) + 300; // Estimate for response
      if (_tokensUsedToday + estimatedTokens > _dailyTokenLimit) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "⚠️ This message would exceed your daily token limit. Please try a shorter message or check your token usage.",
            isUser: false,
          ));
        });
        return;
      }

      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: [
          OpenAIChatCompletionChoiceMessageModel(
            content: [
              OpenAIChatCompletionChoiceMessageContentItemModel.text(
                _lessons[widget.level]!['objective'],
              ),
            ],
            role: OpenAIChatMessageRole.system,
          ),
          ..._messages.map((message) {
            return OpenAIChatCompletionChoiceMessageModel(
              content: [
                OpenAIChatCompletionChoiceMessageContentItemModel.text(
                  message.text,
                ),
              ],
              role: message.isUser
                  ? OpenAIChatMessageRole.user
                  : OpenAIChatMessageRole.assistant,
            );
          }),
        ],
      );

      final assistantResponse =
          chatCompletion.choices.first.message.content?.first.text ??
              "Sorry, I couldn't get a response.";

      final assistantMessage = ChatMessage(
        text: assistantResponse,
        isUser: false,
      );

      // Update token usage with actual usage if available, otherwise use estimate
      final actualTokens = chatCompletion.usage.totalTokens ?? estimatedTokens;
      await _updateTokenUsage(actualTokens);

      setState(() {
        _messages.add(assistantMessage);
        _isTyping = false;
        _betterResponse = _lessons[widget.level]?['betterResponse'];
      });

      if (!_lessonCompleted &&
          _lessons[widget.level]?['successCondition'](assistantResponse) == true) {
        await _completeLesson();
      }
    } catch (e) {
      final errorMessage = ChatMessage(
        text: "An error occurred: ${e.toString()}",
        isUser: false,
      );
      setState(() {
        _messages.add(errorMessage);
        _isTyping = false;
      });
    }
  }

  final Map<int, Map<String, dynamic>> _lessons = {
    1: {
      'type': 'content',
      'title': 'Introduction to AI',
      'content': '''
Artificial Intelligence (AI) refers to machines designed to perform tasks that typically require human intelligence. These include:
- Learning (acquiring information and rules)
- Reasoning (using rules to reach conclusions)
- Self-correction

Modern AI systems can recognize speech, make decisions, and translate languages.
''',
      'questions': [
        {
          'question': 'What does AI stand for?',
          'answers': [
            'Artificial Intelligence',
            'Automated Information',
            'Advanced Internet',
            'Algorithmic Interface'
          ],
          'correctIndex': 0
        },
        {
          'question': 'Which of these is NOT an AI capability?',
          'answers': [
            'Speech recognition',
            'Decision making',
            'Language translation',
            'Photosynthesis'
          ],
          'correctIndex': 3
        }
      ]
    },
    2: {
      'type': 'chat',
      'title': 'Prompt Fundamentals',
      'objective': 'Make the AI say "hello" in its response',
      'successCondition': (response) => response.toLowerCase().contains('hello'),
      'tips': 'Try using greetings in your prompt',
      'betterResponse': 'A more efficient prompt would be: "Respond with just the word \'hello\'"',
    },
    3: {
      'type': 'content',
      'title': 'Prompt Engineering Basics',
      'content': '''
Good prompts should be:
1. Clear and specific
2. Provide enough context
3. State the desired format
4. Include examples when needed

Example of a good prompt:
"Write a 100-word summary of photosynthesis for a 5th grade science textbook."
''',
      'questions': [
        {
          'question': 'What makes a good prompt?',
          'answers': [
            'Vague and open-ended',
            'Clear and specific',
            'As short as possible',
            'Full of technical jargon'
          ],
          'correctIndex': 1
        },
        {
          'question': 'Why include examples in prompts?',
          'answers': [
            'To make the prompt longer',
            'To show the AI exactly what you want',
            'To confuse the AI',
            'Examples are never helpful'
          ],
          'correctIndex': 1
        }
      ]
    },
    4: {
      'type': 'chat',
      'title': 'Structured Outputs',
      'objective': 'Get the AI to respond in JSON format with "message" and "length" fields',
      'successCondition': (response) =>
      response.contains('{') &&
          response.contains('}') &&
          response.contains('"message"') &&
          response.contains('"length"'),
      'tips': 'Explicitly ask for JSON format and specify the fields you want',
      'betterResponse': 'Better prompt: "Respond in JSON format with \'message\' and \'length\' fields containing your response and its character count"',
    },
    5: {
      'type': 'content',
      'title': 'AI Limitations',
      'content': '''
Current AI systems have limitations:
- Can make up false information (hallucinate)
- Don't truly understand context
- May reflect biases in training data
- Can't reason like humans

Always verify important information from AI systems.
''',
      'questions': [
        {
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
          'question': 'Why should you verify AI responses?',
          'answers': [
            'AI is always wrong',
            'AI can provide inaccurate information',
            'It makes the AI work harder',
            'Verification is never necessary'
          ],
          'correctIndex': 1
        }
      ]
    },
    6: {
      'type': 'chat',
      'title': 'Creative Writing',
      'objective': 'Create a prompt that generates a 5-line poem about technology',
      'successCondition': (response) {
        final lines = response.split('\n');
        return lines.length == 5 && lines.every((line) => line.trim().isNotEmpty);
      },
      'tips': 'Specify the exact number of lines and topic',
      'betterResponse': 'More precise prompt: "Write a 5-line poem about technology. Each line should be exactly 10 words long and rhyme."',
    },
    7: {
      'type': 'content',
      'title': 'Ethical AI Use',
      'content': '''
Ethical considerations when using AI:
- Don't use AI to generate harmful content
- Be transparent when using AI-generated content
- Respect copyright and intellectual property
- Consider privacy implications

AI should be used responsibly to benefit society.
''',
      'questions': [
        {
          'question': 'Is it ethical to use AI to generate fake news?',
          'answers': [
            'Yes, always',
            'No, never',
            "Only if it's funny",
            'Only for political purposes'
          ],
          'correctIndex': 1
        },
        {
          'question': 'Should you disclose when content is AI-generated?',
          'answers': [
            'Never',
            'Only if asked',
            'Yes, when appropriate',
            'Always, no exceptions'
          ],
          'correctIndex': 2
        }
      ]
    },
    8: {
      'type': 'chat',
      'title': 'Advanced Techniques',
      'objective': 'Combine multiple instructions in one prompt (summarize then analyze)',
      'successCondition': (response) =>
      response.contains('Summary:') &&
          response.contains('Analysis:'),
      'tips': 'Use clear section headers and sequential instructions',
      'betterResponse': 'Better structure: "First summarize this text in 50 words. Then provide analysis of the author\'s intent. Label each section with \'Summary:\' and \'Analysis:\'"',
    },
  };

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
    _animationController.dispose();
    _techyAnimationController.dispose();
    _tokenWarningController.dispose();
    super.dispose();
  }

  Future<void> _initializeLesson() async {
    try {
      await _checkIfCompleted();
      if (_lessons.containsKey(widget.level)) {
        if (_lessons[widget.level]!['type'] == 'chat') {
          _sendInitialInstruction();
        }
      }
      setState(() => _isLoading = false);
      _animationController.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _checkIfCompleted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final completedLessons = doc.data()?['completedLessons'] as List<dynamic>? ?? [];
        if (completedLessons.contains(widget.level)) {
          setState(() => _lessonCompleted = true);
        }
      }
    } catch (e) {
      throw Exception('Failed to check lesson completion');
    }
  }

  Future<void> _completeLesson() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user.uid)
          .get();

      final currentUnlockedLevel = doc.data()?['unlockedLevel'] as int? ?? 1;
      final completedLessons = doc.data()?['completedLessons'] as List<dynamic>? ?? [];

      final newUnlockedLevel = math.max(currentUnlockedLevel, widget.level + 1);
      final shouldUnlockQuiz = widget.level == 4 || widget.level == 9 || widget.level == 14;

      await FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user.uid)
          .set({
        'completedLessons': FieldValue.arrayUnion([widget.level]),
        'unlockedLevel': newUnlockedLevel,
      }, SetOptions(merge: true));

      setState(() {
        _lessonCompleted = true;
        _showSuccessAnimation = true;
      });

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showSuccessAnimation = false;
          });
        }
      });

      if (!mounted) return;

      String successMessage = 'Level ${widget.level} completed!';
      if (shouldUnlockQuiz) {
        final quizNumber = widget.level == 4 ? 1 : widget.level == 9 ? 2 : 3;
        successMessage += ' Quiz $quizNumber unlocked! 🎉';
      } else {
        successMessage += ' 🎉';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: Colors.green,
          duration: Duration(seconds: shouldUnlockQuiz ? 4 : 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save progress: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _sendInitialInstruction() {
    final lesson = _lessons[widget.level]!;
    final systemMessage = ChatMessage(
      text: 'Lesson Objective: ${lesson['objective']}\n\nTips: ${lesson['tips']}',
      isUser: false,
      isSystem: true,
    );
    setState(() => _messages.add(systemMessage));
  }

  // Improved Techy Helper Widget
  Widget _buildTechyHelper() {
    if (!_showTechyHelper) return const SizedBox();

    return Positioned(
      bottom: 20,
      right: 20,
      child: _techyMinimized
          ? _buildMinimizedTechy()
          : _buildExpandedTechy(),
    );
  }

  Widget _buildMinimizedTechy() {
    return GestureDetector(
      onTap: _toggleTechyMinimized,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _colorScheme.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Floating animation
            AnimatedBuilder(
              animation: _techyAnimationController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -_techyAnimationController.value * 8),
                  child: child,
                );
              },
              child: Center(
                child: Lottie.asset(
                  'assets/animations/robot-idle.json',
                  width: 60,
                  height: 60,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedTechy() {
    return Container(
      width: 320,
      height: 450,
      decoration: BoxDecoration(
        color: _colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: _colorScheme.primary.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _colorScheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Lottie.asset(
                  'assets/animations/robot-idle.json',
                  width: 30,
                  height: 30,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Techy - Your AI Helper',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.minimize, color: Colors.white, size: 16),
                  onPressed: _toggleTechyMinimized,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 16),
                  onPressed: _toggleTechyHelper,
                ),
              ],
            ),
          ),

          // Token Usage Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _colorScheme.surface.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: _colorScheme.primary.withOpacity(0.1)),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tokens: $_tokensUsedToday/$_dailyTokenLimit',
                      style: TextStyle(
                        fontSize: 12,
                        color: _tokenLimitExceeded
                            ? Colors.red
                            : _tokensUsedToday >= _dailyTokenLimit * 0.8
                            ? Colors.orange
                            : _colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_tokenLimitExceeded)
                      Text(
                        'LIMIT EXCEEDED',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: _tokensUsedToday / _dailyTokenLimit,
                  backgroundColor: _colorScheme.surface.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _tokenLimitExceeded
                        ? Colors.red
                        : _tokensUsedToday >= _dailyTokenLimit * 0.8
                        ? Colors.orange
                        : _colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          // Tab Bar
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: _colorScheme.surface.withOpacity(0.05),
              border: Border(
                bottom: BorderSide(color: _colorScheme.primary.withOpacity(0.1)),
              ),
            ),
            child: Row(
              children: [
                _buildTechyTab('💬 Chat', 0),
                _buildTechyTab('👨‍💻 Code', 1),
                _buildTechyTab('📚 Resources', 2),
              ],
            ),
          ),

          // Content Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _buildTechyContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechyTab(String title, int tabIndex) {
    final isActive = _techyActiveTab == tabIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setTechyTab(tabIndex),
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? _colorScheme.primary.withOpacity(0.2) : Colors.transparent,
            border: isActive
                ? Border(
              bottom: BorderSide(
                color: _colorScheme.primary,
                width: 2,
              ),
            )
                : null,
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isActive ? _colorScheme.primary : _colorScheme.onSurface.withOpacity(0.7),
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTechyContent() {
    switch (_techyActiveTab) {
      case 0: // Chat Tab
        return Column(
          children: [
            // Message Display
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _colorScheme.surface.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: _techyIsTyping
                      ? Row(
                    children: [
                      Lottie.asset(
                        'assets/animations/typing.json',
                        width: 40,
                        height: 40,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Techy is thinking...',
                        style: TextStyle(
                          color: _colorScheme.onSurface,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  )
                      : Text(
                    _techyMessage.isEmpty ? 'Hi! I\'m Techy! How can I help you today? 🤖' : _techyMessage,
                    style: TextStyle(
                      color: _colorScheme.onSurface,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Quick Actions
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildTechyActionButton('💡 Get Tip', _giveRandomTip),
                _buildTechyActionButton('🚀 Prompt Help', _getAIPromptHelp),
                _buildTechyActionButton('📊 Token Info', _showTokenUsageInfo),
                _buildTechyActionButton('🎯 Explain', _explainConcept),
              ],
            ),
          ],
        );

      case 1: // Code Tab
        return Column(
          children: [
            Text(
              'Code Analysis',
              style: TextStyle(
                color: _colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _codeAnalysisController,
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText: 'Paste your code here for analysis...',
                  hintStyle: TextStyle(color: _colorScheme.onSurface.withOpacity(0.5)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _analyzeCodeWithAI,
              style: ElevatedButton.styleFrom(
                backgroundColor: _colorScheme.primary,
                foregroundColor: _colorScheme.onPrimary,
                minimumSize: const Size(double.infinity, 40),
              ),
              child: const Text('Analyze Code with AI'),
            ),
          ],
        );

      case 2: // Resources Tab
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Learning Resources',
              style: TextStyle(
                color: _colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            _buildResourceCard(
              '📖 Course Materials',
              'Check the recommended course for this lesson',
              _showResourceSuggestion,
            ),
            const SizedBox(height: 8),
            _buildResourceCard(
              '💡 Quick Tips',
              'Get helpful tips for better prompting',
              _giveRandomTip,
            ),
            const SizedBox(height: 8),
            _buildResourceCard(
              '🎯 Lesson Objective',
              'Review what you\'re trying to achieve',
              _explainConcept,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Need more help? Try the prompt helper or ask me anything!',
                style: TextStyle(
                  color: _colorScheme.onSurface,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );

      default:
        return Container();
    }
  }

  Widget _buildResourceCard(String title, String description, VoidCallback onTap) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.help_outline),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          description,
          style: TextStyle(fontSize: 12, color: _colorScheme.onSurface.withOpacity(0.7)),
        ),
        onTap: onTap,
        dense: true,
      ),
    );
  }

  Widget _buildTechyActionButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: _colorScheme.primary.withOpacity(0.1),
        foregroundColor: _colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  // Add token display to app bar
  List<Widget> _buildAppBarActions() {
    return [
      // Token display
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Tooltip(
          message: 'Tokens used today: $_tokensUsedToday/$_dailyTokenLimit',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _tokenLimitExceeded
                  ? Colors.red.withOpacity(0.2)
                  : _tokensUsedToday >= _dailyTokenLimit * 0.8
                  ? Colors.orange.withOpacity(0.2)
                  : _colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _tokenLimitExceeded
                    ? Colors.red
                    : _tokensUsedToday >= _dailyTokenLimit * 0.8
                    ? Colors.orange
                    : _colorScheme.primary.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _tokenLimitExceeded ? Icons.warning : Icons.token,
                  size: 16,
                  color: _tokenLimitExceeded ? Colors.red : _colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_tokensUsedToday/$_dailyTokenLimit',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _tokenLimitExceeded ? Colors.red : _colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      if (_lessons[widget.level]?['type'] == 'chat')
        IconButton(
          icon: Stack(
            children: [
              const Icon(Icons.help_outline),
              if (_showTechyHelper)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      '•',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          onPressed: _toggleTechyHelper,
          tooltip: 'Toggle Techy Helper',
        ),
      if (_lessonCompleted)
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.check_circle, color: Colors.green, size: 28),
        ),
    ];
  }

  // Add token warning widget
  Widget _buildTokenWarning() {
    if (!_showTokenWarning) return const SizedBox();

    return Positioned(
      top: kToolbarHeight + 10,
      left: 20,
      right: 20,
      child: FadeTransition(
        opacity: _tokenWarningController,
        child: ScaleTransition(
          scale: _tokenWarningController,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Token Limit Warning',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'You\'ve used ${(_tokensUsedToday / _dailyTokenLimit * 100).round()}% of your daily tokens',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    _tokenWarningController.reverse().then((_) {
                      setState(() {
                        _showTokenWarning = false;
                      });
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBetterResponseCard() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _colorScheme.primary.withOpacity(0.3),
                _colorScheme.secondary.withOpacity(0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _colorScheme.primary.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: _colorScheme.primary.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: _colorScheme.secondary, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Pro Tip',
                    style: TextStyle(
                      color: _colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _showingBetterResponse ? Icons.expand_less : Icons.expand_more,
                      color: _colorScheme.onSurface,
                    ),
                    onPressed: () {
                      setState(() {
                        _showingBetterResponse = !_showingBetterResponse;
                      });
                    },
                  ),
                ],
              ),
              if (_showingBetterResponse)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _betterResponse!,
                    style: TextStyle(color: _colorScheme.onSurface, fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentLesson() {
    final lesson = _lessons[widget.level]!;
    final questions = (lesson['questions'] as List<dynamic>?) ?? [];
    final currentQuestion = _currentQuestionIndex < questions.length
        ? questions[_currentQuestionIndex]
        : null;

    return Stack(
      children: [
        CustomPaint(
          painter: ParticlePainter(_particles, _colorScheme),
          size: Size.infinite,
        ),

        Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson['title'],
                          style: TextStyle(
                            color: _colorScheme.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                blurRadius: 10,
                                color: _colorScheme.primary,
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _colorScheme.surface.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _colorScheme.onSurface.withOpacity(0.1),
                            ),
                          ),
                          child: Text(
                            lesson['content'],
                            style: TextStyle(
                              color: _colorScheme.onSurface,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (currentQuestion != null)
              _buildQuestionCard(currentQuestion, questions),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question, List<dynamic> questions) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _colorScheme.primary.withOpacity(0.3),
                _colorScheme.secondary.withOpacity(0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _colorScheme.primary.withOpacity(0.2),
                blurRadius: 15,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question['question'],
                style: TextStyle(
                  color: _colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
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
                            color: _colorScheme.primary.withOpacity(0.5),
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
              const SizedBox(height: 16),
              if (_answerSubmitted && _answerCorrect)
                Column(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 50),
                    const SizedBox(height: 8),
                    Text(
                      'Correct! Well done!',
                      style: TextStyle(
                        color: Colors.green[300],
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              if (_answerSubmitted && !_answerCorrect)
                Text(
                  'Not quite right. The correct answer is: ${question['answers'][question['correctIndex']]}',
                  style: TextStyle(
                    color: Colors.orange[300],
                    fontSize: 16,
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _answerSubmitted
                    ? () {
                  setState(() {
                    _currentQuestionIndex++;
                    _selectedAnswerIndex = null;
                    _answerSubmitted = false;
                    _answerCorrect = false;
                  });
                  if (_currentQuestionIndex >= questions.length) {
                    _completeLesson();
                  }
                }
                    : _selectedAnswerIndex == null
                    ? null
                    : () {
                  setState(() {
                    _answerSubmitted = true;
                    _answerCorrect = _selectedAnswerIndex == question['correctIndex'];
                  });
                  if (_answerCorrect && _currentQuestionIndex == questions.length - 1) {
                    _completeLesson();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colorScheme.primary,
                  foregroundColor: _colorScheme.onPrimary,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                  shadowColor: _colorScheme.primary.withOpacity(0.5),
                ),
                child: Text(
                  _answerSubmitted
                      ? _currentQuestionIndex < questions.length - 1
                      ? 'Next Question'
                      : 'Finish Lesson'
                      : 'Submit Answer',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Gradient? _getAnswerGradient(int index, int correctIndex) {
    if (!_answerSubmitted) {
      return LinearGradient(
        colors: [
          _colorScheme.surface.withOpacity(0.1),
          _colorScheme.surface.withOpacity(0.05),
        ],
      );
    }

    if (index == correctIndex) {
      return LinearGradient(
        colors: [
          Colors.green.withOpacity(0.3),
          Colors.green.withOpacity(0.1)
        ],
      );
    } else if (_selectedAnswerIndex == index) {
      return LinearGradient(
        colors: [
          Colors.red.withOpacity(0.3),
          Colors.red.withOpacity(0.1)
        ],
      );
    }

    return LinearGradient(
      colors: [
        _colorScheme.surface.withOpacity(0.1),
        _colorScheme.surface.withOpacity(0.05),
      ],
    );
  }

  Color _getAnswerBorderColor(int index, int correctIndex) {
    if (!_answerSubmitted) {
      return _colorScheme.onSurface.withOpacity(0.3);
    }

    if (index == correctIndex) {
      return Colors.green;
    } else if (_selectedAnswerIndex == index) {
      return Colors.red;
    }

    return _colorScheme.onSurface.withOpacity(0.3);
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
    if (!_answerSubmitted) return null;

    if (index == correctIndex) {
      return Icon(Icons.check, size: 16, color: Colors.white);
    } else if (_selectedAnswerIndex == index) {
      return Icon(Icons.close, size: 16, color: Colors.white);
    }

    return null;
  }

  Color _getAnswerTextColor(int index, int correctIndex) {
    if (!_answerSubmitted) return _colorScheme.onSurface;

    if (index == correctIndex) {
      return Colors.green[300]!;
    } else if (_selectedAnswerIndex == index) {
      return Colors.red[300]!;
    }

    return _colorScheme.onSurface.withOpacity(0.7);
  }

  Widget _buildChatLesson() {
    final lesson = _lessons[widget.level]!;

    return Column(
      children: [
        FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _colorScheme.primary.withOpacity(0.3),
                    _colorScheme.secondary.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _colorScheme.primary.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lesson Objective',
                    style: TextStyle(
                      color: _colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson['objective'],
                    style: TextStyle(color: _colorScheme.onSurface),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tips',
                    style: TextStyle(
                      color: _colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson['tips'],
                    style: TextStyle(color: _colorScheme.onSurface.withOpacity(0.8)),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              // Messages list
              ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) => _buildMessage(_messages[index]),
              ),
            ],
          ),
        ),
        if (_isTyping) _buildTypingIndicator(),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: _colorScheme.surface.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _colorScheme.onSurface.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _textController,
                    style: TextStyle(color: _colorScheme.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Type your prompt...',
                      hintStyle: TextStyle(color: _colorScheme.onSurface.withOpacity(0.6)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    onSubmitted: (value) => _sendMessage(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_colorScheme.primary, _colorScheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: _colorScheme.primary.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: Icon(Icons.send, color: _colorScheme.onPrimary),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessage(ChatMessage message) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
          child: Align(
            alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: message.isUser
                      ? [_colorScheme.primary, _colorScheme.secondary]
                      : message.isSystem
                      ? [Colors.deepPurple, Colors.indigo]
                      : [_colorScheme.surface.withOpacity(0.7), _colorScheme.surface.withOpacity(0.5)],
                ),
                borderRadius: BorderRadius.circular(16.0),
                boxShadow: [
                  BoxShadow(
                    color: _colorScheme.shadow.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(color: _colorScheme.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "AI is thinking...",
            style: TextStyle(
              color: _colorScheme.onSurface.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessAnimation() {
    return IgnorePointer(
      child: Container(
        color: _colorScheme.surface.withOpacity(0.5),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: _colorScheme.secondary, size: 80),
              const SizedBox(height: 20),
              Text(
                'Level Completed!',
                style: TextStyle(
                  color: _colorScheme.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: _colorScheme.primary,
                    )
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Congratulations!',
                style: TextStyle(
                  color: _colorScheme.primary,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_lessons.containsKey(widget.level)) {
      return Scaffold(
        backgroundColor: _colorScheme.surface,
        appBar: AppBar(
          title: Text('Level ${widget.level}'),
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: _colorScheme.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Text(
            'Lesson content not available',
            style: TextStyle(color: _colorScheme.onSurface),
          ),
        ),
      );
    }

    if (_isLoading) {
      return Scaffold(
        backgroundColor: _colorScheme.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: _colorScheme.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: _colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'Loading lesson...',
                style: TextStyle(color: _colorScheme.onSurface, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Scaffold(
        backgroundColor: _colorScheme.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: _colorScheme.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, color: _colorScheme.error, size: 50),
              const SizedBox(height: 16),
              Text(
                'Failed to load lesson',
                style: TextStyle(color: _colorScheme.onSurface, fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeLesson,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colorScheme.primary,
                  foregroundColor: _colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final lesson = _lessons[widget.level]!;
    final isContentLesson = lesson['type'] == 'content';

    return Scaffold(
      backgroundColor: _colorScheme.surface,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _backgroundGradient,
              ),
            ),
          ),

          Column(
            children: [
              AppBar(
                title: Text(
                  'Level ${widget.level}: ${lesson['title'] ?? 'Interactive Lesson'}',
                  style: TextStyle(
                    color: _colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        blurRadius: 10,
                        color: _colorScheme.primary,
                      )
                    ],
                  ),
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: _colorScheme.onSurface),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: _buildAppBarActions(),
              ),

              // Token warning
              _buildTokenWarning(),

              if (_lessonCompleted && !isContentLesson && _betterResponse != null)
                _buildBetterResponseCard(),
              Expanded(
                child: isContentLesson ? _buildContentLesson() : _buildChatLesson(),
              ),
            ],
          ),

          // Techy Helper
          _buildTechyHelper(),

          // Success animation overlay
          if (_showSuccessAnimation) _buildSuccessAnimation(),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isSystem;

  ChatMessage({
    required this.text,
    this.isUser = false,
    this.isSystem = false,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Offset> particles;
  final ColorScheme colorScheme;

  ParticlePainter(this.particles, this.colorScheme);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colorScheme.onSurface.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    for (final particle in particles) {
      canvas.drawCircle(particle, 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}