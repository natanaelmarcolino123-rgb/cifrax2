import 'package:supabase_flutter/supabase_flutter.dart';

/// Acesso centralizado ao backend CifraX.
/// Retorna null quando o app foi iniciado sem configuração online,
/// preservando o funcionamento offline.
abstract final class SupabaseService {
  static bool get isConfigured {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  static SupabaseClient? get client {
    if (!isConfigured) return null;
    return Supabase.instance.client;
  }

  static User? get currentUser => client?.auth.currentUser;

  static Stream<AuthState>? get authChanges =>
      client?.auth.onAuthStateChange;
}
