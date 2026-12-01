import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class CampusInfoScreen extends StatefulWidget {
  final WeatherService service;
  const CampusInfoScreen({super.key, this.service = const WeatherService()});
  @override
  State<CampusInfoScreen> createState() => _CampusInfoScreenState();
}

class _CampusInfoScreenState extends State<CampusInfoScreen> {
  Weather? _weather;
  String? _error;
  bool _loading = true;
  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final weather = await widget.service.fetchWeather();
      if (!mounted) return;
      setState(() { _weather = weather; _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _weather = null;
        _loading = false;
        _error = error is WeatherException ? error.message : 'Unable to load weather. Please try again.';
      });
    }
  }

  IconData _weatherIcon(Weather w) {
    if (w.code == 0) return w.isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round;
    if (w.code <= 3) return Icons.cloud_outlined;
    if (w.code == 45 || w.code == 48) return Icons.cloud_queue;
    if (w.code >= 95) return Icons.thunderstorm_outlined;
    if ((w.code >= 71 && w.code <= 77) || w.code == 85 || w.code == 86) return Icons.ac_unit;
    return Icons.water_drop_outlined;
  }

  Widget _metric(BuildContext context, IconData icon, String label, String value) => Card(
    elevation: 0,
    color: Theme.of(context).colorScheme.surfaceVariant,
    child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
      Icon(icon), const SizedBox(width: 16), Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label),
          Text(value, style: Theme.of(context).textTheme.titleLarge)]))])),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final w = _weather;
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Info'), actions: [
        IconButton(tooltip: 'Refresh weather', onPressed: _loading ? null : _fetch,
          icon: const Icon(Icons.refresh))]),
      body: SafeArea(child: RefreshIndicator(onRefresh: () async { if (!_loading) await _fetch(); },
        child: ListView(physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20), children: [
            Text('CAMPUS WEATHER', style: theme.textTheme.labelLarge?.copyWith(color: colors.primary)),
            const SizedBox(height: 8),
            Text('Alexandria University', style: theme.textTheme.headlineSmall),
            const Text('Alexandria, Egypt'), const SizedBox(height: 24),
            if (_loading) const Padding(padding: EdgeInsets.all(32), child: Column(children: [
              CircularProgressIndicator(semanticsLabel: 'Loading weather'), SizedBox(height: 16), Text('Loading weather…')])),
            if (!_loading && _error != null) Card(child: Padding(padding: const EdgeInsets.all(24),
              child: Column(children: [Icon(Icons.cloud_off, size: 48, color: colors.error),
                const SizedBox(height: 12), Text('Weather unavailable', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8), Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 20), FilledButton.icon(onPressed: _fetch,
                  icon: const Icon(Icons.refresh), label: const Text('Retry'))]))),
            if (!_loading && w != null) ...[
              Card(elevation: 0, color: colors.primaryContainer, child: Padding(
                padding: const EdgeInsets.all(24), child: Column(children: [
                  Icon(_weatherIcon(w), size: 64, color: colors.onPrimaryContainer),
                  const SizedBox(height: 12),
                  Text('${w.temperature.toStringAsFixed(1)} °C', textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(color: colors.onPrimaryContainer)),
                  Text(w.condition, textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(color: colors.onPrimaryContainer)),
                ]))),
              const SizedBox(height: 12),
              _metric(context, Icons.thermostat, 'Feels like', '${w.feelsLike.toStringAsFixed(1)} °C'),
              _metric(context, Icons.water_drop_outlined, 'Humidity', '${w.humidity}%'),
              _metric(context, Icons.air, 'Wind speed', '${w.windSpeed.toStringAsFixed(1)} km/h'),
              const SizedBox(height: 16),
              Text('Weather valid at ${w.observedAt.toIso8601String().substring(0, 16).replaceFirst('T', ' ')} (Cairo time)',
                style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            Text('Weather data: Open-Meteo (open-meteo.com). Internet required for live weather.',
              style: theme.textTheme.bodySmall),
          ]))),
    );
  }
}
