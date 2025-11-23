import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'map_page.dart';
import 'osm_map_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Kampus Locator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Position? _currentPos;
  bool _tracking = false;
  Stream<Position>? _posStream;

  // ---------------------------------------------------------
  // 🔵  EVENT LIST 
  // ---------------------------------------------------------
  final events = [
    {'title': 'Seminar AI', 'lat': -7.4246, 'lng': 109.2332},
    {'title': 'Job Fair', 'lat': -7.4261, 'lng': 109.2315},
    {'title': 'Expo UKM', 'lat': -7.4229, 'lng': 109.2350},
  ];

  double distanceM(Position me, Map e) => Geolocator.distanceBetween(
        me.latitude,
        me.longitude,
        e['lat'],
        e['lng'],
      );

  // ---------------------------------------------------------
  // 1) Get Current Location
  // ---------------------------------------------------------
  Future<void> _getCurrent() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("GPS belum aktif")),
      );
      return;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever ||
        perm == LocationPermission.denied) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() => _currentPos = pos);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Lokasi diperoleh: ${pos.latitude}, ${pos.longitude}"),
      ),
    );
  }

  // ---------------------------------------------------------
  // 2) Auto Tracking
  // ---------------------------------------------------------
  void _toggleTracking() {
    if (_tracking) {
      setState(() => _tracking = false);
      _posStream = null;
      return;
    }

    _posStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );

    _posStream!.listen((pos) {
      setState(() => _currentPos = pos);
    });

    setState(() => _tracking = true);
  }

  // ---------------------------------------------------------
  // UI HOME
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Event Kampus Locator"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Lokasi Saat Ini:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // ---------------------------------------------------------
              // Lokasi pengguna
              // ---------------------------------------------------------
              Text(
                _currentPos == null
                    ? "Belum ada lokasi"
                    : "${_currentPos!.latitude}, ${_currentPos!.longitude}",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 25),

              // ---------------------------------------------------------
              // EVENT LIST (tampil jika lokasi sudah ada)
              // ---------------------------------------------------------
              if (_currentPos != null) ...[
                const Text(
                  "Event Kampus Terdekat:",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  height: 200,
                  child: ListView(
                    children: events.map((e) {
                      final d = distanceM(_currentPos!, e);
                      return ListTile(
                        leading: const Icon(Icons.event),
                        title: Text(e['title'].toString()),
                        subtitle: Text("${d.toStringAsFixed(0)} meter dari Anda"),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),
              ],

              // ---------------------------------------------------------
              // Tombol fitur
              // ---------------------------------------------------------
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: _getCurrent,
                    icon: const Icon(Icons.my_location),
                    label: const Text("Get Current"),
                  ),
                  FilledButton.icon(
                    onPressed: _toggleTracking,
                    icon:
                        Icon(_tracking ? Icons.stop : Icons.play_arrow_rounded),
                    label: Text(
                        _tracking ? "Stop Tracking" : "Start Tracking"),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapPage()),
                    ),
                    icon: const Icon(Icons.map),
                    label: const Text("Google Maps"),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const OsmMapPage()),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text("OpenStreetMap"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
