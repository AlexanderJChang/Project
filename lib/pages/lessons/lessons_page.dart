// lessons_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:simpleprojectone/pages/learning/learning_page.dart';
import 'package:simpleprojectone/pages/lessons/lesson_level.dart';
import 'package:simpleprojectone/pages/lessons/quiz_page.dart';
import 'package:simpleprojectone/pages/profile.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class LessonsPage extends StatefulWidget {
  const LessonsPage({super.key});

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  int _currentIndex = 2;
  Map<String, dynamic>? _progressData;
  bool _isLoading = true;
  StreamSubscription? _progressSubscription;

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  void _loadProgressData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    _progressSubscription = FirebaseFirestore.instance
        .collection('user_progress')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        setState(() {
          _progressData = snapshot.data();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }, onError: (error) {
      setState(() => _isLoading = false);
    });
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        NavigationService.navigateToRoute(context, '/home');
        break;
      case 1:
        NavigationService.navigateToReplacement(context, LearningPage());
        break;
      case 2:
        break;
      case 3:
        NavigationService.navigateToReplacement(context, const ProfilePage());
        break;
    }
  }

  Widget _buildBottomNavBar() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: scheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.blueAccent,
          unselectedItemColor: scheme.onSurface.withOpacity(0.6),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Lessons'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: scheme.surface,
        body: const Center(
          child: CircularProgressIndicator(color: Colors.blueAccent),
        ),
      );
    }

    final completedLessons = _progressData?['completedLessons'] as List<dynamic>? ?? [];
    final unlockedLevel = _progressData?['unlockedLevel'] as int? ?? 1;
    final quizScores = _progressData?['quizScores'] as Map<String, dynamic>? ?? {};
    final exp = _progressData?['exp'] as int? ?? 0;
    final level = (exp / 1000).floor() + 1;

    return Scaffold(
      backgroundColor: scheme.surface,
      bottomNavigationBar: _buildBottomNavBar(),
      body: Stack(
        children: [
          // Decorative backgrounds keep same color scheme
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -50,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildHeaderCard(completedLessons.length, exp, level),
                const SizedBox(height: 30),
                Text(
                  'Learning Path',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Complete lessons to unlock advanced content and quizzes',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 20),
                ..._buildLessonItems(
                  context,
                  completedLessons: completedLessons,
                  unlockedLevel: unlockedLevel,
                  quizScores: quizScores,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(int completedCount, int exp, int level) {
    final scheme = Theme.of(context).colorScheme;
    final progressToNextLevel = (exp % 1000) / 1000;

    return Card(
      elevation: 8,
      color: scheme.surface.withOpacity(0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.withOpacity(0.3),
              Colors.blue.withOpacity(0.3),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your Learning Progress',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface.withOpacity(0.7),
                      )),
                  const SizedBox(height: 8),
                  Text(
                    '$completedCount of 15 levels completed',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Level $level • $exp EXP',
                      style: const TextStyle(color: Colors.amber, fontSize: 14),
                    )
                  ])
                ]),
                Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: completedCount / 15,
                      strokeWidth: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: Colors.blueAccent,
                    ),
                  ),
                  Text(
                    '${((completedCount / 15) * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ])
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progressToNextLevel,
              backgroundColor: scheme.surfaceContainerHighest,
              color: Colors.amber,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 4),
            Text(
              '${(progressToNextLevel * 100).toStringAsFixed(0)}% to Level ${level + 1}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }


  List<Widget> _buildLessonItems(
      BuildContext context, {
        required List<dynamic> completedLessons,
        required int unlockedLevel,
        required Map<String, dynamic> quizScores,
      }) {
    List<Widget> items = [];

    for (int i = 1; i <= 15; i++) {
      // Add lesson card first
      final lessonData = _getLessonData(i);
      items.add(_buildLessonCard(
        context,
        level: i,
        title: lessonData['title'],
        description: lessonData['description'],
        isUnlocked: unlockedLevel >= i,
        isCompleted: completedLessons.contains(i),
        icon: lessonData['icon'],
      ));
      items.add(const SizedBox(height: 15));

      // Add quiz after specific levels if completed
      if (i == 4 || i == 9 || i == 14) {
        final quizNumber = i == 4 ? 1 : i == 9 ? 2 : 3;
        // Quiz is unlocked if the previous level is completed
        final isQuizUnlocked = completedLessons.contains(i);

        items.add(_buildQuizCard(
          context,
          quizNumber: quizNumber,
          isUnlocked: isQuizUnlocked,
          score: quizScores['quiz$quizNumber'] ?? 0,
        ));
        items.add(const SizedBox(height: 15));
      }
    }

    return items;
  }

  Map<String, dynamic> _getLessonData(int level) {
    final lessons = {
      1: {'title': 'AI Basics', 'description': 'Introduction to AI concepts', 'icon': Iconsax.cpu},
      2: {'title': 'Prompt Fundamentals', 'description': 'Basic prompting techniques', 'icon': Iconsax.message_text},
      3: {'title': 'Structured Outputs', 'description': 'Getting consistent responses', 'icon': Iconsax.code},
      4: {'title': 'Creative Writing', 'description': 'AI-assisted storytelling', 'icon': Iconsax.brush},
      5: {'title': 'Technical Prompts', 'description': 'Coding with AI', 'icon': Iconsax.code},
      6: {'title': 'Advanced Techniques', 'description': 'Few-shot prompting', 'icon': Iconsax.flash},
      7: {'title': 'AI Ethics', 'description': 'Responsible AI use', 'icon': Iconsax.shield_tick},
      8: {'title': 'Master Class I', 'description': 'Combine techniques', 'icon': Iconsax.star},
      9: {'title': 'Real-world Applications', 'description': 'Practical AI uses', 'icon': Iconsax.global},
      10: {'title': 'Custom Assistants', 'description': 'Building AI helpers', 'icon': Iconsax.cpu},
      11: {'title': 'Data Analysis', 'description': 'AI for insights', 'icon': Iconsax.chart},
      12: {'title': 'Multimodal AI', 'description': 'Images and text', 'icon': Iconsax.image},
      13: {'title': 'Fine-tuning', 'description': 'Custom model behavior', 'icon': Iconsax.setting},
      14: {'title': 'Deployment', 'description': 'Putting AI to work', 'icon': Iconsax.cloud},
      15: {'title': 'Master Class II', 'description': 'Expert techniques', 'icon': Iconsax.crown},
    };
    return lessons[level] ??
        {
          'title': 'Coming Soon',
          'description': 'New content in development',
          'icon': Iconsax.lock
        };
  }

  Widget _buildLessonCard(
      BuildContext context, {
        required int level,
        required String title,
        required String description,
        required bool isUnlocked,
        required bool isCompleted,
        required IconData icon,
      }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      color: theme.cardColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: isUnlocked
            ? () => NavigationService.navigateTo(
          context,
          LessonLevelPage(level: level),
        )
            : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isCompleted
                    ? Colors.green.withOpacity(0.3)
                    : isUnlocked
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                isCompleted
                    ? Colors.teal.withOpacity(0.3)
                    : isUnlocked
                    ? Colors.indigo.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: isUnlocked
                  ? theme.colorScheme.onSurface.withOpacity(0.1)
                  : Colors.transparent,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green
                      : isUnlocked
                      ? Colors.blueAccent
                      : Colors.grey.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white)
                      : Icon(icon, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level: $title',
                      style: TextStyle(
                        color: isUnlocked
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: isUnlocked
                            ? theme.colorScheme.onSurface.withOpacity(0.7)
                            : theme.colorScheme.onSurface.withOpacity(0.3),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isUnlocked)
                const Icon(Iconsax.lock, color: Colors.white54, size: 20),
              if (isCompleted)
                const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizCard(
      BuildContext context, {
        required int quizNumber,
        required bool isUnlocked,
        required int score,
      }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      color: theme.cardColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: isUnlocked
            ? () => NavigationService.navigateTo(
          context,
          QuizPage(quizNumber: quizNumber),
        )
            : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isUnlocked
                    ? Colors.purple.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                isUnlocked
                    ? Colors.pink.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: isUnlocked
                  ? theme.colorScheme.onSurface.withOpacity(0.1)
                  : Colors.transparent,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? Colors.purpleAccent
                      : Colors.grey.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Iconsax.award, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quiz $quizNumber',
                      style: TextStyle(
                        color: isUnlocked
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface.withOpacity(0.5),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Test your knowledge from previous levels',
                      style: TextStyle(
                        color: isUnlocked
                            ? theme.colorScheme.onSurface.withOpacity(0.7)
                            : theme.colorScheme.onSurface.withOpacity(0.3),
                        fontSize: 14,
                      ),
                    ),
                    if (score > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'High score: $score%',
                          style: TextStyle(
                            color: _getScoreColor(score),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (!isUnlocked)
                Icon(Iconsax.lock,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                    size: 20),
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
}