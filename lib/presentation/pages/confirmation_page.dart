import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../models/attendance.dart';
import '../../logic/attendance_bloc.dart';

class ConfirmationPage extends StatelessWidget {
  final String name;
  final Position position;
  final double distanceM;
  final String photoPath;

  const ConfirmationPage({
    super.key,
    required this.name,
    required this.position,
    required this.distanceM,
    required this.photoPath,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedTime = DateFormat('dd MMM yyyy, HH:mm').format(now);

    return Scaffold(
      appBar: AppBar(title: const Text("Konfirmasi Absen")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 400,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: FileImage(File(photoPath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              formattedTime,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              "Jarak: ${distanceM.toStringAsFixed(1)}m dari lokasi",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("ULANGI"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final attendance = Attendance(
                        name: name,
                        timestamp: now,
                        latitude: position.latitude,
                        longitude: position.longitude,
                        photoPath: photoPath,
                        distanceM: distanceM,
                      );
                      context.read<AttendanceBloc>().add(AddAttendance(attendance));
                      
                      // Go back to home
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Absensi berhasil disimpan")),
                      );
                    },
                    child: const Text("SIMPAN"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
