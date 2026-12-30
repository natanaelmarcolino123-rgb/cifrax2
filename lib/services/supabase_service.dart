import 'package:supabase_flutter/supabase_flutter.dart';

/// Acesso centralizado ao backend CifraX.
abstract final class SupabaseService {
  /// URL de retorno usada nos e-mails de confirmação e recuperação no Android.
  static const authRedirectUri = 'cifrax://login-callback/';

  static String? _startupIssue;

  static String? get startupIssue => _startupIssue;

  static void reportStartupIssue(String message) {
    _startupIssue = message;
  }

  static void clearStartupIssue() {
    _startupIssue = null;
  }

  static SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static bool get isConfigured => client != null;

  static User? get currentUser => client?.auth.currentUser;

  static Stream<AuthState>? get authChanges =>
      client?.auth.onAuthStateChange;
}
