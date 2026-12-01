import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);
  @override
  String toString() => message;
}

class WeatherService {
  final http.Client? client;
  final Duration timeout;
  const WeatherService({this.client, this.timeout = const Duration(seconds: 12)});
  static final endpoint = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '31.2001', 'longitude': '29.9187',
    'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m',
    'temperature_unit': 'celsius', 'wind_speed_unit': 'kmh', 'timezone': 'Africa/Cairo',
  });

  Future<Weather> fetchWeather() async {
    final activeClient = client ?? http.Client();
    try {
      final response = await activeClient.get(endpoint).timeout(timeout);
      if (response.statusCode != 200) {
        throw WeatherException('Weather service unavailable (HTTP ${response.statusCode}). Please try again.');
      }
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) throw const FormatException('Invalid response');
      return Weather.fromJson(json);
    } on TimeoutException {
      throw const WeatherException('The request timed out. Check your connection and try again.');
    } on http.ClientException {
      throw const WeatherException('Could not connect. Check your internet connection and try again.');
    } on FormatException {
      throw const WeatherException('The weather service returned invalid data. Please try again.');
    } finally {
      if (client == null) activeClient.close();
    }
  }
}
