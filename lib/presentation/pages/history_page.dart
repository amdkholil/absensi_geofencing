import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../logic/attendance_bloc.dart';
import '../../models/attendance.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

  @override
  void initState() {
    super.initState();
    context.read<AttendanceBloc>().add(LoadAttendances());
  }

  Future<void> _exportToCSV(List<Attendance> attendances) async {
    List<List<dynamic>> rows = [];
    rows.add(["Nama", "Tanggal", "Waktu", "Latitude", "Longitude", "Jarak (m)"]);

    for (var a in attendances) {
      rows.add([
        a.name,
        DateFormat('yyyy-MM-dd').format(a.timestamp),
        DateFormat('HH:mm:ss').format(a.timestamp),
        a.latitude,
        a.longitude,
        a.distanceM.toStringAsFixed(1),
      ]);
    }

    String csvData = csv.encode(rows);
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/absensi_${DateTime.now().millisecondsSinceEpoch}.csv";
    final file = File(path);
    await file.writeAsString(csvData);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: 'Export Data Absensi',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Absensi"),
        actions: [
          BlocBuilder<AttendanceBloc, AttendanceState>(
            builder: (context, state) {
              if (state.attendances.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.download),
                onPressed: () => _exportToCSV(state.attendances),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<AttendanceBloc, AttendanceState>(
        builder: (context, state) {
          if (state.isLoading) return const Center(child: CircularProgressIndicator());
          if (state.attendances.isEmpty) {
            return const Center(child: Text("Belum ada data absensi"));
          }

          return ListView.builder(
            itemCount: state.attendances.length,
            itemBuilder: (context, index) {
              final a = state.attendances[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: FileImage(File(a.photoPath)),
                  ),
                  title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    "${DateFormat('dd MMM, HH:mm').format(a.timestamp)} • ${a.distanceM.toStringAsFixed(1)}m",
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.file(File(a.photoPath)),
                            const SizedBox(height: 16),
                            Text("Koordinat: ${a.latitude}, ${a.longitude}"),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
