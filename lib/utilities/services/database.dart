
import 'package:firebase_database/firebase_database.dart';
import 'package:simpleprojectone/utilities/errors/database_error.dart';

class DatabaseService {
  static final DatabaseReference databaseReference = FirebaseDatabase.instance.ref();

  static Future<DatabaseErrorCode> initUserProgress(String uid) async {
    try {
      await databaseReference.child('user_progress/$uid').set({
        'completedLessons': [],
        'unlockedLevel': 1,
        'unlockedQuizzes': [],
        'quizScores': {},
        'exp': 0,
        'lastUpdated': ServerValue.timestamp, // Realtime Database equivalent
      });
      return DatabaseErrorCode.SUCCESS;
    } catch (e) {
      return DatabaseErrorCode.FAILED_TO_SET_INFORMATION;
    }
  }

  static Future<DatabaseErrorCode> deleteInformation(String location) async {
    try {
      final locationReference = FirebaseDatabase.instance.ref(location);
      await locationReference.remove();
      return DatabaseErrorCode.SUCCESS;
    } catch (e){
      return DatabaseErrorCode.FAILED_TO_DELETE_INFORMATION;
    }
  }

  static Future<DatabaseErrorCode> overwriteInformation(String location, Map<String,  Object?> values) async {
    try {
      await DatabaseService.databaseReference.child(location).set(values);
      return DatabaseErrorCode.SUCCESS;
    } catch (e){
      return DatabaseErrorCode.FAILED_TO_SET_INFORMATION;
    }
  }

  static Future<DatabaseErrorCode> updateInformation(String location, Map<String, Object?> values) async{
    try {
      await DatabaseService.databaseReference.child(location).update(values);
      return DatabaseErrorCode.SUCCESS;
    } catch (e){
      return DatabaseErrorCode.FAILED_TO_SET_INFORMATION;
    }
  }

  static Future<Object?> readInformation(String location) async{
    try {
      var dataSnapshot = await DatabaseService.databaseReference
          .child(location)
          .get();
      if (dataSnapshot.exists) {
        return dataSnapshot.value;
      } else {
        return DatabaseErrorCode.INFORMATION_DOES_NOT_EXIST;
      }
    } catch (e){
      return DatabaseErrorCode.UNKNOWN;
    }
  }
}
