import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GuruFormPage extends StatefulWidget {
  final DocumentSnapshot doc; // We only edit existing teachers

  const GuruFormPage({super.key, required this.doc});

  @override
  State<GuruFormPage> createState() => _GuruFormPageState();
}

class _GuruFormPageState extends State<GuruFormPage> {
  String? selectedBundle;

  // Same bundles as Register Page
  final List<String> teacherBundles = [
    "MIPA",
    "IPS",
    "Bahasa",
    "Umum A",
    "Umum B",
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill existing data
    var data = widget.doc.data() as Map<String, dynamic>;
    selectedBundle = data['mapel']; // e.g. "MIPA"
  }

  Future<void> save() async {
    await widget.doc.reference.update({"mapel": selectedBundle});
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Data Guru Diupdate")));
    }
  }

  Future<void> deleteGuru() async {
    // Note: This deletes from Firestore, but Auth account remains until next login failure.
    // For a school project, this is acceptable.
    bool confirm =
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Hapus Guru?"),
            content: const Text("Akses guru ini akan dicabut."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  "Hapus",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      await widget.doc.reference.delete();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    var data = widget.doc.data() as Map<String, dynamic>;
    String email = data['email'] ?? "-";

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Data Guru")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.person, size: 80, color: Colors.blue),
            const SizedBox(height: 10),
            Text(
              email,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            DropdownButtonFormField<String>(
              value: teacherBundles.contains(selectedBundle)
                  ? selectedBundle
                  : null,
              decoration: const InputDecoration(
                labelText: "Spesialisasi (Bundle)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.work),
              ),
              items: teacherBundles
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (v) => setState(() => selectedBundle = v),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: save,
                child: const Text("Simpan Perubahan"),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: deleteGuru,
              child: const Text(
                "Hapus Guru",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
