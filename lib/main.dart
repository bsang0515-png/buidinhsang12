import 'package:flutter/material.dart';
import 'login.dart';

void main() => runApp(SquidJumpApp());

class SquidJumpApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Squid Jump',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const LoginScreen(), // 👈 Mở login trước
    );
  }
}
