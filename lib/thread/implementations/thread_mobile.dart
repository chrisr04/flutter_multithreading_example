import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter_multithreading_example/thread/contracts/computable.dart';
import 'package:flutter_multithreading_example/thread/types/thread_types.dart';
import 'package:uuid/uuid.dart';

class Thread<M, R> extends Computable<M, R> {
  Thread(
    super.handler, {
    required super.workerPath,
    super.debug = false,
    super.debugName = 'Isolate',
  });

  ReceivePort? _receivePort;
  SendPort? _sendPort;
  bool _isRunning = false;
  final _tasks = <String, Completer<R>>{};

  static const _uuid = Uuid();
  static const _stopCommand = 'stop';

  @override
  bool get isRunning => _isRunning;

  @override
  Future<void> run() async {
    if (_isRunning) return;

    final connection = Completer<SendPort>.sync();

    _receivePort = ReceivePort();
    _receivePort?.listen((data) {
      if (data is SendPort) {
        connection.complete(data);
      } else {
        final (id, response) = data as (String, dynamic);
        final task = _tasks.remove(id);

        if (response is RemoteError) {
          task?.completeError(response);
        } else {
          task?.complete(response);
        }
      }
    });

    try {
      final entryPoint = _isolateEntryPoint<M, R>;
      final initalMessage = (_receivePort!.sendPort, handler);
      await Isolate.spawn(entryPoint, initalMessage, debugName: debugName);
    } catch (e) {
      _receivePort?.close();
    }

    _sendPort = await connection.future;
    _isRunning = true;
  }

  @override
  Future<R> compute(M message) async {
    if (!_isRunning) await run();

    final id = _uuid.v4();
    final task = Completer<R>.sync();
    _tasks[id] = task;

    if (debug) debugPrint('[$debugName] message: ${message.toString()}');
    _sendPort?.send((id, message));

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
    _sendPort?.send(_stopCommand);
    _sendPort = null;
    _receivePort?.close();
    _receivePort = null;
    _tasks.clear();
  }

  static void _isolateEntryPoint<M, R>(
    (SendPort, ComputationHandler<M, R>) connectionData,
  ) {
    final (sendPort, handler) = connectionData;
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    receivePort.listen((data) async {
      if (data == _stopCommand) {
        receivePort.close();
        return;
      }

      final (id, message) = data as (String, dynamic);

      try {
        final response = await handler(message);
        sendPort.send((id, response));
      } catch (error) {
        sendPort.send((id, RemoteError(error.toString(), '')));
      }
    });
  }
}
