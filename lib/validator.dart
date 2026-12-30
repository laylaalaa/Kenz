import 'package:Kenz/string_manager.dart';

class Validator {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _idRegex = RegExp(r'^\d{14}$');
  static final RegExp _phoneStartRegex = RegExp(r'^01[0125]');
  static final RegExp _phoneFormatRegex = RegExp(r'^\d{11}$');
  static final RegExp _usernameFormatRegex = RegExp(
    r'^[a-zA-Z][a-zA-Z0-9_ ]{2,}$',
  );
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'\d');
  static final RegExp _specialCharRegex = RegExp(r'[@$!%*?&]');

  static String? validateEmail(String email) {
    if (email.isEmpty) {
      return AppStrings.emailRequired;
    }

    final atIndex = email.indexOf('@');
    if (atIndex == -1 || atIndex < 6) {
      return AppStrings.emailMinLength;
    }

    if (!email.endsWith("@gmail.com")) {
      return AppStrings.emailMustEndGmail;
    }

    if (!_emailRegex.hasMatch(email)) {
      return AppStrings.emailInvalidFormat;
    }

    return null;
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return AppStrings.passwordRequired;
    }
    if (password.length < 8) {
      return AppStrings.passwordAtLeast8Char;
    }
    if (!_uppercaseRegex.hasMatch(password)) {
      return AppStrings.passwordAtLeast1Uppercase;
    }
    if (!_lowercaseRegex.hasMatch(password)) {
      return AppStrings.passwordAtLeast1Lowercase;
    }
    if (!_digitRegex.hasMatch(password)) {
      return AppStrings.passwordAtLeast1Number;
    }
    if (!_specialCharRegex.hasMatch(password)) {
      return AppStrings.passwordAtLeast1SpecialChar;
    }
    return null;
  }

  static String? validateID(String id) {
    if (id.isEmpty) {
      return AppStrings.idRequired;
    }
    if (!_idRegex.hasMatch(id)) {
      return AppStrings.idInvalid;
    }
    return null;
  }

  static String? validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) {
      return AppStrings.phoneRequired;
    }
    if (!_phoneStartRegex.hasMatch(phoneNumber)) {
      return AppStrings.phoneInvalidStart;
    }
    if (phoneNumber.length != 11) {
      return AppStrings.phoneInvalidLength;
    }
    if (!_phoneFormatRegex.hasMatch(phoneNumber)) {
      return AppStrings.phoneInvalidFormat;
    }
    return null;
  }

  static String? validateUserName(String userName) {
    if (userName.isEmpty) {
      return AppStrings.usernameRequired;
    }
    if (!userName.startsWith(RegExp(r'[a-zA-Z]'))) {
      return AppStrings.usernameMustStartWithLetter;
    }
    if (userName.length < 3) {
      return AppStrings.usernameMinLength;
    }
    if (!_usernameFormatRegex.hasMatch(userName)) {
      return AppStrings.usernameInvalidFormat;
    }

    int letterCount = 0;
    for (int i = 0; i < userName.length; i++) {
      final char = userName[i];
      if ((char.codeUnitAt(0) >= 65 && char.codeUnitAt(0) <= 90) ||
          (char.codeUnitAt(0) >= 97 && char.codeUnitAt(0) <= 122)) {
        letterCount++;
      }
    }
    if (letterCount < 3) {
      return AppStrings.usernameMustContainAtLeast3Letters;
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateMinLength(
    String? value,
    int minLength,
    String fieldName,
  ) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    if (value.length < minLength) {
      return '$fieldName must be at least $minLength characters long';
    }
    return null;
  }
}
