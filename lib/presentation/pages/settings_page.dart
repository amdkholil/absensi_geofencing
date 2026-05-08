import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../logic/settings_bloc.dart';
import '../../models/app_settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late double _lat;
  late double _lng;
  late double _radius;
  final _radiusController = TextEditingController();
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsBloc>().state.settings!;
    _lat = settings.latTarget;
    _lng = settings.lngTarget;
    _radius = settings.radiusM;
    _radiusController.text = _radius.toString();
  }

  void _save() {
    final newSettings = AppSettings(
      latTarget: _lat,
      lngTarget: _lng,
      radiusM: double.tryParse(_radiusController.text) ?? 100.0,
    );
    context.read<SettingsBloc>().add(UpdateSettings(newSettings));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pengaturan berhasil disimpan")),
    );
  }

  Future<void> _moveToCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        _mapController.move(LatLng(position.latitude, position.longitude), 15);
        setState(() {
          _lat = position.latitude;
          _lng = position.longitude;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mendapatkan lokasi: $e")),
        );
      }
    }
  }

  void _zoom(double delta) {
    _mapController.move(_mapController.camera.center, _mapController.camera.zoom + delta);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pengaturan Geofencing"),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Tentukan Lokasi Absen",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Tap pada peta untuk memindahkan titik lokasi",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(_lat, _lng),
                        initialZoom: 15,
                        onTap: (tapPosition, point) {
                          setState(() {
                            _lat = point.latitude;
                            _lng = point.longitude;
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.absensi_geofencing',
                        ),
                        CircleLayer(
                          circles: [
                            CircleMarker(
                              point: LatLng(_lat, _lng),
                              radius: double.tryParse(_radiusController.text) ?? _radius,
                              useRadiusInMeter: true,
                              color: Colors.blue.withValues(alpha: 0.3),
                              borderColor: Colors.blue,
                              borderStrokeWidth: 2,
                            ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(_lat, _lng),
                              width: 40,
                              height: 40,
                              child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FloatingActionButton.small(
                            heroTag: "zoom_in",
                            onPressed: () => _zoom(1),
                            backgroundColor: Colors.white,
                            child: const Icon(Icons.add, color: Colors.blue),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            heroTag: "zoom_out",
                            onPressed: () => _zoom(-1),
                            backgroundColor: Colors.white,
                            child: const Icon(Icons.remove, color: Colors.blue),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            heroTag: "center_map",
                            onPressed: _moveToCurrentLocation,
                            backgroundColor: Colors.white,
                            child: const Icon(Icons.my_location, color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _radiusController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Radius Absen (Meter)",
                border: OutlineInputBorder(),
                suffixText: "meter",
              ),
              onChanged: (value) {
                setState(() {}); // Refresh circle on map
              },
            ),
            const SizedBox(height: 10),
            Text("Koordinat: ${_lat.toStringAsFixed(6)}, ${_lng.toStringAsFixed(6)}"),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _save,
              child: const Text("SIMPAN PENGATURAN"),
            ),
          ],
        ),
      ),
    );
  }
}
