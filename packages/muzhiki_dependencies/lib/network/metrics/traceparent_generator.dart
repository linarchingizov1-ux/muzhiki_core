import 'dart:math';

/// traceparent по стандарту W3C Trace Context, 00-traceId-parentId-01 формат
class TraceparentGenerator {
  const TraceparentGenerator._();

  static const headerName = 'traceparent';

  static final _random = Random.secure();

  static String generate() {
    final traceId = _randomHex(16);
    final parentId = _randomHex(8);
    return '00-$traceId-$parentId-01';
  }

  static String _randomHex(int bytes) {
    final values = List.generate(bytes, (_) => _random.nextInt(256));
    if (values.every((value) => value == 0)) return _randomHex(bytes);

    return values
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
  }
}
