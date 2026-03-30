import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/gemini_service.dart';
import 'comparison_table.dart';
import 'swot_table.dart';

class GeneralDecisionPage extends StatefulWidget {
  const GeneralDecisionPage({super.key});

  @override
  State<GeneralDecisionPage> createState() => _GeneralDecisionPageState();
}

class _GeneralDecisionPageState extends State<GeneralDecisionPage> {
  final TextEditingController _queryController = TextEditingController();
  String geminiResponse = '';
  bool isLoading = false;
  String currentSection = 'proscons';
  String currentQuestion = '';
  List<Map<String, String>> questionHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSavedResponse();
    _loadHistory();
  }

  Future<void> _loadSavedResponse() async {
    final prefs = await SharedPreferences.getInstance();
    final savedResponse = prefs.getString('gemini_response') ?? '';
    setState(() {
      geminiResponse = savedResponse;
    });
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList('question_history') ?? [];
    setState(() {
      questionHistory = historyJson.map((item) {
        final parts = item.split('|||');
        return {
          'question': parts[0],
          'response': parts.length > 1 ? parts[1] : '',
        };
      }).toList();
    });
  }

  Future<void> _saveResponse(String response, String question) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_response', response);
    
    // Add to history
    setState(() {
      questionHistory.insert(0, {
        'question': question,
        'response': response,
      });
    });
    
    // Save history (store max 10 items)
    final historyToSave = questionHistory.take(10).map((item) {
      return '${item['question']}|||${item['response']}';
    }).toList();
    await prefs.setStringList('question_history', historyToSave);
  }

  Future<void> _getRecommendation() async {
    if (_queryController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a question first')),
      );
      return;
    }
    
    final question = _queryController.text.trim();
    setState(() => isLoading = true);

    try {
      const apiKey = '';
      final response = await GeminiService.getRecommendation(question, apiKey);
      
      if (!mounted) return;
      
      if (response.isEmpty) {
        setState(() {
          geminiResponse = 'No response received. Please try again.';
          isLoading = false;
        });
        return;
      }
      
      final finalResponse = response;
      setState(() {
        geminiResponse = finalResponse;
        currentQuestion = question;
        isLoading = false;
        currentSection = 'proscons';
      });
      await _saveResponse(finalResponse, question);
      _queryController.clear();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analysis ready!'), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        geminiResponse = 'Error: ${e.toString()}\n\nPlease check your internet connection and try again.';
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _loadFromHistory(Map<String, String> historyItem) {
    setState(() {
      geminiResponse = historyItem['response'] ?? '';
      currentQuestion = historyItem['question'] ?? '';
      currentSection = 'proscons';
    });
  }

  String _extractProsCons() {
    // Find "## Pros and Cons" section
    String lowerResponse = geminiResponse.toLowerCase();
    int startIndex = lowerResponse.indexOf('## pros and cons');
    
    if (startIndex == -1) {
      startIndex = lowerResponse.indexOf('## pros');
    }
    
    if (startIndex == -1) {
      return '';
    }
    
    // Find next main section starting with "##" (exactly 2 hashes)
    // Look for pattern "\n## " (newline, two hashes, space)
    int endIndex = -1;
    int searchPos = startIndex + 15;
    
    while (searchPos < geminiResponse.length - 3) {
      if (geminiResponse[searchPos] == '\n' && 
          geminiResponse[searchPos + 1] == '#' && 
          geminiResponse[searchPos + 2] == '#' && 
          geminiResponse[searchPos + 3] != '#') {
        // Found a ## header (not ###)
        endIndex = searchPos;
        break;
      }
      searchPos++;
    }
    
    if (endIndex == -1) {
      // No next section, take to end
      endIndex = geminiResponse.length;
    }
    
    String result = geminiResponse.substring(startIndex, endIndex).trim();
    return result;
  }

  String _extractComparison() {    
    // Find "## Comparison" section
    String lowerResponse = geminiResponse.toLowerCase();
    int startIndex = lowerResponse.indexOf('## comparison');
    
    if (startIndex == -1) {
      startIndex = lowerResponse.indexOf('## compare');
    }
    
    if (startIndex == -1) {
      return '';
    }
    
    // Find next main section starting with "##" (exactly 2 hashes)
    int endIndex = -1;
    int searchPos = startIndex + 13;
    
    while (searchPos < geminiResponse.length - 3) {
      if (geminiResponse[searchPos] == '\n' && 
          geminiResponse[searchPos + 1] == '#' && 
          geminiResponse[searchPos + 2] == '#' && 
          geminiResponse[searchPos + 3] != '#') {
        // Found a ## header (not ###)
        endIndex = searchPos;
        break;
      }
      searchPos++;
    }
    
    if (endIndex == -1) {
      // No next section, take to end
      endIndex = geminiResponse.length;
    }
    
    return geminiResponse.substring(startIndex, endIndex).trim();
  }

  String _extractSwot() {    
    // Find "## SWOT" section
    String lowerResponse = geminiResponse.toLowerCase();
    int startIndex = lowerResponse.indexOf('## swot');
    
    if (startIndex == -1) {
      return '';
    }
    
    // SWOT is usually the last section, so just take from here to end
    // But still look for next ## just in case
    int endIndex = geminiResponse.length;
    int searchPos = startIndex + 7;
    
    while (searchPos < geminiResponse.length - 3) {
      if (geminiResponse[searchPos] == '\n' && 
          geminiResponse[searchPos + 1] == '#' && 
          geminiResponse[searchPos + 2] == '#' && 
          geminiResponse[searchPos + 3] != '#') {
        // Found a ## header (not ###)
        endIndex = searchPos;
        break;
      }
      searchPos++;
    }
    
    return geminiResponse.substring(startIndex, endIndex).trim();
  }

  Widget _buildProsCons() {
    String content = _extractProsCons();
    
    // Don't use fallback - if extraction fails, show empty state
    return SingleChildScrollView(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pros & Cons',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (content.isEmpty)
                const Text(
                  'No Pros and Cons section found in the response.',
                  style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                )
              else
                MarkdownBody(
                  data: content,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet(
                    p: const TextStyle(height: 1.6, fontSize: 14),
                    listBullet: const TextStyle(height: 1.6, fontSize: 14),
                    h2: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    h3: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparison() {
    String content = _extractComparison();
    return SingleChildScrollView(
      child: ComparisonTable(
        content: content,
        userQuestion: currentQuestion,
      ),
    );
  }

  Widget _buildSwot() {
    String content = _extractSwot();
    return SingleChildScrollView(
      child: SwotTable(
        content: content,
      ),
    );
  }

  Widget _buildSection() {
    switch (currentSection) {
      case 'proscons':
        return _buildProsCons();
      case 'comparison':
        return _buildComparison();
      case 'swot':
        return _buildSwot();
      default:
        return const Center(child: Text('Select a section'));
    }
  }

  void _clearChat() {
    setState(() {
      geminiResponse = '';
      currentSection = 'proscons';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask AI Question'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.smart_toy, size: 64, color: Colors.orange),
                            if (questionHistory.isNotEmpty)
                              PopupMenuButton<int>(
                                icon: const Icon(Icons.history, color: Colors.orange),
                                itemBuilder: (context) {
                                  return List.generate(questionHistory.length, (index) {
                                    final item = questionHistory[index];
                                    final question = item['question'] ?? '';
                                    return PopupMenuItem<int>(
                                      value: index,
                                      child: SizedBox(
                                        width: 200,
                                        child: Text(
                                          question.length > 30
                                              ? '${question.substring(0, 30)}...'
                                              : question,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    );
                                  });
                                },
                                onSelected: (index) {
                                  _loadFromHistory(questionHistory[index]);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ask AI for decision help',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _queryController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Ask AI for decision help',
                            border: const OutlineInputBorder(),
                            suffixIcon: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : IconButton(
                                  onPressed: () => _getRecommendation(),
                                  icon: const Icon(Icons.send),
                                  padding: EdgeInsets.zero,
                                ),
                          ),
                          onSubmitted: (_) => _getRecommendation(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (geminiResponse.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => currentSection = 'proscons'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentSection == 'proscons' ? Colors.orange : null,
                          ),
                          child: const Text('Pros & Cons'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => currentSection = 'comparison'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentSection == 'comparison' ? Colors.orange : null,
                          ),
                          child: const Text('Comparison'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => currentSection = 'swot'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentSection == 'swot' ? Colors.orange : null,
                          ),
                          child: const Text('SWOT'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                Expanded(
                  child: isLoading 
                    ? const Center(child: CircularProgressIndicator())
                    : geminiResponse.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.quiz_outlined, size: 80, color: Colors.grey),
                              const SizedBox(height: 16),
                              const Text(
                                'Enter your question above and press send',
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : _buildSection(),
                ),
              ],
            ),
          ),
          if (geminiResponse.isNotEmpty)
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton.extended(
                onPressed: _clearChat,
                icon: const Icon(Icons.add),
                label: const Text('New Chat'),
                backgroundColor: Colors.orange,
              ),
            ),
        ],
      ),
    );
  }
}

