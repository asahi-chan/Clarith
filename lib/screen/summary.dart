//要約結果を表示する画面
import 'package:flutter/material.dart';
import 'package:clarith/service/ai_service.dart';

class SummaryPage extends StatelessWidget {
  final String summary;

  const SummaryPage({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('要約結果'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: FutureBuilder<String>(
          //要約を生成する
          future: GeminiService().generateSummary(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('エラーが発生しました');
            } else {
              return Text(snapshot.data ?? '要約がありません');
            }
          },
        ),
      ),
    );
  }
}
