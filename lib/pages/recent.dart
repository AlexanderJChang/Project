import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class RecentActivityPage extends StatefulWidget {
  const RecentActivityPage({super.key});

  @override
  State<RecentActivityPage> createState() => _RecentActivityPageState();
}

class _RecentActivityPageState extends State<RecentActivityPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadRecentActivities();
  }

  Future<void> _loadRecentActivities() async {
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('activities')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      setState(() {
        _activities = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'action': data['action'] ?? 'Activity',
            'details': data['details'] ?? '',
            'timestamp': data['timestamp']?.toDate(),
          };
        }).toList();
      });
    } catch (e) {
      print('Error loading activities: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Recent Activity',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => NavigationService.goBack(context),
        ),
      ),
      body: _activities.isEmpty
          ? Center(
        child: Text(
          'No activities yet',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _activities.length,
        itemBuilder: (context, index) {
          final activity = _activities[index];
          final time = activity['timestamp'] != null
              ? DateFormat('MMM d, h:mm a').format(activity['timestamp'])
              : 'Unknown time';

          return Card(
            color: Colors.white.withOpacity(0.1),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blueAccent,
                ),
              ),
              title: Text(
                activity['action'],
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                activity['details'],
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              trailing: Text(
                time,
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
            ),
          );
        },
      ),
    );
  }
}