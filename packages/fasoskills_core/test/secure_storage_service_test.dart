import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:fasoskills_core/core/storage/secure_storage_service.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';

class MockStorage extends Mock implements FlutterSecureStorage {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockStorage storage;
  late SecureStorageService service;

  setUp(() {
    storage = MockStorage();
    service = SecureStorageService(storage: storage);
    when(() => storage.deleteAll()).thenAnswer((_) async {});
  });

  test(
      'saveTokens écrit les deux jetons l\'un après l\'autre (pas en parallèle)',
      () async {
    final firstWrite = Completer<void>();
    when(() => storage.write(key: 'access_token', value: 'a'))
        .thenAnswer((_) => firstWrite.future);
    when(() => storage.write(key: 'refresh_token', value: 'r'))
        .thenAnswer((_) async {});

    final saving = service.saveTokens(accessToken: 'a', refreshToken: 'r');
    await Future<void>.delayed(Duration.zero);
    verifyNever(() => storage.write(key: 'refresh_token', value: 'r'));

    firstWrite.complete();
    await saving;
    verify(() => storage.write(key: 'refresh_token', value: 'r')).called(1);
  });

  test(
      'une valeur illisible (ex. OperationError web) vide le stockage et renvoie null',
      () async {
    when(() => storage.read(key: 'access_token'))
        .thenThrow('OperationError'); // not a Dart Exception, like on the web

    expect(await service.getAccessToken(), isNull);
    verify(() => storage.deleteAll()).called(1);
  });

  test("AuthBloc passe à Unauthenticated si la lecture de session échoue",
      () async {
    final repo = MockAuthRepository();
    when(() => repo.hasValidToken()).thenThrow(StateError('storage'));
    final bloc = AuthBloc(authRepository: repo)..add(CheckAuthStatus());
    await expectLater(bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<Unauthenticated>()]));
    await bloc.close();
  });
}
