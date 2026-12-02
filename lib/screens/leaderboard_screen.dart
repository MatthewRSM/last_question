import 'package:flutter/material.dart';
import '../theme/app_colours.dart';
import '../theme/trivia_categories.dart';

class LeaderboardScreen extends StatefulWidget {
    
    const LeaderboardScreen({super.key});

    @override
    State<LeaderboardScreen> createState() => _LeaderboardScreenState();

}

class _LeaderboardScreenState extends State<LeaderboardScreen> {

    String selectedCategory = 'All Categories';
    String selectedDifficulty = 'All';

    List<Map<String, dynamic>> get filteredScores {

        return scores.where((score) {

            bool matchesCategory =
                selectedCategory == 'All Categories' ||
                score['category'] == selectedCategory;

            bool matchesDifficulty =
                selectedDifficulty == 'All' ||
                score['difficulty'] == selectedDifficulty;

            return matchesCategory && matchesDifficulty;

        }).toList();
    
    }

    // Test data - to be replaced with database call
    final List<Map<String, dynamic>> scores = [
        {
            'name': 'Thomas',
            'category': 'General Knowledge',
            'difficulty': 'Medium',
            'score': 11,
        },
        {
            'name': 'Thomas',
            'category': 'History',
            'difficulty': 'Medium',
            'score': 8,
        },
        {
            'name': 'Matt',
            'category': 'General Knowledge',
            'difficulty': 'Easy',
            'score': 19,
        },
        {
            'name': 'Matt',
            'category': 'Science & Nature',
            'difficulty': 'Easy',
            'score': 9,
        },
        {
            'name': 'Matt',
            'category': 'History',
            'difficulty': 'Hard',
            'score': 3,
        },
    ];

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                                                    'Leaderboard',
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
                                // Leaderboard Filters
                                Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Row(
                                        children: [
                                            // Category Dropdown
                                            Expanded(
                                                child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                        // Label
                                                        const Text(
                                                            'CATEGORY',
                                                            style: TextStyle(
                                                                color: AppColours.foreground,
                                                                fontSize: 18,
                                                                fontWeight: FontWeight.bold,
                                                            ),
                                                        ),
                                                        // Spacing
                                                        const SizedBox(height: 10),
                                                        // Dropdown
                                                        Container (
                                                            padding: const EdgeInsets.symmetric(
                                                                horizontal: 10
                                                            ),
                                                            decoration: BoxDecoration(
                                                                color: AppColours.foreground,
                                                                borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: DropdownButton<String>(
                                                                style: const TextStyle(
                                                                    color: AppColours.white,
                                                                ),
                                                                dropdownColor: AppColours.foreground,
                                                                value: selectedCategory,
                                                                isExpanded: true,
                                                                underline: const SizedBox(),
                                                                items: [
                                                                    const DropdownMenuItem(
                                                                        value: 'All Categories',
                                                                        child: Text('All Categories'),
                                                                    ),
                                                                    ...TriviaCategories.categories.keys.map(
                                                                        (category) => DropdownMenuItem(
                                                                            value: category,
                                                                            child: Text(category),
                                                                        ),
                                                                    ),
                                                                ],
                                                                onChanged: (value) {
                                                                    if (value != null) {
                                                                        setState(() {
                                                                            selectedCategory = value!;
                                                                        });
                                                                    }
                                                                },
                                                            ),
                                                        ),
                                                    ],
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(width: 20),
                                            // Difficulty Dropdown
                                            Expanded(
                                                child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                        // Label
                                                        const Text(
                                                            'DIFFICULTY',
                                                            style: TextStyle(
                                                                color: AppColours.foreground,
                                                                fontSize: 18,
                                                                fontWeight: FontWeight.bold,
                                                            ),
                                                        ),
                                                        // Spacing
                                                        const SizedBox(height: 10),
                                                        // Dropdown
                                                        Container (
                                                            padding: const EdgeInsets.symmetric(
                                                                horizontal: 10
                                                            ),
                                                            decoration: BoxDecoration(
                                                                color: AppColours.foreground,
                                                                borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: DropdownButton<String>(
                                                                style: const TextStyle(
                                                                    color: AppColours.white,
                                                                ),
                                                                dropdownColor: AppColours.foreground,
                                                                value: selectedDifficulty,
                                                                isExpanded: true,
                                                                underline: const SizedBox(),
                                                                items: ['All', 'Easy', 'Medium', 'Hard']
                                                                    .map((difficulty) {
                                                                        return DropdownMenuItem(
                                                                            value: difficulty,
                                                                            child: Text(difficulty),
                                                                        );
                                                                    }).toList(),
                                                                onChanged: (value) {
                                                                    if (value != null) {
                                                                        setState(() {
                                                                            selectedDifficulty = value!;
                                                                        });
                                                                    }
                                                                },
                                                            ),
                                                        ),    
                                                    ],
                                                ),
                                            ),      
                                        ],
                                    ),
                                ),
                                // Rankings Heading
                                const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 25),
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                            'RANKINGS',
                                            style: TextStyle(
                                                color: AppColours.foreground,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                            ),
                                        ),
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 15),
                                // Leaderboard
                                Expanded(
                                    child: filteredScores.isEmpty
                                        ? const Center(
                                            child: Text(
                                                'No scores found.',
                                                style: TextStyle(
                                                    color: AppColours.foreground,
                                                ),
                                            ),
                                        )
                                        : ListView(
                                            padding: const EdgeInsets.symmetric(horizontal: 20),
                                            children: filteredScores.map((score) {
                                                return Container(
                                                    margin: const EdgeInsets.only(bottom: 10),
                                                    decoration: BoxDecoration(
                                                        color: AppColours.white,
                                                        borderRadius: BorderRadius.circular(15),
                                                    ),
                                                    child: ListTile(
                                                        title: Text(
                                                            score['name'],
                                                            style: const TextStyle(
                                                                color: AppColours.foreground,
                                                                fontWeight: FontWeight.bold,
                                                            ),
                                                        ),
                                                        subtitle: Text(
                                                            '${score['category']} - ${score['difficulty']}',
                                                            style: const TextStyle(
                                                                color: AppColours.foreground,
                                                            ),
                                                        ),
                                                        trailing: Text(
                                                            '${score['score']} pts',
                                                            style: const TextStyle(
                                                                color: AppColours.foreground,
                                                                fontWeight: FontWeight.bold,
                                                            ),
                                                        ),
                                                    ),
                                                );
                                            }).toList(),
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