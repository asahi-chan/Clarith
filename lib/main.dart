import 'package:clarith/screen/login.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:clarith/screen/home.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ClarithApp());
}

// アプリ全体の設定（テーマ・最初の画面）を行うクラス
class ClarithApp extends StatelessWidget {
  //気にしなくて良い
  const ClarithApp({super.key});
  //画面をどう作るかを定義する(buildを呼び出している)
  @override
  Widget build(BuildContext context) {
    //Material Design を使ったアプリですよ、という宣言
    return MaterialApp(
      title: 'Clarith',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        textTheme: GoogleFonts.notoSansJpTextTheme(),
      ),
      //routeの最初の画面を指定
      initialRoute: '/',
      routes: {'/': (context) => const AuthGate()},
    );
  }
}

//ログイン状態で分岐するゲート画面
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ログイン済みならhome.dartへ
        if (snapshot.hasData) {
          return const HomePage(title: 'Clarith(デモ版)');
        }

        // 未ログインならlogin.dartへ
        return const LoginPage(title: 'Clarith(デモ版) ログイン');
      },
    );
  }
}
