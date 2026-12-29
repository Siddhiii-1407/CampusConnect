import 'dart:async';

class StudentSession {
  final String uid;
  final String name;
  final String email;
  final String college;

  const StudentSession({
    required this.uid,
    required this.name,
    required this.email,
    required this.college,
  });
}

class AuthServiceException implements Exception {
  final String code;

  const AuthServiceException(this.code);
}

class _Account {
  final String password;
  StudentSession session;

  _Account({required this.password, required this.session});
}

class AuthService {
  static final Map<String, _Account> _accounts = {};
  static final StreamController<StudentSession?> _authChanges =
      StreamController<StudentSession?>.broadcast();
  static StudentSession? _currentUser;

  static Stream<StudentSession?> get authStateChanges async* {
    yield _currentUser;
    yield* _authChanges.stream;
  }

  static StudentSession? get currentUser => _currentUser;

  static Future<void> register({
    required String name,
    required String college,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthServiceException('email-already-in-use');
    }

    final session = StudentSession(
      uid: 'local-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      college: college.trim(),
    );
    _accounts[normalizedEmail] =
        _Account(password: password, session: session);
    _setCurrentUser(session);
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw const AuthServiceException('invalid-credential');
    }
    _setCurrentUser(account.session);
  }

  static Future<void> updateProfile({
    required String name,
    required String college,
  }) async {
    final user = _currentUser;
    if (user == null) throw StateError('No student is signed in.');

    final updated = StudentSession(
      uid: user.uid,
      name: name.trim(),
      email: user.email,
      college: college.trim(),
    );
    _accounts[user.email]!.session = updated;
    _setCurrentUser(updated);
  }

  static Future<void> signOut() async => _setCurrentUser(null);

  static void _setCurrentUser(StudentSession? user) {
    _currentUser = user;
    _authChanges.add(user);
  }
}
