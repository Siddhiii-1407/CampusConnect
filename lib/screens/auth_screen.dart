import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  static Stream<StudentSession?> get authStateChanges =>
      AuthService.authStateChanges;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _collegeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _registering = false;
  bool _busy = false;
  bool _hidePassword = true;
  String? _statusMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _collegeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      if (_registering) {
        await AuthService.register(
          name: _nameController.text,
          college: _collegeController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await AuthService.login(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      TextInput.finishAutofillContext();
    } on AuthServiceException catch (error) {
      if (error.code == 'email-confirmation-required' && mounted) {
        setState(() {
          _registering = false;
          _statusMessage = error.message;
        });
        _passwordController.clear();
      }
      _showMessage(_authError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      await AuthService.signInWithGoogle();
    } on AuthServiceException catch (error) {
      _showMessage(_authError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authError(AuthServiceException error) {
    switch (error.code) {
      case 'email-already-in-use':
      case 'user_already_exists':
      case 'email_exists':
        return 'An account already exists for this email.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a password with at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid_credentials':
        return 'The email or password is incorrect.';
      case 'email_not_confirmed':
        return 'Please confirm your email address first, then sign in.';
      case 'over_email_send_rate_limit':
        return 'Too many confirmation emails sent. Please wait a bit and try again.';
      case 'email-confirmation-required':
        return error.message;
      case 'network-request-failed':
        return 'Check your internet connection and try again.';
      default:
        return error.message;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      height: 72,
                      width: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5EDFF),
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 40,
                        color: Color(0xFF173B75),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'CampusConnect',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Lost Something? Find It Here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your account is managed securely by Supabase. Confirm your email before signing in.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    _registering ? 'Join your campus' : 'Welcome back',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _registering
                        ? 'Create an account to connect with your campus.'
                        : 'Sign in to browse and manage campus reports.',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 22),
                  if (_statusMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5EDFF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFB9CCF8)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mark_email_read_outlined,
                            color: Color(0xFF173B75),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: const TextStyle(
                                color: Color(0xFF173B75),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        children: [
                        if (_registering) ...[
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Student name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                _registering &&
                                    (value == null || value.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: _collegeController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'College name',
                              prefixIcon: Icon(Icons.account_balance_outlined),
                            ),
                            validator: (value) =>
                                _registering &&
                                    (value == null || value.trim().isEmpty)
                                ? 'Enter your college name'
                                : null,
                          ),
                          const SizedBox(height: 13),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'College email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty) return 'Enter your email';
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          autofillHints: [
                            _registering
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (value) {
                            final password = value ?? '';
                            if (password.isEmpty) return 'Enter your password';
                            if (_registering && password.length < 6) {
                              return 'Use at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_registering ? 'Create account' : 'Sign in'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
                    label: const Text('Continue with Google'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _registering = !_registering;
                            _statusMessage = null;
                          }),
                    child: Text(
                      _registering
                          ? 'Already have an account? Sign in'
                          : 'New to CampusConnect? Create account',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
