import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SiswaRaporPage extends StatefulWidget {
  const SiswaRaporPage({super.key});

  @override
  State<SiswaRaporPage> createState() => _SiswaRaporPageState();
}

class _SiswaRaporPageState extends State<SiswaRaporPage> {
  // ✅ State for Semester
  String selectedSemester = "Ganjil";

  // --- PDF GENERATOR ---
  Future<void> _generatePdf(
    List<Map<String, dynamic>> grades,
    String nama,
    String kelas,
    String semester,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  "LAPORAN HASIL BELAJAR (RAPOR)",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              // ✅ Add Semester Info to PDF
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Nama: $nama"),
                  pw.Text("Semester: $semester"),
                ],
              ),
              pw.Text("Kelas: $kelas"),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                border: pw.TableBorder.all(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                headers: <String>[
                  'Mata Pelajaran',
                  'Tugas',
                  'UTS',
                  'UAS',
                  'Akhir',
                  'Predikat',
                ],
                data: grades.map((g) {
                  return [
                    g['mapel'],
                    g['tugas'].toString(),
                    g['uts'].toString(),
                    g['uas'].toString(),
                    g['nilaiAkhir'].toStringAsFixed(1),
                    g['predikat'],
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                "Dicetak pada: ${DateTime.now().toString().split('.')[0]}",
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    // 🌑 Dark Mode Variables
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    Color cardColor = isDark ? Colors.grey[850]! : Colors.white;
    Color textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Rapor Akademik"),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        actions: [
          // ✅ SEMESTER TOGGLE
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: DropdownButton<String>(
              dropdownColor: const Color(0xFF5C6BC0),
              value: selectedSemester,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              iconEnabledColor: Colors.white,
              underline: Container(),
              items: const [
                DropdownMenuItem(value: "Ganjil", child: Text("Sem. 1")),
                DropdownMenuItem(value: "Genap", child: Text("Sem. 2")),
              ],
              onChanged: (v) => setState(() => selectedSemester = v!),
            ),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("students")
            .doc(uid)
            .snapshots(),
        builder: (context, studentSnap) {
          if (!studentSnap.hasData)
            return const Center(child: CircularProgressIndicator());

          var sData = studentSnap.data!;
          String nama = sData['nama'] ?? "Siswa";
          String kelas = "${sData['kelas']} ${sData['jurusan']}";

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("grades")
                .where("studentId", isEqualTo: uid)
                .where(
                  "semester",
                  isEqualTo: selectedSemester,
                ) // ✅ Filter by Semester
                .snapshots(),
            builder: (context, gradeSnap) {
              if (gradeSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = gradeSnap.data?.docs ?? [];
              List<Map<String, dynamic>> gradeList = docs
                  .map((d) => d.data() as Map<String, dynamic>)
                  .toList();
              bool isEmpty = gradeList.isEmpty;

              // Calculate Average
              double average = 0;
              if (!isEmpty) {
                double totalScore = 0;
                for (var g in gradeList) {
                  totalScore += (g['nilaiAkhir'] as num).toDouble();
                }
                average = totalScore / gradeList.length;
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // --- HEADER CARD ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3949AB), Color(0xFF1E88E5)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                kelas,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                              // Show selected semester in card
                              Text(
                                "Sem: $selectedSemester",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white24, height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Rata-Rata Nilai",
                                style: TextStyle(color: Colors.white),
                              ),
                              Text(
                                isEmpty ? "-" : average.toStringAsFixed(2),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- EMPTY STATE ---
                    if (isEmpty)
                      Container(
                        padding: const EdgeInsets.all(40),
                        width: double.infinity,
                        child: Column(
                          children: [
                            Icon(
                              Icons.assignment_late,
                              size: 60,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Belum ada nilai di Semester $selectedSemester",
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: gradeList.length,
                        separatorBuilder: (c, i) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          var g = gradeList[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardColor, // 🌑 Dark Mode
                              borderRadius: BorderRadius.circular(12),
                              // Remove border in dark mode for cleaner look
                              border: isDark
                                  ? null
                                  : Border.all(color: Colors.grey.shade200),
                              boxShadow: isDark
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: Colors.grey.shade100,
                                        blurRadius: 4,
                                      ),
                                    ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      g['mapel'],
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Tgs: ${g['tugas']} • UTS: ${g['uts']} • UAS: ${g['uas']}",
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      g['predikat'],
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                        color: g['predikat'] == 'A'
                                            ? Colors.green
                                            : (g['predikat'] == 'D'
                                                  ? Colors.red
                                                  : Colors.blue),
                                      ),
                                    ),
                                    Text(
                                      "${g['nilaiAkhir'].toStringAsFixed(0)}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 30),

                    // --- PDF BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        // ✅ Pass Semester to PDF generator
                        onPressed: isEmpty
                            ? null
                            : () => _generatePdf(
                                gradeList,
                                nama,
                                kelas,
                                selectedSemester,
                              ),
                        icon: const Icon(Icons.print),
                        label: const Text("Cetak / Download PDF"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          disabledBackgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
