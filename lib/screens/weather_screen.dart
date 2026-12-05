import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCity = ref.watch(selectedCityProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Forecast'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(weatherProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Select a City',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CitySelector(selectedCity: selectedCity),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      child: Column(
                        children: [
                          Text(
                            selectedCity.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 16),
                          weatherAsync.when(
                            skipLoadingOnRefresh: false,
                            loading: () => const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: CircularProgressIndicator(),
                            ),
                            data: (weather) => _WeatherDetails(weather: weather),
                            error: (error, _) => _WeatherError(
                              onRetry: () => ref.invalidate(weatherProvider),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: () => ref.invalidate(weatherProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CitySelector extends ConsumerWidget {
  final City selectedCity;

  const _CitySelector({required this.selectedCity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final city in supportedCities)
          ChoiceChip(
            label: Text(city.name),
            selected: city == selectedCity,
            onSelected: (_) =>
                ref.read(selectedCityProvider.notifier).selectCity(city),
          ),
      ],
    );
  }
}

class _WeatherDetails extends StatelessWidget {
  final Weather weather;

  const _WeatherDetails({required this.weather});

  @override
  Widget build(BuildContext context) {
    final _TemperatureAppearance appearance =
        _TemperatureAppearance.fromTemperature(weather.temperature);

    return Column(
      children: [
        Icon(
          appearance.icon,
          size: 64,
          color: appearance.color,
        ),
        const SizedBox(height: 8),
        Text(
          appearance.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: appearance.color,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${weather.temperature.toStringAsFixed(1)} °C',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.air, size: 20),
            const SizedBox(width: 6),
            Text(
              'Wind Speed: ${weather.windSpeed.toStringAsFixed(1)} km/h',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ],
    );
  }
}

class _WeatherError extends StatelessWidget {
  final VoidCallback onRetry;

  const _WeatherError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.wifi_off,
          size: 48,
          color: Colors.red,
        ),
        const SizedBox(height: 12),
        const Text(
          'Unable to load weather data.\nPlease check your internet connection.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.red,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}

class _TemperatureAppearance {
  final IconData icon;
  final Color color;
  final String label;

  const _TemperatureAppearance({
    required this.icon,
    required this.color,
    required this.label,
  });

  factory _TemperatureAppearance.fromTemperature(double temperature) {
    if (temperature >= 28) {
      return const _TemperatureAppearance(
        icon: Icons.wb_sunny,
        color: Colors.deepOrange,
        label: 'Hot',
      );
    }
    if (temperature >= 18) {
      return const _TemperatureAppearance(
        icon: Icons.wb_cloudy,
        color: Colors.teal,
        label: 'Mild',
      );
    }
    return const _TemperatureAppearance(
      icon: Icons.ac_unit,
      color: Colors.lightBlue,
      label: 'Cold',
    );
  }
}
