import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/auth_service.dart';
import '../core/services/firestore_service.dart';
import '../models/app_user.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

final authStateChangesProvider = StreamProvider<fb.User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

class AuthState {
  final bool isLoading;
  final AppUser? user;
  final String? errorMessage;

  const AuthState({
    this.isLoading = false,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    AppUser? user,
    String? Function()? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  StreamSubscription<fb.User?>? _authSubscription;

  AuthNotifier(this._authService, this._firestoreService)
      : super(const AuthState()) {
    _init();
  }

  void _init() {
    _authSubscription = _authService.authStateChanges().listen((fbUser) async {
      if (fbUser != null) {
        try {
          final appUser = await _firestoreService.getUser(fbUser.uid);
          if (appUser != null) {
            state = state.copyWith(user: appUser, isLoading: false);
          } else {
            final newUser = AppUser(
              uid: fbUser.uid,
              name: fbUser.displayName ?? '',
              email: fbUser.email ?? '',
              photoUrl: fbUser.photoURL,
              provider: 'firebase',
              createdAt: DateTime.now(),
            );
            state = state.copyWith(user: newUser, isLoading: false);
          }
        } catch (e, stack) {
          debugPrint("Error in authStateChanges listener: $e\n$stack");
        }
      } else {
        state = state.copyWith(user: null, isLoading: false);
      }
    });
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    debugPrint("Calling AuthProvider.login for $email");
    state = state.copyWith(isLoading: true, errorMessage: () => null);
    try {
      final creds = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final fbUser = creds.user;
      if (fbUser != null) {
        var appUser = await _firestoreService.getUser(fbUser.uid);
        if (appUser == null) {
          appUser = AppUser(
            uid: fbUser.uid,
            name: fbUser.displayName ?? '',
            email: fbUser.email ?? email,
            photoUrl: fbUser.photoURL,
            provider: 'email',
            createdAt: DateTime.now(),
          );
          await _firestoreService.createUser(appUser);
        }
        state = state.copyWith(isLoading: false, user: appUser);
        debugPrint("Login Success for $email");
        return true;
      }
      state = state.copyWith(isLoading: false);
      return false;
    } catch (e, stack) {
      final cleanMsg = _cleanErrorMessage(e);
      debugPrint("Login Exception in AuthProvider: $cleanMsg\n$stack");
      state = state.copyWith(
        isLoading: false,
        errorMessage: () => cleanMsg,
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    debugPrint("Calling AuthProvider.signUp for $email");
    state = state.copyWith(isLoading: true, errorMessage: () => null);
    try {
      debugPrint("Calling AuthService");
      final creds = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      final fbUser = creds.user;
      if (fbUser != null) {
        if (name.isNotEmpty) {
          await fbUser.updateDisplayName(name);
        }
        final newUser = AppUser(
          uid: fbUser.uid,
          name: name,
          email: email,
          photoUrl: fbUser.photoURL,
          provider: 'email',
          createdAt: DateTime.now(),
        );
        debugPrint("Creating Firestore document");
        await _firestoreService.createUser(newUser);
        state = state.copyWith(isLoading: false, user: newUser);
        debugPrint("Signup Success");
        return true;
      }
      state = state.copyWith(isLoading: false);
      return false;
    } catch (e, stack) {
      final cleanMsg = _cleanErrorMessage(e);
      debugPrint("Signup Exception in AuthProvider: $cleanMsg\n$stack");
      state = state.copyWith(
        isLoading: false,
        errorMessage: () => cleanMsg,
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    debugPrint("AuthProvider.signInWithGoogle()");
    state = state.copyWith(isLoading: true, errorMessage: () => null);
    try {
      final creds = await _authService.signInWithGoogle();
      final fbUser = creds.user;
      if (fbUser != null) {
        var appUser = await _firestoreService.getUser(fbUser.uid);
        if (appUser == null) {
          appUser = AppUser(
            uid: fbUser.uid,
            name: fbUser.displayName ?? '',
            email: fbUser.email ?? '',
            photoUrl: fbUser.photoURL,
            provider: 'google',
            createdAt: DateTime.now(),
          );
          await _firestoreService.createUser(appUser);
        }
        state = state.copyWith(isLoading: false, user: appUser);
        debugPrint("Google Sign-In Success");
        return true;
      }
      state = state.copyWith(isLoading: false);
      return false;
    } catch (e, stack) {
      final cleanMsg = _cleanErrorMessage(e);
      debugPrint("Google Sign-In Exception in AuthProvider: $cleanMsg\n$stack");
      state = state.copyWith(
        isLoading: false,
        errorMessage: () => cleanMsg,
      );
      return false;
    }
  }

  Future<void> logout() async {
    debugPrint("Calling AuthProvider.logout");
    state = state.copyWith(isLoading: true);
    try {
      await _authService.signOut();
      state = state.copyWith(isLoading: false, user: null);
      debugPrint("Logout Success");
    } catch (e, stack) {
      debugPrint("Logout Error in AuthProvider: $e\n$stack");
      state = state.copyWith(isLoading: false);
    }
  }

  String _cleanErrorMessage(Object error) {
    if (error is fb.FirebaseAuthException) {
      return error.message ?? error.code;
    }
    final msg = error.toString();
    return msg.startsWith('Exception: ') ? msg.substring(11) : msg;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final firestoreService = ref.watch(firestoreServiceProvider);
  return AuthNotifier(authService, firestoreService);
});
