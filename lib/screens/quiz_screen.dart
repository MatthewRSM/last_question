import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../theme/app_audio.dart';
import '../data/trivia_question.dart';
import '../data/trivia_api.dart';
import 'dart:async';

enum _LeaderboardSaveResult { saved, notNewHighScore, zeroScore, failed }

class QuizScreen extends StatefulWidget {
    
    const QuizScreen({
        super.key,
        required this.difficulty,
        required this.categoryId,
        required this.categoryName,
    });

    final String difficulty;
    final int categoryId;
    final String categoryName;

    @override
    State<QuizScreen> createState() => _QuizScreenState();

}

class _QuizScreenState extends State<QuizScreen> {

    /*
     * Question variables and functions
     */

    final TriviaApi triviaApi = TriviaApi();
    bool isLoading = true;
    bool isFetchingMore = false;
    bool noMoreQuestions = false;
    bool gameOverDialogShown = false;
    _LeaderboardSaveResult leaderboardSaveResult = _LeaderboardSaveResult.failed;

    List<TriviaQuestion> questions = [];
    List<String> shuffledAnswers = [];

    // Calls API on page load
    @override
    void initState() {

        super.initState();
        remainingSeconds = maxSeconds;
        loadTriviaQuestions();

    }

    // Cancels timer on page close
    @override
    void dispose() {

        gameTimer?.cancel();
        super.dispose();

    }

    // Fetch trivia questions
    Future<void> loadTriviaQuestions() async {
        if (isFetchingMore || noMoreQuestions) return;
        setState(() => isFetchingMore = true);

        try {
            final newQuestions = await triviaApi.fetchTriviaQuestions(
                // OpenTDB allows up to 50 questions per request.
                amount: 50,
                difficulty: widget.difficulty.toLowerCase(),
                categoryId: widget.categoryId,
            );

            if (!mounted) return;
            final wasWaitingForQuestion = currentQuestionIndex >= questions.length;
            setState(() {
                questions.addAll(newQuestions);
                noMoreQuestions = newQuestions.isEmpty;
                isLoading = false;
                isFetchingMore = false;

                if (questions.isNotEmpty && currentQuestionIndex < questions.length &&
                    (wasWaitingForQuestion || shuffledAnswers.isEmpty)) {
                    shuffleAnswers();
                }
            });

            if (wasWaitingForQuestion && questions.isNotEmpty) {
                remainingSeconds = maxSeconds;
                startTimer();
            } else if (currentQuestionIndex == 0 && questions.isNotEmpty && gameTimer == null) {
                startTimer();
            } else if (wasWaitingForQuestion && noMoreQuestions) {
                showGameOverDialog(null);
            }
        } catch (e) {
            print('Error loading questions: $e');
            if (mounted) {
                setState(() {
                    isLoading = false;
                    isFetchingMore = false;
                });
            }
        }

    }

    void shuffleAnswers() {
        shuffledAnswers = [questions[currentQuestionIndex].correctAnswer, ...questions[currentQuestionIndex].incorrectAnswers];
        shuffledAnswers.shuffle();
    }

    /*
     * Game state variables and functions
     */

    int score = 0;
    int currentQuestionIndex = 0;

    Timer? gameTimer;
    int maxSeconds = 20;
    int remainingSeconds = 20;
    bool isGameOver = false;

    void startTimer() {

        gameTimer?.cancel();

        gameTimer = Timer.periodic(
            const Duration(seconds: 1),
            (timer) {
                if (!mounted || isGameOver) {
                    timer.cancel();
                    return;
                }
                if (remainingSeconds <= 0) {
                    timer.cancel();
                    if (currentQuestionIndex >= questions.length) return;
                    setState(() {
                        remainingSeconds = 0;
                        isGameOver = true;
                    });
                    showGameOverDialog(questions[currentQuestionIndex].correctAnswer);
                } 
                else {
                    setState(() {
                        remainingSeconds--;
                    });
                }
            }
        );

    }

    void showGameOverDialog(String? correctAnswer) {

        if (gameOverDialogShown || !mounted) return;
        gameOverDialogShown = true;
        
        gameTimer?.cancel();

        _saveScoreAndShowDialog(correctAnswer);

    }

    Future<void> _saveScoreAndShowDialog(String? correctAnswer) async {
        leaderboardSaveResult = await _saveLeaderboardScore();
        if (!mounted) return;
        final questionSummary = correctAnswer == null
            ? 'No more questions are available for this category and difficulty.\n'
            : 'Correct Answer: $correctAnswer\n';
        final saveSummary = switch (leaderboardSaveResult) {
            _LeaderboardSaveResult.saved => 'New high score saved to the leaderboard.',
            _LeaderboardSaveResult.notNewHighScore => 'Your score did not beat your existing high score.',
            _LeaderboardSaveResult.zeroScore => 'A score of 0 was not saved to the leaderboard.',
            _LeaderboardSaveResult.failed => 'Score could not be saved to the leaderboard.',
        };

        showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
                final colours = Theme.of(context).extension<AppThemeColours>()!;

                return AlertDialog(
                    title: const Text('Game Over!'),
                    content: Text('${questionSummary}Final Score: $score\n$saveSummary'),
                    actions: [
                        TextButton(
                            style: TextButton.styleFrom(
                                foregroundColor: colours.secondaryText,
                            ),
                            onPressed: () {
                                Navigator.popUntil(
                                    context,
                                    (route) => route.isFirst,
                                );
                            },
                            child: const Text('Back to Home'),
                        ),
                    ],
                );
            },
        );

    }

    Future<_LeaderboardSaveResult> _saveLeaderboardScore() async {
        if (score == 0) return _LeaderboardSaveResult.zeroScore;

        final user = FirebaseAuth.instance.currentUser;
        if (user == null) return _LeaderboardSaveResult.failed;

        final difficulty = widget.difficulty.isEmpty
            ? widget.difficulty
            : '${widget.difficulty[0].toUpperCase()}${widget.difficulty.substring(1).toLowerCase()}';

        try {
            final matchingScores = await FirebaseFirestore.instance
                .collection('leaderboard')
                .where('userID', isEqualTo: user.uid)
                .where('category', isEqualTo: widget.categoryName)
                .where('difficulty', isEqualTo: difficulty)
                .get();

            var currentHighScore = -1;
            QueryDocumentSnapshot<Map<String, dynamic>>? highScoreDocument;
            for (final document in matchingScores.docs) {
                final storedScore = document.data()['score'];
                if (storedScore is num && storedScore > currentHighScore) {
                    currentHighScore = storedScore.toInt();
                    highScoreDocument = document;
                }
            }

            if (score <= currentHighScore) {
                return _LeaderboardSaveResult.notNewHighScore;
            }

            final newScoreData = {
                'category': widget.categoryName,
                'difficulty': difficulty,
                'score': score,
                'userID': user.uid,
            };

            if (highScoreDocument == null) {
                await FirebaseFirestore.instance.collection('leaderboard').add(newScoreData);
            } else {
                await highScoreDocument.reference.update(newScoreData);
            }
            return _LeaderboardSaveResult.saved;
        } catch (error) {
            debugPrint('Failed to save leaderboard score: $error');
            return _LeaderboardSaveResult.failed;
        }
    }

    void handleAnswer(String answer) {
        final question = questions[currentQuestionIndex];
        if (answer != question.correctAnswer) {
            setState(() => isGameOver = true);
            showGameOverDialog(question.correctAnswer);
            return;
        }

        unawaited(AppAudio.playCorrectAnswer());

        final nextQuestionIndex = currentQuestionIndex + 1;
        setState(() {
            score++;
            currentQuestionIndex = nextQuestionIndex;
            remainingSeconds = maxSeconds;
            if (currentQuestionIndex < questions.length) {
                shuffleAnswers();
            } else {
                shuffledAnswers = [];
            }
        });

        if (currentQuestionIndex < questions.length) {
            startTimer();
        } else {
            gameTimer?.cancel();
        }

        if (noMoreQuestions && currentQuestionIndex >= questions.length) {
            showGameOverDialog(null);
        } else if (!noMoreQuestions && questions.length - currentQuestionIndex <= 5) {
            loadTriviaQuestions();
        }
    }

    @override
    Widget build(BuildContext context) {
        final colours = Theme.of(context).extension<AppThemeColours>()!;
        final hasCurrentQuestion = currentQuestionIndex < questions.length;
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
                                    child: Column(
                                        children: [
                                            Text(
                                                'Question ${currentQuestionIndex + 1}',
                                                style: TextStyle(
                                                    color: colours.primaryText,
                                                    fontSize: 34,
                                                    fontWeight: FontWeight.bold,
                                                ),
                                            ),
                                            // Spacing
                                            const SizedBox(height: 10),
                                            // Display the question text or a loading indicator
                                            if (isLoading)
                                                const CircularProgressIndicator()
                                            else if (!hasCurrentQuestion)
                                                Text(
                                                    'Waiting for more questions...',
                                                    style: TextStyle(color: colours.primaryText),
                                                )
                                            else
                                                Text(
                                                    questions[currentQuestionIndex].question,
                                                    style: TextStyle(
                                                        color: colours.primaryText,
                                                        fontSize: 14,
                                                    ),
                                                ),
                                        ],
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 50),
                                // Display answer buttons or a loading indicator
                                if (isLoading)
                                    const CircularProgressIndicator()
                                else if (!hasCurrentQuestion)
                                    isFetchingMore
                                        ? const CircularProgressIndicator()
                                        : noMoreQuestions
                                            ? const Text('No more questions available.')
                                            : ElevatedButton(
                                                onPressed: loadTriviaQuestions,
                                                child: const Text('RETRY LOADING QUESTIONS'),
                                            )
                                else
                                    Column(
                                        children: shuffledAnswers.map((answer) {
                                            return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
                                                child: SizedBox(
                                                    width: double.infinity,
                                                    height: 60,
                                                    child: ElevatedButton(
                                                        onPressed: () => handleAnswer(answer),
                                                        style: ElevatedButton.styleFrom(
                                                            backgroundColor: colours.surface,
                                                            foregroundColor: colours.secondaryText,
                                                            shape: RoundedRectangleBorder(
                                                                borderRadius: BorderRadius.circular(15),
                                                            ),
                                                            elevation: 0,
                                                        ),  
                                                        child: Text(
                                                            answer,
                                                            style: const TextStyle(
                                                                fontSize: 14,
                                                                fontWeight: FontWeight.bold,
                                                                letterSpacing: 1,
                                                            ),
                                                        ),
                                                    ),
                                                ),
                                            );
                                        }).toList(),
                                    ),   
                                // Spacing
                                const SizedBox(height: 20),
                                // Score
                                Text (
                                    'Score: $score',
                                    style: TextStyle(
                                        color: colours.secondaryText,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 20),
                                // Timer
                                Text (
                                    'Time Remaining: ${remainingSeconds}s',
                                    style: TextStyle(
                                        color: colours.secondaryText,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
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
