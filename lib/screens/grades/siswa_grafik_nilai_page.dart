import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

class SiswaGrafikNilaiPage extends StatefulWidget {
  const SiswaGrafikNilaiPage({super.key});

  @override
  State<SiswaGrafikNilaiPage> createState() => _SiswaGrafikNilaiPageState();
}

class _SiswaGrafikNilaiPageState extends State<SiswaGrafikNilaiPage> {
  // ✅ Semester State
  String selectedSemester = "Ganjil";

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    // 🌑 Dark Mode Check
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // 🌑 Fixed BG
      appBar: AppBar(
        title: const Text("Grafik Akademik"),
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
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("grades")
            .where("studentId", isEqualTo: uid)
            .where("semester", isEqualTo: selectedSemester) // ✅ Filter
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 80, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Belum ada data nilai semester ini."),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;
          List<Map<String, dynamic>> dataList = [];
          for (var doc in docs) {
            dataList.add(doc.data() as Map<String, dynamic>);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey[800]
                        : Colors.white, // 🌑 Dark Mode Card
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Analisis Performa",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 30),

                      AspectRatio(
                        aspectRatio: 1.2,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 100,
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                // Removed getTooltipColor to prevent error
                                getTooltipItem:
                                    (group, groupIndex, rod, rodIndex) {
                                      String mapel =
                                          dataList[group.x.toInt()]['mapel'];
                                      return BarTooltipItem(
                                        '$mapel\n',
                                        const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text: (rod.toY).toString(),
                                            style: const TextStyle(
                                              color: Colors.yellow,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (double value, TitleMeta meta) {
                                        int index = value.toInt();
                                        if (index >= 0 &&
                                            index < dataList.length) {
                                          String label =
                                              dataList[index]['mapel']
                                                  .toString()
                                                  .substring(0, 3)
                                                  .toUpperCase();
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Text(
                                              label,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: dataList.asMap().entries.map((entry) {
                              int index = entry.key;
                              Map data = entry.value;
                              double score = (data['nilaiAkhir'] as num)
                                  .toDouble();
                              Color barColor = score >= 85
                                  ? Colors.green
                                  : (score >= 75 ? Colors.blue : Colors.orange);

                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: score,
                                    color: barColor,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                    backDrawRodData: BackgroundBarChartRodData(
                                      show: true,
                                      toY: 100,
                                      color: Colors.grey.withOpacity(0.2),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
