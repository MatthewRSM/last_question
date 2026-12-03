import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../theme/trivia_categories.dart';
import 'quiz_screen.dart';

class QuizSetupScreen extends StatefulWidget {
    const QuizSetupScreen({super.key});

    @override
    State<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends State<QuizSetupScreen> {

    String selectedDifficulty = "Medium";
    String? selectedCategory;   

    Widget _buildHighScore(AppThemeColours colours) {
        final userId = FirebaseAuth.instance.currentUser?.uid;
        final category = selectedCategory;
        if (userId == null || category == null) return const SizedBox.shrink();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('leaderboard')
                .where('userID', isEqualTo: userId)
                .where('category', isEqualTo: category)
                .where('difficulty', isEqualTo: selectedDifficulty)
                .snapshots(),
            builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.hasError || snapshot.data!.docs.isEmpty) {
                    return const SizedBox.shrink();
                }

                var highScore = 0;
                for (final document in snapshot.data!.docs) {
                    final value = document.data()['score'];
                    if (value is num && value > highScore) {
                        highScore = value.toInt();
                    }
                }

                return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                            'YOUR HIGH SCORE: $highScore',
                            style: TextStyle(
                                color: colours.secondaryText,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                            ),
                        ),
                    ),
                );
            },
        );
    }

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;
        final dropdownDecoration = InputDecoration(
            filled: true,
            fillColor: colours.foreground,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
            ),
        );

        return Scaffold(
            backgroundColor: colours.background,
            body: SafeArea(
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
                                            Expanded (
                                                child: Text(
                                                    'Quiz Setup',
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
                                const SizedBox(height: 40),

                                // Difficulty Selection
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Label
                                            Text(
                                                'SELECT DIFFICULTY',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Selector
                                            DropdownButtonFormField<String>(
                                                initialValue: selectedDifficulty,
                                                decoration: dropdownDecoration,
                                                dropdownColor: colours.foreground,
                                                style: TextStyle(
                                                    color: colours.primaryText,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                                iconEnabledColor: colours.primaryText,
                                                items: ['Easy', 'Medium', 'Hard'].map((difficulty) {
                                                    return DropdownMenuItem(
                                                        value: difficulty,
                                                        child: Text(difficulty),
                                                    );
                                                }).toList(),
                                                onChanged: (value) {
                                                    if (value == null) return;
                                                    setState(() {
                                                        selectedDifficulty = value;
                                                    });
                                                },
                                            ),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 20),
                                // Category Selection
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 30),
                                    child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                            // Label
                                            Text(
                                                'SELECT A CATEGORY',
                                                style: TextStyle(
                                                    color: colours.secondaryText,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 12),
                                            // Selector
                                            DropdownButtonFormField<String>(
                                                initialValue: selectedCategory,
                                                decoration: dropdownDecoration,
                                                hint: Text(
                                                    'Choose a category',
                                                    style: TextStyle(
                                                        color: colours.primaryText,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                                dropdownColor: colours.foreground,
                                                style: TextStyle(
                                                    color: colours.primaryText,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                                iconEnabledColor: colours.primaryText,
                                                items: TriviaCategories.categories.keys.map((category) {
                                                    return DropdownMenuItem(
                                                        value: category,
                                                        child: Text(category),
                                                    );
                                                }).toList(),
                                                onChanged: (value) {
                                                    if (value == null) return;
                                                    setState(() {
                                                        selectedCategory = value;
                                                    });
                                                },
                                            ),
                                        ],
                                    ),
                                ),
                                const SizedBox(height: 24),
                                _buildHighScore(colours),
                                // Spacing
                                const SizedBox(height: 26),
                                // Start Quiz Button
                                Padding (
                                    padding: const EdgeInsets.symmetric(horizontal: 40),
                                    child: SizedBox(
                                        width: double.infinity,
                                        height: 60,
                                        child: ElevatedButton(
                                            // Disable button if no category is selected
                                            onPressed: selectedCategory == null ? null : () {
                                                final categoryName = selectedCategory;
                                                if (categoryName == null) return;

                                                final categoryId = TriviaCategories.categories[categoryName]!;
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) => QuizScreen(
                                                            difficulty: selectedDifficulty.toLowerCase(),
                                                            categoryId: categoryId,
                                                            categoryName: categoryName, 
                                                        ),
                                                    ),
                                                );
                                            },
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: colours.surface,
                                                foregroundColor: colours.secondaryText,
                                                disabledBackgroundColor: colours.surface.withValues(alpha: 0.5),
                                                disabledForegroundColor: colours.secondaryText.withValues(alpha: 0.5),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(15),
                                                ),
                                                elevation: 0,
                                            ),
                                            child: const Text(
                                                'START QUIZ',
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 1,
                                                ),
                                            ),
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
