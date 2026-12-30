import 'dart:developer';

import 'package:Kenz/services/google_auth_service.dart';
import 'package:Kenz/services/local_user_store.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    _restoreSession();
  }

  final Map<String, dynamic> _userData = {};

  Map<String, dynamic> get userData => Map.unmodifiable(_userData);
  String? get profileImagePath => _userData['imagePath'];
  int? get avatarIndex => _userData['avatarIndex'] as int?;
  String? get location => _userData['location'];

  // لو فيه حساب مسجل دخول قبل كده، بنرجعه
  Future<void> _restoreSession() async {
    try {
      final user = await LocalUserStore.currentUser();
      if (user != null) {
        _userData
          ..clear()
          ..addAll(user);
        _reEmitUserData();
      }
    } catch (e) {
      log('Restore session failed: $e');
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      emit(LoginLoading());
      final user = await LocalUserStore.signIn(email, password);
      _userData
        ..clear()
        ..addAll(user);
      emit(LoginSuccess(userData: Map<String, dynamic>.from(_userData)));
    } catch (e) {
      emit(LoginFailure(_cleanMessage(e)));
    }
  }

  Future<void> signInWithGoogle({bool isSignUp = false}) async {
    try {
      emit(isSignUp ? RegisterLoading() : LoginLoading());
      final account = await GoogleAuthService.signIn();

      final names = (account.displayName ?? 'Google User').split(' ');
      final email = (account.email).trim().toLowerCase();
      final user = <String, dynamic>{
        'email': email,
        'name': {
          'firstname': names.isNotEmpty ? names[0] : 'Google',
          'lastname': names.length > 1 ? names.sublist(1).join(' ') : 'User',
        },
        'username': email.split('@')[0],
        'photoUrl': account.photoUrl,
        'provider': 'google',
      };

      _userData
        ..clear()
        ..addAll(user);
      await LocalUserStore.saveSession(email);
      await LocalUserStore.updateUser(_userData);

      if (isSignUp) {
        emit(RegisterSuccess(userData: Map<String, dynamic>.from(_userData)));
      } else {
        emit(LoginSuccess(userData: Map<String, dynamic>.from(_userData)));
      }
    } catch (e) {
      log('Google Sign In Error: $e');
      if (isSignUp) {
        emit(RegisterFailure(_cleanMessage(e)));
      } else {
        emit(LoginFailure(_cleanMessage(e)));
      }
    }
  }

  Future<void> signUp(Map<String, dynamic> newUserData) async {
    try {
      emit(RegisterLoading());
      await LocalUserStore.register(newUserData);
      final user = await LocalUserStore.signIn(
        (newUserData['email'] ?? '').toString(),
        (newUserData['password'] ?? '').toString(),
      );
      _userData
        ..clear()
        ..addAll(user);
      emit(RegisterSuccess(userData: Map<String, dynamic>.from(_userData)));
    } catch (e) {
      emit(RegisterFailure(_cleanMessage(e)));
    }
  }

  void updateProfileImage({String? imagePath, int? avatarIndex}) {
    _userData['imagePath'] = imagePath;
    _userData['avatarIndex'] = avatarIndex;
    _reEmitUserData();
    _saveProfile();
  }

  void updateLocation(String location) {
    _userData['location'] = location.trim().isEmpty ? null : location.trim();
    _reEmitUserData();
    _saveProfile();
  }

  void updateUserProfile({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
    required String countryCode,
    String? birthDate,
    String? gender,
  }) {
    _userData['name'] = {'firstname': firstName, 'lastname': lastName};
    _userData['username'] = username;
    _userData['email'] = email;
    _userData['phone'] = phone;
    _userData['countryCode'] = countryCode;
    _userData['birthDate'] = birthDate;
    _userData['gender'] = gender;

    _reEmitUserData();
    _saveProfile();
  }

  void _reEmitUserData() {
    final copy = Map<String, dynamic>.from(_userData);
    emit(LoginSuccess(userData: copy));
  }

  // بنحفظ أي تعديل في البروفايل، عشان ميتوهش لما التطبيق يتقفل
  Future<void> _saveProfile() async {
    try {
      await LocalUserStore.updateUser(_userData);
    } catch (e) {
      log('Saving profile failed: $e');
    }
  }

  String _cleanMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> logout() async {
    _userData.clear();
    await LocalUserStore.clearSession();
    await GoogleAuthService.signOut();
    emit(AuthInitial());
  }
}
