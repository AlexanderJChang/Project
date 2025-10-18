import 'package:flutter/material.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Community'),
        backgroundColor: Colors.grey[850],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCommunityCard('Discussion Forum', Icons.forum),
          _buildCommunityCard('Study Groups', Icons.group),
          _buildCommunityCard('Q&A Section', Icons.question_answer),
          _buildCommunityCard('Latest News', Icons.new_releases),
        ],
      ),
    );
  }

  Widget _buildCommunityCard(String title, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.grey[800],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 30, color: Colors.blueAccent),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}