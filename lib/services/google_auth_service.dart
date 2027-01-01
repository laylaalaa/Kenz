import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static bool _initialized = false;

  static const String? _serverClientId = null;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
      _initialized = true;
    } catch (e) {
      throw Exception(_setupHint(e));
    }
  }

  static Future<GoogleSignInAccount> signIn() async {
    await _ensureInitialized();

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    try {
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      return account;
    } on GoogleSignInException catch (e) {
      if (e.code.name.toLowerCase().contains('cancel')) {
        throw Exception('Google sign-in has been disabled');
      }
      throw Exception(_setupHint(e));
    }
  }

  static Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  static String _setupHint(Object error) {
    final text = error.toString();
    if (text.contains('serverClientId must be provided') || text.contains('clientConfigurationError')) {
      return 'Google Sign-In requires a serverClientId. Please configure your Google Client ID.';
    }
    if (text.contains('PlatformException') ||
        text.contains('ApiException') ||
        text.contains('10') ||
        text.contains('developer')) {
      return '$text';
    }
    return 'Google sign-in failed $text';
  }
}
