import 'package:flutter/material.dart';
import '../theme/app_colours.dart';
import '../data/trivia_question.dart';
import '../data/trivia_api.dart';
import 'dart:async';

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

        showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
                return AlertDialog(
                    title: const Text('Game Over!'),
                    content: Text(
                        correctAnswer == null
                            ? 'No more questions are available for this category and difficulty.\nFinal Score: $score'
                            : 'Final Score: $score\nCorrect Answer: $correctAnswer',
                    ),
                    actions: [
                        TextButton(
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

    void handleAnswer(String answer) {
        final question = questions[currentQuestionIndex];
        if (answer != question.correctAnswer) {
            setState(() => isGameOver = true);
            showGameOverDialog(question.correctAnswer);
            return;
        }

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
        final hasCurrentQuestion = currentQuestionIndex < questions.length;
        return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                                    decoration: const BoxDecoration(
                                        color: AppColours.foreground,
                                        borderRadius: BorderRadius.vertical(
                                            bottom: Radius.circular(30),
                                        ),
                                    ),
                                    child: Column(
                                        children: [
                                            Text(
                                                'Question ${currentQuestionIndex + 1}',
                                                style: TextStyle(
                                                    color: AppColours.white,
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
                                                const Text(
                                                    'Waiting for more questions...',
                                                    style: TextStyle(color: AppColours.white),
                                                )
                                            else
                                                Text(
                                                    questions[currentQuestionIndex].question,
                                                    style: const TextStyle(
                                                        color: AppColours.white,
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
                                                            backgroundColor: AppColours.white,
                                                            foregroundColor: AppColours.foreground,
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
                                    style: const TextStyle(
                                        color: AppColours.foreground,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                    ),
                                ),
                                // Spacing
                                const SizedBox(height: 20),
                                // Timer
                                Text (
                                    'Time Remaining: ${remainingSeconds}s',
                                    style: const TextStyle(
                                        color: AppColours.foreground,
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
