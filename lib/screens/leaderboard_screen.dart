import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../theme/trivia_categories.dart';

class LeaderboardScreen extends StatefulWidget {
    
    const LeaderboardScreen({super.key});

    @override
    State<LeaderboardScreen> createState() => _LeaderboardScreenState();

}

class _LeaderboardScreenState extends State<LeaderboardScreen> {

    String selectedCategory = 'All Categories';
    String selectedDifficulty = 'All';

    Widget _buildScoreCard(Map<String, dynamic> score) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;
        final uid = score['userID'] as String?;
        final userStream = uid == null || uid.isEmpty
            ? null
            : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: userStream,
            builder: (context, userSnapshot) {
                final profileDocument = userSnapshot.data;
                final displayName = profileDocument?.data()?['displayName'];
                late final String playerName;
                String? nameIssue;

                if (uid == null || uid.isEmpty) {
                    playerName = 'Name unavailable';
                    nameIssue = 'Leaderboard record has no userID.';
                } else if (userSnapshot.hasError) {
                    playerName = 'Name unavailable';
                    nameIssue = 'Profile read failed: ${userSnapshot.error}';
                } else if (userSnapshot.connectionState == ConnectionState.waiting) {
                    playerName = 'Loading name...';
                } else if (profileDocument?.exists != true) {
                    playerName = 'Name unavailable';
                    nameIssue = 'No users/$uid document exists.';
                } else if (displayName is! String || displayName.trim().isEmpty) {
                    playerName = 'Name unavailable';
                    nameIssue = 'users/$uid has no non-empty displayName field.';
                } else {
                    playerName = displayName.trim();
                }

                final categoryDetails =
                    '${score['category'] ?? 'Unknown category'} - ${score['difficulty'] ?? 'Unknown difficulty'}';

                return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: colours.surface,
                        borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                        title: Text(
                            playerName,
                            style: TextStyle(
                                color: colours.secondaryText,
                                fontWeight: FontWeight.bold,
                            ),
                        ),
                        subtitle: Text(
                            nameIssue != null
                                ? '$categoryDetails\n$nameIssue'
                                : categoryDetails,
                            style: TextStyle(color: colours.secondaryText),
                        ),
                        trailing: Text(
                            '${score['score'] ?? 0} pts',
                            style: TextStyle(
                                color: colours.secondaryText,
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
                                                    'Leaderboard',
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
                                                        Text(
                                                            'CATEGORY',
                                                            style: TextStyle(
                                                                color: colours.secondaryText,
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
                                                                color: colours.foreground,
                                                                borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: DropdownButton<String>(
                                                                style: TextStyle(
                                                                    color: colours.primaryText,
                                                                ),
                                                                dropdownColor: colours.foreground,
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
                                                        Text(
                                                            'DIFFICULTY',
                                                            style: TextStyle(
                                                                color: colours.secondaryText,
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
                                                                color: colours.foreground,
                                                                borderRadius: BorderRadius.circular(10),
                                                            ),
                                                            child: DropdownButton<String>(
                                                                style: TextStyle(
                                                                    color: colours.primaryText,
                                                                ),
                                                                dropdownColor: colours.foreground,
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
                                Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 25),
                                    child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                            'RANKINGS',
                                            style: TextStyle(
                                                color: colours.secondaryText,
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
                                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                                        stream: FirebaseFirestore.instance
                                            .collection('leaderboard')
                                            .snapshots(),
                                        builder: (context, snapshot) {
                                            if (snapshot.hasError) {
                                                return Center(
                                                    child: Text(
                                                        'Unable to load leaderboard.',
                                                        style: TextStyle(color: colours.secondaryText),
                                                    ),
                                                );
                                            }
                                            if (snapshot.connectionState == ConnectionState.waiting) {
                                                return const Center(
                                                    child: CircularProgressIndicator(),
                                                );
                                            }

                                            final scores = snapshot.data?.docs
                                                .map((document) => document.data())
                                                .where((score) {
                                                    final matchesCategory = selectedCategory == 'All Categories' ||
                                                        score['category'] == selectedCategory;
                                                    final matchesDifficulty = selectedDifficulty == 'All' ||
                                                        score['difficulty'] == selectedDifficulty;
                                                    return matchesCategory && matchesDifficulty;
                                                })
                                                .toList() ?? [];

                                            scores.sort((a, b) {
                                                final scoreA = (a['score'] as num?) ?? 0;
                                                final scoreB = (b['score'] as num?) ?? 0;
                                                return scoreB.compareTo(scoreA);
                                            });

                                            if (scores.isEmpty) {
                                                return Center(
                                                    child: Text(
                                                        'No scores found.',
                                                        style: TextStyle(color: colours.secondaryText),
                                                    ),
                                                );
                                            }

                                            return ListView.builder(
                                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                                itemCount: scores.length,
                                                itemBuilder: (context, index) => _buildScoreCard(scores[index]),
                                            );
                                        },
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
