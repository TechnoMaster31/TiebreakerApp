import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/desicion_result.dart';

class DecisionService extends ChangeNotifier {
  // FIX 1: Change type from DecisionService? to DecisionResult?
  DecisionResult? currentResult;
  bool isLoading = false;
  String? errorMessage;

  // Make sure to put your actual API Key here
  final _apiKey = "YOUR_API_KEY_HERE";

  Future<void> analyzeDecision(String decisionPrompt) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // FIX 2: Use a valid model name (e.g., 'gemini-1.5-flash')
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);

      final prompt = '''
You are an expert decision-making assistant. The user is trying to make a decision: '$decisionPrompt'.
Please provide exactly 3 sections of markdown:

### Pros and Cons
Provide a detailed pros and cons list.

### Comparison Table
If applicable, provide a comparison table comparing the main alternatives.

### SWOT Analysis 
Provide a SWOT (Strengths, Weaknesses, Opportunities, Threats) analysis for the decision.

Ensure the markdown is well-formatted and easy to read.
Do not include extra text outside of these headers.
''';

      final response = await model.generateContent([Content.text(prompt)]);

      // This now works because the types match
      currentResult = _parseResponse(response.text ?? '', decisionPrompt);

    } catch (e) {
      errorMessage = 'Failed: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  DecisionResult _parseResponse(String text, String decision) {
    // Splitting by '###'
    final parts = text.split('###');

    return DecisionResult(
      decision: decision,
      // Added .trim() to remove extra spaces/newlines
      prosAndCons: parts.length > 1 ? parts[1].trim() : text,
      comparisonTable: parts.length > 2 ? parts[2].trim() : 'No Table',
      swotAnalysis: parts.length > 3 ? parts[3].trim() : "No SWOT",
    );
  }
}