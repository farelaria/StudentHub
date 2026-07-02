import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'guru_input_nilai_form_page.dart';

class GuruListSiswaNilaiPage extends StatelessWidget {
  final String kelas; // This comes in as "X IPA"
  final String mapel;

  const GuruListSiswaNilaiPage({
    super.key,
    required this.kelas,
    required this.mapel,
  });

  @override
  Widget build(BuildContext context) {
    // 1. SPLIT THE STRING "X IPA" -> ["X", "IPA"]
    // This fixes the mismatch
    List<String> parts = kelas.split(" ");
    String gradeLevel = parts[0]; // "X"
    String major = parts.length > 1 ? parts[1] : ""; // "IPA"

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Daftar Siswa", style: TextStyle(fontSize: 18)),
            Text("$kelas • $mapel", style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
      // 2. UPDATED QUERY: Filter by BOTH 'kelas' AND 'jurusan'
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("students")
            .where("kelas", isEqualTo: gradeLevel) // Filter "X"
            .where("jurusan", isEqualTo: major) // Filter "IPA"
            .orderBy("nama") // Sort alphabetically
            .snapshots(),
        builder: (context, studentSnap) {
          if (studentSnap.hasError) {
            return Center(child: Text("Error: ${studentSnap.error}"));
          }
          if (studentSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = studentSnap.data!.docs;

          if (students.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 60, color: Colors.grey),
                  const SizedBox(height: 10),
                  Text("Tidak ada siswa di kelas $kelas"),
                  const SizedBox(height: 5),
                  // Debug hint to ensure you know why
                  Text(
                    "(Cari: Kelas=$gradeLevel, Jurusan=$major)",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // 3. INNER STREAM: Get existing grades
          // Note: Grades store "kelas" as "X IPA" (combined) for simplicity,
          // so this query remains correct.
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("grades")
                .where("kelas", isEqualTo: kelas) // Grades use "X IPA"
                .where("mapel", isEqualTo: mapel)
                .snapshots(),
            builder: (context, gradeSnap) {
              Set<String> gradedStudentIds = {};
              if (gradeSnap.hasData) {
                for (var doc in gradeSnap.data!.docs) {
                  gradedStudentIds.add(doc["studentId"]);
                }
              }

              return ListView.separated(
                itemCount: students.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final s = students[index];
                  final String studentId = s.id;
                  final String nama = s["nama"];
                  final String nis = s["nis"];

                  final bool isGraded = gradedStudentIds.contains(studentId);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: isGraded
                          ? Colors.green.shade100
                          : Colors.grey.shade200,
                      child: Icon(
                        isGraded ? Icons.check : Icons.person,
                        color: isGraded ? Colors.green : Colors.grey,
                      ),
                    ),
                    title: Text(
                      nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("NIS: $nis"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isGraded)
                          const Text(
                            "Sudah Dinilai",
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else
                          const Text(
                            "Belum Dinilai",
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GuruInputNilaiFormPage(
                            studentId: studentId,
                            studentName: nama,
                            kelas: kelas, // Pass "X IPA" to store in grade
                            mapel: mapel,
                          ),
                        ),
                      );
                    },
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
