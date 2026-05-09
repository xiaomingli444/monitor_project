import 'package:flutter/material.dart';

import './app.dart';
import './loading.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AppMonitor',
      theme: ThemeData(
        primaryColor: const Color(0xff303030),
        scaffoldBackgroundColor: const Color(0xFFebebeb),
        cardColor: const Color(0xff393a3f),
      ),

      routes: <String, WidgetBuilder>{ // 路由
        "app": (BuildContext context) => const App()
      },

      home: LoadingPage(),
    );
  }
}
