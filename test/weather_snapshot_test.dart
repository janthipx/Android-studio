
import 'package:flutter_test/flutter_test.dart';
import 'package:activity_weather/models/weather_snapshot.dart';

void main() {
  test('Reject JSON when main.temp is missing', () {
    final invalidJson = {
      'coord': {
        'lat': 14.9736,
        'lon': 102.0831,
      },
      'main': {
        'humidity': 70,
      },
      'weather': [
        {
          'description': 'overcast clouds',
        }
      ],
      'dt': 1797485834,
    };

    expect(
      () => WeatherSnapshot.fromJson(invalidJson),
      throwsFormatException,
    );
  });
}
