import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:fasoskills_core/core/errors/result.dart';
import 'package:fasoskills_core/features/auth/domain/models/user.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

User _user(String role) => User(
      id: 'u-$role',
      email: '$role@fasoskills.bf',
      fullName: 'Test $role',
      role: role,
    );

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.logout()).thenAnswer((_) async => const Success(null));
  });

  group('AuthBloc allowedRoles (séparation app client/artisan et admin)', () {
    blocTest<AuthBloc, AuthState>(
      "refuse un compte admin dans l'app client/artisan et révoque la session",
      setUp: () => when(() => repo.login(
              email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => Success(_user('admin'))),
      build: () => AuthBloc(
        authRepository: repo,
        allowedRoles: const {'client', 'artisan'},
        roleDeniedMessage: 'refusé',
      ),
      act: (bloc) =>
          bloc.add(const LoginSubmitted(email: 'a@b.c', password: 'x')),
      expect: () => [AuthLoading(), const AuthFailureState('refusé')],
      verify: (_) => verify(() => repo.logout()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      "refuse un compte client dans l'app admin",
      setUp: () => when(() => repo.login(
              email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => Success(_user('client'))),
      build: () =>
          AuthBloc(authRepository: repo, allowedRoles: const {'admin'}),
      act: (bloc) =>
          bloc.add(const LoginSubmitted(email: 'a@b.c', password: 'x')),
      expect: () => [AuthLoading(), isA<AuthFailureState>()],
      verify: (_) => verify(() => repo.logout()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      "accepte un compte admin dans l'app admin",
      setUp: () => when(() => repo.login(
              email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => Success(_user('admin'))),
      build: () =>
          AuthBloc(authRepository: repo, allowedRoles: const {'admin'}),
      act: (bloc) =>
          bloc.add(const LoginSubmitted(email: 'a@b.c', password: 'x')),
      expect: () => [AuthLoading(), Authenticated(_user('admin'))],
      verify: (_) => verifyNever(() => repo.logout()),
    );

    blocTest<AuthBloc, AuthState>(
      'une session admin restaurée au démarrage est fermée côté client/artisan',
      setUp: () {
        when(() => repo.hasValidToken()).thenAnswer((_) async => true);
        when(() => repo.getCurrentUser())
            .thenAnswer((_) async => Success(_user('admin')));
      },
      build: () => AuthBloc(
          authRepository: repo, allowedRoles: const {'client', 'artisan'}),
      act: (bloc) => bloc.add(CheckAuthStatus()),
      expect: () => [AuthLoading(), Unauthenticated()],
      verify: (_) => verify(() => repo.logout()).called(1),
    );
  });
}
