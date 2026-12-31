import 'dart:math';

import 'clock.dart';

/// Makes identifiers that are unique per device without a round trip.
///
/// The idempotency key of a completion comes from here: it has to exist before
/// the first send attempt, because that is what makes a retry safe.
abstract interface class IdGenerator {
  String next(String prefix);
}

class RandomIdGenerator implements IdGenerator {
  RandomIdGenerator({Clock? clock, Random? random})
      : _clock = clock ?? DateTime.now,
        _random = random ?? Random.secure();

  final Clock _clock;
  final Random _random;

  @override
  String next(String prefix) {
    final String random = List<String>.generate(
      8,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return '${prefix}_${_clock().microsecondsSinceEpoch}_$random';
  }
}
