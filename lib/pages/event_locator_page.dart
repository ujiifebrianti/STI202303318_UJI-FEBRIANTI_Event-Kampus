import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class EventLocatorPage extends StatefulWidget {
  const EventLocatorPage({super.key});

  @override
  State<EventLocatorPage> createState() => _EventLocatorPageState();
}

class _EventLocatorPageState extends State<EventLocatorPage> {
  String _locationMessage = "Tekan tombol untuk mengambil lokasi";

  // Cek izin lokasi
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Cek apakah GPS nyala
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error("GPS tidak aktif");
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error("Izin lokasi ditolak");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error("Izin lokasi ditolak permanen");
    }

    return await Geolocator.getCurrentPosition();
  }

  // Ambil lokasi
  void _getLocation() async {
    try {
      Position pos = await _determinePosition();
      setState(() {
        _locationMessage =
            "Latitude: ${pos.latitude}\nLongitude: ${pos.longitude}";
      });
    } catch (e) {
      setState(() {
        _locationMessage = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Event Kampus Locator")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_locationMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _getLocation,
                child: const Text("Ambil Lokasi Saat Ini"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
