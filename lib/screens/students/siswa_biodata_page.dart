import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class SiswaBiodataPage extends StatefulWidget {
  const SiswaBiodataPage({super.key});

  @override
  State<SiswaBiodataPage> createState() => _SiswaBiodataPageState();
}

class _SiswaBiodataPageState extends State<SiswaBiodataPage> {
  final namaController = TextEditingController();
  final nisController = TextEditingController();

  bool loading = true;
  bool firstTimeSetup = false;

  String? selectedKelas;
  String? selectedJurusan;
  String? profilePhotoUrl;

  final List<String> kelasList = ["X", "XI", "XII"];
  final List<String> jurusanList = ["IPA", "IPS", "Bahasa"];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection("students")
        .doc(uid)
        .get();

    if (!doc.exists) {
      firstTimeSetup = true;
      // Auto-generate NIS based on Year + UID segment
      final year = DateTime.now().year.toString().substring(2, 4);
      nisController.text = "$year${uid.substring(0, 6).toUpperCase()}";
    } else {
      firstTimeSetup = false;
      nisController.text = doc["nis"];
      namaController.text = doc["nama"];
      selectedKelas = doc["kelas"];
      selectedJurusan = doc["jurusan"];
      profilePhotoUrl = doc["photoUrl"];
    }
    setState(() => loading = false);
  }

  Future<void> uploadPhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (img == null) return;

    String uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = FirebaseStorage.instance.ref().child("profile_photos/$uid.jpg");

    // Upload
    await ref.putFile(File(img.path));
    final url = await ref.getDownloadURL();
    setState(() => profilePhotoUrl = url);
  }

  Future<void> save() async {
    if (namaController.text.isEmpty ||
        selectedKelas == null ||
        selectedJurusan == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lengkapi data")));
      return;
    }

    String uid = FirebaseAuth.instance.currentUser!.uid;

    // Save to Firestore (Merge to keep existing fields safe)
    await FirebaseFirestore.instance.collection("students").doc(uid).set({
      "uid": uid,
      "nis": nisController.text, // Saved once
      "nama": namaController.text.trim(),
      "kelas": selectedKelas,
      "jurusan": selectedJurusan,
      "photoUrl": profilePhotoUrl,
    }, SetOptions(merge: true));

    setState(() => firstTimeSetup = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Biodata berhasil disimpan")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Biodata Siswa")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // --- 1. PHOTO ---
                  GestureDetector(
                    onTap: uploadPhoto,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: profilePhotoUrl != null
                          ? NetworkImage(profilePhotoUrl!)
                          : null,
                      child: profilePhotoUrl == null
                          ? const Icon(Icons.camera_alt, size: 40)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("Ketuk foto untuk mengubah"),
                  const SizedBox(height: 25),

                  // --- 2. NIS (Always Read Only) ---
                  TextField(
                    controller: nisController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: "NIS (Auto)",
                      border: OutlineInputBorder(),
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- 3. NAMA (Editable) ---
                  TextField(
                    controller: namaController,
                    decoration: const InputDecoration(
                      labelText: "Nama Lengkap",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- 4. KELAS (Locked after first setup) ---
                  // FIX: Added <String> to fix the error
                  DropdownButtonFormField<String>(
                    value: selectedKelas,
                    // Disable dropdown if NOT first time setup
                    onChanged: firstTimeSetup
                        ? (v) => setState(() => selectedKelas = v)
                        : null,
                    decoration: InputDecoration(
                      labelText: "Kelas",
                      border: const OutlineInputBorder(),
                      filled: !firstTimeSetup, // Grey out if disabled
                    ),
                    items: kelasList
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                  ),
                  if (!firstTimeSetup)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 5, bottom: 10),
                        child: Text(
                          "*Hubungi Admin untuk pindah kelas",
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    ),
                  const SizedBox(height: 15),

                  // --- 5. JURUSAN (Locked after first setup) ---
                  // FIX: Added <String> to fix the error
                  DropdownButtonFormField<String>(
                    value: selectedJurusan,
                    onChanged: firstTimeSetup
                        ? (v) => setState(() => selectedJurusan = v)
                        : null,
                    decoration: InputDecoration(
                      labelText: "Jurusan",
                      border: const OutlineInputBorder(),
                      filled: !firstTimeSetup,
                    ),
                    items: jurusanList
                        .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                        .toList(),
                  ),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: save,
                      child: const Text("Simpan Biodata"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
