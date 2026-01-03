import '../../domain/entities/user.dart';
import '../../core/errors/failures.dart';

class MockAuthRepository {
  // Mock users database
  static final List<Map<String, String>> _mockUsers = [
    {
      'id': 'user001',
      'email': 'demo@smartcity.com',
      'password': 'demo123',
      'name': 'Demo User',
      'phone': '+1234567890',
      'role': 'citizen',
    },
    {
      'id': 'admin001',
      'email': 'admin@smartcity.com',
      'password': 'admin123',
      'name': 'Admin User',
      'phone': '+1234567891',
      'role': 'admin',
    },
  ];

  User? _currentUser;

  Stream<User?> get authStateChanges {
    return Stream.value(_currentUser);
  }

  Future<User> signIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

    final mockUser = _mockUsers.firstWhere(
      (user) => user['email'] == email && user['password'] == password,
      orElse: () => throw AuthFailure('Invalid email or password'),
    );

    _currentUser = User(
      id: mockUser['id']!,
      email: mockUser['email']!,
      name: mockUser['name']!,
      phone: mockUser['phone']!,
      role: mockUser['role']!,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );

    return _currentUser!;
  }

  Future<User> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    // Check if email exists
    if (_mockUsers.any((u) => u['email'] == email)) {
      throw AuthFailure('Email already in use');
    }

    _currentUser = User(
      id: 'user${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      phone: phone,
      role: 'citizen',
      createdAt: DateTime.now(),
    );

    return _currentUser!;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock password reset - just succeed
  }

  User? get currentUser => _currentUser;
}
