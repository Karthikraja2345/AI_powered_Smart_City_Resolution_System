import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../domain/entities/user.dart';

// Mock Auth Repository Provider
final authRepositoryProvider = Provider<MockAuthRepository>((ref) {
  return MockAuthRepository();
});

// Auth State Provider
final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

// Current User Provider
final currentUserProvider = Provider<User?>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  return authRepository.currentUser;
});

// Sign In Provider
final signInProvider =
    StateNotifierProvider<SignInNotifier, AsyncValue<User?>>((ref) {
  return SignInNotifier(ref.read(authRepositoryProvider));
});

class SignInNotifier extends StateNotifier<AsyncValue<User?>> {
  final MockAuthRepository _authRepository;

  SignInNotifier(this._authRepository) : super(const AsyncValue.data(null));

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authRepository.signIn(email, password);
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

// Sign Up Provider
final signUpProvider =
    StateNotifierProvider<SignUpNotifier, AsyncValue<User?>>((ref) {
  return SignUpNotifier(ref.read(authRepositoryProvider));
});

class SignUpNotifier extends StateNotifier<AsyncValue<User?>> {
  final MockAuthRepository _authRepository;

  SignUpNotifier(this._authRepository) : super(const AsyncValue.data(null));

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authRepository.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      state = AsyncValue.data(user);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
