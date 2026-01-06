import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/providers/auth_provider.dart';
import 'package:hawahawa/constants/colors.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController displayNameController;
  late TextEditingController usernameController;
  bool isSignupMode = false;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    displayNameController = TextEditingController();
    usernameController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    displayNameController.dispose();
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: Text(isSignupMode ? 'Create Account' : 'Login'),
        backgroundColor: kDarkPrimary,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 40),
          Text(
            isSignupMode ? 'SIGN UP' : 'LOGIN',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: kDarkAccent,
            ),
          ),
          const SizedBox(height: 40),
          if (authState.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                authState.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          if (authState.error != null) const SizedBox(height: 20),
          TextField(
            controller: emailController,
            style: const TextStyle(color: kDarkText),
            decoration: InputDecoration(
              hintText: 'Email',
              hintStyle: TextStyle(color: kDarkText.withValues(alpha: 0.5)),
              filled: true,
              fillColor: kDarkSecondary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
            enabled: !authState.isLoading,
          ),
          const SizedBox(height: 16),
          if (isSignupMode) ...[
            TextField(
              controller: displayNameController,
              style: const TextStyle(color: kDarkText),
              decoration: InputDecoration(
                hintText: 'Display Name',
                hintStyle: TextStyle(color: kDarkText.withValues(alpha: 0.5)),
                filled: true,
                fillColor: kDarkSecondary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              enabled: !authState.isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: usernameController,
              style: const TextStyle(color: kDarkText),
              decoration: InputDecoration(
                hintText: 'Username',
                hintStyle: TextStyle(color: kDarkText.withValues(alpha: 0.5)),
                filled: true,
                fillColor: kDarkSecondary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              enabled: !authState.isLoading,
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: passwordController,
            style: const TextStyle(color: kDarkText),
            obscureText: obscurePassword,
            decoration: InputDecoration(
              hintText: 'Password',
              hintStyle: TextStyle(color: kDarkText.withValues(alpha: 0.5)),
              filled: true,
              fillColor: kDarkSecondary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: kDarkAccent,
                ),
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
              ),
            ),
            enabled: !authState.isLoading,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kDarkAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: authState.isLoading ? null : _handleAuthAction,
            child: authState.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: kDarkText,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    isSignupMode ? 'Sign Up' : 'Login',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kDarkPrimary,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: authState.isLoading
                ? null
                : () {
                    setState(() {
                      isSignupMode = !isSignupMode;
                      emailController.clear();
                      passwordController.clear();
                      displayNameController.clear();
                      usernameController.clear();
                    });
                  },
            child: Text(
              isSignupMode
                  ? 'Already have an account? Login'
                  : 'Don\'t have an account? Sign Up',
              style: const TextStyle(color: kDarkAccent),
            ),
          ),
          if (!isSignupMode) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: authState.isLoading ? null : _showForgotPasswordDialog,
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: kDarkAccent),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kDarkSecondary,
        title: const Text('Reset Password', style: TextStyle(color: kDarkText)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your email address to receive a password reset link',
              style: TextStyle(color: kDarkText),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: resetEmailController,
              style: const TextStyle(color: kDarkText),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(color: kDarkText),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: kDarkAccent.withOpacity(0.5)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: kDarkAccent),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: kDarkText)),
          ),
          TextButton(
            onPressed: () async {
              final email = resetEmailController.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid email')),
                );
                return;
              }
              
              Navigator.pop(context);
              await ref.read(authProvider.notifier).resetPassword(email);
              
              if (mounted) {
                final authState = ref.read(authProvider);
                if (authState.error == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password reset email sent! Check your inbox.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(authState.error!),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('SEND', style: TextStyle(color: kDarkAccent)),
          ),
        ],
      ),
    );
  }

  void _handleAuthAction() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    // Email validation
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    // Password validation
    if (password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password is required')),
      );
      return;
    }

    if (isSignupMode && password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    if (isSignupMode) {
      final displayName = displayNameController.text.trim();
      final username = usernameController.text.trim();

      if (displayName.isEmpty || username.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All fields are required for signup')),
        );
        return;
      }

      // Username validation
      if (username.length < 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username must be at least 3 characters')),
        );
        return;
      }

      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username can only contain letters, numbers, and underscores')),
        );
        return;
      }

      await ref
          .read(authProvider.notifier)
          .signup(email, password, displayName, username);
      
      // Check if signup was successful
      if (mounted) {
        final authState = ref.read(authProvider);
        if (authState.isAuthenticated) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created and logged in successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } else {
      await ref.read(authProvider.notifier).login(email, password);
      
      // Check if login was successful
      if (mounted) {
        final authState = ref.read(authProvider);
        if (authState.isAuthenticated) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logged in successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }
  }
}
