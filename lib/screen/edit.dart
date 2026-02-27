//ジャーナルを編集するページ
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clarith/service/auth_service.dart';
import 'package:clarith/screen/home.dart';

class EditPage extends StatefulWidget {
  final String documentId;
  final String className;
  final String reason;
  final String learn;
  final String difficulty;
  final String mood;

  const EditPage({
    super.key,
    required this.documentId,
    required this.className,
    required this.reason,
    required this.learn,
    required this.difficulty,
    required this.mood,
  });

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late TextEditingController classNameController;
  late TextEditingController reasonController;
  late TextEditingController learnController;
  late TextEditingController difficultyController;
  late TextEditingController moodController;

  @override
  void initState() {
    super.initState();
    classNameController = TextEditingController(text: widget.className);
    reasonController = TextEditingController(text: widget.reason);
    learnController = TextEditingController(text: widget.learn);
    difficultyController = TextEditingController(text: widget.difficulty);
    moodController = TextEditingController(text: widget.mood);
  }

  @override
  void dispose() {
    classNameController.dispose();
    reasonController.dispose();
    learnController.dispose();
    difficultyController.dispose();
    moodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('ジャーナルの編集'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: classNameController,
              decoration: InputDecoration(labelText: '授業名'),
            ),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(labelText: '理由'),
            ),
            TextField(
              controller: learnController,
              decoration: InputDecoration(labelText: '学んだこと'),
            ),
            TextField(
              controller: difficultyController,
              decoration: InputDecoration(labelText: '苦労したこと'),
            ),
            TextField(
              controller: moodController,
              decoration: InputDecoration(labelText: '気分'),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final doc = {
                  'className': classNameController.text,
                  'reason': reasonController.text,
                  'learn': learnController.text,
                  'difficulty': difficultyController.text,
                  'mood': moodController.text,
                  //日にちは変えない
                  'updatedAt': FieldValue.serverTimestamp(),
                };
                // 編集内容をFirestoreに保存する
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(AuthService().currentUser?.uid)
                    .collection('journals')
                    .doc(widget.documentId)
                    .set(doc, SetOptions(merge: true));
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => HomePage(title: 'ジャーナル一覧'),
                  ),
                );
              },
              child: Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}
