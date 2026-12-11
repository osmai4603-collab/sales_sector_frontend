/// Small, dependency-free helpers shared by the generated models.
///
/// The sales backend is a Go service. Some modules expose `snake_case` JSON
/// (the ones with explicit `json` tags) while older modules still serialise the
/// exported Go field names (`PascalCase`). Every model therefore reads both
/// spellings so a payload can be consumed regardless of which module produced
/// it.
library;

Map<String, dynamic> jsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Expected a JSON object, got ${value.runtimeType}');
}

Map<String, dynamic>? optionalJsonMap(dynamic value) {
  if (value == null) return null;
  if (value is Map && value.isEmpty) return null;
  return jsonMap(value);
}

List<Map<String, dynamic>> jsonMapList(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

List<String> jsonStringList(dynamic value) {
  if (value is! List) return const [];
  return value.map((item) => item.toString()).toList(growable: false);
}

dynamic pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key) && json[key] != null) {
      return json[key];
    }
  }
  return null;
}

String stringValue(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  final value = pick(json, keys);
  if (value == null) return fallback;
  return value.toString();
}

String? optionalString(Map<String, dynamic> json, List<String> keys) {
  final value = pick(json, keys);
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

int intValue(Map<String, dynamic> json, List<String> keys, {int fallback = 0}) {
  final value = pick(json, keys);
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double doubleValue(
  Map<String, dynamic> json,
  List<String> keys, {
  double fallback = 0,
}) {
  final value = pick(json, keys);
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

bool boolValue(
  Map<String, dynamic> json,
  List<String> keys, {
  bool fallback = false,
}) {
  final value = pick(json, keys);
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final text = value.toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
  }
  return fallback;
}

DateTime? dateTimeValue(Map<String, dynamic> json, List<String> keys) {
  final value = pick(json, keys);
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}

/// Exact decimals are transported as strings by the API contract. Decimal
/// fields are kept as strings so no precision is lost on the client.
String decimalValue(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '0',
}) {
  final value = pick(json, keys);
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? optionalDecimalValue(Map<String, dynamic> json, List<String> keys) {
  final value = pick(json, keys);
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String formatApiDate(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-$month-$day';
}

String formatApiDateTime(DateTime value) => value.toUtc().toIso8601String();
