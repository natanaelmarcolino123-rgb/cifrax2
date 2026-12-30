/// Converte erros de autenticação em mensagens claras para quem usa o app.
abstract final class AuthErrorMessages {
  static bool isEmailNotConfirmed(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('email not confirmed') ||
        normalized.contains('email_not_confirmed');
  }

  static String from(String message) {
    final normalized = message.toLowerCase();

    if (isEmailNotConfirmed(message)) {
      return 'Seu e-mail ainda não foi confirmado. Reenvie a confirmação e '
          'abra o link no mesmo aparelho em que usa o CifraX.';
    }
    if (normalized.contains('invalid login credentials') ||
        normalized.contains('invalid_credentials')) {
      return 'E-mail ou senha incorretos. Confira os dados e tente novamente.';
    }
    if (normalized.contains('already registered') ||
        normalized.contains('user already exists') ||
        normalized.contains('already been registered')) {
      return 'Este e-mail já possui uma conta. Entre nela em vez de criar outra.';
    }
    if (normalized.contains('one-time token not found') ||
        normalized.contains('email link is invalid or has expired') ||
        normalized.contains('otp expired') ||
        normalized.contains('token has expired')) {
      return 'Este link já expirou ou foi utilizado. Volte ao CifraX e peça um novo e-mail.';
    }
    if (normalized.contains('flow state not found') ||
        normalized.contains('pkce code verifier not found') ||
        normalized.contains('code verifier not found') ||
        normalized.contains('invalid flow state')) {
      return 'Não foi possível concluir o retorno do e-mail. Abra o link mais recente '
          'no mesmo aparelho em que pediu a mensagem ou solicite outro link.';
    }
    if (normalized.contains('rate limit') ||
        normalized.contains('too many requests') ||
        normalized.contains('email rate limit')) {
      return 'Muitas tentativas em pouco tempo. Aguarde alguns minutos e tente novamente.';
    }
    if (normalized.contains('weak password') ||
        normalized.contains('password should be') ||
        normalized.contains('password is too')) {
      return 'A senha é fraca. Use pelo menos 8 caracteres.';
    }
    if (normalized.contains('invalid email') ||
        normalized.contains('email address is invalid')) {
      return 'O endereço de e-mail parece inválido. Confira a escrita.';
    }
    if (normalized.contains('signup is disabled') ||
        normalized.contains('signups not allowed')) {
      return 'Novos cadastros estão temporariamente desativados neste serviço.';
    }
    if (normalized.contains('network') ||
        normalized.contains('socket') ||
        normalized.contains('connection')) {
      return 'Não foi possível conectar ao servidor. Verifique a internet e tente novamente.';
    }

    return 'Não foi possível concluir a operação. Confira os dados e tente novamente.';
  }
}
