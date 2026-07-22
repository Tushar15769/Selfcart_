import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../firebase_options.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _isInitialized = false;

  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _googleSignIn.initialize(
        serverClientId: DefaultFirebaseOptions.webClientId,
      );
      _isInitialized = true;
    }
  }

  Stream<User?> authStateChanges() {
    return _firebaseAuth.authStateChanges();
  }

  User? currentUser() {
    return _firebaseAuth.currentUser;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("Calling AuthService.signInWithEmail for $email");
      final creds = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      debugPrint("Firebase Authentication Success for $email");
      return creds;
    } on FirebaseAuthException catch (e) {
      debugPrint("FirebaseAuthException in signInWithEmail: [${e.code}] ${e.message}");
      rethrow;
    } catch (e, stack) {
      debugPrint("Error in signInWithEmail: $e\n$stack");
      rethrow;
    }
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("Calling AuthService.signUpWithEmail for $email");
      final creds = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      debugPrint("Firebase Authentication Success for $email (uid: ${creds.user?.uid})");
      return creds;
    } on FirebaseAuthException catch (e) {
      debugPrint("FirebaseAuthException in signUpWithEmail: [${e.code}] ${e.message}");
      rethrow;
    } catch (e, stack) {
      debugPrint("Error in signUpWithEmail: $e\n$stack");
      rethrow;
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      debugPrint("AuthService.signInWithGoogle()");
      await _ensureInitialized();

      debugPrint("Before authenticate()");

      final GoogleSignInAccount googleAccount =
          await _googleSignIn.authenticate();

      debugPrint("After authenticate()");

      final GoogleSignInAuthentication googleAuth =
          googleAccount.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final creds = await _firebaseAuth.signInWithCredential(credential);
      debugPrint("Firebase Authentication Success for Google Sign In");
      return creds;
    } on FirebaseAuthException catch (e) {
      debugPrint("FirebaseAuthException in signInWithGoogle: [${e.code}] ${e.message}");
      rethrow;
    } catch (e, stack) {
      debugPrint("Error in signInWithGoogle: $e\n$stack");
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      debugPrint("Calling AuthService.signOut");
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      debugPrint("AuthService.signOut completed");
    } catch (e, stack) {
      debugPrint("Error in signOut: $e\n$stack");
      rethrow;
    }
  }
}
