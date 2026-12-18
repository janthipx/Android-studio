import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:activity_weather/data/weather_api.dart';

void main() {
  test('HTTP 401 should throw HttpException', () async {
    final mockClient = MockClient((request) async {
      return http.Response('{"cod":401,"message":"Invalid API key"}', 401);
    });

    final api = WeatherApi(client: mockClient);

    expect(
      () => api.fetch(
        latitude: 14.9736,
        longitude: 102.0831,
        apiKey: 'invalid-test-key',
      ),
      throwsA(isA<HttpException>()),
    );

    api.close();
  });

  test('HTTP 429 should throw HttpException', () async {
    final mockClient = MockClient((request) async {
      return http.Response('{"cod":429,"message":"Too many requests"}', 429);
    });

    final api = WeatherApi(client: mockClient);

    expect(
      () => api.fetch(
        latitude: 14.9736,
        longitude: 102.0831,
        apiKey: 'test-api-key',
      ),
      throwsA(isA<HttpException>()),
    );

    api.close();
  });

  test('Request should timeout after 10 seconds', () async {
    final mockClient = MockClient((request) async {
      await Future<void>.delayed(const Duration(seconds: 11));

      return http.Response('{}', 200);
    });

    final api = WeatherApi(client: mockClient);

    expect(
      () => api.fetch(
        latitude: 14.9736,
        longitude: 102.0831,
        apiKey: 'test-api-key',
      ),
      throwsA(isA<TimeoutException>()),
    );

    api.close();
  });

  test('Network error should throw SocketException', () async {
    final mockClient = MockClient((request) async {
      throw const SocketException('No internet connection');
    });

    final api = WeatherApi(client: mockClient);

    expect(
      () => api.fetch(
        latitude: 14.9736,
        longitude: 102.0831,
        apiKey: 'test-api-key',
      ),
      throwsA(isA<SocketException>()),
    );

    api.close();
  });
}
