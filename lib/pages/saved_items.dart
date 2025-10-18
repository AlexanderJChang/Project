import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class SavedItemsPage extends StatefulWidget {
  const SavedItemsPage({super.key});

  @override
  State<SavedItemsPage> createState() => _SavedItemsPageState();
}

class _SavedItemsPageState extends State<SavedItemsPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  List<Map<String, dynamic>> _savedItems = [];

  @override
  void initState() {
    super.initState();
    _loadSavedItems();
  }

  Future<void> _loadSavedItems() async {
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('saved_items')
          .orderBy('savedAt', descending: true)
          .get();

      setState(() {
        _savedItems = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'title': data['title'] ?? 'Untitled',
            'type': data['type'] ?? 'item',
            'savedAt': data['savedAt']?.toDate(),
          };
        }).toList();
      });
    } catch (e) {
      print('Error loading saved items: $e');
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
          'Saved Items',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => NavigationService.goBack(context),
        ),
      ),
      body: _savedItems.isEmpty
          ? Center(
        child: Text(
          'No saved items yet',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _savedItems.length,
        itemBuilder: (context, index) {
          final item = _savedItems[index];
          return Card(
            color: Colors.white.withOpacity(0.1),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(
                item['title'],
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                item['type'].toString().toUpperCase(),
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red[300]),
                onPressed: () => _removeItem(item['id']),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _removeItem(String id) async {
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('saved_items')
          .doc(id)
          .delete();

      _loadSavedItems(); // Reload the list
    } catch (e) {
      print('Error removing item: $e');
    }
  }
}