import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/auth_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {}

class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  const LoginSubmitted({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class RegisterSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  final String? phone;
  final String role;
  final String? specialty;
  final String? city;
  final String? categoryId;

  const RegisterSubmitted({
    required this.email,
    required this.password,
    required this.fullName,
    this.phone,
    required this.role,
    this.specialty,
    this.city,
    this.categoryId,
  });

  @override
  List<Object?> get props =>
      [email, password, fullName, phone, role, specialty, city, categoryId];
}

class LogoutRequested extends AuthEvent {}

/// The current user's profile was edited: refresh it everywhere.
class UserUpdated extends AuthEvent {
  final User user;
  const UserUpdated(this.user);
  @override
  List<Object?> get props => [user];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthFailureState extends AuthState {
  final String message;
  final dynamic details;
  const AuthFailureState(this.message, {this.details});
  @override
  List<Object?> get props => [message, details];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  /// Roles allowed to open a session in this application.
  /// The client/artisan app and the admin app are separate builds: an account
  /// whose role is not listed here is signed out immediately (tokens revoked).
  /// `null` accepts every role.
  final Set<String>? allowedRoles;

  /// Message shown when an account with a non-allowed role tries to sign in.
  final String roleDeniedMessage;

  AuthBloc({
    required AuthRepository authRepository,
    this.allowedRoles,
    this.roleDeniedMessage =
        "Ce compte n'est pas autorisé à utiliser cette application.",
  })  : _authRepository = authRepository,
        super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<UserUpdated>((event, emit) => emit(Authenticated(event.user)));
  }

  Future<void> _onCheckAuthStatus(
      CheckAuthStatus event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    // Any unexpected error while restoring the session must lead to the login
    // screen, never leave the app stuck on the splash screen.
    bool hasToken;
    try {
      hasToken = await _authRepository.hasValidToken();
    } catch (_) {
      hasToken = false;
    }
    if (!hasToken) {
      emit(Unauthenticated());
      return;
    }

    final result = await _authRepository.getCurrentUser();
    final user = result.when(success: (u) => u, failure: (_) => null);
    if (user == null) {
      emit(Unauthenticated());
      return;
    }
    if (!_isAllowed(user)) {
      await _authRepository.logout();
      emit(Unauthenticated());
      return;
    }
    emit(Authenticated(user));
  }

  bool _isAllowed(User user) =>
      allowedRoles == null || allowedRoles!.contains(user.role);

  /// Emits the session for an allowed user, or revokes it for a denied role.
  Future<void> _emitSession(User user, Emitter<AuthState> emit) async {
    if (_isAllowed(user)) {
      emit(Authenticated(user));
      return;
    }
    await _authRepository.logout();
    emit(AuthFailureState(roleDeniedMessage));
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.login(
      email: event.email,
      password: event.password,
    );

    await result.when(
      success: (user) => _emitSession(user, emit),
      failure: (failure) async =>
          emit(AuthFailureState(failure.message, details: failure.details)),
    );
  }

  Future<void> _onRegisterSubmitted(
      RegisterSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.register(
      email: event.email,
      password: event.password,
      fullName: event.fullName,
      phone: event.phone,
      role: event.role,
      specialty: event.specialty,
      city: event.city,
      categoryId: event.categoryId,
    );

    await result.when(
      success: (user) => _emitSession(user, emit),
      failure: (failure) async =>
          emit(AuthFailureState(failure.message, details: failure.details)),
    );
  }

  Future<void> _onLogoutRequested(
      LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await _authRepository.logout();
    emit(Unauthenticated());
  }
}
