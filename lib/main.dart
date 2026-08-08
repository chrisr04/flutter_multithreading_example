import 'package:flutter/material.dart';
import 'package:flutter_multithreading_example/examples/fibonacci/fibonacci_example_page.dart';
import 'package:flutter_multithreading_example/examples/pdf_generator/pdf_generator_example_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HomePage());
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          spacing: 16.0,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => FibonacciExamplePage(),
                  ),
                );
              },
              child: Text('Ejemplo fibonacci'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PdfGeneratorExamplePage(),
                  ),
                );
              },
              child: Text('Ejemplo Pdf'),
            ),
          ],
        ),
      ),
    );
  }
}
