enum SkyCondition { clear, partlyCloudy, cloudy }

enum PrecipitationType { none, rain, rainAndSnow, snow, shower }

SkyCondition skyConditionFromCode(String code) {
  switch (code) {
    case '1':
      return SkyCondition.clear;
    case '3':
      return SkyCondition.partlyCloudy;
    case '4':
      return SkyCondition.cloudy;
    default:
      return SkyCondition.clear;
  }
}

/// PTY 코드 → 강수형태. 단기예보는 0~4, 초단기실황/초단기예보는 0~3과 5~7을 쓴다
/// (5 빗방울, 6 빗방울눈날림, 7 눈날림). 5~7을 빠뜨리면 눈날림이 '강수 없음'으로
/// 떨어져 눈이 오는데도 맑음/흐림 아이콘이 떴다 — 가까운 형태로 묶어 표시한다.
PrecipitationType precipitationTypeFromCode(String code) {
  switch (code) {
    case '1':
    case '5':
      return PrecipitationType.rain;
    case '2':
    case '6':
      return PrecipitationType.rainAndSnow;
    case '3':
    case '7':
      return PrecipitationType.snow;
    case '4':
      return PrecipitationType.shower;
    default:
      return PrecipitationType.none;
  }
}

/// One row of KMA's flat, category-based forecast response
/// (e.g. `{category: "TMP", fcstDate: "20260619", fcstTime: "1400", fcstValue: "24"}`).
class KmaForecastItem {
  final String category;
  final String fcstDate;
  final String fcstTime;
  final String fcstValue;

  const KmaForecastItem({
    required this.category,
    required this.fcstDate,
    required this.fcstTime,
    required this.fcstValue,
  });
}

/// Mutable, partially-filled hourly slot produced by grouping
/// [KmaForecastItem]s before [WeatherInterpolator] fills in defaults.
class HourlyForecastDraft {
  final DateTime time;
  double? temperature;
  SkyCondition? sky;
  PrecipitationType? precipitationType;
  double? precipitationAmount;
  /// SNO(1시간 신적설, cm).
  double? snowAmount;
  int? precipitationProbability;

  HourlyForecastDraft({required this.time});
}
