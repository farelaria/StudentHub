import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JadwalFormPage extends StatefulWidget {
  final DocumentSnapshot? existing;
  const JadwalFormPage({super.key, this.existing});

  @override
  State<JadwalFormPage> createState() => _JadwalFormPageState();
}

class _JadwalFormPageState extends State<JadwalFormPage> {
  String? selectedHari;
  String? selectedJam;
  String? selectedMapel;
  String? selectedKelas;
  String? selectedGuru;

  // --- DATA SOURCES ---
  final List<String> hariList = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat"];
  final Map<String, int> hariIndexMap = {
    "Senin": 1,
    "Selasa": 2,
    "Rabu": 3,
    "Kamis": 4,
    "Jumat": 5,
  };

  final List<String> jamBlocks = [
    "07:00 - 08:30",
    "08:30 - 10:00",
    "10:00 - 10:30 (Istirahat 1)",
    "10:30 - 12:00",
    "12:00 - 13:00 (Istirahat 2)",
    "13:00 - 14:30",
  ];

  // SUBJECT LISTS
  final List<String> mapelUmum = [
    "Pendidikan Agama",
    "PKn",
    "Bahasa Indonesia",
    "Bahasa Inggris",
    "Matematika Wajib",
    "Sejarah Indonesia",
    "Seni Budaya",
    "PJOK",
    "PKWU",
  ];
  final List<String> mapelIPA = [
    "Matematika Peminatan",
    "Fisika",
    "Kimia",
    "Biologi",
    "Informatika",
  ];
  final List<String> mapelIPS = [
    "Ekonomi",
    "Sosiologi",
    "Geografi",
    "Sejarah Peminatan",
  ];
  final List<String> mapelBahasa = [
    "Sastra Indonesia",
    "Sastra Inggris",
    "Bahasa Asing",
    "Antropologi",
  ];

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
    if (widget.existing != null) {
      final d = widget.existing!;
      selectedHari = d["hari"];
      selectedJam = d["jam"];
      selectedMapel = d["mapel"];
      selectedKelas = d["kelas"];
      selectedGuru = d["guru"];
    }
  }

  // --- SMART FILTER LOGIC ---
  Future<List<String>> loadGuruList(String? targetMapel) async {
    // 1. Fetch ALL teachers
    final snap = await FirebaseFirestore.instance
        .collection("users")
        .where("role", isEqualTo: "guru")
        .get();

    // 2. Filter in Memory (Smart Matching)
    return snap.docs
        .where((doc) {
          // If no subject selected or it's a break, show everyone (or none)
          if (targetMapel == null ||
              targetMapel == "-" ||
              targetMapel.contains("Istirahat"))
            return true;

          final guruBundle = (doc.data())["mapel"] as String?; // e.g., "MIPA"
          if (guruBundle == null) return false;

          // MAP BUNDLE TO SUBJECTS
          if (guruBundle == "MIPA") {
            return targetMapel.contains("Matematika") ||
                targetMapel == "Fisika" ||
                targetMapel == "Kimia" ||
                targetMapel == "Biologi" ||
                targetMapel == "Informatika";
          }
          if (guruBundle == "IPS") {
            return targetMapel.contains("Sejarah") ||
                targetMapel == "Sosiologi" ||
                targetMapel == "Geografi" ||
                targetMapel == "Ekonomi";
          }
          if (guruBundle == "Bahasa") {
            return targetMapel.contains("Bahasa") ||
                targetMapel.contains("Sastra") ||
                targetMapel.contains("Antropologi");
          }
          if (guruBundle == "Umum A") {
            // Agama, PKn, PJOK
            return targetMapel.contains("Agama") ||
                targetMapel == "PKn" ||
                targetMapel.contains("PJOK");
          }
          if (guruBundle == "Umum B") {
            // Seni, PKWU, Informatika (sometimes here too)
            return targetMapel.contains("Seni") || targetMapel.contains("PKWU");
          }
          return false; // No match found
        })
        .map((d) => d["email"] as String)
        .toList();
  }

  Future<void> save() async {
    if (selectedHari == null || selectedJam == null || selectedKelas == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lengkapi data jadwal")));
      return;
    }

    // --- COLLISION DETECTION ---
    if (selectedGuru != null && selectedGuru != "-") {
      final collisionQuery = await FirebaseFirestore.instance
          .collection("schedules")
          .where("guru", isEqualTo: selectedGuru)
          .where("hari", isEqualTo: selectedHari)
          .where("jam", isEqualTo: selectedJam)
          .get();

      if (collisionQuery.docs.isNotEmpty) {
        final collisionDoc = collisionQuery.docs.first;
        // Check if it's not the same doc we are editing
        if (widget.existing == null || collisionDoc.id != widget.existing!.id) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(
                "BENTROK! $selectedGuru mengajar di ${collisionDoc['kelas']} pada jam ini.",
              ),
            ),
          );
          return;
        }
      }
    }
    // ---------------------------

    final data = {
      "hari": selectedHari,
      "hariIndex": hariIndexMap[selectedHari],
      "jam": selectedJam,
      "mapel": selectedMapel ?? "-",
      "kelas": selectedKelas,
      "guru": selectedGuru ?? "-",
      "timestamp": FieldValue.serverTimestamp(),
    };

    if (widget.existing == null) {
      await FirebaseFirestore.instance.collection("schedules").add(data);
    } else {
      await widget.existing!.reference.update(data);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> deleteJadwal() async {
    if (widget.existing == null) return;
    await widget.existing!.reference.delete();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.existing != null;

    // Merge Subjects based on Class
    List<String> activeMapelList = [...mapelUmum];
    if (selectedKelas != null) {
      if (selectedKelas!.contains("IPA"))
        activeMapelList.addAll(mapelIPA);
      else if (selectedKelas!.contains("IPS"))
        activeMapelList.addAll(mapelIPS);
      else if (selectedKelas!.contains("Bahasa"))
        activeMapelList.addAll(mapelBahasa);
    }
    activeMapelList.sort();
    activeMapelList.insert(0, "-");
    activeMapelList.insert(1, "Istirahat 1");
    activeMapelList.insert(2, "Istirahat 2");

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Slot" : "Tambah Slot")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedKelas,
              decoration: const InputDecoration(
                labelText: "Kelas",
                border: OutlineInputBorder(),
              ),
              items: kelasList
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() {
                selectedKelas = v;
                selectedMapel = null;
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedHari,
              decoration: const InputDecoration(
                labelText: "Hari",
                border: OutlineInputBorder(),
              ),
              items: hariList
                  .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                  .toList(),
              onChanged: (v) => setState(() => selectedHari = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedJam,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: "Jam",
                border: OutlineInputBorder(),
              ),
              items: jamBlocks
                  .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                  .toList(),
              onChanged: (v) => setState(() => selectedJam = v),
            ),
            const SizedBox(height: 16),

            // MAPEL SELECTOR
            DropdownButtonFormField<String>(
              value: selectedMapel,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: "Mata Pelajaran",
                border: OutlineInputBorder(),
              ),
              items: activeMapelList
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => setState(() {
                selectedMapel = v;
                selectedGuru = null;
              }), // Reset teacher when mapel changes
            ),
            const SizedBox(height: 16),

            // GURU SELECTOR (Filtered)
            FutureBuilder<List<String>>(
              future: loadGuruList(selectedMapel),
              builder: (context, snap) {
                List<String> teachers = snap.data ?? [];
                if (!teachers.contains("-")) teachers.insert(0, "-");

                return DropdownButtonFormField<String>(
                  value: teachers.contains(selectedGuru) ? selectedGuru : null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: "Guru Pengampu",
                    border: OutlineInputBorder(),
                  ),
                  items: teachers
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => selectedGuru = v),
                );
              },
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: save,
                child: const Text("Simpan Jadwal"),
              ),
            ),

            if (isEdit)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextButton(
                  onPressed: deleteJadwal,
                  child: const Text(
                    "Hapus Slot",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
