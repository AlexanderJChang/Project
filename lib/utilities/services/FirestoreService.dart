import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simpleprojectone/utilities/errors/database_error.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<DatabaseErrorCode> initUserProgress(String uid) async {
    try {
      await _firestore.collection('user_progress').doc(uid).set({
        'completedLessons': [],
        'unlockedLevel': 1,
        'unlockedQuizzes': [],
        'quizScores': {},
        'exp': 0,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return DatabaseErrorCode.SUCCESS;
    } catch (e) {
      return DatabaseErrorCode.FAILED_TO_SET_INFORMATION;
    }
  }
}