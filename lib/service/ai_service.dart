//ジャーナルを実際に要約するサービス
import 'package:cloud_functions/cloud_functions.dart';

class GeminiService {
  Future<String> generateSummary() async {
    try {
      // サーバー側の関数 'generateSummary' を呼び出す
      final result = await FirebaseFunctions.instance
          .httpsCallable('generateSummary')
          .call();

      // TypeScript側で { summary: responseText } と返してその値を取り出す
      return result.data['summary'] as String;
    } on FirebaseFunctionsException catch (e) {
      print('Cloud Functions Error: ${e.code} ${e.message}');
      return 'AIの処理中にエラーが発生しました。';
    } catch (e) {
      print('Unexpected Error: $e');
      return 'エラーが発生しました。';
    }
  }
}
