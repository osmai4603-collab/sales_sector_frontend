import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';

void main() {
  group('DecimalMoney', () {
    test('parses API decimal strings exactly', () {
      expect(
        DecimalMoney.parse('12500.25', places: 2).toPlainString(),
        '12500.25',
      );
      expect(DecimalMoney.parse('-0.01', places: 2).toPlainString(), '-0.01');
      expect(DecimalMoney.parse('٠.٥', places: 2).toPlainString(), '0.50');
    });

    test('adds and subtracts with aligned scales', () {
      final sum =
          DecimalMoney.parse('10.10', places: 2) +
          DecimalMoney.parse('2.005', places: 3);
      expect(sum.places, 3);
      expect(sum.toPlainString(), '12.105');

      final difference =
          DecimalMoney.parse('10.00', places: 2) -
          DecimalMoney.parse('10.25', places: 2);
      expect(difference.toPlainString(), '-0.25');
    });

    test('multiplies without binary floating point', () {
      final quantity = DecimalMoney.parse('10', places: 2);
      final price = DecimalMoney.parse('125.25', places: 2);
      expect(quantity.multiply(price).toPlainString(), '1252.5000');
    });

    test('calculates discount and tax exactly', () {
      final net = DecimalMoney.parse('100.00', places: 2);
      final discount = DecimalMoney.parse('15.00', places: 2);
      final discounted = (net - discount).maxZero();
      final taxRate = DecimalMoney.parse('0.05', places: 2);
      final tax = discounted.multiply(taxRate).roundToPlaces(2);
      final total = discounted + tax;

      expect(discounted.toPlainString(), '85.00');
      expect(tax.toPlainString(), '4.25');
      expect(total.toPlainString(), '89.25');
    });

    test('rounds half up and supports truncate', () {
      expect(
        DecimalMoney.parse(
          '1.005',
          places: 2,
          rounding: DecimalRounding.halfUp,
        ).toPlainString(),
        '1.01',
      );
      expect(
        DecimalMoney.parse(
          '1.009',
          places: 2,
          rounding: DecimalRounding.truncate,
        ).toPlainString(),
        '1.00',
      );
    });

    test('handles negative and zero values', () {
      expect(DecimalMoney.parse('-1.25', places: 2).isNegative, isTrue);
      expect(DecimalMoney.zero(places: 2).isZero, isTrue);
      expect(DecimalMoney.parse('-0.01', places: 2).maxZero().isZero, isTrue);
    });

    test('supports minor units directly', () {
      final money = DecimalMoney.fromMinorUnits(BigInt.from(12345), places: 3);
      expect(money.toPlainString(), '12.345');
    });

    test('rejects result scales outside the supported range', () {
      final money = DecimalMoney.parse('1', places: 18);
      expect(
        () => money.multiply(DecimalMoney.parse('1', places: 1)),
        throwsArgumentError,
      );
      expect(() => money.zeroAt(-1), throwsArgumentError);
      expect(() => money.zeroAt(19), throwsArgumentError);
    });
  });
}
