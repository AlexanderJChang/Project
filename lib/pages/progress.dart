import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';
import 'dart:math';
import 'package:lottie/lottie.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> with SingleTickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic> _progressData = {};
  int _level = 1;
  int _exp = 0;
  List<dynamic> _achievements = [];
  List<dynamic> _allAchievements = [];
  String _filterType = 'all';
  late AnimationController _animationController;
  final Random _random = Random();
  bool _isLoading = true;
  bool _hasError = false;
  StreamSubscription? _progressSubscription;
  StreamSubscription? _achievementsSubscription;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadProgressData();
    _loadAllAchievements();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _progressSubscription?.cancel();
    _achievementsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadProgressData() async {
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      _progressSubscription = FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user!.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.exists) {
          setState(() {
            _progressData = snapshot.data() ?? {};
            _exp = _progressData['exp'] ?? 0;
            _level = (_exp / 1000).floor() + 1;
            _achievements = _progressData['achievements'] ?? [];
            _isLoading = false;
          });
        }
      }, onError: (error) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAllAchievements() async {
    try {
      _achievementsSubscription = FirebaseFirestore.instance
          .collection('achievements')
          .snapshots()
          .listen((snapshot) {
        setState(() {
          _allAchievements = snapshot.docs.map((doc) => doc.data()).toList();
        });
      }, onError: (error) {
        print('Error loading achievements: $error');
      });
    } catch (e) {
      print('Error loading achievements: $e');
    }
  }

  Future<void> _claimAchievementReward(Map<String, dynamic> achievement) async {
    if (user == null || achievement['claimed'] == true) return;

    try {
      await FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user!.uid)
          .update({
        'achievements': FieldValue.arrayRemove([achievement]),
      });

      final updatedAchievement = Map<String, dynamic>.from(achievement);
      updatedAchievement['claimed'] = true;
      updatedAchievement['claimedDate'] = DateTime.now().toIso8601String();

      await FirebaseFirestore.instance
          .collection('user_progress')
          .doc(user!.uid)
          .update({
        'achievements': FieldValue.arrayUnion([updatedAchievement]),
        'exp': FieldValue.increment(achievement['expReward'] ?? 0),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Claimed ${achievement['expReward']} EXP from ${achievement['title']}!',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to claim reward: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/loading.json',
            width: 100,
            height: 100,
          ),
          const SizedBox(height: 20),
          const Text(
            'Loading your progress...',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 20),
          const Text(
            'Failed to load progress',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 10),
          Text(
            'Please check your connection and try again',
            style: TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadProgressData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[900],
        body: _buildLoadingState(),
      );
    }

    if (_hasError) {
      return Scaffold(
        backgroundColor: Colors.grey[900],
        body: _buildErrorState(),
      );
    }

    final progressToNextLevel = _exp % 1000;
    final progressPercentage = (progressToNextLevel / 1000) * 100;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Your Progress',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => NavigationService.goBack(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadProgressData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Animated background elements
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.purple.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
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
                gradient: RadialGradient(
                  colors: [
                    Colors.blue.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // FIXED: Use ListView instead of SingleChildScrollView with Column
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildGlassCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Level $_level',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              '$_exp XP',
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progressPercentage / 100,
                      backgroundColor: Colors.grey[700],
                      color: Colors.blueAccent,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$progressToNextLevel/1000 XP to level ${_level + 1}',
                      style: TextStyle(color: Colors.white.withOpacity(0.7)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Achievements',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_achievements.where((a) => a['claimed'] == true).length}/${_allAchievements.length}',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildFilterChips(),
              const SizedBox(height: 16),
              _buildAchievements(),
              const SizedBox(height: 20),
              _buildLockedAchievementsPreview(),
              const SizedBox(height: 20), // Extra padding at bottom
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLockedAchievementsPreview() {
    final lockedAchievements = _allAchievements.where((achievement) {
      return !_achievements.any((a) => a['id'] == achievement['id']);
    }).toList();

    if (lockedAchievements.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'More to unlock:',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: lockedAchievements.take(5).map((achievement) {
              return Container(
                width: 80,
                margin: const EdgeInsets.only(right: 12),
                child: _buildGlassCard(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        achievement['icon'] ?? '🔒',
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '???',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final types = ['all', 'score', 'speed', 'perfection', 'completion'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: types.map((type) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(
                type == 'all' ? 'All' : type,
                style: TextStyle(
                  color: _filterType == type ? Colors.white : Colors.white70,
                ),
              ),
              selected: _filterType == type,
              onSelected: (selected) {
                setState(() {
                  _filterType = selected ? type : 'all';
                });
              },
              backgroundColor: Colors.grey[800],
              selectedColor: _getTypeColor(type),
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'score':
        return Colors.blueAccent;
      case 'speed':
        return Colors.green;
      case 'perfection':
        return Colors.purpleAccent;
      case 'completion':
        return Colors.orange;
      default:
        return Colors.blueAccent;
    }
  }

  Widget _buildAchievements() {
    List<dynamic> filteredAchievements = _achievements;

    if (_filterType != 'all') {
      filteredAchievements = _achievements.where((achievement) {
        return achievement['type'] == _filterType;
      }).toList();
    }

    if (filteredAchievements.isEmpty) {
      return _buildGlassCard(
        child: Center(
          child: Column(
            children: [
              Lottie.asset(
                'assets/animations/trophy.json',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 16),
              Text(
                _filterType == 'all'
                    ? 'No achievements yet!\nComplete quizzes to earn rewards!'
                    : 'No $_filterType achievements yet.',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Start Learning'),
              ),
            ],
          ),
        ),
      );
    }

    filteredAchievements.sort((a, b) {
      final aClaimed = a['claimed'] == true;
      final bClaimed = b['claimed'] == true;
      if (aClaimed != bClaimed) {
        return aClaimed ? 1 : -1;
      }
      return b['dateEarned'].compareTo(a['dateEarned']);
    });

    return Column(
      children: filteredAchievements.map((achievement) {
        final isClaimed = achievement['claimed'] == true;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildGlassCard(
            child: Column(
              children: [
                ListTile(
                  leading: Stack(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _getTierColor(achievement['tier']).withOpacity(0.3),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _getTierColor(achievement['tier']),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            achievement['icon'] ?? '🏆',
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      if (isClaimed)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    achievement['title'] ?? 'Achievement',
                    style: TextStyle(
                      color: Colors.white,
                      decoration: isClaimed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        achievement['description'] ?? '',
                        style: TextStyle(color: Colors.white.withOpacity(0.7)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Earned on ${_formatDate(achievement['dateEarned'])}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          if (achievement['expReward'] != null)
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 2),
                                Text(
                                  '${achievement['expReward']} EXP',
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isClaimed && achievement['expReward'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _claimAchievementReward(achievement),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Claim Reward'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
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

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.month}/${date.day}/${date.year}';
    } catch (e) {
      return 'Unknown date';
    }
  }
}