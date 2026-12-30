import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.onSyncRequested,
  });

  final Future<void> Function() onSyncRequested;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _creatingAccount = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(SupabaseClient client) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      if (_creatingAccount) {
        final response = await client.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        final message = response.session == null
            ? 'Conta criada. Confira seu e-mail para confirmar o cadastro.'
            : 'Conta criada e conectada com sucesso.';
        _showMessage(message);
      } else {
        await client.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (mounted) _showMessage('Acesso realizado com sucesso.');
      }
    } on AuthException catch (error) {
      if (mounted) _showMessage(_friendlyAuthError(error.message));
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível concluir. Verifique a conexão e tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'E-mail ou senha incorretos.';
    }
    if (lower.contains('already registered') || lower.contains('already exists')) {
      return 'Este e-mail já possui uma conta. Entre nela.';
    }
    if (lower.contains('password')) {
      return 'A senha não atende aos requisitos do serviço.';
    }
    if (lower.contains('email')) {
      return 'Confira o endereço de e-mail informado.';
    }
    return message;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _signOut(SupabaseClient client) async {
    try {
      await client.auth.signOut();
      if (mounted) _showMessage('Sessão encerrada neste aparelho.');
    } on AuthException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _sync() async {
    setState(() => _loading = true);
    try {
      await widget.onSyncRequested();
      if (mounted) _showMessage('Biblioteca sincronizada com a nuvem.');
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = SupabaseService.client;

    return Scaffold(
      appBar: AppBar(title: const Text('Minha conta')),
      body: client == null
          ? _buildOfflineSetup()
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
        const Text(
          'A biblioteca local continua funcionando. Para usar contas, catálogo e sincronização, abra a versão do CifraX compilada com a conexão online habilitada.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        const SizedBox(height: 22),
        _featureRow(Icons.library_music_outlined, 'Cifras e favoritos neste aparelho'),
        _featureRow(Icons.cloud_sync_outlined, 'Sincronização disponível na versão online'),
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
            ButtonSegment(value: false, label: Text('Entrar'), icon: Icon(Icons.login)),
            ButtonSegment(value: true, label: Text('Criar conta'), icon: Icon(Icons.person_add_alt_1)),
          ],
          selected: {_creatingAccount},
          onSelectionChanged: _loading
              ? null
              : (selection) => setState(() {
                    _creatingAccount = selection.first;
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
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                    return 'Informe um e-mail válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _loading ? null : _submit(client),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? 'Mostrar senha' : 'Ocultar senha',
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(_hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').length < 8) {
                    return 'Use pelo menos 8 caracteres.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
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
        const SizedBox(height: 16),
        const Text(
          'Sua senha é enviada diretamente ao Supabase Auth. O CifraX não a armazena na biblioteca local.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4),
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
                child: Icon(Icons.person_rounded, color: Color(0xFF55D6E8), size: 30),
              ),
              const SizedBox(height: 15),
              Text(
                'Olá, $displayName',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(user.email ?? 'Conta conectada', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.verified_rounded, color: Color(0xFF6DD9A7), size: 17),
                  SizedBox(width: 7),
                  Text('Conta conectada', style: TextStyle(color: Color(0xFF6DD9A7), fontWeight: FontWeight.w700)),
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
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _loading ? null : () => _signOut(client),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sair da conta'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        ),
        const SizedBox(height: 16),
        const Text(
          'A sincronização adiciona ao perfil os dados deste aparelho e mescla os registros encontrados na nuvem. A biblioteca local não é apagada ao sair da conta.',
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
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}
