import '../../domain/currency_code.dart';

/// `CurrencyCode`: Bam=1, Eur=2.
CurrencyCode currencyCodeFromJson(Object? value) {
  final code = value is num ? value.toInt() : int.parse(value as String);
  return switch (code) {
    1 => CurrencyCode.bam,
    2 => CurrencyCode.eur,
    _ => throw FormatException('Nepoznat CurrencyCode: $value'),
  };
}
