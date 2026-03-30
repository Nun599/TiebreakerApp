import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static Future<String> getRecommendation(String userQuery, String apiKey) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topP: 0.9,
          maxOutputTokens: 3000,
        ),
      );

      final prompt = '''You are a decision-making expert. For the question: "$userQuery"

You MUST provide EXACTLY THREE complete sections in this exact format:

## Pros and Cons

### Option 1:
**Pros:**
• Benefit 1
• Benefit 2  
• Benefit 3

**Cons:**
• Drawback 1
• Drawback 2
• Drawback 3

### Option 2:
**Pros:**
• Benefit 1
• Benefit 2
• Benefit 3

**Cons:**
• Drawback 1
• Drawback 2
• Drawback 3

## Comparison

| Factor | Option 1 | Option 2 |
|--------|----------|----------|
| Cost | Low/Medium/High | Low/Medium/High |
| Time | Quick/Medium/Long | Quick/Medium/Long |
| Difficulty | Easy/Medium/Hard | Easy/Medium/Hard |
| Results | Low/Medium/High quality | Low/Medium/High quality |

## SWOT Analysis

### Option 1:
S - Strengths: strength points
W - Weaknesses: weakness points
O - Opportunities: opportunity points
T - Threats: threat points

### Option 2:
S - Strengths: strength points
W - Weaknesses: weakness points
O - Opportunities: opportunity points
T - Threats: threat points

IMPORTANT: Include all three sections - Pros and Cons, Comparison, and SWOT Analysis.''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      final responseText = response.text?.trim() ?? '';
      
      if (responseText.isEmpty) {
        return '''## Pros and Cons

### Option 1:
**Pros:**
• Unable to analyze - please try again with a clearer question

**Cons:**
• Limited context to provide detailed analysis

## Comparison

| Aspect | Option 1 | Option 2 |
|--------|----------|----------|
| Status | Error | Error |

## SWOT Analysis

### Option 1:
S - Please rephrase your question for better analysis
W - Not enough information provided
O - Try asking about specific alternatives
T - Connection issue - check internet''';
      }

      return responseText;
    } catch (e) {
      return '''## Pros and Cons

### Option 1:
**Pros:**
• N/A

**Cons:**
• Connection Error: ${e.toString()}

## Comparison

| Aspect | Status |
|--------|--------|
| Analysis | Failed |

## SWOT Analysis

### Option 1:
S - Please check your internet connection
W - API Key might be invalid
O - Try asking again in a few moments
T - Server might be temporarily unavailable

Please ensure you have:
1. Valid internet connection
2. Correct API key configured
3. Clear, specific question

Error Details: $e''';
    }
  }
}

