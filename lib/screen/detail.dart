//各ジャーナルの詳細を表示する画面
import 'package:flutter/material.dart';
import 'package:clarith/screen/edit.dart';

class DetailPage extends StatefulWidget {
  final String documentId;
  final String className;
  final String reason;
  final String learn;
  final String difficulty;
  final String mood;

  const DetailPage({
    super.key,
    required this.documentId,
    required this.className,
    required this.reason,
    required this.learn,
    required this.difficulty,
    required this.mood,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('ジャーナルの詳細'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('授業名: ${widget.className}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('理由: ${widget.reason}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('学んだこと: ${widget.learn}', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text(
              '苦労したこと: ${widget.difficulty}',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text('気分: ${widget.mood}', style: TextStyle(fontSize: 18)),
            SizedOverflowBox(size: Size(0, 16), child: SizedBox()),
            //ジャーナルの編集画面に遷移するボタン
            ElevatedButton(
              onPressed: () {
                // 編集画面に遷移
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditPage(
                      documentId: widget.documentId,
                      className: widget.className,
                      reason: widget.reason,
                      learn: widget.learn,
                      difficulty: widget.difficulty,
                      mood: widget.mood,
                    ),
                  ),
                );
              },
              child: Text('ジャーナルを編集'),
            ),
          ],
        ),
      ),
    );
  }
}
