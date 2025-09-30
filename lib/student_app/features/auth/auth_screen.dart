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

class AuthForm extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onSwitch;
  final VoidCallback? onForgotPassword;

  const AuthForm({super.key, required this.isLogin, required this.onSwitch, this.onForgotPassword});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(isLogin ? 'Welcome Back!' : 'Create an Account', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(isLogin ? 'Log in to continue' : 'Sign up to get started', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        const SizedBox(height: 30),
        if (!isLogin) ...[
          const TextField(decoration: InputDecoration(labelText: 'Full Name')),
          const SizedBox(height: 16),
        ],
        const TextField(decoration: InputDecoration(labelText: 'Email Address')),
        const SizedBox(height: 16),
        const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password')),
        if (isLogin)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onForgotPassword, child: const Text('Forgot Password?')),
          ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen())),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(isLogin ? 'Login' : 'Sign Up', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: onSwitch,
          child: Text.rich(
            TextSpan(
              text: isLogin ? "Don't have an account? " : "Already have an account? ",
              style: TextStyle(color: Colors.grey[600]),
              children: [TextSpan(text: isLogin ? 'Sign Up' : 'Login', style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold))],
            ),
          ),
        )
      ],
    );
  }
}

class ForgotPasswordForm extends StatelessWidget {
  final VoidCallback onBackToLogin;
  const ForgotPasswordForm({super.key, required this.onBackToLogin});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Reset Password', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('We will send a recovery link to your email', style: TextStyle(fontSize: 16, color: Colors.grey[600]), textAlign: TextAlign.center,),
        const SizedBox(height: 30),
        const TextField(decoration: InputDecoration(labelText: 'Enter your Email')),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () { /* TODO */ },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Send Recovery Link', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        TextButton(onPressed: onBackToLogin, child: const Text('Back to Login')),
      ],
    );
  }
}

