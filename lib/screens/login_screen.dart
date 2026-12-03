import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'register_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {

    const LoginScreen({super.key});

    @override
    State<LoginScreen> createState() => _LoginScreenState();

}

class _LoginScreenState extends State<LoginScreen> {

    String email = '';
    String password = '';
    bool isLoading = false;

    Future<void> _login() async {
        setState(() => isLoading = true);

        try {
            await FirebaseAuth.instance.signInWithEmailAndPassword(
                email: email.trim(),
                password: password,
            );

            if (!mounted) return;
            Navigator.pop(context);
        } on FirebaseAuthException catch (error) {
            if (!mounted) return;

            final message = switch (error.code) {
                'user-not-found' => 'No account was found for that email. Register to create one.',
                'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
                'invalid-email' => 'Enter a valid email address.',
                'user-disabled' => 'This account has been disabled. Contact support.',
                'too-many-requests' => 'Too many attempts. Please wait and try again.',
                _ => 'Unable to log in right now. Please try again.',
            };

            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(message),
                    action: error.code == 'user-not-found'
                        ? SnackBarAction(
                            label: 'REGISTER',
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const RegisterScreen(),
                                    ),
                                );
                            },
                        )
                        : null,
                ),
            );
        } catch (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Unable to log in right now. Please try again.')),
            );
        } finally {
            if (mounted) setState(() => isLoading = false);
        }
    }

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;

        return Scaffold(
            backgroundColor: colours.background,
            body: SafeArea (
                child: Stack(
                    children: [
                        Column(
                            children: [
                                // Header
                                Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 35,
                                        horizontal: 20,
                                    ),
                                    decoration: BoxDecoration(
                                        color: colours.foreground,
                                        borderRadius: BorderRadius.vertical(
                                            bottom: Radius.circular(30),
                                        ),
                                    ),
                                    child: Row(
                                        children: [
                                            // Navigation - Back Arrow
                                            IconButton(
                                                onPressed: () {
                                                    Navigator.pop(context);
                                                },
                                                icon: Icon(
                                                    Icons.arrow_back,
                                                    color: colours.primaryText,
                                                ),
                                            ),
                                            // Header Text
                                            Expanded(
                                                child: Text(
                                                    'Login',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: colours.primaryText,
                                                        fontSize: 34,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                            ),
                                            // Padding for Back Arrow
                                            const SizedBox(width: 48),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 50),
                                // Email Text Field
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Label
                                            Text(
                                                'EMAIL',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Text Field
                                            Container(
                                                decoration: BoxDecoration(
                                                    color: colours.surface,
                                                    borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: TextField(
                                                    style: TextStyle(color: colours.secondaryText),
                                                    onChanged: (value) {
                                                        setState(() {
                                                            email = value;
                                                        });
                                                    },
                                                    decoration: InputDecoration(
                                                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                                        border: InputBorder.none,
                                                        hintText: 'Enter your email',
                                                        hintStyle: TextStyle(
                                                            color: colours.secondaryText.withValues(alpha: 0.7),
                                                            fontSize: 16,
                                                        ),
                                                    ),
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 20),
                                // Password Text Field
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Label
                                            Text(
                                                'PASSWORD',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Text Field
                                            Container(
                                                decoration: BoxDecoration(
                                                    color: colours.surface,
                                                    borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: TextField(
                                                    style: TextStyle(color: colours.secondaryText),
                                                    onChanged: (value) {
                                                        setState(() {
                                                            password = value;
                                                        });
                                                    },
                                                    obscureText: true,
                                                    decoration: InputDecoration(
                                                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                                        border: InputBorder.none,
                                                        hintText: 'Enter your password',
                                                        hintStyle: TextStyle(
                                                            color: colours.secondaryText.withValues(alpha: 0.7),
                                                            fontSize: 16,
                                                        ),
                                                    ),
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 50),
                                // Login Button
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                            onPressed: email.trim().isNotEmpty && password.isNotEmpty && !isLoading
                                                ? _login
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: colours.surface,
                                                foregroundColor: colours.secondaryText,
                                                disabledBackgroundColor: colours.surface.withValues(alpha: 0.5),
                                                disabledForegroundColor: colours.secondaryText.withValues(alpha: 0.5),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(15),
                                                ),
                                            ),
                                            child: isLoading
                                                ? const SizedBox(
                                                    width: 22,
                                                    height: 22,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                )
                                                : const Text(
                                                    'LOGIN',
                                                    style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                        ),
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 20),
                                // Register Link
                                TextButton(
                                    onPressed: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => const RegisterScreen(),
                                            ),
                                        );
                                    },
                                    child: Text(
                                        "Don't have an account? Register",
                                        style: TextStyle(
                                            color: colours.secondaryText,
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                ),
                            ],
                        ),
                    ],
                ),
            ),
        );
    }

}
