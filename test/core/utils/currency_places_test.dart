import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/utils/currency_places.dart';

void main() {
  group('CurrencyPlaces', () {
    test('supports zero decimal places', () {
      expect(CurrencyPlaces.placesFor('JPY'), 0);
    });

    test('supports two decimal places', () {
      expect(CurrencyPlaces.placesFor('YER'), 2);
      expect(CurrencyPlaces.placesFor('USD'), 2);
      expect(CurrencyPlaces.placesFor('SAR'), 2);
    });

    test('supports three decimal places', () {
      expect(CurrencyPlaces.placesFor('KWD'), 3);
      expect(CurrencyPlaces.placesFor('BHD'), 3);
      expect(CurrencyPlaces.placesFor('OMR'), 3);
    });

    test('normalizes code and defaults unknown currencies to two places', () {
      expect(CurrencyPlaces.placesFor(' usd '), 2);
      expect(CurrencyPlaces.placesFor('XX'), 2);
      expect(CurrencyPlaces.placesFor(''), 2);
    });
  });
}
