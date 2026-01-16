import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service class for handling user authentication
/// This class manages all authentication operations (login, register, logout)
class AuthService {
  // Firebase Auth instance - handles all authentication
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Google Sign-In instance - handles Google authentication
  // Configure with scopes and request server auth code for better compatibility
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Get the current logged-in user
  /// Returns null if no user is logged in
  User? get currentUser => _auth.currentUser;

  /// Stream that listens to authentication state changes
  /// This helps us know when a user logs in or out
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Check if current user's email is verified
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Register a new user with email and password
  /// Returns the User object if successful, throws an error if failed
  Future<User?> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Create user account with email and password
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Send email verification after successful registration
      if (result.user != null && !result.user!.emailVerified) {
        await result.user!.sendEmailVerification();
      }
      
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors with user-friendly messages
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak. Please use a stronger password.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists for this email. Please sign in instead.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid. Please check and try again.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled. Please contact support.';
          break;
        default:
          errorMessage = 'Registration failed: ${e.message ?? 'Unknown error occurred'}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      // If registration fails, throw the error so the UI can display it
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  /// Sign in with email and password
  /// Returns the User object if successful, throws an error if failed
  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in with email and password
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Reload user to get latest email verification status
      await result.user?.reload();
      final updatedUser = _auth.currentUser;
      
      return updatedUser;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors with user-friendly messages
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email. Please register first.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password. Please try again.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is not valid. Please check and try again.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled. Please contact support.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password sign in is not enabled. Please contact support.';
          break;
        default:
          errorMessage = 'Sign in failed: ${e.message ?? 'Unknown error occurred'}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      // If sign in fails, throw the error so the UI can display it
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  /// Sign in with Google account
  /// Returns the User object if successful, throws an error if failed
  Future<User?> signInWithGoogle() async {
    try {
      // Sign out from any existing Google session first to ensure clean state
      await _googleSignIn.signOut();
      
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      // If user cancels, return null (not an error)
      if (googleUser == null) {
        return null;
      }

      // Get authentication details from Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Verify we have both tokens
      if (googleAuth.idToken == null || googleAuth.accessToken == null) {
        throw Exception('Failed to obtain authentication tokens from Google');
      }

      // Create a new credential for Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      UserCredential result = await _auth.signInWithCredential(credential);
      
      // Reload user to get latest information
      await result.user?.reload();
      final updatedUser = _auth.currentUser;
      
      return updatedUser;
    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth errors
      String errorMessage;
      switch (e.code) {
        case 'account-exists-with-different-credential':
          errorMessage = 'An account already exists with this email using a different sign-in method.';
          break;
        case 'invalid-credential':
          errorMessage = 'The credential is invalid. Please try again.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Google Sign-In is not enabled. Please contact support.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled. Please contact support.';
          break;
        default:
          errorMessage = 'Google sign in failed: ${e.message ?? 'Unknown error occurred'}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      // If Google sign in fails, throw a user-friendly error
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('sign_in_canceled') || 
          errorString.contains('cancelled')) {
        return null; // User cancelled, not an error
      }
      throw Exception('Google sign in failed: ${e.toString()}');
    }
  }

  /// Send email verification to the current user
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    } else {
      throw Exception('No unverified user found or email already verified');
    }
  }
  
  /// Reload the current user to refresh email verification status
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  /// Sign out the current user
  /// Signs out from both Firebase and Google (if signed in with Google)
  Future<void> signOut() async {
    try {
      // Sign out from Google (if signed in with Google)
      await _googleSignIn.signOut();
      // Sign out from Firebase
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }
}

