import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_multithreading_example/thread/thread.dart';

Future<Map> _decodeJson(String json) async {
  return jsonDecode(json);
}

void main() {
  late Thread<String, Map> thread;

  setUpAll(() {
    thread = Thread(_decodeJson, workerPath: '');
  });

  tearDown(() {
    thread.stop();
  });

  test('Should response a valid Json when compute method is called', () async {
    // Arrange
    const json = '{"name":"Jhon", "lastName":"Doe"}';
    final expectedJson = {'name': 'Jhon', 'lastName': 'Doe'};

    // Act
    final result = await thread.compute(json);

    //Assert
    expect(result, equals(expectedJson));
  });

  test('Should throws a RemoteError when compute is failed', () async {
    // Arrange
    const badJson = '{"name":"Jhon", "lastName":"Doe"';

    // Assert
    expect(
      () async => await thread.compute(badJson),
      throwsA(isA<RemoteError>()),
    );
  });

  test('isRunning is true when run method is called', () async {
    // Act
    await thread.run();

    expect(thread.isRunning, isTrue);
  });

  test('isRunning is false when stop method is called', () async {
    // Act
    await thread.run();
    expect(thread.isRunning, isTrue);

    await thread.stop();
    expect(thread.isRunning, isFalse);
  });
}
