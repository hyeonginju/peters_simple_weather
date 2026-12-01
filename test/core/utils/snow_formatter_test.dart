import 'package:flutter_test/flutter_test.dart';
import 'package:peters_simple_weather/core/utils/snow_formatter.dart';

void main() {
  test('0.5cm 미만 합계는 기상청 표기 그대로', () {
    expect(formatSnowCm(0.25), '0.5cm 미만');
  });

  test('0.5cm 이상은 소수 한 자리 cm', () {
    expect(formatSnowCm(0.5), '0.5cm');
    expect(formatSnowCm(3.25), '3.3cm');
  });
}
