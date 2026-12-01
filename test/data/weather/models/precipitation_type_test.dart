import 'package:flutter_test/flutter_test.dart';
import 'package:peters_simple_weather/data/weather/models/kma_forecast_item.dart';

void main() {
  group('precipitationTypeFromCode', () {
    test('단기예보 코드 0~4', () {
      expect(precipitationTypeFromCode('0'), PrecipitationType.none);
      expect(precipitationTypeFromCode('1'), PrecipitationType.rain);
      expect(precipitationTypeFromCode('2'), PrecipitationType.rainAndSnow);
      expect(precipitationTypeFromCode('3'), PrecipitationType.snow);
      expect(precipitationTypeFromCode('4'), PrecipitationType.shower);
    });

    test('초단기 코드 5 빗방울 / 6 빗방울눈날림 / 7 눈날림도 강수로 본다', () {
      expect(precipitationTypeFromCode('5'), PrecipitationType.rain);
      expect(precipitationTypeFromCode('6'), PrecipitationType.rainAndSnow);
      expect(precipitationTypeFromCode('7'), PrecipitationType.snow);
    });
  });
}
