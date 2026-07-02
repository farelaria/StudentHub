import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_service.dart';

class SiswaFormPage extends StatefulWidget {
  final StudentModel? existingModel;

  const SiswaFormPage({super.key, this.existingModel});

  @override
  State<SiswaFormPage> createState() => _SiswaFormPageState();
}

class _SiswaFormPageState extends State<SiswaFormPage> {
  final nisController = TextEditingController();
  final namaController = TextEditingController();

  String? selectedKelas;
  String? selectedJurusan;

  final StudentService _service = StudentService();

  // Options
  final List<String> kelasList = ["X", "XI", "XII", "Alumni"];
  final List<String> jurusanList = ["IPA", "IPS", "Bahasa"];

  @override
  void initState() {
    super.initState();
    if (widget.existingModel != null) {
      final s = widget.existingModel!;
      nisController.text = s.nis;
      namaController.text = s.nama;
      selectedKelas = s.kelas;
      selectedJurusan = s.jurusan;
    }
  }

  Future<void> save() async {
    if (namaController.text.isEmpty ||
        selectedKelas == null ||
        selectedJurusan == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lengkapi semua data")));
      return;
    }

    final model = StudentModel(
      id:
          widget.existingModel?.id ??
          '', // ID handled by service/firestore on create
      nis: nisController.text.trim(),
      nama: namaController.text.trim(),
      kelas: selectedKelas!,
      jurusan: selectedJurusan!,
    );

    try {
      if (widget.existingModel == null) {
        await _service.addStudent(model);
      } else {
        await _service.updateStudent(model);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> delete() async {
    if (widget.existingModel != null) {
      await _service.deleteStudent(widget.existingModel!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingModel != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Siswa" : "Tambah Siswa")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nisController,
              decoration: const InputDecoration(
                labelText: "NIS",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama Lengkap",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              value: selectedKelas,
              decoration: const InputDecoration(
                labelText: "Kelas",
                border: OutlineInputBorder(),
              ),
              items: kelasList
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => selectedKelas = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              value: selectedJurusan,
              decoration: const InputDecoration(
                labelText: "Jurusan",
                border: OutlineInputBorder(),
              ),
              items: jurusanList
                  .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                  .toList(),
              onChanged: (v) => setState(() => selectedJurusan = v),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: save,
                child: const Text("Simpan Data"),
              ),
            ),

            if (isEdit) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: delete,
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text("Hapus Siswa"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
