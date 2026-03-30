import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class RecommendationDisplay extends StatelessWidget {
  final String recommendation;
  final bool isLoading;

  const RecommendationDisplay({
    super.key,
    required this.recommendation,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.smart_toy,
                  color: Colors.blue,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Gemini Recommendation',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (recommendation.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    width: double.infinity,
                    child: Markdown(
                      data: recommendation,
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(color: Colors.black87, fontSize: 16),
                        h1: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                        h2: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                        h3: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                        tableHead: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        tableBody: const TextStyle(color: Colors.black87),
                        code: const TextStyle(color: Colors.black87),
                        codeblockPadding: const EdgeInsets.all(8),
                        codeblockDecoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              const Text(
                'Enter a query and tap "Get Analysis" to get decision help from Gemini AI.',
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}

