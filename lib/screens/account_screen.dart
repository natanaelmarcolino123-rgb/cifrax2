import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_error_messages.dart';
import '../services/supabase_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.onSyncRequested,
    this.onRecoveryRequested,
  });

  final Future<void> Function() onSyncRequested;
  final VoidCallback? onRecoveryRequested;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recoveryFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  StreamSubscription<AuthState>? _authSubscription;
  bool _creatingAccount = false;
  bool _loading = false;
  bool _hidePassword = true;
  bool _hideNewPassword = true;
  bool _awaitingEmailConfirmation = false;
  bool _passwordRecoveryMode = false;

  String? get _emailRedirectTo =>
      kIsWeb ? null : SupabaseService.authRedirectUri;

  @override
  void initState() {
    super.initState();
    _authSubscription = SupabaseService.authChanges?.listen(
      _handleAuthState,
      onError: (Object error) {
        if (!mounted) return;
        if (error is AuthException) {
          _showMessage(AuthErrorMessages.from(error.message));
        } else {
          _showMessage(
            'Não foi possível concluir o retorno do e-mail. '
            'Peça um novo link e abra-o neste aparelho.',
          );
        }
      },
    );
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    _emailController.dispose();
    _passwordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleAuthState(AuthState state) {
    if (!mounted) return;

    if (state.event == AuthChangeEvent.passwordRecovery) {
      setState(() => _passwordRecoveryMode = true);
      widget.onRecoveryRequested?.call();
    }
  }

  Future<void> _submit(SupabaseClient client) async {
    if (!_formKey.currentState!.validate() || _loading) return;

    setState(() => _loading = true);
    final email = _emailController.text.trim();

    try {
      if (_creatingAccount) {
        final response = await client.auth.signUp(
          email: email,
          password: _passwordController.text,
          emailRedirectTo: _emailRedirectTo,
        );

        if (!mounted) return;
        _passwordController.clear();

        if (response.session == null) {
          setState(() {
            _creatingAccount = false;
            _awaitingEmailConfirmation = true;
          });
          _showMessage(
            'Cadastro iniciado. Confirme o e-mail pelo link enviado. '
            'Depois, volte ao CifraX para entrar.',
          );
        } else {
          setState(() => _awaitingEmailConfirmation = false);
          _showMessage('Conta criada e conectada com sucesso.');
        }
      } else {
        await client.auth.signInWithPassword(
          email: email,
          password: _passwordController.text,
        );

        if (!mounted) return;
        setState(() => _awaitingEmailConfirmation = false);
        _passwordController.clear();
        _showMessage('Acesso realizado com sucesso.');
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      if (AuthErrorMessages.isEmailNotConfirmed(error.message)) {
        setState(() => _awaitingEmailConfirmation = true);
      }
      _showMessage(AuthErrorMessages.from(error.message));
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Não foi possível conectar ao serviço de conta. '
          'Verifique a internet e tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendConfirmation(SupabaseClient client) async {
    final email = _emailController.text.trim();
    if (email.isEmpty || _loading) {
      _showMessage('Informe seu e-mail primeiro.');
      return;
    }

    setState(() => _loading = true);
    try {
      await client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _emailRedirectTo,
      );
      if (mounted) {
        _showMessage(
          'Solicitação enviada. Confira a caixa de entrada e o spam. '
          'Use o link mais recente recebido.',
        );
      }
    } on AuthException catch (error) {
      if (mounted) _showMessage(AuthErrorMessages.from(error.message));
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível reenviar o e-mail. Confira a conexão.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendPasswordReset(SupabaseClient client) async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      _showMessage('Informe um e-mail válido antes de pedir a recuperação.');
      return;
    }
    if (_loading) return;

    setState(() => _loading = true);
    try {
      await client.auth.resetPasswordForEmail(
        email,
        redirectTo: _emailRedirectTo,
      );
      if (mounted) {
        _showMessage(
          'Se o endereço estiver cadastrado, enviaremos um link para '
          'redefinir a senha. Abra-o neste aparelho.',
        );
      }
    } on AuthException catch (error) {
      if (mounted) _showMessage(AuthErrorMessages.from(error.message));
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível enviar a recuperação. Confira a conexão.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveRecoveredPassword(SupabaseClient client) async {
    if (!_recoveryFormKey.currentState!.validate() || _loading) return;

    setState(() => _loading = true);
    try {
      await client.auth.updateUser(
        UserAttributes(password: _newPasswordController.text),
      );
      if (!mounted) return;

      _newPasswordController.clear();
      _confirmPasswordController.clear();
      setState(() => _passwordRecoveryMode = false);
      _showMessage('Senha atualizada. Sua conta está pronta para uso.');
    } on AuthException catch (error) {
      if (mounted) _showMessage(AuthErrorMessages.from(error.message));
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível atualizar a senha. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut(SupabaseClient client) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await client.auth.signOut();
      if (mounted) _showMessage('Sessão encerrada neste aparelho.');
    } on AuthException catch (error) {
      if (mounted) _showMessage(AuthErrorMessages.from(error.message));
    } catch (_) {
      if (mounted) _showMessage('Não foi possível encerrar a sessão. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sync() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await widget.onSyncRequested();
      if (mounted) _showMessage('Biblioteca sincronizada com a nuvem.');
    } catch (_) {
      if (mounted) {
        _showMessage(
          'A sincronização falhou. Confira a conexão e tente novamente. '
          'Sua biblioteca local foi preservada.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final client = SupabaseService.client;

    return Scaffold(
      appBar: AppBar(
        title: Text(_passwordRecoveryMode ? 'Redefinir senha' : 'Minha conta'),
      ),
      body: client == null
          ? _buildOfflineSetup()
          : _passwordRecoveryMode
              ? _buildPasswordRecovery(client)
              : StreamBuilder<AuthState>(
                  stream: client.auth.onAuthStateChange,
                  builder: (context, snapshot) {
                    final user = snapshot.hasData
                        ? snapshot.data!.session?.user
                        : client.auth.currentUser;
                    if (user != null) {
                      return _buildSignedIn(client, user);
                    }
                    return _buildSignIn(client);
                  },
                ),
    );
  }

  Widget _buildOfflineSetup() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 28),
        const Icon(Icons.cloud_off_rounded, size: 56, color: Color(0xFF55D6E8)),
        const SizedBox(height: 18),
        const Text(
          'Modo offline',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Text(
          SupabaseService.startupIssue ??
              'A biblioteca local continua funcionando. Para usar contas, '
                  'catálogo e sincronização, abra a versão online do CifraX.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, height: 1.5),
        ),
        const SizedBox(height: 22),
        _featureRow(Icons.library_music_outlined, 'Cifras e favoritos neste aparelho'),
        _featureRow(Icons.cloud_sync_outlined, 'Sincronização quando a conexão online estiver ativa'),
      ],
    );
  }

  Widget _buildSignIn(SupabaseClient client) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF171827),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x33A78BFA)),
          ),
          child: const Column(
            children: [
              Icon(Icons.graphic_eq_rounded, size: 48, color: Color(0xFF55D6E8)),
              SizedBox(height: 12),
              Text(
                'Sua música em todos os lugares.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 8),
              Text(
                'Entre para guardar sua biblioteca na nuvem e acessar o catálogo online.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(
              value: false,
              label: Text('Entrar'),
              icon: Icon(Icons.login),
            ),
            ButtonSegment(
              value: true,
              label: Text('Criar conta'),
              icon: Icon(Icons.person_add_alt_1),
            ),
          ],
          selected: {_creatingAccount},
          onSelectionChanged: _loading
              ? null
              : (selection) => setState(() {
                    _creatingAccount = selection.first;
                    _awaitingEmailConfirmation = false;
                  }),
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!_isValidEmail(email)) {
                    return 'Informe um e-mail válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: _hidePassword,
                enableSuggestions: false,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_loading) _submit(client);
                },
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? 'Mostrar senha' : 'Ocultar senha',
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  final password = value ?? '';
                  if (!_creatingAccount && password.isEmpty) {
                    return 'Informe sua senha.';
                  }
                  if (_creatingAccount && password.length < 8) {
                    return 'Use pelo menos 8 caracteres.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        if (!_creatingAccount) ...[
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _loading ? null : () => _sendPasswordReset(client),
              child: const Text('Esqueci minha senha'),
            ),
          ),
        ],
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _loading ? null : () => _submit(client),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
          ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_creatingAccount ? 'Criar minha conta' : 'Entrar no CifraX'),
        ),
        if (_awaitingEmailConfirmation && !_creatingAccount) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _loading ? null : () => _resendConfirmation(client),
            icon: const Icon(Icons.mark_email_unread_outlined),
            label: const Text('Reenviar confirmação de e-mail'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'Sua senha é enviada diretamente ao Supabase Auth. O CifraX não a armazena.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildPasswordRecovery(SupabaseClient client) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
      children: [
        const Icon(
          Icons.lock_reset_rounded,
          size: 52,
          color: Color(0xFF55D6E8),
        ),
        const SizedBox(height: 16),
        const Text(
          'Crie uma nova senha',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text(
          'O link de recuperação foi aberto. Escolha uma nova senha para sua conta.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        const SizedBox(height: 24),
        Form(
          key: _recoveryFormKey,
          child: Column(
            children: [
              TextFormField(
                controller: _newPasswordController,
                obscureText: _hideNewPassword,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: 'Nova senha',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _hideNewPassword ? 'Mostrar senha' : 'Ocultar senha',
                    onPressed: () => setState(
                      () => _hideNewPassword = !_hideNewPassword,
                    ),
                    icon: Icon(
                      _hideNewPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').length < 8) {
                    return 'Use pelo menos 8 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Confirme a nova senha',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
                validator: (value) {
                  if (value != _newPasswordController.text) {
                    return 'As senhas não coincidem.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) {
                  if (!_loading) _saveRecoveredPassword(client);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _loading ? null : () => _saveRecoveredPassword(client),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
          ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar nova senha'),
        ),
      ],
    );
  }

  Widget _buildSignedIn(SupabaseClient client, User user) {
    final displayName = user.email?.split('@').first ?? 'Músico';
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF292044), Color(0xFF171827)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0x44A78BFA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 27,
                backgroundColor: Color(0x3355D6E8),
                child: Icon(
                  Icons.person_rounded,
                  color: Color(0xFF55D6E8),
                  size: 30,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Olá, ' + displayName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                user.email ?? 'Conta conectada',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF6DD9A7),
                    size: 17,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Conta conectada',
                    style: TextStyle(
                      color: Color(0xFF6DD9A7),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _featureRow(Icons.cloud_done_rounded, 'Favoritos e repertórios na nuvem'),
        _featureRow(Icons.phone_android_rounded, 'Cifras pessoais sincronizadas'),
        _featureRow(Icons.offline_pin_rounded, 'Biblioteca local preservada'),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _loading ? null : _sync,
          icon: const Icon(Icons.sync_rounded),
          label: Text(_loading ? 'Sincronizando...' : 'Sincronizar biblioteca'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _loading ? null : () => _signOut(client),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sair da conta'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'A sincronização mescla os dados encontrados na nuvem. A biblioteca local não é apagada ao sair da conta.',
          style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45),
        ),
      ],
    );
  }

  Widget _featureRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFA78BFA), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
