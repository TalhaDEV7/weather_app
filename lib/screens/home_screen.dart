import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final cityController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Load cached weather automatically when app opens
    Provider.of<WeatherProvider>(context, listen: false)
        .loadLastWeatherOnStartup();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        centerTitle: true,
        title: Consumer<WeatherProvider>(
          builder: (context, provider, _) {
            final iconCode = provider.weather?.weather?.first.icon ?? "01d";
            final iconUrl =
                "https://openweathermap.org/img/wn/$iconCode.png";

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  iconUrl,
                  width: 30,
                  height: 30,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.wb_sunny, color: Colors.white),
                ),
                const SizedBox(width: 10),
                const Text(
                  "Weather App",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: () =>
                Provider.of<WeatherProvider>(context, listen: false)
                    .getWeatherByLocation(),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SEARCH FIELD
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                hintText: "Search city...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () =>
                      provider.getWeather(cityController.text),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // RECENT SEARCHES
            if (provider.recentSearches.isNotEmpty) ...[
              const Text(
                "Recent Searches",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: provider.recentSearches.map((city) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        backgroundColor: Colors.white,
                        label: Text(city),
                        avatar: const Icon(Icons.location_city),
                        onPressed: () => provider.getWeather(city),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],

            const SizedBox(height: 20),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator()),

            if (provider.errorMessage != null)
              Center(
                child: Text(
                  provider.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            if (provider.weather != null)
              _buildWeatherUI(provider),
          ],
        ),
      ),
    );
  }

  // WEATHER UI
  Widget _buildWeatherUI(WeatherProvider provider) {
    final weather = provider.weather!;
    final iconCode = weather.weather?.first.icon ?? "01d";
    final iconUrl =
        "https://openweathermap.org/img/wn/$iconCode@2x.png";

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                weather.name ?? "",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Image.network(iconUrl, width: 100, height: 100),

              Text(
                "${weather.main?.temp?.round()}°C",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 50,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                weather.weather!.first.description ?? "",
                style: const TextStyle(
                    color: Colors.white70, fontSize: 18),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _infoCard(Icons.water_drop, "Humidity",
                "${weather.main?.humidity}%"),
            _infoCard(Icons.air, "Wind",
                "${weather.wind?.speed} m/s"),
          ],
        ),

        const SizedBox(height: 15),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _infoCard(Icons.speed, "Pressure",
                "${weather.main?.pressure} hPa"),
            _infoCard(Icons.cloud, "Cloudiness",
                "${weather.clouds?.all}%"),
          ],
        ),
      ],
    );
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Colors.blue),
            const SizedBox(height: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 5),
            Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
