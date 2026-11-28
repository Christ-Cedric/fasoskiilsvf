import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:fasoskills_core/core/errors/failure.dart';
import 'package:fasoskills_core/core/errors/result.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/password_reset_cubit.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  const email = 'client1@fasoskills.bf';

  setUp(() => repo = MockAuthRepository());

  group('PasswordResetCubit (mot de passe oublié par code OTP)', () {
    blocTest<PasswordResetCubit, PasswordResetState>(
      "demande un code et passe à l'étape de saisie du code",
      setUp: () => when(() => repo.requestPasswordReset(email: email))
          .thenAnswer((_) async => const Success(null)),
      build: () => PasswordResetCubit(repository: repo),
      act: (c) => c.requestCode('  $email '),
      expect: () => [
        const PasswordResetState(email: email, loading: true),
        isA<PasswordResetState>()
            .having((s) => s.step, 'step', PasswordResetStep.code)
            .having((s) => s.loading, 'loading', false),
      ],
    );

    blocTest<PasswordResetCubit, PasswordResetState>(
      "reste sur l'étape code avec une erreur si le code est faux",
      setUp: () => when(
              () => repo.verifyResetCode(email: email, code: '000000'))
          .thenAnswer((_) async =>
              const FailureResult(ServerFailure('Code invalide ou expiré'))),
      build: () => PasswordResetCubit(repository: repo),
      seed: () =>
          const PasswordResetState(step: PasswordResetStep.code, email: email),
      act: (c) => c.verifyCode('000000'),
      expect: () => [
        const PasswordResetState(
            step: PasswordResetStep.code,
            email: email,
            code: '000000',
            loading: true),
        const PasswordResetState(
            step: PasswordResetStep.code,
            email: email,
            code: '000000',
            error: 'Code invalide ou expiré'),
      ],
    );

    blocTest<PasswordResetCubit, PasswordResetState>(
      'vérifie le code puis enregistre le nouveau mot de passe',
      setUp: () {
        when(() => repo.verifyResetCode(email: email, code: '123456'))
            .thenAnswer((_) async => const Success(null));
        when(() => repo.resetPassword(
                email: email, code: '123456', newPassword: 'Nouveau123!'))
            .thenAnswer((_) async => const Success(null));
      },
      build: () => PasswordResetCubit(repository: repo),
      seed: () =>
          const PasswordResetState(step: PasswordResetStep.code, email: email),
      act: (c) async {
        await c.verifyCode('123456');
        await c.resetPassword('Nouveau123!');
      },
      skip: 3,
      expect: () => [
        const PasswordResetState(
            step: PasswordResetStep.done, email: email, code: '123456'),
      ],
    );
  });
}
