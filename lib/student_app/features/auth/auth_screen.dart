import 'package:atmiya_sabha/shared/services/auth_service.dart';
import 'package:atmiya_sabha/student_app/features/verify_email_screen.dart';
import 'package:flutter/material.dart';
import '../home/home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final PageController _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Image.asset('assets/images/logo.png', height: 90),
              const SizedBox(height: 15),
              const Text('Atmiya University', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              SizedBox(
                height: 450,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    AuthForm(
                      isLogin: true,
                      onSwitch: () => _pageController.animateToPage(1, duration: const Duration(milliseconds: 400), curve: Curves.ease),
                      onForgotPassword: () => _pageController.animateToPage(2, duration: const Duration(milliseconds: 400), curve: Curves.ease),
                    ),
                    AuthForm(
                      isLogin: false,
                      onSwitch: () => _pageController.animateToPage(0, duration: const Duration(milliseconds: 400), curve: Curves.ease),
                    ),
                    ForgotPasswordForm(
                      onBackToLogin: () => _pageController.animateToPage(0, duration: const Duration(milliseconds: 400), curve: Curves.ease),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable Auth Form
class AuthForm extends StatefulWidget {
  final bool isLogin;
  final VoidCallback onSwitch;
  final VoidCallback? onForgotPassword;

  const AuthForm({super.key, required this.isLogin, required this.onSwitch, this.onForgotPassword});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    String? result;
    if (widget.isLogin) {
      result = await _authService.signIn(email: _emailController.text, password: _passwordController.text);
    } else {
      result = await _authService.signUp(email: _emailController.text, password: _passwordController.text, fullName: _nameController.text);
    }

    setState(() => _isLoading = false);

    if (result == "Success") {
      if (widget.isLogin) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        // Clear fields only on successful sign up
        _nameController.clear();
        _emailController.clear();
        _passwordController.clear();
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VerifyEmailScreen()));
      }
    } else {
      String errorMessage = "An error occurred. Please try again.";
      if (result == 'email-already-in-use') {
        errorMessage = "This email is already registered. Please login.";
      } else if (result == 'wrong-password' || result == 'user-not-found') {
        errorMessage = "Invalid email or password.";
      } else if (result == 'email-not-verified') {
        errorMessage = "Your email is not verified. A new verification link has been sent.";
      }
      _showErrorDialog(errorMessage);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Authentication Failed'),
        content: Text(message),
        actions: [TextButton(child: const Text('Okay'), onPressed: () => Navigator.of(ctx).pop())],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Text(widget.isLogin ? 'Welcome Back!' : 'Create an Account', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(widget.isLogin ? 'Log in to continue' : 'Sign up to get started', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          const SizedBox(height: 30),
          if (!widget.isLogin) ...[
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name'), validator: (v) => v!.isEmpty ? 'Please enter your name' : null),
            const SizedBox(height: 16),
          ],
          TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email Address'), validator: (v) => v!.isEmpty || !v.contains('@') ? 'Enter a valid email' : null),
          const SizedBox(height: 16),
          TextFormField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password'), validator: (v) => v!.length < 6 ? 'Password must be at least 6 characters' : null),
          if (widget.isLogin)
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: widget.onForgotPassword, child: const Text('Forgot Password?'))),
          const SizedBox(height: 20),
          _isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(widget.isLogin ? 'Login' : 'Sign Up', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: widget.onSwitch,
            child: Text.rich(
              TextSpan(
                text: widget.isLogin ? "Don't have an account? " : "Already have an account? ",
                style: TextStyle(color: Colors.grey[600]),
                children: [TextSpan(text: widget.isLogin ? 'Sign Up' : 'Login', style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold))],
              ),
            ),
          )
        ],
      ),
    );
  }
}

// Forgot Password Form
class ForgotPasswordForm extends StatefulWidget {
  final VoidCallback onBackToLogin;
  const ForgotPasswordForm({super.key, required this.onBackToLogin});

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _emailController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _sendResetLink() async {
    if (_emailController.text.isEmpty || !_emailController.text.contains('@')) {
      _showResultDialog("Invalid Email", "Please enter a valid email address.");
      return;
    }
    setState(() => _isLoading = true);
    final result = await _authService.sendPasswordResetEmail(email: _emailController.text);
    setState(() => _isLoading = false);

    if (result == "Success") {
      _showResultDialog("Check Your Email", "A password reset link has been sent to ${_emailController.text}.");
      // Clear the text field on success
      _emailController.clear();
    } else {
      _showResultDialog("Error", "Could not send reset link. Please check the email address and try again.");
    }
  }

  void _showResultDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(child: const Text('Okay'), onPressed: () => Navigator.of(ctx).pop())],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Reset Password', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('We will send a recovery link to your email', style: TextStyle(fontSize: 16, color: Colors.grey[600]), textAlign: TextAlign.center),
        const SizedBox(height: 30),
        TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Enter your Email')),
        const SizedBox(height: 20),
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(
          onPressed: _sendResetLink,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Send Recovery Link', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        TextButton(onPressed: widget.onBackToLogin, child: const Text('Back to Login')),
      ],
    );
  }
}

