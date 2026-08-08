import 'package:flutter_multithreading_example/thread/types/thread_types.dart';

abstract class Computable<M, R> {
  Computable(
    this.handler, {
    required this.workerPath,
    required this.debug,
    required this.debugName,
  });

  final ComputationHandler<M, R> handler;
  final String workerPath;
  final bool debug;
  final String debugName;

  bool get isRunning;

  Future<void> run();

  Future<R> compute(M message);

  Future<void> stop();
}
