//ジャーナルを実際に要約するサービス
import 'package:clarith/service/auth_service.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GeminiService {
  // APIキーを環境変数から取得
  static const _apiKey = String.fromEnvironment('API_KEY');

  Future<String> generateSummary() async {
    // 言語モデルの指定
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: _apiKey,
    );

    // firestore中のデータを文字列に変換
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(AuthService().currentUser?.uid)
          .collection('journals')
          .orderBy('createdAt', descending: false)
          .get();

      if (snapshot.docs.isEmpty) {
        return 'ジャーナルが見つかりませんでした。';
      }

      // ジャーナルの内容をまとめてプロンプトにする
      final connectedText = snapshot.docs
          .map((doc) {
            final data = doc.data();
            return "授業名: ${data['className']}, 理由: ${data['reason']}, 学んだこと: ${data['learn']}, 苦労したこと: ${data['difficulty']}, 気分: ${data['mood']}";
          })
          .join('\n\n');

      final prompt =
          '''
        以下の学習記録を、ユーザーの成長が分かるようにポジティブに300字程度の文章で要約してください！
        学生自身の言葉を重視し、考え方の変化や全体の流れが伝わるように言語化してください！(記録内に口語的な表現があれば、適切な言葉に変換して要約してください)

        ---
        $connectedText
        ---
        ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      return response.text ?? '要約の生成に失敗しました。';
    } catch (e) {
      print('Error generating summary: $e');
      return '要約の生成に失敗しました。';
    }
  }
}
