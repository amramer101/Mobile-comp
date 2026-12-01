class Weather {
  final double temperature, feelsLike, windSpeed;
  final int humidity, code;
  final bool isDay;
  final DateTime observedAt;
  const Weather({required this.temperature, required this.feelsLike,
    required this.windSpeed, required this.humidity, required this.code,
    required this.isDay, required this.observedAt});

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing current weather');
    }
    double number(String key) {
      final value = current[key];
      if (value is! num || !value.isFinite) {
        throw FormatException('Invalid weather field: $key');
      }
      return value.toDouble();
    }
    int integer(String key) {
      final value = number(key);
      if (value != value.roundToDouble()) throw FormatException('Invalid $key');
      return value.toInt();
    }
    final time = current['time'];
    final date = time is String ? DateTime.tryParse(time) : null;
    if (date == null) throw const FormatException('Invalid observation time');
    final humidity = integer('relative_humidity_2m');
    final day = integer('is_day');
    if (humidity < 0 || humidity > 100 || (day != 0 && day != 1)) {
      throw const FormatException('Invalid weather values');
    }
    return Weather(temperature: number('temperature_2m'),
      feelsLike: number('apparent_temperature'), windSpeed: number('wind_speed_10m'),
      humidity: humidity, code: integer('weather_code'), isDay: day == 1,
      observedAt: date);
  }

  String get condition => switch (code) {
    0 => 'Clear sky',
    1 => 'Mainly clear',
    2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    51 || 53 || 55 || 56 || 57 => 'Drizzle',
    61 || 63 || 65 || 66 || 67 => 'Rain',
    71 || 73 || 75 || 77 || 85 || 86 => 'Snow',
    80 || 81 || 82 => 'Rain showers',
    95 || 96 || 99 => 'Thunderstorm',
    _ => 'Unknown conditions',
  };
}
