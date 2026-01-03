import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../core/errors/failures.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/user.dart' as app_user;
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Expose firestore for provider access
  FirebaseFirestore get firestore => _firestore;

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  firebase_auth.User? get currentUser => _auth.currentUser;

  Future<app_user.User> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return await _getUserData(credential.user!.uid);
      } else {
        throw AuthFailure('Failed to sign in');
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Sign in error', e);
      throw AuthFailure(_getAuthErrorMessage(e.code), e.code);
    } catch (e) {
      AppLogger.error('Unexpected sign in error', e);
      throw AuthFailure('An unexpected error occurred');
    }
  }

  Future<app_user.User> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    String role = 'citizen',
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final user = app_user.User(
          id: credential.user!.uid,
          email: email,
          name: name,
          phone: phone,
          role: role,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(user.id)
            .set(user.toFirestore());
        return user;
      } else {
        throw AuthFailure('Failed to create account');
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Sign up error', e);
      throw AuthFailure(_getAuthErrorMessage(e.code), e.code);
    } catch (e) {
      AppLogger.error('Unexpected sign up error', e);
      throw AuthFailure('An unexpected error occurred');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      AppLogger.error('Sign out error', e);
      throw AuthFailure('Failed to sign out');
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      AppLogger.error('Reset password error', e);
      throw AuthFailure(_getAuthErrorMessage(e.code), e.code);
    }
  }

  Future<app_user.User> _getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return app_user.User.fromFirestore(doc);
      } else {
        throw AuthFailure('User data not found');
      }
    } catch (e) {
      AppLogger.error('Error getting user data', e);
      throw AuthFailure('Failed to load user data');
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email is already registered';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication failed';
    }
  }
}
