import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'guru_list_siswa_nilai_page.dart';

class GuruPilihKelasPage extends StatefulWidget {
  const GuruPilihKelasPage({super.key});

  @override
  State<GuruPilihKelasPage> createState() => _GuruPilihKelasPageState();
}

class _GuruPilihKelasPageState extends State<GuruPilihKelasPage> {
  String? selectedKelas;
  String? selectedMapel;
  bool isLoading = true;
  List<String> availableMapel = [];

  final List<String> kelasList = [
    "X IPA",
    "X IPS",
    "X Bahasa",
    "XI IPA",
    "XI IPS",
    "XI Bahasa",
    "XII IPA",
    "XII IPS",
    "XII Bahasa",
  ];

  @override
  void initState() {
    super.initState();
    _loadTeacherSpecialization();
  }

  Future<void> _loadTeacherSpecialization() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    var doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    if (doc.exists) {
      String? bundle = doc.data()?['mapel'];
      if (bundle != null) {
        setState(() {
          availableMapel = _decodeBundle(bundle);
          isLoading = false;
        });
      }
    }
  }

  // 🛠️ FIXED LOGIC FOR GURU UMUM A vs B
  List<String> _decodeBundle(String bundle) {
    if (bundle.contains("MIPA")) {
      return [
        "Matematika Peminatan",
        "Fisika",
        "Kimia",
        "Biologi",
        "Matematika Wajib",
      ];
    } else if (bundle.contains("IPS")) {
      return [
        "Sejarah Peminatan",
        "Geografi",
        "Sosiologi",
        "Ekonomi",
        "Sejarah Indonesia",
      ];
    } else if (bundle.contains("Bahasa")) {
      return [
        "Bahasa Indonesia",
        "Bahasa Inggris",
        "Sastra Indonesia",
        "Sastra Inggris",
        "Antropologi",
        "Bahasa Asing",
      ];
    }
    // ✅ UMUM A
    else if (bundle == "Umum A") {
      return ["Pendidikan Agama", "PKn", "PJOK"];
    }
    // ✅ UMUM B (Seni, PKWU, Informatika)
    else if (bundle == "Umum B") {
      return ["Seni Budaya", "PKWU", "Informatika"];
    }
    // Fallback for old broken data (Treat just "Umum" as A)
    else if (bundle == "Umum") {
      return ["Pendidikan Agama", "PKn", "PJOK"];
    }

    return [];
  }

  void _goToStudentList() {
    if (selectedKelas == null || selectedMapel == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GuruListSiswaNilaiPage(
          kelas: selectedKelas!,
          mapel: selectedMapel!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🌑 Dark Mode Check
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Input Nilai")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Mulai Penilaian",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Pilih kelas dan mata pelajaran yang akan dinilai.",
                  ),
                  const SizedBox(height: 30),

                  DropdownButtonFormField<String>(
                    value: selectedKelas,
                    dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                    decoration: const InputDecoration(
                      labelText: "Pilih Kelas",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.class_),
                    ),
                    items: kelasList
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedKelas = v),
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    value: selectedMapel,
                    dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                    decoration: const InputDecoration(
                      labelText: "Pilih Mata Pelajaran",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.book),
                    ),
                    items: availableMapel
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedMapel = v),
                  ),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed:
                          (selectedKelas != null && selectedMapel != null)
                          ? _goToStudentList
                          : null,
                      child: const Text("Lanjut ke Daftar Siswa"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
