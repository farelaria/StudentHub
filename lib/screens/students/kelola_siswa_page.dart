import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_service.dart';
import 'siswa_form_page.dart';
import 'admin_kenaikan_kelas_page.dart';

class KelolaSiswaPage extends StatelessWidget {
  const KelolaSiswaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Siswa"),
        actions: [
          // SHORTCUT TO PROMOTION PAGE
          IconButton(
            icon: const Icon(Icons.upgrade),
            tooltip: "Kenaikan Kelas",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminKenaikanKelasPage(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          // Go to Form in Create Mode
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SiswaFormPage()),
          );
        },
      ),
      body: StreamBuilder<List<StudentModel>>(
        stream: StudentService().getStudents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final students = snapshot.data ?? [];

          if (students.isEmpty) {
            return const Center(child: Text("Belum ada data siswa."));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final s = students[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Text(s.kelas), // Show Class in bubble
                ),
                title: Text("${s.nama} (${s.nis})"),
                subtitle: Text("${s.kelas} ${s.jurusan}"),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Go to Form in Edit Mode
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SiswaFormPage(existingModel: s),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
