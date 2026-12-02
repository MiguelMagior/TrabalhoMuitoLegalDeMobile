import 'package:flutter/material.dart';

import '../bloc/auth_bloc.dart';
import '../config/app_theme.dart';

enum _AuthForm {
  login('LOGIN', 'ENTRAR'),
  register('CADASTRO', 'CADASTRAR'),
  reset('RECUPERAR SENHA', 'ENVIAR INSTRUÇÕES');

  const _AuthForm(this.title, this.action);

  final String title;
  final String action;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.bloc, required this.auth});

  final AuthBloc bloc;
  final AuthState auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  var _form = _AuthForm.login;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _show(_AuthForm form) {
    if (widget.bloc.state.busy) return;
    FocusScope.of(context).unfocus();
    _password.clear();
    _confirmation.clear();
    widget.bloc.clearFeedback();
    setState(() => _form = form);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await switch (_form) {
      _AuthForm.login => widget.bloc.signIn(_email.text, _password.text),
      _AuthForm.register => widget.bloc.register(
        _email.text,
        _password.text,
        _confirmation.text,
      ),
      _AuthForm.reset => widget.bloc.resetPassword(_email.text),
    };
  }

  Widget _passwordField(TextEditingController controller, String label) =>
      TextField(
        controller: controller,
        enabled: !widget.auth.busy,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: AppTheme.authField(label, Icons.lock_outline),
      );

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    final message = auth.error ?? auth.notice;
    final hasError = auth.error != null;

    return PopScope(
      canPop: _form == _AuthForm.login,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _form != _AuthForm.login) _show(_AuthForm.login);
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: AppTheme.authPadding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - AppTheme.authPadding.vertical)
                          .clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: AppTheme.cardPadding,
                    decoration: AppTheme.card,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: AppTheme.accentSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.fitness_center_rounded,
                            color: AppTheme.accent,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _form.title,
                          textAlign: TextAlign.center,
                          style: AppTheme.authTitle,
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _email,
                          enabled: !auth.busy,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: AppTheme.authField(
                            'E-MAIL',
                            Icons.email_outlined,
                          ),
                        ),
                        if (_form != _AuthForm.reset) ...[
                          const SizedBox(height: 14),
                          _passwordField(_password, 'SENHA'),
                        ],
                        if (_form == _AuthForm.register) ...[
                          const SizedBox(height: 14),
                          _passwordField(_confirmation, 'CONFIRME A SENHA'),
                        ],
                        const SizedBox(height: 18),
                        if (auth.busy)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: ClipRRect(
                              borderRadius: BorderRadius.all(
                                Radius.circular(4),
                              ),
                              child: LinearProgressIndicator(),
                            ),
                          ),
                        if (message != null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: hasError
                                  ? AppTheme.accentSoft
                                  : AppTheme.positiveSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: hasError
                                    ? AppTheme.accent.withValues(alpha: 0.3)
                                    : AppTheme.positive.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: hasError
                                      ? AppTheme.accent
                                      : AppTheme.positiveDark,
                                ),
                              ),
                            ),
                          ),
                        ElevatedButton(
                          onPressed: auth.busy ? null : _submit,
                          style: AppTheme.loginButton,
                          child: Text(_form.action),
                        ),
                        const SizedBox(height: 8),
                        if (_form == _AuthForm.login) ...[
                          TextButton(
                            onPressed: auth.busy
                                ? null
                                : () => _show(_AuthForm.register),
                            child: const Text('Criar conta'),
                          ),
                          TextButton(
                            onPressed: auth.busy
                                ? null
                                : () => _show(_AuthForm.reset),
                            child: const Text('Esqueci minha senha'),
                          ),
                        ] else
                          TextButton(
                            onPressed: auth.busy
                                ? null
                                : () => _show(_AuthForm.login),
                            child: const Text('Voltar ao login'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}