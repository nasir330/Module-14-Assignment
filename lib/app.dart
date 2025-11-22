
import 'package:class_3/crude.dart';
import 'package:flutter/material.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Module 14|API Call",
      debugShowCheckedModeBanner: false,
      home: CRUD(),
    );
  }
}
