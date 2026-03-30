import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ComparisonTable extends StatelessWidget {
  final String content;
  final String userQuestion;

  const ComparisonTable({
    super.key,
    required this.content,
    required this.userQuestion,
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
            Text(
              'Comparison: $userQuestion',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              child: MarkdownBody(
                data: content.isEmpty 
                    ? 'No comparison data available. Please ask a question to see the comparison.' 
                    : content,
                selectable: true,
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(height: 1.8, fontSize: 13),
                  tableHead: const TextStyle(height: 1.8, fontWeight: FontWeight.bold, fontSize: 13),
                  tableBody: const TextStyle(height: 1.8, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
