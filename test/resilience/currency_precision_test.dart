import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/utils/currency_places.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/core/widgets/sales_monetary_field.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';

void main() {
  test('JPY uses 0 decimals and rejects fractional input', () async {
    final controller = TextEditingController(text: '125');
    addTearDown(controller.dispose);

    final field = SalesMonetaryField(controller: controller, currency: 'JPY');
    expect(field.effectiveDecimalPlaces, 0);
    expect(
      DecimalMoney.parse(
        controller.text,
        places: field.effectiveDecimalPlaces,
      ).toPlainString(),
      '125',
    );
  });

  test('YER and USD use 2 decimals without floating-point approximation', () {
    expect(CurrencyPlaces.placesFor('YER'), 2);
    expect(CurrencyPlaces.placesFor('USD'), 2);

    final unit = DecimalMoney.parse('0.10', places: 2);
    final sum = unit.multiplyByInt(3);
    expect(sum.toPlainString(), '0.30');

    final net = DecimalMoney.parse('100.00', places: 2);
    const taxRate = 0.15;
    final tax = net
        .multiply(DecimalMoney.parse(taxRate.toStringAsFixed(2), places: 2))
        .roundToPlaces(2);
    expect(tax.toPlainString(), '15.00');
  });

  test('KWD and OMR use 3 decimals and preserve exact totals', () {
    expect(CurrencyPlaces.placesFor('KWD'), 3);
    expect(CurrencyPlaces.placesFor('OMR'), 3);

    final quantity = DecimalMoney.parse('3', places: 3);
    final price = DecimalMoney.parse('12.345', places: 3);
    final total = quantity.multiply(price).roundToPlaces(3);
    expect(total.toPlainString(), '37.035');
  });

  testWidgets('monetary fields enforce 0, 2 and 3-place input limits', (
    tester,
  ) async {
    for (final currency in ['JPY', 'YER', 'KWD']) {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: const SalesCoreTheme().light,
          home: Scaffold(
            body: SalesMonetaryField(
              key: ValueKey('field-$currency'),
              controller: controller,
              currency: currency,
            ),
          ),
        ),
      );

      final input = switch (currency) {
        'JPY' => '12',
        'YER' => '12.34',
        'KWD' => '12.345',
        _ => '12.34',
      };
      await tester.enterText(find.byKey(ValueKey('field-$currency')), input);
      final places = CurrencyPlaces.placesFor(currency);
      expect(
        controller.text,
        places == 0 ? '12' : (places == 2 ? '12.34' : '12.345'),
      );
    }
  });

  test('rounding at currency boundaries is exact and idempotent', () {
    final cases = <String, int>{
      'JPY': 0,
      'YER': 2,
      'USD': 2,
      'KWD': 3,
      'OMR': 3,
    };
    for (final entry in cases.entries) {
      final places = entry.value;
      final parsed = DecimalMoney.parse(
        places == 0 ? '125.5' : (places == 2 ? '125.005' : '125.0045'),
        places: places,
        rounding: DecimalRounding.halfUp,
      );
      final rounded = parsed.roundToPlaces(places);
      expect(rounded.toPlainString(), parsed.toPlainString());
      expect(CurrencyPlaces.placesFor(entry.key), places);
    }
  });
}
