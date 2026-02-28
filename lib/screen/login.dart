import 'package:clarith/screen/home.dart';
import 'package:clarith/screen/terms.dart';
import 'package:clarith/service/auth_service.dart';
import 'package:clarith/screen/signup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

//loginpage自体を作る（）
class LoginPage extends StatefulWidget {
  //気にしなくて良い
  const LoginPage({super.key, required this.title});
  //finalは変更不可ということ(つまりtitleの文字列は変更不可である)
  final String title;
  //このウィジェットに対応するStateクラスを作る
  @override
  State<LoginPage> createState() => _LoginPageState();
}

//プログラムの中枢。この内容をmyhomepageに渡す。
class _LoginPageState extends State<LoginPage> {
  String loginEmail = "";
  String loginPassword = "";

  String infoText = "";

  final authService = AuthService();

  //画面そのものを組み立てている設計図
  @override
  //画面を作るメソッド。setStateが呼ばれるたびに実行される。※build() は「描画するだけ関数」
  Widget build(BuildContext context) {
    //Scaffoldは画面の骨組み
    return Scaffold(
      //上のバー
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        //widget は MyAuthPage（StatefulWidget）
        title: Text(widget.title),
      ),
      //中央の内容
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          //縦方向にウィジェットを並べる※Column（縦に並べる）
          //childは中にウィジェットを1つだけ入れる。childrenは中にウィジェットを複数入れる
          child: Column(
            children: [
              //ログイン用のフォーム
              TextFormField(
                decoration: const InputDecoration(labelText: "メールアドレス"),
                onChanged: (value) {
                  setState(() {
                    loginEmail = value;
                  });
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "パスワード"),
                obscureText: true,
                onChanged: (value) {
                  setState(() {
                    loginPassword = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final UserCredential userCredential = await authService
                        .signIn(loginEmail, loginPassword);
                    setState(() {
                      infoText = "ログイン完了:${userCredential.user?.email}";
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomePage(title: 'ログイン完了'),
                        ),
                      );
                    });
                  } catch (e) {
                    setState(() {
                      infoText = "ログイン失敗：${e.toString()}";
                    });
                  }
                },
                child: Text("ログイン"),
              ),
              const SizedBox(height: 8),
              //会員登録画面へのボタン
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignupPage(title: "会員登録"),
                    ),
                  );
                },
                child: Text("アカウントを作成"),
              ),
              const SizedBox(height: 8),
              //利用規約
              TextButton(
                onPressed: () {
                  //利用規約画面に遷移
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TermsPage(title: '利用規約'),
                    ),
                  );
                },
                child: Text("利用規約", style: TextStyle(color: Colors.brown)),
              ),
              Text(infoText),
            ],
          ),
        ),
      ),
    );
  }
}
