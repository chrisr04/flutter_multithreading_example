import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:flutter_multithreading_example/thread/contracts/web_worker_entry_point.dart';

class WebWorker<M, R> extends WebWorkerEntryPoint<M, R> {
  WebWorker(super.self, {required super.handler});

  @override
  void run() {
    self.onmessage =
        (MessageEvent event) {
          final args = event.data.dartify() as Map;
          _handleMessage(args);
        }.toJS;
  }

  @override
  void stop() => self.close();

  Future<void> _handleMessage(Map args) async {
    final id = args[_idKey];
    try {
      final message = args[_messageKey];
      final response = await handler(message);
      self.postMessage({_idKey: id, _responseKey: response}.jsify());
    } catch (error) {
      self.postMessage({_idKey: id, _errorKey: error}.jsify());
    }
  }

  static const _idKey = 'id';
  static const _messageKey = 'message';
  static const _responseKey = 'response';
  static const _errorKey = 'error';
}
