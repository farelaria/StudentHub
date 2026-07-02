import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminKenaikanKelasPage extends StatefulWidget {
  const AdminKenaikanKelasPage({super.key});

  @override
  State<AdminKenaikanKelasPage> createState() => _AdminKenaikanKelasPageState();
}

class _AdminKenaikanKelasPageState extends State<AdminKenaikanKelasPage> {
  String selectedCurrentKelas = "X";
  String targetKelas = "XI";

  // Set of IDs to EXCLUDE (students who fail/stay behind)
  Set<String> excludedStudentIds = {};

  void _updateTargetKelas(String current) {
    setState(() {
      selectedCurrentKelas = current;
      if (current == "X")
        targetKelas = "XI";
      else if (current == "XI")
        targetKelas = "XII";
      else if (current == "XII")
        targetKelas = "Alumni";
      excludedStudentIds.clear();
    });
  }

  Future<void> processPromotion(List<QueryDocumentSnapshot> docs) async {
    // 1. Filter out excluded students
    final studentsToPromote = docs
        .where((d) => !excludedStudentIds.contains(d.id))
        .toList();
    if (studentsToPromote.isEmpty) return;

    bool confirm =
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Konfirmasi Kenaikan"),
            content: Text(
              "Naikkan ${studentsToPromote.length} siswa ke $targetKelas?\n(${excludedStudentIds.length} siswa tinggal kelas)",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Ya"),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    // 2. Batch Update
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in studentsToPromote) {
      batch.update(doc.reference, {"kelas": targetKelas});
    }

    await batch.commit();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Kenaikan kelas berhasil!")));
    setState(() => excludedStudentIds.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kenaikan Kelas Massal")),
      body: Column(
        children: [
          // HEADER
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<String>(
                  value: selectedCurrentKelas,
                  items: const [
                    DropdownMenuItem(value: "X", child: Text("Dari Kelas X")),
                    DropdownMenuItem(value: "XI", child: Text("Dari Kelas XI")),
                    DropdownMenuItem(
                      value: "XII",
                      child: Text("Dari Kelas XII"),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) _updateTargetKelas(v);
                  },
                ),
                const Icon(Icons.arrow_forward),
                Text(
                  "Ke $targetKelas",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("students")
                  .where("kelas", isEqualTo: selectedCurrentKelas)
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData)
                  return const Center(child: CircularProgressIndicator());
                final docs = snap.data!.docs;

                if (docs.isEmpty)
                  return const Center(
                    child: Text("Tidak ada siswa di kelas ini"),
                  );

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final d = docs[index];
                    final isPromoted = !excludedStudentIds.contains(d.id);

                    return CheckboxListTile(
                      title: Text(d["nama"]),
                      subtitle: Text(d["jurusan"]),
                      value: isPromoted,
                      activeColor: Colors.green,
                      secondary: isPromoted
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : const Icon(Icons.cancel, color: Colors.red),
                      onChanged: (val) {
                        setState(() {
                          if (val == true)
                            excludedStudentIds.remove(d.id);
                          else
                            excludedStudentIds.add(d.id);
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),

          // BUTTON
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection("students")
                      .where("kelas", isEqualTo: selectedCurrentKelas)
                      .get()
                      .then((snap) => processPromotion(snap.docs));
                },
                child: const Text("PROSES SEMUA"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
