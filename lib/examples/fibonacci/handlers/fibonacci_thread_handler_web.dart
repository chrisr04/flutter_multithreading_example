import 'dart:js_interop';

import 'package:flutter_multithreading_example/examples/fibonacci/handlers/fibonacci_thread_handler.dart';
import 'package:flutter_multithreading_example/thread/implementations/web_worker.dart';

import 'package:web/web.dart';

@JS('self')
external DedicatedWorkerGlobalScope get self;

void main() {
  final worker = WebWorker(self, handler: FibonacciThreadHandler.handler);
  worker.run();
}
