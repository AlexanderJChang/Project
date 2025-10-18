import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StreakService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> checkAndUpdateStreak() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        await _auth.signInAnonymously();
        user = _auth.currentUser;
      }

      if (user == null) {
        throw Exception('User not authenticated.');
      }

      final userStreakRef = _firestore.collection('users').doc(user.uid);
      final streakDoc = await userStreakRef.get();

      final today = _getToday();

      final data = streakDoc.data();
      final lastLoginTimestamp = streakDoc.exists && data != null
          ? data['last_login_date'] as Timestamp?
          : null;

      final lastLoginDate = lastLoginTimestamp != null
          ? DateTime(
        lastLoginTimestamp.toDate().year,
        lastLoginTimestamp.toDate().month,
        lastLoginTimestamp.toDate().day,
      )
          : null;

      int newStreak;
      String message;
      bool isNewDay = false;

      if (!streakDoc.exists) {
        // First time user
        newStreak = 1;
        message = '🚀 First day of your AI learning journey!';
        isNewDay = true;
        await userStreakRef.set({
          'streak_count': newStreak,
          'last_login_date': today,
          'streak_start_date': today,
          'total_days_learned': 1,
          'neural_connections': 10, // Starting neural connections
          'ai_level': 'Novice AI Explorer',
        });
      } else if (lastLoginDate != null && lastLoginDate.isAtSameMomentAs(today)) {
        // Already checked in today
        newStreak = data?['streak_count'] ?? 0;
        message = '🧠 Neural pathways maintained!';
        isNewDay = false;
      } else if (lastLoginDate != null && today.difference(lastLoginDate).inDays == 1) {
        // Consecutive day
        newStreak = (data?['streak_count'] ?? 0) + 1;
        final totalDays = (data?['total_days_learned'] ?? 0) + 1;
        final neuralConnections = (data?['neural_connections'] ?? 0) + _calculateDailyReward(newStreak);

        message = _getStreakMessage(newStreak);
        isNewDay = true;

        await userStreakRef.update({
          'streak_count': newStreak,
          'last_login_date': today,
          'total_days_learned': totalDays,
          'neural_connections': neuralConnections,
          'ai_level': _getAILevel(newStreak),
        });
      } else {
        // Streak broken
        newStreak = 1;
        message = '⚡ Streak reset! Time to rebuild your neural network!';
        isNewDay = true;
        await userStreakRef.update({
          'streak_count': newStreak,
          'last_login_date': today,
          'streak_start_date': today,
          'total_days_learned': FieldValue.increment(1),
          'neural_connections': FieldValue.increment(5),
        });
      }

      return {
        'streak': newStreak,
        'message': message,
        'isNewDay': isNewDay,
        'neuralConnections': data?['neural_connections'] ?? 10,
        'aiLevel': data?['ai_level'] ?? 'Novice AI Explorer',
        'totalDays': data?['total_days_learned'] ?? 1,
      };
    } catch (e) {
      return {
        'streak': 0,
        'message': 'System error: Neural network offline',
        'isNewDay': false,
        'neuralConnections': 0,
        'aiLevel': 'System Offline',
        'totalDays': 0,
      };
    }
  }

  int _calculateDailyReward(int streak) {
    // Exponential rewards for longer streaks
    if (streak >= 30) return 50; // Quantum level
    if (streak >= 20) return 30; // Advanced level
    if (streak >= 10) return 20; // Intermediate level
    if (streak >= 5) return 15;  // Growing level
    return 10; // Beginner level
  }

  String _getStreakMessage(int streak) {
    if (streak == 1) return '🌱 First neural connection established!';
    if (streak == 3) return '🔌 Neural network expanding!';
    if (streak == 7) return '💡 One week! Your AI is learning fast!';
    if (streak == 14) return '🚀 Two weeks! Neural pathways strengthening!';
    if (streak == 21) return '🎯 Three weeks! Becoming an AI expert!';
    if (streak == 30) return '🏆 One month! Quantum learning achieved!';
    if (streak == 60) return '🌟 Two months! AI Master in training!';
    if (streak == 90) return '⚡ Three months! Neural network optimized!';

    // Generic encouraging messages for other milestones
    final messages = [
      '🧠 Another day of AI mastery!',
      '⚡ Knowledge matrix updated!',
      '🔋 Neural capacity increased!',
      '🎯 Learning algorithms optimized!',
      '💫 AI intelligence growing!',
      '🚀 Pushing the boundaries of knowledge!',
    ];

    return messages[streak % messages.length];
  }

  String _getAILevel(int streak) {
    if (streak >= 90) return 'Quantum AI Master';
    if (streak >= 60) return 'Neural Network Architect';
    if (streak >= 30) return 'AI Specialist';
    if (streak >= 21) return 'Advanced AI Learner';
    if (streak >= 14) return 'Intermediate AI Explorer';
    if (streak >= 7) return 'Growing AI Enthusiast';
    if (streak >= 3) return 'Novice AI Explorer';
    return 'AI Beginner';
  }

  DateTime _getToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<Map<String, dynamic>> getStreakData() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return _getDefaultStreakData();

      final userStreakRef = _firestore.collection('users').doc(user.uid);
      final streakDoc = await userStreakRef.get();

      if (!streakDoc.exists) return _getDefaultStreakData();

      final data = streakDoc.data()!;
      return {
        'streak': data['streak_count'] ?? 0,
        'neuralConnections': data['neural_connections'] ?? 0,
        'aiLevel': data['ai_level'] ?? 'Novice AI Explorer',
        'totalDays': data['total_days_learned'] ?? 0,
        'lastLogin': data['last_login_date']?.toDate(),
      };
    } catch (e) {
      return _getDefaultStreakData();
    }
  }

  Map<String, dynamic> _getDefaultStreakData() {
    return {
      'streak': 0,
      'neuralConnections': 0,
      'aiLevel': 'AI Beginner',
      'totalDays': 0,
      'lastLogin': null,
    };
  }
}