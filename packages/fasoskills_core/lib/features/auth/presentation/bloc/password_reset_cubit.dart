import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/auth_repository.dart';

enum PasswordResetStep { email, code, newPassword, done }

class PasswordResetState extends Equatable {
  final PasswordResetStep step;
  final String email;
  final String code;
  final bool loading;
  final String? error;

  /// Information message (e.g. "code envoyé").
  final String? info;

  const PasswordResetState({
    this.step = PasswordResetStep.email,
    this.email = '',
    this.code = '',
    this.loading = false,
    this.error,
    this.info,
  });

  PasswordResetState copyWith({
    PasswordResetStep? step,
    String? email,
    String? code,
    bool? loading,
    String? error,
    String? info,
  }) =>
      PasswordResetState(
        step: step ?? this.step,
        email: email ?? this.email,
        code: code ?? this.code,
        loading: loading ?? this.loading,
        error: error,
        info: info,
      );

  @override
  List<Object?> get props => [step, email, code, loading, error, info];
}

/// Forgotten password by one-time code sent to the account's email:
/// email -> code (6 digits) -> new password -> done.
class PasswordResetCubit extends Cubit<PasswordResetState> {
  final AuthRepository _repository;

  PasswordResetCubit({required AuthRepository repository, String? initialEmail})
      : _repository = repository,
        super(PasswordResetState(email: initialEmail ?? ''));

  Future<void> requestCode(String email) async {
    final trimmed = email.trim();
    emit(state.copyWith(email: trimmed, loading: true));
    final result = await _repository.requestPasswordReset(email: trimmed);
    result.when(
      success: (_) => emit(state.copyWith(
        step: PasswordResetStep.code,
        loading: false,
        info: 'Si un compte est associé à $trimmed, '
            'un code à 6 chiffres vient d\'y être envoyé.',
      )),
      failure: (f) => emit(state.copyWith(loading: false, error: f.message)),
    );
  }

  /// Sends a new code to the same email (the API ignores requests made
  /// less than a minute after the previous one).
  Future<void> resendCode() => requestCode(state.email);

  Future<void> verifyCode(String code) async {
    emit(state.copyWith(code: code, loading: true));
    final result =
        await _repository.verifyResetCode(email: state.email, code: code);
    result.when(
      success: (_) => emit(
          state.copyWith(step: PasswordResetStep.newPassword, loading: false)),
      failure: (f) => emit(state.copyWith(loading: false, error: f.message)),
    );
  }

  Future<void> resetPassword(String newPassword) async {
    emit(state.copyWith(loading: true));
    final result = await _repository.resetPassword(
        email: state.email, code: state.code, newPassword: newPassword);
    result.when(
      success: (_) =>
          emit(state.copyWith(step: PasswordResetStep.done, loading: false)),
      // The code may have expired meanwhile: go back to the code step.
      failure: (f) => emit(state.copyWith(
        loading: false,
        error: f.message,
        step: PasswordResetStep.code,
      )),
    );
  }

  void changeEmail() =>
      emit(state.copyWith(step: PasswordResetStep.email, code: ''));
}
