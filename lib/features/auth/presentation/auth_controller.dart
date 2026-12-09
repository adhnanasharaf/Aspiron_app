import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';
import '../data/token_storage.dart';
import '../domain/user_session.dart';

// Providers for dependencies
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final sessionRevocationNotifierProvider = StateProvider<String?>((ref) => null);

final dioClientProvider = Provider<DioClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return DioClient(
    tokenStorage: tokenStorage,
    onSessionRevoked: (reason) {
      ref.read(sessionRevocationNotifierProvider.notifier).state = reason;
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthRepository(dioClient: dioClient, tokenStorage: tokenStorage);
});

/// Authentication State
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserSession? session;
  final String? errorMessage;
  final String? revocationNotice;

  const AuthState({
    required this.status,
    this.session,
    this.errorMessage,
    this.revocationNotice,
  });

  const AuthState.initial()
      : status = AuthStatus.initial,
        session = null,
        errorMessage = null,
        revocationNotice = null;

  AuthState copyWith({
    AuthStatus? status,
    UserSession? session,
    String? errorMessage,
    String? revocationNotice,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: session ?? this.session,
      errorMessage: errorMessage ?? this.errorMessage,
      revocationNotice: revocationNotice ?? this.revocationNotice,
    );
  }
}

/// Auth State Notifier
class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController({required AuthRepository repository})
      : _repository = repository,
        super(const AuthState.initial());

  /// Check saved token on splash
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final session = await _repository.restoreSession();
      if (session != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          session: session,
        );
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Perform Phone + Password Login
  Future<bool> login(String phone, String password) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    
    final result = await _repository.login(phone: phone, password: password);

    if (result.success && result.data != null) {
      state = state.copyWith(
        status: AuthStatus.authenticated,
        session: result.data,
      );
      return true;
    } else {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: result.message ?? 'Login failed. Please check credentials.',
      );
      return false;
    }
  }

  /// Called when concurrent login or 401 ejects user
  void handleSessionRevocation(String reason) {
    state = AuthState(
      status: AuthStatus.unauthenticated,
      revocationNotice: reason,
    );
  }

  /// Logout
  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final controller = AuthController(repository: repository);
  
  // Listen for session revocations without circular inference
  ref.listen<String?>(sessionRevocationNotifierProvider, (_, reason) {
    if (reason != null) {
      controller.handleSessionRevocation(reason);
    }
  });

  return controller;
});
