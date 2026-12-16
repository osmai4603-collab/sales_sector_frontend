enum DecimalRounding { halfUp, truncate }

/// An exact decimal value represented as signed minor units and a scale.
///
/// This type never converts through `double`. Values parsed from API decimal
/// strings remain exact, and [minorUnits] is suitable for storage or transport.
class DecimalMoney {
  const DecimalMoney._(this.minorUnits, this.places);

  factory DecimalMoney.zero({int places = 2}) {
    _validatePlaces(places);
    return DecimalMoney._(BigInt.zero, places);
  }

  factory DecimalMoney.fromMinorUnits(
    BigInt minorUnits, {
    required int places,
  }) {
    _validatePlaces(places);
    return DecimalMoney._(minorUnits, places);
  }

  factory DecimalMoney.parse(
    String value, {
    int places = 2,
    DecimalRounding rounding = DecimalRounding.halfUp,
  }) {
    _validatePlaces(places);
    var normalized = value.trim();
    if (normalized.isEmpty) {
      throw const FormatException('Decimal value cannot be empty');
    }

    normalized = normalized
        .replaceAll('\u066B', '.')
        .replaceAllMapped(
          RegExp('[\u0660-\u0669]'),
          (match) => String.fromCharCode(
            match.group(0)!.codeUnitAt(0) - 0x0660 + 0x30,
          ),
        )
        .replaceAllMapped(
          RegExp('[\u06F0-\u06F9]'),
          (match) => String.fromCharCode(
            match.group(0)!.codeUnitAt(0) - 0x06F0 + 0x30,
          ),
        );

    final match = RegExp(r'^([+-]?)(\d*)(?:\.(\d*))?$').firstMatch(normalized);
    if (match == null || (match.group(2)!.isEmpty && match.group(3)!.isEmpty)) {
      throw FormatException('Invalid decimal value: $value');
    }

    final negative = match.group(1) == '-';
    final whole = match.group(2)!.isEmpty ? '0' : match.group(2)!;
    var fraction = match.group(3) ?? '';

    if (fraction.length > places) {
      if (rounding == DecimalRounding.truncate) {
        fraction = fraction.substring(0, places);
      } else {
        final kept = fraction.substring(0, places);
        final remainder = fraction.substring(places);
        var rounded = BigInt.parse(kept.isEmpty ? '0' : kept);
        if (remainder.isNotEmpty && int.parse(remainder.substring(0, 1)) >= 5) {
          rounded += BigInt.one;
        }
        final factor = _powerOfTen(places);
        var absolute = BigInt.parse(whole) * factor + rounded;
        if (negative) absolute = -absolute;
        return DecimalMoney._(absolute, places);
      }
    }

    if (fraction.length < places) {
      fraction = fraction.padRight(places, '0');
    }

    var absolute =
        BigInt.parse(whole) * _powerOfTen(places) +
        (fraction.isEmpty ? BigInt.zero : BigInt.parse(fraction));
    if (negative) absolute = -absolute;
    return DecimalMoney._(absolute, places);
  }

  final BigInt minorUnits;
  final int places;

  bool get isZero => minorUnits == BigInt.zero;
  bool get isNegative => minorUnits.isNegative;

  DecimalMoney operator +(DecimalMoney other) {
    final scale = places >= other.places ? places : other.places;
    final left = minorUnits * _powerOfTen(scale - places);
    final right = other.minorUnits * _powerOfTen(scale - other.places);
    return DecimalMoney._(left + right, scale);
  }

  DecimalMoney operator -(DecimalMoney other) {
    final scale = places >= other.places ? places : other.places;
    final left = minorUnits * _powerOfTen(scale - places);
    final right = other.minorUnits * _powerOfTen(scale - other.places);
    return DecimalMoney._(left - right, scale);
  }

  /// Exact product with a scale equal to the sum of both operands' scales.
  DecimalMoney multiply(DecimalMoney other) {
    final resultPlaces = places + other.places;
    _validatePlaces(resultPlaces);
    return DecimalMoney._(minorUnits * other.minorUnits, resultPlaces);
  }

  DecimalMoney multiplyByInt(int multiplier) {
    return DecimalMoney._(minorUnits * BigInt.from(multiplier), places);
  }

  DecimalMoney roundToPlaces(int targetPlaces) {
    _validatePlaces(targetPlaces);
    if (targetPlaces == places) return this;
    if (targetPlaces > places) {
      return DecimalMoney._(
        minorUnits * _powerOfTen(targetPlaces - places),
        targetPlaces,
      );
    }

    final divisor = _powerOfTen(places - targetPlaces);
    final absolute = minorUnits.abs();
    final quotient = absolute ~/ divisor;
    final remainder = absolute.remainder(divisor);
    final shouldRoundUp = remainder * BigInt.from(2) >= divisor;
    final rounded = shouldRoundUp ? quotient + BigInt.one : quotient;
    return DecimalMoney._(
      minorUnits.isNegative ? -rounded : rounded,
      targetPlaces,
    );
  }

  DecimalMoney maxZero() => isNegative ? zeroAt(places) : this;

  DecimalMoney zeroAt(int targetPlaces) {
    _validatePlaces(targetPlaces);
    return DecimalMoney._(BigInt.zero, targetPlaces);
  }

  bool operator <(DecimalMoney other) =>
      (_alignedForComparison(other).$1 < _alignedForComparison(other).$2);

  (BigInt, BigInt) _alignedForComparison(DecimalMoney other) {
    final scale = places >= other.places ? places : other.places;
    return (
      minorUnits * _powerOfTen(scale - places),
      other.minorUnits * _powerOfTen(scale - other.places),
    );
  }

  String toPlainString() {
    if (places == 0) return minorUnits.toString();

    final negative = minorUnits.isNegative;
    var absolute = minorUnits.abs();
    final factor = _powerOfTen(places);
    final whole = absolute ~/ factor;
    final fraction = (absolute.remainder(
      factor,
    )).toString().padLeft(places, '0');
    return '${negative ? '-' : ''}$whole.$fraction';
  }

  @override
  String toString() => toPlainString();

  @override
  bool operator ==(Object other) {
    if (other is! DecimalMoney) return false;
    final aligned = _alignedForComparison(other);
    return aligned.$1 == aligned.$2;
  }

  @override
  int get hashCode {
    const canonicalPlaces = 18;
    final minorUnitsAtCanonicalScale =
        minorUnits * _powerOfTen(canonicalPlaces - places);
    return minorUnitsAtCanonicalScale.hashCode;
  }

  static void _validatePlaces(int places) {
    if (places < 0 || places > 18) {
      throw ArgumentError.value(places, 'places', 'Must be between 0 and 18');
    }
  }

  static BigInt _powerOfTen(int places) => BigInt.from(10).pow(places);
}
