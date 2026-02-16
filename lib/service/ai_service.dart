import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  // APIキーを環境変数から取得
  static const _apiKey = String.fromEnvironment('API_KEY');

  Future<String> generateSummary(String journalEntry) async {
    final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);

    final prompt = 'これらの学習記録を、ユーザーの成長が分かるようにポジティブに要約してください！';
    final content = [Content.text(prompt)];

    try {
      final response = await model.generateContent(content);
      return response.text ?? '要約の生成に失敗しました。';
    } catch (e) {
      print('Error generating summary: $e');
      return '要約の生成に失敗しました。';
    }
  }
}
