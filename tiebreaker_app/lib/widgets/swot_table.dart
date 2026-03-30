import 'package:flutter/material.dart';

class SwotTable extends StatelessWidget {
  final String content;

  const SwotTable({super.key, required this.content});

  Map<String, String> _parseSwotData() {
    String strengths = _extractSwotItem('s');
    String weaknesses = _extractSwotItem('w');
    String opportunities = _extractSwotItem('o');
    String threats = _extractSwotItem('t');

    return {
      'Strengths': strengths.isEmpty ? 'No data available' : strengths,
      'Weaknesses': weaknesses.isEmpty ? 'No data available' : weaknesses,
      'Opportunities': opportunities.isEmpty ? 'No data available' : opportunities,
      'Threats': threats.isEmpty ? 'No data available' : threats,
    };
  }

  String _extractSwotItem(String letter) {
    // Look for lines like "S - Strengths: ..." or "S - content..."
    // Also handle "**S** - Strengths:" format from markdown
    List<String> lines = content.split('\n');
    StringBuffer result = StringBuffer();
    bool foundItem = false;

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      String lineLower = line.toLowerCase();

      // Check if this line starts our SWOT item
      if ((lineLower.startsWith(letter.toLowerCase() + ' -') ||
           lineLower.contains('**' + letter.toLowerCase() + '**') ||
           lineLower.contains('*' + letter.toLowerCase() + '*')) &&
          (lineLower.contains('strength') || 
           lineLower.contains('weakness') || 
           lineLower.contains('opportunit') || 
           lineLower.contains('threat'))) {
        foundItem = true;
        
        // Extract content after the colon or dash
        String content = line;
        if (content.contains(':')) {
          int colonIndex = content.indexOf(':');
          content = content.substring(colonIndex + 1).trim();
        } else if (content.contains(' - ')) {
          int dashIndex = content.indexOf(' - ');
          // Skip the label (Strengths, Weaknesses, etc)
          int nextColon = content.indexOf(':', dashIndex);
          if (nextColon != -1) {
            content = content.substring(nextColon + 1).trim();
          } else {
            content = content.substring(dashIndex + 3).trim();
            // Remove the label
            if (content.contains(':')) {
              content = content.substring(content.indexOf(':') + 1).trim();
            }
          }
        }
        
        if (content.isNotEmpty) {
          result.write(content);
        }
        continue;
      }

      // If we found the item and hit a new item marker, stop
      if (foundItem) {
        if (lineLower.startsWith('s -') || 
            lineLower.startsWith('w -') || 
            lineLower.startsWith('o -') || 
            lineLower.startsWith('t -') ||
            lineLower.startsWith('### option')) {
          break;
        }

        // Continue adding lines that are part of the item
        if (line.trim().isNotEmpty && 
            !line.trim().startsWith('#') &&
            !lineLower.startsWith('s -') &&
            !lineLower.startsWith('w -') &&
            !lineLower.startsWith('o -') &&
            !lineLower.startsWith('t -')) {
          result.write(' ${line.trim()}');
        }
      }
    }

    return result.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final data = _parseSwotData();

    if (content.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SWOT Analysis',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              const Text('No SWOT data available. Please ask a question to see the analysis.'),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SWOT Analysis',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                dataRowMinHeight: 80,
                dataRowMaxHeight: 120,
                columns: const [
                  DataColumn(
                    label: Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Factor', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
                rows: [
                  DataRow(cells: [
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Strengths', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Expanded(
                          child: SingleChildScrollView(
                            child: Text(data['Strengths'] ?? '', textAlign: TextAlign.left),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  DataRow(cells: [
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Weaknesses', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Expanded(
                          child: SingleChildScrollView(
                            child: Text(data['Weaknesses'] ?? '', textAlign: TextAlign.left),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  DataRow(cells: [
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Opportunities', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Expanded(
                          child: SingleChildScrollView(
                            child: Text(data['Opportunities'] ?? '', textAlign: TextAlign.left),
                          ),
                        ),
                      ),
                    ),
                  ]),
                  DataRow(cells: [
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Threats', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    DataCell(
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Expanded(
                          child: SingleChildScrollView(
                            child: Text(data['Threats'] ?? '', textAlign: TextAlign.left),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
