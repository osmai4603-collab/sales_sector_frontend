/// Exact decimal places supported for currencies used by the application.
///
/// Unknown three-letter currency codes intentionally fall back to 2 places,
/// matching the ISO 4217 convention for most fiat currencies. Callers should
/// add an explicit entry when a new currency requires 0 or 3 places.
class CurrencyPlaces {
  const CurrencyPlaces._();

  static int placesFor(String currencyCode) {
    final code = currencyCode.trim().toUpperCase();
    if (code.length != 3) return 2;

    if (_zeroPlaceCurrencies.contains(code)) return 0;
    if (_threePlaceCurrencies.contains(code)) return 3;
    return 2;
  }

  static const _zeroPlaceCurrencies = {'JPY'};

  static const _threePlaceCurrencies = {'BHD', 'KWD', 'OMR', 'TND'};
}
