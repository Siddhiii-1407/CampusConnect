import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final String message;

  const AuthServiceException(this.code, this.message);
}

class AuthService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Stream<StudentSession?> get authStateChanges => _client
      .auth
      .onAuthStateChange
      .map((state) => _sessionFor(state.session?.user));

  static StudentSession? get currentUser =>
      _sessionFor(_client.auth.currentUser);

  static Future<void> register({
    required String name,
    required String college,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'name': name.trim(), 'college': college.trim()},
      );
      if (response.session == null) {
        throw const AuthServiceException(
          'email-confirmation-required',
          'Account created. Check your email to confirm it, then sign in.',
        );
      }
    } on AuthException catch (error) {
      throw AuthServiceException(error.code ?? '', error.message);
    }
  }

  static Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.session == null) {
        throw const AuthServiceException(
          'session-missing',
          'Could not create a login session. Please try again.',
        );
      }
    } on AuthException catch (error) {
      throw AuthServiceException(error.code ?? '', error.message);
    }
  }

  static const _mobileRedirectUrl = 'io.supabase.campusconnect://login-callback';

  static Future<void> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : _mobileRedirectUrl,
      );
    } on AuthException catch (error) {
      throw AuthServiceException(error.code ?? '', error.message);
    }
  }

  static Future<StudentSession?> loadProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final fallback = _sessionFor(user)!;
    try {
      final row = await _client
          .from('profiles')
          .select('name, email, college')
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) return fallback;
      final name = (row['name'] as String?)?.trim();
      final college = (row['college'] as String?)?.trim();
      final email = (row['email'] as String?)?.trim();
      return StudentSession(
        uid: user.id,
        name: (name == null || name.isEmpty) ? fallback.name : name,
        email: (email == null || email.isEmpty) ? fallback.email : email,
        college: college ?? fallback.college,
      );
    } catch (_) {
      return fallback;
    }
  }

  static Future<StudentSession> updateProfile({
    required String name,
    required String college,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No student is signed in.');

    final updatedName = name.trim();
    final updatedCollege = college.trim();
    await _client
        .from('profiles')
        .upsert(
          {
            'id': user.id,
            'email': user.email ?? '',
            'name': updatedName,
            'college': updatedCollege,
          },
          onConflict: 'id',
        )
        .select('id')
        .single();
    await _client.auth.updateUser(
      UserAttributes(data: {'name': updatedName, 'college': updatedCollege}),
    );
    return StudentSession(
      uid: user.id,
      name: updatedName,
      email: user.email ?? '',
      college: updatedCollege,
    );
  }

  static Future<void> signOut() => _client.auth.signOut();

  static StudentSession? _sessionFor(User? user) {
    if (user == null) return null;
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    return StudentSession(
      uid: user.id,
      name: metadata['name'] as String? ?? 'Student',
      email: user.email ?? '',
      college: metadata['college'] as String? ?? '',
    );
  }
}
