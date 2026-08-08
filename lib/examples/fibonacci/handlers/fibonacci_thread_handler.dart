abstract class FibonacciThreadHandler {
  static Future<int> handler(int n) async {
    return _fibonacci(n);
  }

  static int _fibonacci(int n) {
    if (n <= 1) return n;
    return _fibonacci(n - 1) + _fibonacci(n - 2);
  }
}
