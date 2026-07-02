import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GuruInputNilaiFormPage extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String kelas;
  final String mapel;

  const GuruInputNilaiFormPage({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.kelas,
    required this.mapel,
  });

  @override
  State<GuruInputNilaiFormPage> createState() => _GuruInputNilaiFormPageState();
}

class _GuruInputNilaiFormPageState extends State<GuruInputNilaiFormPage> {
  final tugasCtrl = TextEditingController();
  final utsCtrl = TextEditingController();
  final uasCtrl = TextEditingController();

  double finalScore = 0.0;
  String predikat = "-";
  bool isLoading = true;
  String? existingDocId;

  // ✅ NEW: Semester State
  String selectedSemester = "Ganjil";

  @override
  void initState() {
    super.initState();
    tugasCtrl.addListener(_calculate);
    utsCtrl.addListener(_calculate);
    uasCtrl.addListener(_calculate);
    _loadExistingGrade();
  }

  Future<void> _loadExistingGrade() async {
    setState(() => isLoading = true);
    // 🛠️ Filter by Semester too
    final query = await FirebaseFirestore.instance
        .collection("grades")
        .where("studentId", isEqualTo: widget.studentId)
        .where("mapel", isEqualTo: widget.mapel)
        .where("semester", isEqualTo: selectedSemester)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final data = query.docs.first.data();
      existingDocId = query.docs.first.id;
      tugasCtrl.text = data["tugas"].toString();
      utsCtrl.text = data["uts"].toString();
      uasCtrl.text = data["uas"].toString();
      _calculate();
    } else {
      tugasCtrl.clear();
      utsCtrl.clear();
      uasCtrl.clear();
      setState(() {
        finalScore = 0;
        predikat = "-";
        existingDocId = null;
      });
    }
    setState(() => isLoading = false);
  }

  void _calculate() {
    double t = double.tryParse(tugasCtrl.text) ?? 0;
    double ut = double.tryParse(utsCtrl.text) ?? 0;
    double ua = double.tryParse(uasCtrl.text) ?? 0;

    if (t > 100) t = 100;
    if (ut > 100) ut = 100;
    if (ua > 100) ua = 100;

    double result = (t * 0.3) + (ut * 0.3) + (ua * 0.4);
    String p;
    if (result >= 85)
      p = "A";
    else if (result >= 75)
      p = "B";
    else if (result >= 65)
      p = "C";
    else
      p = "D";

    setState(() {
      finalScore = result;
      predikat = p;
    });
  }

  Future<void> _save() async {
    if (tugasCtrl.text.isEmpty ||
        utsCtrl.text.isEmpty ||
        uasCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Isi semua nilai")));
      return;
    }
    setState(() => isLoading = true);
    final user = FirebaseAuth.instance.currentUser;
    final gradeData = {
      "studentId": widget.studentId,
      "studentName": widget.studentName,
      "kelas": widget.kelas,
      "mapel": widget.mapel,
      "guruId": user?.email ?? "unknown",
      "semester": selectedSemester, // ✅ Save Semester
      "tugas": double.parse(tugasCtrl.text),
      "uts": double.parse(utsCtrl.text),
      "uas": double.parse(uasCtrl.text),
      "nilaiAkhir": finalScore,
      "predikat": predikat,
      "timestamp": FieldValue.serverTimestamp(),
    };

    if (existingDocId != null) {
      await FirebaseFirestore.instance
          .collection("grades")
          .doc(existingDocId)
          .update(gradeData);
    } else {
      await FirebaseFirestore.instance.collection("grades").add(gradeData);
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nilai Disimpan!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color scoreColor = predikat == "A"
        ? Colors.green
        : (predikat == "D" ? Colors.red : Colors.orange);

    return Scaffold(
      appBar: AppBar(title: const Text("Input Nilai")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // --- HEADER INFO (Dark Mode Aware) ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey[800]
                          : Colors.blue.shade50, // 🌑
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.studentName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text("${widget.kelas}  •  ${widget.mapel}"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ✅ SEMESTER DROPDOWN
                  DropdownButtonFormField<String>(
                    value: selectedSemester,
                    dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                    decoration: const InputDecoration(
                      labelText: "Semester",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Ganjil",
                        child: Text("Semester Ganjil (1)"),
                      ),
                      DropdownMenuItem(
                        value: "Genap",
                        child: Text("Semester Genap (2)"),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => selectedSemester = v);
                        _loadExistingGrade(); // Reload when semester changes
                      }
                    },
                  ),
                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(child: _buildInput("Tugas (30%)", tugasCtrl)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildInput("UTS (30%)", utsCtrl)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildInput("UAS (40%)", uasCtrl)),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // --- PREVIEW CARD ---
                  Card(
                    elevation: 4,
                    color: isDark ? Colors.grey[800] : Colors.white, // 🌑
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 40,
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "NILAI AKHIR",
                            style: TextStyle(
                              color: Colors.grey,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            finalScore.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: scoreColor,
                            ),
                          ),
                          const Divider(),
                          const Text(
                            "PREDIKAT",
                            style: TextStyle(
                              color: Colors.grey,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            predikat,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: scoreColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text("SIMPAN NILAI"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
