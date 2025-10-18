import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DailyStreakPage extends StatefulWidget {
  const DailyStreakPage({super.key});

  @override
  State<DailyStreakPage> createState() => _DailyStreakPageState();
}

class _DailyStreakPageState extends State<DailyStreakPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _currentStreak = 0;
  String _statusMessage = 'Checking streak...';
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAndIncrementStreak();
  }

  DateTime _getToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _checkAndIncrementStreak() async {
    setState(() {
      _isChecking = true;
    });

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

      // Fix: Properly handle null data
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

      if (!streakDoc.exists) {
        await userStreakRef.set({
          'streak_count': 1,
          'last_login_date': today,
        });
        _currentStreak = 1;
        _statusMessage = 'Welcome! Your first daily check-in!';
      } else if (lastLoginDate != null && lastLoginDate.isAtSameMomentAs(today)) {
        // Fix: Handle null data properly
        _currentStreak = data?['streak_count'] ?? 0;
        _statusMessage = 'You already checked in today! Streak maintained.';
      } else if (lastLoginDate != null && today.difference(lastLoginDate).inDays == 1) {
        // Fix: Handle null data properly
        final newStreak = (data?['streak_count'] ?? 0) + 1;
        await userStreakRef.update({
          'streak_count': newStreak,
          'last_login_date': today,
        });
        _currentStreak = newStreak;
        _statusMessage = 'Streak continued! Keep it up!';
      } else {
        await userStreakRef.update({
          'streak_count': 1,
          'last_login_date': today,
        });
        _currentStreak = 1;
        _statusMessage = 'Oh no! Streak reset. Start a new one today!';
      }
    } catch (e) {
      _statusMessage = 'An error occurred: $e';
    } finally {
      setState(() {
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Streak'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isChecking)
                const CircularProgressIndicator()
              else ...[
                const Text(
                  'Your Current Streak',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '$_currentStreak 🔥',
                  style: const TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrangeAccent,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: _isChecking ? null : _checkAndIncrementStreak,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white, backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Re-check Streak',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}