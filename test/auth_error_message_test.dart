import 'package:flutter_test/flutter_test.dart';
import 'package:cifrax/services/auth_error_messages.dart';

void main() {
  test('identifica e orienta e-mail ainda não confirmado', () {
    const message = 'Email not confirmed';
    expect(AuthErrorMessages.isEmailNotConfirmed(message), isTrue);
    expect(
      AuthErrorMessages.from(message),
      contains('Reenvie a confirmação'),
    );
  });

  test('não confunde credenciais inválidas com falha de conexão', () {
    expect(
      AuthErrorMessages.from('Invalid login credentials'),
      contains('E-mail ou senha incorretos'),
    );
    expect(
      AuthErrorMessages.from('Network request failed'),
      contains('Verifique a internet'),
    );
  });

  test('orienta o usuário quando o limite de tentativas foi atingido', () {
    expect(
      AuthErrorMessages.from('Email rate limit exceeded'),
      contains('Aguarde alguns minutos'),
    );
  });

  test('não exibe mensagens técnicas desconhecidas sem contexto', () {
    expect(
      AuthErrorMessages.from('internal error xyz'),
      contains('Não foi possível concluir'),
    );
  });
}
