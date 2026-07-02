import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _controller = TextEditingController();

  final String apiKey = 'PUT_YOUR_REAL_KEY_HERE';
  // أضف هذا هنا
  final Map<String, String> jordanCities = {
    "عمان": "Amman",
    "الزرقاء": "Zarqa",
    "إربد": "Irbid",
    "اربد": "Irbid",
    "العقبة": "Aqaba",
    "البلقاء": "Balqa",
    "السلط": "As Salt",
    "الكرك": "Karak",
    "معان": "Ma'an",
    "المفرق": "Mafraq",
    "جرش": "Jerash",
    "عجلون": "Ajloun",
    "الطفيلة": "Tafilah",
    "مادبا": "Madaba",
  };

  // باقي المتغيرات...

  String cityName = '';
  double? temperature;
  String? description;
  String? iconCode;
  bool isLoading = false;
  String? errorMsg;

  Future<void> fetchWeather(String city) async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    city = city.trim();

    if (jordanCities.containsKey(city)) {
      city = jordanCities[city]!;
    }

    print(city);

    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          cityName = data['name'];
          temperature = data['main']['temp'].toDouble();
          description = data['weather'][0]['description'];
          iconCode = data['weather'][0]['icon'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMsg = 'City not found. Try again.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Error: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Widget _buildWeatherIcon(String? icon) {
    if (icon == null) return const SizedBox();

    final imageUrl = 'https://openweathermap.org/img/wn/$icon@4x.png';

    return Image.network(
      imageUrl,
      width: 130,
      height: 130,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.wb_sunny,
        size: 100,
        color: Colors.amber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
        child: Column(
          children: [
            // Search Bar
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Enter city name',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    if (_controller.text.trim().isNotEmpty) {
                      fetchWeather(_controller.text.trim());
                    }
                  },
                ),
                border: const OutlineInputBorder(),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  fetchWeather(value.trim());
                }
              },
            ),

            const SizedBox(height: 60),

            // Weather Result
            if (isLoading)
              const CircularProgressIndicator()
            else if (errorMsg != null)
              Text(
                errorMsg!,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              )
            else if (cityName.isNotEmpty)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  _buildWeatherIcon(iconCode),
                  const SizedBox(height: 20),
                  Text(
                    cityName,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${temperature?.toStringAsFixed(1)} °C',
                    style: const TextStyle(
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    description ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }
}
