import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:simpleprojectone/pages/explore_page.dart';
import 'package:simpleprojectone/pages/learning/learning_page.dart';
import 'package:simpleprojectone/pages/lessons/lessons_page.dart';
import 'package:simpleprojectone/pages/profile.dart';
import 'package:simpleprojectone/pages/progress.dart';
import 'package:simpleprojectone/pages/recent.dart';
import 'package:simpleprojectone/pages/saved_items.dart';
import 'package:simpleprojectone/pages/settings.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';
import 'package:simpleprojectone/utilities/services/neural_network_visual.dart';
import 'package:simpleprojectone/utilities/services/neural_streak_popup.dart';
import 'dart:math' as math;
import 'package:simpleprojectone/utilities/services/streak_service.dart';

class HomePage extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final ThemeMode currentTheme;

  const HomePage({
    super.key,
    required this.onThemeChanged,
    required this.currentTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showStreakPopup = false;
  int _currentStreak = 0;
  int _currentNeuralConnections = 0;
  String _currentAILevel = 'AI Beginner';
  String _currentStreakMessage = '';
  bool _isLoadingStreak = true;
  final StreakService _streakService = StreakService();
  late AnimationController _animationController;
  late AnimationController _streakAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // Theme-aware colors
  Color get _backgroundColor => widget.currentTheme == ThemeMode.dark
      ? Colors.grey[900]!
      : Colors.grey[100]!;

  Color get _cardColor => widget.currentTheme == ThemeMode.dark
      ? Colors.white.withOpacity(0.1)
      : Colors.white.withOpacity(0.9);

  Color get _textColor => widget.currentTheme == ThemeMode.dark
      ? Colors.white
      : Colors.grey[900]!;

  Color get _secondaryTextColor => widget.currentTheme == ThemeMode.dark
      ? Colors.white.withOpacity(0.8)
      : Colors.grey[700]!;

  Color get _navBarColor => widget.currentTheme == ThemeMode.dark
      ? Colors.grey[850]!
      : Colors.grey[200]!;

  Color get _navBarSelectedColor => widget.currentTheme == ThemeMode.dark
      ? Colors.blueAccent
      : Colors.blue[700]!;

  Color get _navBarUnselectedColor => widget.currentTheme == ThemeMode.dark
      ? Colors.white70
      : Colors.grey[600]!;

  void _checkStreakOnStartup() async {
    try {
      final streakData = await _streakService.checkAndUpdateStreak();
      setState(() {
        _currentStreak = streakData['streak'] ?? 0;
        _currentNeuralConnections = streakData['neuralConnections'] ?? 0;
        _currentAILevel = streakData['aiLevel'] ?? 'AI Beginner';
        _currentStreakMessage = streakData['message'] ?? 'Welcome!';
        _isLoadingStreak = false;
      });

      if (streakData['isNewDay'] == true && !_showStreakPopup) {
        setState(() {
          _showStreakPopup = true;
        });
      }
    } catch (e) {
      print('Error checking streak: $e');
      setState(() {
        _isLoadingStreak = false;
      });
    }
  }

  Widget _buildStreakDisplay() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _streakService.getStreakData(),
      builder: (context, snapshot) {
        final streakData = snapshot.data ?? {
          'streak': 0,
          'neuralConnections': 0,
          'aiLevel': 'AI Beginner',
        };

        final streak = streakData['streak'] ?? 0;
        final neuralConnections = streakData['neuralConnections'] ?? 0;
        final aiLevel = streakData['aiLevel'] ?? 'AI Beginner';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _cardColor.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getStreakColor(streak).withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Neural Network Visual
              NeuralNetworkVisual(
                streak: streak,
                neuralConnections: neuralConnections,
                size: 40,
                isAnimating: true,
              ),

              const SizedBox(width: 12),

              // Streak Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.bolt,
                        color: _getStreakColor(streak),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streak days',
                        style: TextStyle(
                          color: _textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    aiLevel,
                    style: TextStyle(
                      color: _secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '$neuralConnections connections',
                    style: TextStyle(
                      color: _getStreakColor(streak),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStreakColor(int streak) {
    if (streak >= 30) return Colors.cyan;
    if (streak >= 20) return Colors.purple;
    if (streak >= 10) return Colors.blue;
    if (streak >= 5) return Colors.green;
    return Colors.orange;
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _streakAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _checkStreakOnStartup();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _streakAnimationController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        break;
      case 1:
        NavigationService.navigateToReplacement(context, const ExplorePage());
        break;
      case 2:
        NavigationService.navigateToReplacement(context, const LessonsPage());
        break;
      case 3:
        NavigationService.navigateToReplacement(context, const ProfilePage());
        break;
    }
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        color: _navBarColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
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
          selectedItemColor: _navBarSelectedColor,
          unselectedItemColor: _navBarUnselectedColor,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: 'Lessons',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      bottomNavigationBar: _buildBottomNavBar(),
      body: Stack(
        children: [
          // Background elements
          if (widget.currentTheme == ThemeMode.dark) ...[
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
          ],

          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildWelcomeHeader(),
                const SizedBox(height: 20),
                _buildFeaturedSection(),
                const SizedBox(height: 20),
                _buildQuickActions(),
                const SizedBox(height: 20),
                _buildRecentActivity(),
              ],
            ),
          ),

          if (_showStreakPopup)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: NeuralStreakPopup(
                    streak: _currentStreak,
                    neuralConnections: _currentNeuralConnections,
                    aiLevel: _currentAILevel,
                    message: _currentStreakMessage,
                    onContinue: () {
                      setState(() {
                        _showStreakPopup = false;
                      });
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    final user = FirebaseAuth.instance.currentUser;

    return FutureBuilder<List<DocumentSnapshot>>(
      future: Future.wait([
        FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
        FirebaseFirestore.instance.collection('user_progress').doc(user?.uid).get()
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return _buildDefaultWelcome();
        }

        final userDoc = snapshot.data![0];
        final progressDoc = snapshot.data![1];

        if (!userDoc.exists) {
          return _buildDefaultWelcome();
        }

        final data = userDoc.data() as Map<String, dynamic>?;
        final userName = data?['name'] as String? ?? 'User';

        final exp = progressDoc.exists ? progressDoc['exp'] ?? 0 : 0;
        final level = (exp / 1000).floor() + 1;
        final progress = (exp % 1000) / 1000;

        return ScaleTransition(
          scale: _scaleAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Card(
              elevation: 8,
              color: _cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple.withOpacity(0.3),
                      Colors.blue.withOpacity(0.3),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Colors.amber,
                                Colors.orange,
                              ],
                            ),
                          ),
                          child: const Icon(Icons.star, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome Back,',
                                style: TextStyle(
                                  color: _secondaryTextColor,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                userName,
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Level $level',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$exp EXP',
                          style: TextStyle(
                            color: _secondaryTextColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: _secondaryTextColor.withOpacity(0.2),
                      color: Colors.amber,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% to Level ${level + 1}',
                      style: TextStyle(
                        color: _secondaryTextColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _isLoadingStreak
                        ? const CircularProgressIndicator(color: Colors.orange, strokeWidth: 2)
                        : _buildStreakDisplay(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDefaultWelcome() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 8,
          color: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.deepPurple.withOpacity(0.3),
                  Colors.blue.withOpacity(0.3),
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.waving_hand, color: Colors.amber, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Welcome!',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'Sign in to access your personalized dashboard',
                  style: TextStyle(
                    color: _secondaryTextColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 8,
          color: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.deepPurple.withOpacity(0.3),
                  Colors.blue.withOpacity(0.3),
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.rocket_launch, color: Colors.amber),
                    SizedBox(width: 10),
                    Text(
                      'Featured Course',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.purple.withOpacity(0.3),
                        Colors.blueAccent.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Icon(
                          Icons.auto_awesome,
                          size: 100,
                          color: _textColor.withOpacity(0.1),
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'AI Fundamentals',
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Master the basics of AI and prompt engineering',
                                style: TextStyle(
                                  color: _secondaryTextColor,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    NavigationService.navigateTo(context, LearningPage());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                    elevation: 5,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow),
                      SizedBox(width: 8),
                      Text(
                        'Start Learning',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 8,
          color: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.deepPurple.withOpacity(0.3),
                  Colors.blue.withOpacity(0.3),
                ],
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 15),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  children: [
                    _buildActionItem(Icons.bookmark, 'Saved Items', Colors.purple, () {
                      NavigationService.navigateTo(context, const SavedItemsPage());
                    }),
                    _buildActionItem(Icons.history, 'Recent', Colors.orange, () {
                      NavigationService.navigateTo(context, const RecentActivityPage());
                    }),
                    _buildActionItem(Icons.trending_up, 'Progress', Colors.green, () {
                      NavigationService.navigateTo(context, const ProgressPage());
                    }),
                    _buildActionItem(Icons.settings, 'Settings', Colors.blue, () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SettingsPage(
                            onThemeChanged: widget.onThemeChanged,
                            currentTheme: widget.currentTheme,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String title, Color color, VoidCallback onTap) {
    return MouseRegion(
      onEnter: (_) => _animationController.forward(),
      onExit: (_) => _animationController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Card(
          elevation: 5,
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.3),
                  color.withOpacity(0.1),
                ],
              ),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(15),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 30, color: color),
                      SizedBox(height: 8),
                      Text(
                        title,
                        style: TextStyle(
                          color: _textColor,
                          fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildRecentActivity() {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: user != null
          ? FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(3)
          .snapshots()
          : null,
      builder: (context, snapshot) {
        List<Map<String, dynamic>> activities = [];

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          activities = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return {
              'action': data['action'] ?? 'Activity',
              'timestamp': data['timestamp']?.toDate(),
            };
          }).toList();
        }

        return ScaleTransition(
          scale: _scaleAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Card(
              elevation: 8,
              color: _cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple.withOpacity(0.3),
                      Colors.blue.withOpacity(0.3),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time, color: _textColor),
                        SizedBox(width: 10),
                        Text(
                          'Recent Activity',
                          style: TextStyle(
                            color: _textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    if (activities.isEmpty)
                      Text(
                        'No recent activity',
                        style: TextStyle(color: _secondaryTextColor),
                      )
                    else
                      ...activities.map((activity) => _buildActivityItem(
                        activity['action'],
                        _formatTime(activity['timestamp']),
                      )),
                    if (activities.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            NavigationService.navigateTo(context, const RecentActivityPage());
                          },
                          child: Text(
                            'View All',
                            style: TextStyle(color: _navBarSelectedColor),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime? timestamp) {
    if (timestamp == null) return 'Unknown time';

    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes} min ago';
    if (difference.inDays < 1) return '${difference.inHours} hours ago';
    if (difference.inDays < 7) return '${difference.inDays} days ago';

    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  Widget _buildActivityItem(String title, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _navBarSelectedColor,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 16,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: _secondaryTextColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    final random = math.Random();
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 3 + 1;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}