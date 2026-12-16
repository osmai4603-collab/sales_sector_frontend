import '../../core/utils/decimal_money.dart';

DecimalMoney decimalFromApi(String? value, {int places = 2}) {
  if (value == null || value.trim().isEmpty) {
    return DecimalMoney.zero(places: places);
  }
  return DecimalMoney.parse(value, places: places);
}

String decimalToApi(DecimalMoney value) => value.toPlainString();

DateTime? dateFromApi(DateTime? value) => value?.toUtc();
