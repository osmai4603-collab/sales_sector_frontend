import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/core/widgets/sales_monetary_field.dart';

void main() {
  test('derives zero decimal places from JPY', () {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    final field = SalesMonetaryField(controller: controller, currency: 'JPY');
    expect(field.effectiveDecimalPlaces, 0);
  });

  test('derives two decimal places from SAR', () {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    final field = SalesMonetaryField(
      controller: controller,
      currencyCode: 'SAR',
    );
    expect(field.effectiveDecimalPlaces, 2);
  });

  test('derives three decimal places from KWD', () {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    final field = SalesMonetaryField(
      controller: controller,
      currencyCode: 'KWD',
    );
    expect(field.effectiveDecimalPlaces, 3);
  });

  test('explicit decimalPlaces remains a compatibility override', () {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    final field = SalesMonetaryField(
      controller: controller,
      currency: 'JPY',
      decimalPlaces: 2,
    );
    expect(field.effectiveDecimalPlaces, 2);
  });
}
