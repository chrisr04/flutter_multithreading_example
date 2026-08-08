import 'dart:async';
import 'dart:isolate';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:flutter_multithreading_example/thread/contracts/computable.dart';
import 'package:web/web.dart';

class Thread<M, R> extends Computable<M, R> {
  Thread(
    super.handler, {
    required super.workerPath,
    super.debug = false,
    super.debugName = 'Worker',
  }) : assert(workerPath.isNotEmpty);

  Worker? _worker;
  bool _isRunning = false;
  final _tasks = <String, Completer<R>>{};

  @override
  bool get isRunning => _isRunning;

  @override
  Future<void> run() async {
    if (_isRunning) return;

    final scriptURL = workerPath.toJS;
    final options = debug ? WorkerOptions(name: debugName) : WorkerOptions();
    _worker = Worker(scriptURL, options);

    _worker?.onmessage =
        (MessageEvent event) {
          final data = event.data.dartify() as Map;
          final id = data[_idKey];
          final task = _tasks.remove(id);

          try {
            if (data.containsKey(_errorKey)) {
              final error = data[_errorKey];
              task?.completeError(RemoteError(error.toString(), ''));
            } else {
              final response = data[_responseKey] as R;
              task?.complete(response);
            }
          } catch (error) {
            task?.completeError(RemoteError(error.toString(), ''));
          }
        }.toJS;

    _isRunning = true;
  }

  @override
  Future<R> compute(M message) async {
    if (!_isRunning) await run();

    final id = window.crypto.randomUUID();
    final task = Completer<R>.sync();
    _tasks[id] = task;

    if (debug) debugPrint('[$debugName] message: ${message.toString()}');
    _worker?.postMessage({_idKey: id, _messageKey: message}.jsify());

    final response = await task.future.onError<RemoteError>((error, _) {
      if (debug) debugPrint('[$debugName] error: ${error.toString()}');
      throw error;
    });

    if (debug) debugPrint('[$debugName] response: ${response.toString()}');
    return response;
  }

  @override
  Future<void> stop() async {
    if (!_isRunning) return;
    _isRunning = false;
    _worker?.terminate();
    _worker = null;
    _tasks.clear();
  }

  static const _idKey = 'id';
  static const _messageKey = 'message';
  static const _responseKey = 'response';
  static const _errorKey = 'error';
}
