import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_campus_member4/models/weather_model.dart';
import 'package:smart_campus_member4/services/weather_service.dart';
import 'package:smart_campus_member4/screens/campus_info_screen.dart';

final fixture = <String, dynamic>{'current': <String, dynamic>{
  'temperature_2m': 22, 'relative_humidity_2m': 65,
  'apparent_temperature': 21.5, 'is_day': 1, 'weather_code': 2,
  'wind_speed_10m': 12, 'time': '2026-12-01T14:00',
}};
http.Response success() => http.Response(jsonEncode(fixture), 200);

void main() {
  test('parses integer and decimal values', () {
    final w = Weather.fromJson(fixture);
    expect(w.temperature, 22.0);
    expect(w.humidity, 65);
    expect(w.condition, 'Partly cloudy');
  });
  test('rejects malformed JSON structure', () {
    expect(() => Weather.fromJson({}), throwsFormatException);
  });
  test('fetches weather with required query parameters', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, 'api.open-meteo.com');
      expect(request.url.queryParameters['timezone'], 'Africa/Cairo');
      return success();
    });
    expect((await WeatherService(client: client).fetchWeather()).temperature, 22.0);
    client.close();
  });
  test('handles server errors', () async {
    final client = MockClient((_) async => http.Response('unavailable', 503));
    await expectLater(WeatherService(client: client).fetchWeather(), throwsA(isA<WeatherException>()));
    client.close();
  });
  test('handles invalid JSON', () async {
    final client = MockClient((_) async => http.Response('invalid', 200));
    await expectLater(WeatherService(client: client).fetchWeather(), throwsA(isA<WeatherException>()));
    client.close();
  });
  test('handles offline errors', () async {
    final client = MockClient((_) async => throw http.ClientException('offline'));
    await expectLater(WeatherService(client: client).fetchWeather(), throwsA(isA<WeatherException>()));
    client.close();
  });
  test('handles timeouts', () async {
    final pending = Completer<http.Response>();
    final client = MockClient((_) => pending.future);
    await expectLater(WeatherService(client: client, timeout: Duration.zero).fetchWeather(), throwsA(isA<WeatherException>()));
    pending.complete(success());
    client.close();
  });
  testWidgets('loading, success, and readable layout at large text size', (tester) async {
    final pending = Completer<http.Response>();
    final client = MockClient((_) => pending.future);
    await tester.pumpWidget(MaterialApp(builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(2)), child: child!),
      home: CampusInfoScreen(service: WeatherService(client: client))));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(success());
    await tester.pumpAndSettle();
    expect(find.text('22.0 °C'), findsOneWidget);
    expect(tester.takeException(), isNull);
    client.close();
  });
  testWidgets('offline error and successful retry', (tester) async {
    var attempts = 0;
    final client = MockClient((_) async {
      if (++attempts == 1) throw http.ClientException('offline');
      return success();
    });
    await tester.pumpWidget(MaterialApp(home: CampusInfoScreen(service: WeatherService(client: client))));
    await tester.pumpAndSettle();
    expect(find.text('Weather unavailable'), findsOneWidget);
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('22.0 °C'), findsOneWidget);
    client.close();
  });
}
