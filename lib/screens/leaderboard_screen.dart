import 'package:flutter/material.dart';
import '../theme/app_colours.dart';

class LeaderboardScreen extends StatefulWidget {
    
    const LeaderboardScreen({super.key});

    @override
    State<LeaderboardScreen> createState() => _LeaderboardScreenState();

}

class _LeaderboardScreenState extends State<LeaderboardScreen> {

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
                            ],
                        ),
                    ],
                ),
            ),
        );
    }

}