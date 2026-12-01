/// 적설(cm) 표시 문자열. SNO의 "0.5cm 미만"은 0.25로 파싱되므로, 0.5cm 미만
/// 합계는 숫자 대신 기상청 표기 그대로 "0.5cm 미만"으로 보여준다.
String formatSnowCm(double cm) => cm < 0.5 ? '0.5cm 미만' : '${cm.toStringAsFixed(1)}cm';
