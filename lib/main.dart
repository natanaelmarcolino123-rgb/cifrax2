import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'services/supabase_service.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (_supabaseUrl.trim().isEmpty || _supabasePublishableKey.trim().isEmpty) {
    SupabaseService.reportStartupIssue(
      'Esta compilação não recebeu a URL e a chave pública do Supabase. '
      'O CifraX continuará funcionando no modo offline.',
    );
  } else {
    try {
      await Supabase.initialize(
        url: _supabaseUrl.trim(),
        publishableKey: _supabasePublishableKey.trim(),
      );
      SupabaseService.clearStartupIssue();
    } catch (_) {
      // Uma falha de configuração online não deve impedir a abertura do app.
      SupabaseService.reportStartupIssue(
        'Não foi possível iniciar a conexão online. '
        'Confira a configuração desta versão e tente novamente.',
      );
      debugPrint('CifraX: falha ao inicializar o Supabase.');
    }
  }

  runApp(const CifraXApp());
}
