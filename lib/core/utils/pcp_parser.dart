/// Parses KMA's PCP (precipitation amount) field, which arrives as
/// inconsistent Korean string literals instead of a plain number.
///
/// Examples: "강수없음" -> 0.0, "1mm 미만" -> 0.5, "30~50mm" -> 40.0 (avg),
/// "50mm 이상" -> 50.0 (extracted from the literal, not hardcoded).
double parsePrecipitationAmount(String raw) => _parseKmaAmount(raw, noneLiteral: '강수없음');

/// Parses KMA's SNO (1시간 신적설, cm) field. Same literal style as PCP:
/// "적설없음" -> 0.0, "0.5cm 미만" -> 0.25 (half the bound), "1.0cm" -> 1.0,
/// "5.0cm 이상" -> 5.0.
double parseSnowAmount(String raw) => _parseKmaAmount(raw, noneLiteral: '적설없음');

double _parseKmaAmount(String raw, {required String noneLiteral}) {
  final value = raw.trim();

  if (value == noneLiteral || value == '0' || value.isEmpty) {
    return 0.0;
  }
  if (value.contains('미만')) {
    // "1mm 미만" → 0.5, "0.5cm 미만" → 0.25: 경계값의 절반.
    final bound = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(value);
    return bound == null ? 0.5 : double.parse(bound.group(1)!) / 2;
  }

  final rangeMatch = RegExp(r'(\d+(?:\.\d+)?)\s*~\s*(\d+(?:\.\d+)?)').firstMatch(value);
  if (rangeMatch != null) {
    final low = double.parse(rangeMatch.group(1)!);
    final high = double.parse(rangeMatch.group(2)!);
    return (low + high) / 2;
  }

  final numberMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(value);
  if (numberMatch != null) {
    return double.parse(numberMatch.group(1)!);
  }

  return 0.0;
}
