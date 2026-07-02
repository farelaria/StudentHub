import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SiswaJadwalPage extends StatefulWidget {
  const SiswaJadwalPage({super.key});

  @override
  State<SiswaJadwalPage> createState() => _SiswaJadwalPageState();
}

class _SiswaJadwalPageState extends State<SiswaJadwalPage> {
  // Default to 1 (Senin)
  int selectedDayIndex = 1;

  // Helper to map index to name
  final Map<int, String> dayNames = {
    1: "Senin",
    2: "Selasa",
    3: "Rabu",
    4: "Kamis",
    5: "Jumat",
  };

  Future<String?> _getKelasFull() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;
    var doc = await FirebaseFirestore.instance
        .collection("students")
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return "${doc['kelas']} ${doc['jurusan']}";
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getKelasFull(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );

        final kelasFull = snapshot.data!;

        return Scaffold(
          appBar: AppBar(title: Text("Jadwal $kelasFull"), elevation: 0),
          body: Column(
            children: [
              // --- 1. DAY SELECTOR (Horizontal Scroll) ---
              Container(
                height: 60,
                color: Theme.of(context).primaryColor.withOpacity(0.05),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    int dayIdx = index + 1; // 1 to 5
                    bool isSelected = selectedDayIndex == dayIdx;

                    return GestureDetector(
                      onTap: () => setState(() => selectedDayIndex = dayIdx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            dayNames[dayIdx]!,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // --- 2. SCHEDULE LIST (Filtered by selectedDayIndex) ---
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("schedules")
                      .where("kelas", isEqualTo: kelasFull)
                      .where(
                        "hariIndex",
                        isEqualTo: selectedDayIndex,
                      ) // Filter by Day
                      // NOTE: You might need a Composite Index for (kelas + hariIndex).
                      // If it errors, check debug console for link!
                      .orderBy("jam") // Sort by time
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError)
                      return Center(child: Text("Error: ${snap.error}"));
                    if (!snap.hasData)
                      return const Center(child: CircularProgressIndicator());

                    var docs = snap.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "Tidak ada jadwal hari ini.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        var d = docs[i];
                        bool isBreak = d["mapel"].toString().contains(
                          "Istirahat",
                        );

                        // --- CARD DESIGN ---
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isBreak
                                ? Colors.orange.shade50
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isBreak
                                  ? Colors.orange.shade200
                                  : Colors.grey.shade200,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isBreak
                                    ? Colors.orange.shade100
                                    : Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                d["jam"].toString().split(
                                  " - ",
                                )[0], // Show start time
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isBreak
                                      ? Colors.deepOrange
                                      : Colors.blue.shade800,
                                ),
                              ),
                            ),
                            title: Text(
                              d["mapel"],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isBreak
                                    ? Colors.deepOrange
                                    : Colors.black87,
                              ),
                            ),
                            subtitle: isBreak
                                ? null
                                : Text(
                                    "Guru: ${d['guru']}",
                                    style: const TextStyle(fontSize: 13),
                                  ),
                            trailing: isBreak
                                ? const Icon(Icons.coffee, color: Colors.orange)
                                : const Icon(
                                    Icons.class_outlined,
                                    color: Colors.blueGrey,
                                  ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
