import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clarith/screen/write_journal.dart';
import 'package:clarith/service/auth_service.dart';
import 'package:clarith/service/ai_service.dart';
import 'package:clarith/screen/detail.dart';

//myhomepage自体を作る（）
class HomePage extends StatefulWidget {
  //気にしなくて良い
  const HomePage({super.key, required this.title});
  //finalは変更不可ということ(つまりtitleの文字列は変更不可である)
  final String title;
  //このウィジェットに対応するStateクラスを作る
  @override
  State<HomePage> createState() => _HomePageState();
}

//プログラムの中枢。この内容をmyhomepageに渡す。
class _HomePageState extends State<HomePage> {
  //画面そのものを組み立てている設計図
  @override
  //画面を作るメソッド。setStateが呼ばれるたびに実行される。※build() は「描画するだけ関数」
  //contextは「今、自分がこのツリーのどの位置か」を示すノード。つまりウィジェットの居場所を示すピン
  Widget build(BuildContext context) {
    //Scaffoldは画面の骨組み
    return Scaffold(
      //上のバー
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        //widget は MyHomePage（StatefulWidget）
        //ユーザーのメールアドレスを表示
        title: Text(
          '${AuthService().currentUser?.email?.substring(0, 5)}のClarith(デモ版)',
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              // ログアウト後、ログイン画面に遷移
              Navigator.of(context).pushReplacementNamed('/');
            },
          ),
        ],
      ),
      //中央の内容
      body: Column(
        children: [
          FutureBuilder<String>(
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
          Expanded(
            // Firestoreからジャーナルのデータをリアルタイムで取得
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(AuthService().currentUser?.uid)
                  .collection('journals')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final journals = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: journals.length,
                    itemBuilder: (context, index) {
                      final journal = journals[index];
                      return ListTile(
                        title: Text(
                          DateFormat(
                            'yyyy/MM/dd',
                          ).format(journal['createdAt'].toDate()),
                        ),
                        subtitle: Text(journal['className'] ?? '無題'),
                        onTap: () {
                          // ジャーナルの詳細画面に遷移
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DetailPage(
                                className: journal['className'] ?? '無題',
                                reason: journal['reason'] ?? '',
                                learn: journal['learn'] ?? '',
                                difficulty: journal['difficulty'] ?? '',
                                mood: journal['mood'] ?? '',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                } else if (snapshot.hasError) {
                  return Center(child: Text('エラーが発生しました'));
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 入力画面に遷移
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => journalAddPage(title: 'ジャーナルを書く'),
            ),
          );
        },
        child: Icon(Icons.create),
      ),
    );
  }
}
