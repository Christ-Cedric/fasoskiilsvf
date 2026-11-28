import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/repositories/auth_repository.dart';
import '../bloc/password_reset_cubit.dart';

/// "Mot de passe oublié" : a 6-digit code is emailed to the account, then the
/// user chooses a new password. Shared by the client/artisan and admin apps.
class ForgotPasswordScreen extends StatelessWidget {
  final AuthRepository repository;
  final String? initialEmail;
  final Color accentColor;

  /// Called after a successful reset (typically navigates back to login).
  final VoidCallback onDone;

  const ForgotPasswordScreen({
    super.key,
    required this.repository,
    required this.onDone,
    this.initialEmail,
    this.accentColor = AppTheme.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PasswordResetCubit(
          repository: repository, initialEmail: initialEmail),
      child: _ForgotPasswordView(accentColor: accentColor, onDone: onDone),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  final Color accentColor;
  final VoidCallback onDone;
  const _ForgotPasswordView({required this.accentColor, required this.onDone});

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  late final _emailCtrl = TextEditingController(
      text: context.read<PasswordResetCubit>().state.email);
  final _codeCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit(PasswordResetState state) {
    if (state.loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final cubit = context.read<PasswordResetCubit>();
    switch (state.step) {
      case PasswordResetStep.email:
        cubit.requestCode(_emailCtrl.text);
      case PasswordResetStep.code:
        cubit.verifyCode(_codeCtrl.text.trim());
      case PasswordResetStep.newPassword:
        cubit.resetPassword(_passwordCtrl.text);
      case PasswordResetStep.done:
        widget.onDone();
    }
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: widget.accentColor),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: widget.accentColor, width: 1.6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetCubit, PasswordResetState>(
      listenWhen: (a, b) =>
          b.error != null && (a.error != b.error || a.loading != b.loading),
      listener: (context, state) {
        if (state.step == PasswordResetStep.code) _codeCtrl.clear();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(state.error!),
            backgroundColor: AppTheme.destructiveColor,
            behavior: SnackBarBehavior.floating,
          ));
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            title: const Text('Mot de passe oublié'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: AppTheme.textColor,
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _StepIndicator(
                            step: state.step, color: widget.accentColor),
                        const SizedBox(height: 28),
                        ..._stepContent(state),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            key: const Key('forgot_password_submit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.accentColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed:
                                state.loading ? null : () => _submit(state),
                            child: state.loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2.5, color: Colors.white),
                                  )
                                : Text(_buttonLabel(state.step),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16)),
                          ),
                        ),
                        if (state.step == PasswordResetStep.code) ...[
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: state.loading
                                    ? null
                                    : context
                                        .read<PasswordResetCubit>()
                                        .changeEmail,
                                child: const Text("Changer d'email"),
                              ),
                              TextButton(
                                onPressed: state.loading
                                    ? null
                                    : context
                                        .read<PasswordResetCubit>()
                                        .resendCode,
                                child: const Text('Renvoyer le code'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _buttonLabel(PasswordResetStep step) => switch (step) {
        PasswordResetStep.email => 'Recevoir un code',
        PasswordResetStep.code => 'Vérifier le code',
        PasswordResetStep.newPassword => 'Enregistrer le mot de passe',
        PasswordResetStep.done => 'Se connecter',
      };

  List<Widget> _stepContent(PasswordResetState state) {
    const titleStyle = TextStyle(
        fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textColor);
    const bodyStyle = TextStyle(color: AppTheme.textSecondary, height: 1.4);

    switch (state.step) {
      case PasswordResetStep.email:
        return [
          const Text('Réinitialiser votre mot de passe', style: titleStyle),
          const SizedBox(height: 8),
          const Text(
            'Saisissez l\'email associé à votre compte. Nous vous enverrons '
            'un code à 6 chiffres pour choisir un nouveau mot de passe.',
            style: bodyStyle,
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('forgot_password_email'),
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(state),
            decoration: _decoration('Email', Icons.mail_outline_rounded),
            validator: (v) {
              final value = v?.trim() ?? '';
              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
              return ok ? null : 'Saisissez une adresse email valide';
            },
          ),
        ];
      case PasswordResetStep.code:
        return [
          const Text('Vérifiez vos emails', style: titleStyle),
          const SizedBox(height: 8),
          Text(
            state.info ??
                'Saisissez le code à 6 chiffres reçu sur ${state.email}.',
            style: bodyStyle,
          ),
          const SizedBox(height: 8),
          const Text(
            'Le code est valable 10 minutes. Pensez à vérifier vos spams.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('forgot_password_code'),
            controller: _codeCtrl,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            textAlign: TextAlign.center,
            maxLength: 6,
            style: const TextStyle(
                fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w700),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) {
              if (v.length == 6) _submit(state);
            },
            decoration: _decoration('Code', Icons.pin_outlined)
                .copyWith(counterText: ''),
            validator: (v) => (v?.trim().length ?? 0) == 6
                ? null
                : 'Le code contient 6 chiffres',
          ),
        ];
      case PasswordResetStep.newPassword:
        return [
          const Text('Nouveau mot de passe', style: titleStyle),
          const SizedBox(height: 8),
          const Text(
            'Choisissez un nouveau mot de passe. Vous serez déconnecté de '
            'tous vos appareils.',
            style: bodyStyle,
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('forgot_password_new'),
            controller: _passwordCtrl,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.newPassword],
            decoration: _decoration(
              'Nouveau mot de passe',
              Icons.lock_outline_rounded,
              suffix: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) =>
                (v?.length ?? 0) >= 6 ? null : 'Au moins 6 caractères',
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('forgot_password_confirm'),
            controller: _confirmCtrl,
            obscureText: _obscure,
            onFieldSubmitted: (_) => _submit(state),
            decoration: _decoration(
                'Confirmer le mot de passe', Icons.lock_reset_rounded),
            validator: (v) => v == _passwordCtrl.text
                ? null
                : 'Les mots de passe ne correspondent pas',
          ),
        ];
      case PasswordResetStep.done:
        return [
          Icon(Icons.check_circle_rounded, size: 72, color: widget.accentColor),
          const SizedBox(height: 16),
          const Text('Mot de passe modifié',
              textAlign: TextAlign.center, style: titleStyle),
          const SizedBox(height: 8),
          const Text(
            'Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.',
            textAlign: TextAlign.center,
            style: bodyStyle,
          ),
        ];
    }
  }
}

class _StepIndicator extends StatelessWidget {
  final PasswordResetStep step;
  final Color color;
  const _StepIndicator({required this.step, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        final active = i <= step.index;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            decoration: BoxDecoration(
              color: active ? color : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}
