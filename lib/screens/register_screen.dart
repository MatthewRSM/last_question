import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {

    const RegisterScreen({super.key});

    @override
    State<RegisterScreen> createState() => _RegisterScreenState();

}

class _RegisterScreenState extends State<RegisterScreen> {

    String displayName = '';
    String email = '';
    String password = '';
    String confirmPassword = '';
    bool isLoading = false;
    User? pendingProfileUser;

    Future<void> _register() async {
        setState(() => isLoading = true);

        try {
            final user = pendingProfileUser ??
                (await FirebaseAuth.instance.createUserWithEmailAndPassword(
                    email: email.trim(),
                    password: password,
                )).user;

            if (user == null) {
                throw Exception('Firebase did not return the created user.');
            }

            // Keep the user so a Firestore failure can be retried without
            // attempting to create the same Auth account again.
            pendingProfileUser = user;
            await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
                'displayName': displayName.trim(),
                'darkMode': false,
                'soundEffects': true,
                'backgroundMusic': false,
            });

            if (!mounted) return;
            Navigator.pop(context);
        } on FirebaseAuthException catch (error) {
            if (!mounted) return;

            final message = switch (error.code) {
                'email-already-in-use' => 'An account already exists for this email. Please log in.',
                'invalid-email' => 'Enter a valid email address.',
                'weak-password' => 'Choose a stronger password (at least 6 characters).',
                'too-many-requests' => 'Too many attempts. Please wait and try again.',
                _ => 'Unable to create your account right now. Please try again.',
            };

            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(message),
                    action: error.code == 'email-already-in-use'
                        ? SnackBarAction(
                            label: 'LOG IN',
                            onPressed: () => Navigator.pop(context),
                        )
                        : null,
                ),
            );
        } catch (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        pendingProfileUser != null
                            ? 'Account created, but its Firestore profile could not be saved. Tap retry to try again.'
                            : 'Unable to create your account right now. Please try again.',
                    ),
                ),
            );
        } finally {
            if (mounted) setState(() => isLoading = false);
        }
    }

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;

        bool passwordsMatch = password == confirmPassword;

        bool canRegister = displayName.trim().isNotEmpty &&
            email.trim().isNotEmpty &&
            password.isNotEmpty &&
            confirmPassword.isNotEmpty &&
            passwordsMatch &&
            !isLoading;

        return Scaffold(
            backgroundColor: colours.background,
            body: SafeArea(
                child: SingleChildScrollView(
                    child: Column(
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
                                                'Register',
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
                            // Display Name Text Field
                            Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        // Label
                                        Text(
                                            'DISPLAY NAME',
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
                                                onChanged: (value) {
                                                    setState(() {
                                                        displayName = value;
                                                    });
                                                },
                                                decoration: const InputDecoration(
                                                    contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 15,
                                                    ),
                                                    border: InputBorder.none,
                                                    hintText: 'Enter your display name',
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                            // Spacing
                            const SizedBox(height: 20),
                            // Email Text Field
                            Padding(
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
                                                onChanged: (value) {
                                                    setState(() {
                                                        email = value;
                                                    });
                                                },
                                                decoration: const InputDecoration(
                                                    contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 15,
                                                    ),
                                                    border: InputBorder.none,
                                                    hintText: 'Enter your email',
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                            // Spacing
                            const SizedBox(height: 20),
                            // Password Text Field
                            Padding(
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
                                                obscureText: true,
                                                onChanged: (value) {
                                                    setState(() {
                                                        password = value;
                                                    });
                                                },
                                                decoration: const InputDecoration(
                                                    contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 15,
                                                    ),
                                                    border: InputBorder.none,
                                                    hintText: 'Enter your password',
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                            // Spacing
                            const SizedBox(height: 20),
                            // Confirm Password Text Field
                            Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        // Label
                                        Text(
                                            'CONFIRM PASSWORD',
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
                                                obscureText: true,
                                                onChanged: (value) {
                                                    setState(() {
                                                        confirmPassword = value;
                                                    });
                                                },
                                                decoration: const InputDecoration(
                                                    contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 15,
                                                    ),
                                                    border: InputBorder.none,
                                                    hintText: 'Re-enter your password',
                                                ),
                                            ),
                                        ),
                                        // Password mismatch warning
                                        if (confirmPassword.isNotEmpty && !passwordsMatch)
                                        const Padding(
                                            padding: EdgeInsets.only(top: 8, left: 5),
                                            child: Text(
                                                'Passwords do not match',
                                                style: TextStyle(
                                                    color: Colors.red,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                            // Spacing
                            const SizedBox(height: 40),
                            // Register Button
                            Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 30),
                                child: SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                        onPressed: canRegister ? _register : null,
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: colours.surface,
                                            foregroundColor: colours.secondaryText,
                                            disabledBackgroundColor:
                                                colours.surface.withValues(alpha: 0.5),
                                            disabledForegroundColor:
                                                colours.secondaryText.withValues(alpha: 0.5),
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
                                            : Text(
                                                pendingProfileUser == null
                                                    ? 'REGISTER'
                                                    : 'RETRY PROFILE SAVE',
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
                            // Login Link
                            TextButton(
                                onPressed: () {
                                    Navigator.pop(context);
                                },
                                child: Text(
                                    'Already have an account? Login',
                                    style: TextStyle(
                                        color: colours.secondaryText,
                                        fontWeight: FontWeight.bold,
                                    ),
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}
