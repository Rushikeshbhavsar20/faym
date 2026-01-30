import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class ManualSignupState {
  final String fullName;
  final String username;
  final DateTime? dob;
  final String gender;
  final String instagramHandle;
  final String youtubeHandle;

  ManualSignupState({
    this.fullName = '',
    this.username = '',
    this.dob,
    this.gender = '',
    this.instagramHandle = '',
    this.youtubeHandle = '',
  });

  ManualSignupState copyWith({
    String? fullName,
    String? username,
    DateTime? dob,
    String? gender,
    String? instagramHandle,
    String? youtubeHandle,
  }) {
    return ManualSignupState(
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      instagramHandle: instagramHandle ?? this.instagramHandle,
      youtubeHandle: youtubeHandle ?? this.youtubeHandle,
    );
  }

  bool get isValid {
    if (fullName.isEmpty) return false;
    if (username.length < 3) return false;
    if (dob == null) return false;
    // Calculate age
    final age = DateTime.now().difference(dob!).inDays / 365;
    if (age < 13) return false;
    if (gender.isEmpty) return false;
    if (instagramHandle.isEmpty) return false;
    if (youtubeHandle.isEmpty) return false;
    return true;
  }
}

class SignupNotifier extends AutoDisposeNotifier<ManualSignupState> {
  @override
  ManualSignupState build() {
    return ManualSignupState();
  }

  void updateName(String val) => state = state.copyWith(fullName: val);
  void updateUsername(String val) => state = state.copyWith(username: val);
  void updateDob(DateTime? val) => state = state.copyWith(dob: val);
  void updateGender(String val) => state = state.copyWith(gender: val);
  void updateInstagram(String val) =>
      state = state.copyWith(instagramHandle: val);
  void updateYoutube(String val) => state = state.copyWith(youtubeHandle: val);

  UserModel createManualUser() {
    return UserModel(
      fullName: state.fullName,
      username: state.username,
      dob: state.dob,
      gender: state.gender,
      instagramHandle: state.instagramHandle,
      youtubeHandle: state.youtubeHandle,
      signupType: SignupType.manual,
    );
  }
}

final manualSignupProvider =
    NotifierProvider.autoDispose<SignupNotifier, ManualSignupState>(() {
      return SignupNotifier();
    });

// Google Sign In Provider
final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn(scopes: ['email']),
);

final googleUserProvider = StateProvider<GoogleSignInAccount?>((ref) => null);

// Firebase Auth Providers
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});
