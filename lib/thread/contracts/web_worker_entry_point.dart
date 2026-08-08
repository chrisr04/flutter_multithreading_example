import 'package:flutter_multithreading_example/thread/types/thread_types.dart';
import 'package:web/web.dart';

abstract class WebWorkerEntryPoint<M, R> {
  WebWorkerEntryPoint(this.self, {required this.handler});

  final DedicatedWorkerGlobalScope self;
  final ComputationHandler<M, R> handler;

  void run();

  void stop();
}
