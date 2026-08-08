import 'package:flutter/material.dart';
import 'package:flutter_multithreading_example/examples/fibonacci/handlers/fibonacci_thread_handler.dart';
import 'package:flutter_multithreading_example/thread/thread.dart';

class FibonacciExamplePage extends StatefulWidget {
  const FibonacciExamplePage({super.key});

  @override
  State<FibonacciExamplePage> createState() => _FibonacciExamplePageState();
}

class _FibonacciExamplePageState extends State<FibonacciExamplePage> {
  bool _showLoading = false;
  int? _fibonacciResult;

  final _fibonacciThread = Thread(
    FibonacciThreadHandler.handler,
    workerPath: './workers/fibonacci.js',
    debug: true,
    debugName: 'FibonacciThread',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fibonacci')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton(
              onPressed: _onPressed,
              child: Text('Calcular fibonnaci'),
            ),
            SizedBox(height: 16.0),
            if (_showLoading)
              CircularProgressIndicator()
            else if (_fibonacciResult != null)
              Text(_fibonacciResult!.toString()),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fibonacciThread.stop();
    super.dispose();
  }

  Future<void> _onPressed() async {
    setState(() {
      _showLoading = true;
      _fibonacciResult = null;
    });

    _fibonacciResult = await _fibonacciThread.compute(50);

    setState(() {
      _showLoading = false;
    });
  }
}
