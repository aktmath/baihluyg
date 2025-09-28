import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  // Register with email and password
  Future<AuthResult> registerWithEmail(
      String email, String password, String name) async {
    try {
      // Create user account
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = credential.user;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(name);

        // Create user document in Firestore
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .set({
          'profile': {
            'name': name.trim(),
            'email': email.trim().toLowerCase(),
            'createdAt': FieldValue.serverTimestamp(),
            'profileCompleted': false,
            'lastLoginAt': FieldValue.serverTimestamp(),
          }
        });

        return AuthResult.success(user);
      } else {
        return AuthResult.failure(AppConstants.errorGeneric);
      }
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure(AppConstants.errorGeneric);
    }
  }

  // Sign in with email and password
  Future<AuthResult> signInWithEmail(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = credential.user;
      if (user != null) {
        // Update last login time
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .update({
          'profile.lastLoginAt': FieldValue.serverTimestamp(),
        });

        return AuthResult.success(user);
      } else {
        return AuthResult.failure(AppConstants.errorGeneric);
      }
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure(AppConstants.errorGeneric);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception(AppConstants.errorGeneric);
    }
  }

  // Reset password
  Future<AuthResult> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return AuthResult.success(null,
          message: 'Şifre sıfırlama e-postası gönderildi');
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure(AppConstants.errorGeneric);
    }
  }

  // Delete account
  Future<AuthResult> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        // Delete user data from Firestore
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .delete();

        // Delete authentication account
        await user.delete();

        return AuthResult.success(null, message: 'Hesap başarıyla silindi');
      } else {
        return AuthResult.failure('Kullanıcı bulunamadı');
      }
    } on FirebaseAuthException catch (e) {
      String message = _getAuthErrorMessage(e.code);
      return AuthResult.failure(message);
    } catch (e) {
      return AuthResult.failure(AppConstants.errorGeneric);
    }
  }

  // Check if user profile is completed
  Future<bool> isProfileCompleted() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.uid)
            .get();

        if (doc.exists) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          return data['profile']['profileCompleted'] ?? false;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get Firebase Auth error messages in Turkish
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return AppConstants.errorUserNotFound;
      case 'wrong-password':
        return AppConstants.errorWrongPassword;
      case 'email-already-in-use':
        return AppConstants.errorEmailInUse;
      case 'weak-password':
        return AppConstants.errorWeakPassword;
      case 'invalid-email':
        return AppConstants.errorInvalidEmail;
      case 'network-request-failed':
        return AppConstants.errorNetwork;
      case 'too-many-requests':
        return 'Çok fazla deneme. Lütfen daha sonra tekrar deneyin.';
      case 'operation-not-allowed':
        return 'Bu işlem şu anda mevcut değil.';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmıştır.';
      default:
        return AppConstants.errorGeneric;
    }
  }
}

// Auth Result class
class AuthResult {
  final bool success;
  final User? user;
  final String? message;
  final String? error;

  AuthResult._({
    required this.success,
    this.user,
    this.message,
    this.error,
  });

  factory AuthResult.success(User? user, {String? message}) {
    return AuthResult._(
      success: true,
      user: user,
      message: message,
    );
  }

  factory AuthResult.failure(String error) {
    return AuthResult._(
      success: false,
      error: error,
    );
  }
}
