import 'dart:convert';

import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;

import 'trivia_question.dart';

class TriviaApi {
    static const String _baseUrl = 'https://opentdb.com';

    /// Fetches up to 50 questions, reducing the batch if the selected query
    /// does not have that many available.
    Future<List<TriviaQuestion>> fetchTriviaQuestions({
        required int amount,
        required String difficulty,
        required int categoryId,
    }) async {
        var batchSize = amount.clamp(1, 50);

        while (batchSize >= 1) {
            final uri = Uri.parse('$_baseUrl/api.php').replace(
                queryParameters: {
                    'amount': '$batchSize',
                    'difficulty': difficulty,
                    'category': '$categoryId',
                    'type': 'multiple',
                },
            );
            final data = await _getJson(uri);
            final responseCode = data['response_code'] as int?;

            if (responseCode == 1) {
                // Some category/difficulty combinations have fewer than 50
                // questions. Retry with a smaller batch until it can be served.
                if (batchSize == 1) return [];
                batchSize = (batchSize / 2).floor();
                continue;
            }

            if (responseCode != 0) {
                throw Exception('OpenTDB returned response code $responseCode');
            }

            final results = data['results'] as List<dynamic>;
            return results.map((questionData) {
                return TriviaQuestion(
                    question: _decodeHtml(questionData['question'] as String),
                    correctAnswer: _decodeHtml(questionData['correct_answer'] as String),
                    incorrectAnswers: (questionData['incorrect_answers'] as List<dynamic>)
                        .cast<String>()
                        .map(_decodeHtml)
                        .toList(),
                );
            }).toList();
        }

        return [];
    }

    Future<Map<String, dynamic>> _getJson(Uri uri) async {
        final response = await http.get(uri);

        final Map<String, dynamic> data;
        try {
            data = jsonDecode(response.body) as Map<String, dynamic>;
        } on FormatException {
            throw Exception('OpenTDB returned an invalid response');
        }

        if (data['response_code'] == 5 || response.statusCode == 429) {
            throw Exception('OpenTDB rate limit reached. Try again shortly.');
        }
        if (response.statusCode != 200) {
            throw Exception('OpenTDB request failed (${response.statusCode})');
        }
        return data;
    }

    String _decodeHtml(String text) => parse(text).documentElement!.text;
}
