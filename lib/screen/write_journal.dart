import 'package:clarith/service/auth_service.dart';
import 'package:clarith/screen/home.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class journalAddPage extends StatefulWidget {
  //気にしなくて良い
  const journalAddPage({super.key, required this.title});
  //finalは変更不可ということ(つまりtitleの文字列は変更不可である)
  final String title;
  //このウィジェットに対応するStateクラスを作る
  @override
  State<journalAddPage> createState() => _journalAddPageState();
}

class _journalAddPageState extends State<journalAddPage> {
  // 入力されたテキストをデータとして持つ
  String _className = '';
  String _reason = '';
  String _learn = '';
  String _difficulty = '';
  String _mood = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(DateFormat('yyyy年M月d日').format(DateTime.now())),
      ),
      body: Container(
        // 余白を付ける
        padding: EdgeInsets.all(64),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 授業名入力
            TextField(
              decoration: InputDecoration(labelText: "履修した授業の名前"),
              // 入力されたテキストの値を受け取る（valueが入力されたテキスト）
              onChanged: (value) {
                // データが変更したことを知らせる（画面を更新する）
                setState(() {
                  // データを変更
                  _className = value;
                });
              },
            ),
            const SizedBox(height: 8),
            // 授業を選んだ理由入力
            TextField(
              decoration: InputDecoration(labelText: "この授業を履修した理由"),
              // 入力されたテキストの値を受け取る（valueが入力されたテキスト）
              onChanged: (value) {
                // データが変更したことを知らせる（画面を更新する）
                setState(() {
                  // データを変更
                  _reason = value;
                });
              },
            ),
            const SizedBox(height: 8),
            //学んだことを入力
            TextField(
              decoration: InputDecoration(labelText: "今日学んだこと"),
              // 入力されたテキストの値を受け取る（valueが入力されたテキスト）
              onChanged: (value) {
                // データが変更したことを知らせる（画面を更新する）
                setState(() {
                  // データを変更
                  _learn = value;
                });
              },
            ),
            const SizedBox(height: 8),
            //苦労した点を入力
            TextField(
              decoration: InputDecoration(labelText: "苦労した点"),
              // 入力されたテキストの値を受け取る（valueが入力されたテキスト）
              onChanged: (value) {
                // データが変更したことを知らせる（画面を更新する）
                setState(() {
                  // データを変更
                  _difficulty = value;
                });
              },
            ),
            const SizedBox(height: 8),
            //そのほか感想・気分を入力
            TextField(
              decoration: InputDecoration(labelText: "その他感想・気分"),
              // 入力されたテキストの値を受け取る（valueが入力されたテキスト）
              onChanged: (value) {
                // データが変更したことを知らせる（画面を更新する）
                setState(() {
                  // データを変更
                  _mood = value;
                });
              },
            ),
            const SizedBox(height: 8),
            //リスト追加ボタン
            SizedBox(
              // 横幅いっぱいに広げる
              width: double.infinity,
              // リスト追加ボタン
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                onPressed: () {
                  if (_className != '' ||
                      _reason != '' ||
                      _learn != '' ||
                      _difficulty != '' ||
                      _mood != '') {
                    // Firestoreに保存する処理を追加
                    final doc = {
                      'className': _className,
                      'reason': _reason,
                      'learn': _learn,
                      'difficulty': _difficulty,
                      'mood': _mood,
                      'createdAt': FieldValue.serverTimestamp(),
                      'updatedAt': FieldValue.serverTimestamp(),
                    };
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(AuthService().currentUser?.uid)
                        .collection('journals')
                        .doc()
                        .set(doc)
                        .then((value) {
                          // 保存に成功した場合、home.dartに遷移する
                          Navigator.of(context).pop();
                        });
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                child: Text('記録する！', style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              // 横幅いっぱいに広げる
              width: double.infinity,
              // キャンセルボタン
              child: TextButton(
                // ボタンをクリックした時の処理
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => HomePage(title: widget.title),
                    ),
                  );
                },
                child: Text('キャンセル'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
