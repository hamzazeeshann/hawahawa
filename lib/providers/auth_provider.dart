import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hawahawa/models/user_model.dart';
import 'package:hawahawa/services/firestore_service.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  final User? firebaseUser;
  final UserProfile? userProfile;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
    this.firebaseUser,
    this.userProfile,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    User? firebaseUser,
    UserProfile? userProfile,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      firebaseUser: firebaseUser ?? this.firebaseUser,
      userProfile: userProfile ?? this.userProfile,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  AuthNotifier() : super(const AuthState()) {
    _initializeAuth();
  }

  void _initializeAuth() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        try {
          final userProfile = await _firestore.getUserProfile(user.uid);
          if (userProfile != null) {
            state = AuthState(
              isAuthenticated: true,
              isLoading: false,
              firebaseUser: user,
              userProfile: userProfile,
            );
          } else {
            state = const AuthState(isAuthenticated: false);
          }
        } catch (e) {
          state = AuthState(
            isAuthenticated: true,
            isLoading: false,
            firebaseUser: user,
            error: null,
          );
        }
      } else {
        state = const AuthState(isAuthenticated: false);
      }
    });
  }

  Future<void> signup(
    String email,
    String password,
    String displayName,
    String username,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(displayName);

      await _firestore.createUserProfile(
        userCredential.user!.uid,
        email,
        displayName,
        username,
      );

      final userProfile = UserProfile(
        uid: userCredential.user!.uid,
        email: email,
        displayName: displayName,
        username: username,
        createdAt: DateTime.now(),
        selectedLocationId: null,
      );

      state = AuthState(
        isAuthenticated: true,
        isLoading: false,
        firebaseUser: userCredential.user,
        userProfile: userProfile,
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Signup failed';
      if (e.code == 'weak-password') {
        errorMessage = 'Password is too weak';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Email already exists';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email address';
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Signup error: ${e.toString()}',
      );
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userProfile = await _firestore.getUserProfile(
        userCredential.user!.uid,
      );

      if (userProfile != null) {
        state = AuthState(
          isAuthenticated: true,
          isLoading: false,
          firebaseUser: userCredential.user,
          userProfile: userProfile,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'User profile not found',
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Login failed';
      if (e.code == 'user-not-found') {
        errorMessage = 'User not found';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Wrong password';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email address';
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Login error: ${e.toString()}',
      );
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _auth.signOut();
      state = const AuthState(isAuthenticated: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Logout error: ${e.toString()}',
      );
    }
  }

  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _auth.sendPasswordResetEmail(email: email);
      state = state.copyWith(isLoading: false);
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Failed to send reset email';
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found with this email';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'Invalid email address';
      }
      state = state.copyWith(isLoading: false, error: errorMessage);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error: ${e.toString()}',
      );
    }
  }

  Future<void> updateSelectedLocation(String locationId) async {
    if (state.firebaseUser == null) return;

    try {
      await _firestore.updateUserProfile(state.firebaseUser!.uid, {
        'selectedLocationId': locationId,
      });

      final updatedProfile = state.userProfile?.copyWith(
        selectedLocationId: locationId,
      );
      state = state.copyWith(userProfile: updatedProfile);
    } catch (e) {
      debugPrint('Error updating location: $e');
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
