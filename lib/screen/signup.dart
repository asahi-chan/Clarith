import 'package:clarith/screen/terms.dart';
import 'package:flutter/material.dart';
import 'package:clarith/service/auth_service.dart';
import 'package:clarith/screen/home.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

//loginpage自体を作る（）
class SignupPage extends StatefulWidget {
  //気にしなくて良い
  const SignupPage({super.key, required this.title});
  //finalは変更不可ということ(つまりtitleの文字列は変更不可である)
  final String title;
  //このウィジェットに対応するStateクラスを作る
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  String email = "";
  String password = "";

  String infoText = "";

  final authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: "メールアドレス"),
                onChanged: (value) {
                  setState(() {
                    email = value;
                  });
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "パスワード"),
                obscureText: true,
                onChanged: (value) {
                  setState(() {
                    password = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final UserCredential userCredential = await authService
                        .signUp(email, password);

                    //firestoreにユーザー情報を保存
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(AuthService().currentUser?.uid)
                        .set({'email': email, 'createdAt': Timestamp.now()});

                    setState(() {
                      infoText = "登録完了:${userCredential.user?.email}";
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HomePage(title: 'ログイン完了'),
                        ),
                      );
                    });
                  } catch (e) {
                    setState(() {
                      infoText = "登録失敗：${e.toString()}";
                    });
                  }
                },
                child: Text("登録する"),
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
              const SizedBox(height: 8),
              Text(infoText),
            ],
          ),
        ),
      ),
    );
  }
}
