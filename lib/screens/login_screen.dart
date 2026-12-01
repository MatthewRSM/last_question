import 'package:flutter/material.dart';
import '../theme/app_colours.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {

    const LoginScreen({super.key});

    @override
    State<LoginScreen> createState() => _LoginScreenState();

}

class _LoginScreenState extends State<LoginScreen> {

    String username = '';
    String password = '';

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: AppColours.background,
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
                                    decoration: const BoxDecoration(
                                        color: AppColours.foreground,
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
                                                icon: const Icon(
                                                    Icons.arrow_back,
                                                    color: AppColours.white,
                                                ),
                                            ),
                                            // Header Text
                                            const Expanded(
                                                child: Text(
                                                    'Login',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: AppColours.white,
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
                                // Username Text Field
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Label
                                            const Text(
                                                'USERNAME',
                                                style: TextStyle(
                                                    color: AppColours.foreground,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Text Field
                                            Container(
                                                decoration: BoxDecoration(
                                                    color: AppColours.white,
                                                    borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: TextField(
                                                    onChanged: (value) {
                                                        setState(() {
                                                            username = value;
                                                        });
                                                    },
                                                    decoration: InputDecoration(
                                                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                                                        border: InputBorder.none,
                                                        hintText: 'Enter your username',
                                                        hintStyle: TextStyle(
                                                            color: AppColours.foreground,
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
                                            const Text(
                                                'PASSWORD',
                                                style: TextStyle(
                                                    color: AppColours.foreground,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Text Field
                                            Container(
                                                decoration: BoxDecoration(
                                                    color: AppColours.white,
                                                    borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: TextField(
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
                                                            color: AppColours.foreground,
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
                                            onPressed: username.trim().isNotEmpty && password.trim().isNotEmpty
                                                ? () {
                                                    // Handle login logic here
                                                }
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColours.white,
                                                foregroundColor: AppColours.foreground,
                                                disabledBackgroundColor: AppColours.white.withOpacity(0.5),
                                                disabledForegroundColor: AppColours.foreground.withOpacity(0.5),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(15),
                                                ),
                                            ),
                                            child: const Text(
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
                                    child: const Text(
                                        "Don't have an account? Register",
                                        style: TextStyle(
                                            color: AppColours.foreground,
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