
import 'package:firebase_auth/firebase_auth.dart';
import 'package:simpleprojectone/utilities/errors/auth_error.dart';


class AuthService{
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  // Check if the password is a valid length
  static bool isValidPasswordLength(String? password){
    if(password == null || password.length < 8) {
      return false;
    }
    else {
      return true;
    }
  }

  static bool isValidEmailLength(String? username){
    if(username == null || username.isEmpty) {
      return false;
    }
    else{
      return true;
    }
  }
  Future<void> signOut() async {
    await _auth.signOut();
  }
  Future<AuthErrorCode> createUser(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user != null && !result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e){
      if (e.code == 'weak-password'){
        return AuthErrorCode.WEAK_PASSWORD;
      } else if (e.code == 'email-already-in-use'){
        return AuthErrorCode.EMAIL_IN_USE;
      } else{
        return AuthErrorCode.UNKNOWN;
      }
    } catch (e){
      return AuthErrorCode.UNKNOWN;
    }
    return AuthErrorCode.SUCCESS;
  }

  static Future<AuthErrorCode> loginToUser(String email, String password) async{
    try{
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

    } on FirebaseAuthException catch (e){
      if (e.code == 'user-not-found'){
        return AuthErrorCode.USER_NOT_FOUND;
      } else if (e.code =='wrong-password'){
        return AuthErrorCode.WRONG_PASSWORD;
      } else if (e.code == 'invalid-credential'){
        return AuthErrorCode.INVALID_CREDENTIALS;
      } else {
        return AuthErrorCode.UNKNOWN;
      }
    } catch (e){
      return AuthErrorCode.UNKNOWN;
    }
    return AuthErrorCode.SUCCESS;
  }
  Future<void> sendEmailVerification() async {
    try {
      final user = currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      } else {
        throw 'No user found or email already verified';
      }
    } on FirebaseAuthException {
      throw AuthErrorCode.UNKNOWN;
    } catch (e) {
      throw 'Failed to send verification email: $e';
    }
  }

  // Check if email is verified (refresh user data)
  Future<bool> checkEmailVerified() async {
    try {
      await currentUser?.reload();
      return currentUser?.emailVerified ?? false;
    } catch (e) {
      return false;
    }
  }

}