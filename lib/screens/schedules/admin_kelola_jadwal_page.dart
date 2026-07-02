import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'jadwal_form_page.dart';

// ==========================================
// 1. MAIN PAGE: CLASS SELECTOR
// ==========================================
class AdminKelolaJadwalPage extends StatelessWidget {
  const AdminKelolaJadwalPage({super.key});

  final List<String> kelasList = const [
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

  // ---------------------------------------------------------
  // ⚡ "GOD MODE" SEEDER: Generates Schedule for ALL 9 Classes
  // ---------------------------------------------------------
  Future<void> seedFullDatabase(BuildContext context) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("⚠️ GOD MODE: RESET DATABASE"),
            content: const Text(
              "PERINGATAN: Ini akan MENGHAPUS semua jadwal yang ada.\n\n"
              "Sistem akan membuat jadwal otomatis untuk SEMUA 9 KELAS (X-XII) dan mengisinya dengan Guru & Mapel default.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  "GAS! (Reset Semua)",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Sedang menghapus data lama...")),
    );

    // 1. CLEAR OLD DATA
    var collection = FirebaseFirestore.instance.collection("schedules");
    var snapshots = await collection.get();
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // 2. DEFINE TEACHERS & SUBJECTS (Must match your registered accounts)
    const guruMipa = "guru1@gmail.com";
    const guruIps = "guru2@gmail.com";
    const guruBhs = "guru3@gmail.com";
    const guruUmum1 = "guru4@gmail.com";
    const guruUmum2 = "guru5@gmail.com";

    // Patterns for each major
    final ipaSubjects = [
      {"m": "Matematika Peminatan", "g": guruMipa},
      {"m": "Fisika", "g": guruMipa},
      {"m": "Kimia", "g": guruMipa},
      {"m": "Biologi", "g": guruMipa},
      {"m": "Bahasa Indonesia", "g": guruBhs},
      {"m": "Bahasa Inggris", "g": guruBhs},
      {"m": "Pendidikan Agama", "g": guruUmum1},
      {"m": "PKn", "g": guruUmum1},
      {"m": "Seni Budaya", "g": guruUmum2},
      {"m": "Informatika", "g": guruUmum2},
    ];

    final ipsSubjects = [
      {"m": "Sejarah Peminatan", "g": guruIps},
      {"m": "Geografi", "g": guruIps},
      {"m": "Sosiologi", "g": guruIps},
      {"m": "Ekonomi", "g": guruIps},
      {"m": "Bahasa Indonesia", "g": guruBhs},
      {"m": "Bahasa Inggris", "g": guruBhs},
      {"m": "Pendidikan Agama", "g": guruUmum1},
      {"m": "PKn", "g": guruUmum1},
      {"m": "Seni Budaya", "g": guruUmum2},
      {"m": "Informatika", "g": guruUmum2},
    ];

    final bahSubjects = [
      {"m": "Sastra Indonesia", "g": guruBhs},
      {"m": "Sastra Inggris", "g": guruBhs},
      {"m": "Antropologi", "g": guruBhs},
      {"m": "Bahasa Asing", "g": guruBhs},
      {"m": "Matematika Wajib", "g": guruMipa},
      {"m": "Sejarah Indonesia", "g": guruIps},
      {"m": "Pendidikan Agama", "g": guruUmum1},
      {"m": "PKn", "g": guruUmum1},
      {"m": "Seni Budaya", "g": guruUmum2},
      {"m": "Informatika", "g": guruUmum2},
    ];

    final days = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat"];
    final timeSlots = [
      {"jam": "07:00 - 08:30", "isBreak": false},
      {"jam": "08:30 - 10:00", "isBreak": false},
      {"jam": "10:00 - 10:30", "isBreak": true, "name": "Istirahat 1"},
      {"jam": "10:30 - 12:00", "isBreak": false},
      {"jam": "12:00 - 13:00", "isBreak": true, "name": "Istirahat 2"},
      {"jam": "13:00 - 14:30", "isBreak": false},
    ];

    // 3. GENERATE LOOPS
    batch = FirebaseFirestore.instance.batch();
    int opCount = 0;

    for (String className in kelasList) {
      // Pick the right subject list based on major
      List<Map<String, String>> subjects;
      if (className.contains("IPA"))
        subjects = ipaSubjects;
      else if (className.contains("IPS"))
        subjects = ipsSubjects;
      else
        subjects = bahSubjects;

      int subjectIndex = 0;
      int dayIndex = 1;

      for (String day in days) {
        for (var slot in timeSlots) {
          var docRef = collection.doc();
          bool isBreak = slot["isBreak"] as bool;

          String mapel = "-";
          String guru = "-";

          if (isBreak) {
            mapel = slot["name"] as String;
          } else {
            // Round-robin assignment
            var sub = subjects[subjectIndex % subjects.length];
            mapel = sub["m"]!;
            guru = sub["g"]!;
            subjectIndex++;
          }

          batch.set(docRef, {
            "kelas": className,
            "hari": day,
            "hariIndex": dayIndex,
            "jam": slot["jam"],
            "mapel": mapel,
            "guru": guru,
            "timestamp": FieldValue.serverTimestamp(),
          });

          opCount++;
          if (opCount >= 450) {
            await batch.commit();
            batch = FirebaseFirestore.instance.batch();
            opCount = 0;
          }
        }
        dayIndex++;
      }
    }

    await batch.commit();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("DATABASE SELESAI DI-SEED! Silakan cek jadwal."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pilih Kelas"),
        actions: [
          // THE GOD MODE BUTTON 🐞
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.red),
            tooltip: "God Mode: Reset & Seed Database",
            onPressed: () => seedFullDatabase(context),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: kelasList.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final className = kelasList[index];

          IconData iconData;
          if (className.contains("IPA"))
            iconData = Icons.science;
          else if (className.contains("IPS"))
            iconData = Icons.public;
          else if (className.contains("Bahasa"))
            iconData = Icons.translate;
          else
            iconData = Icons.class_;

          Color cardColor = Colors.blue.shade50;
          Color iconColor = Colors.blue;

          if (className.startsWith("XI ")) {
            cardColor = Colors.green.shade50;
            iconColor = Colors.green;
          } else if (className.startsWith("XII")) {
            cardColor = Colors.orange.shade50;
            iconColor = Colors.orange;
          }

          return Card(
            elevation: 2,
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClassScheduleDetail(className: className),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: iconColor.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(iconData, color: iconColor, size: 28),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            className,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87.withOpacity(0.8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Kelola Jadwal Pelajaran",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.grey.shade400),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 2. DETAIL PAGE: THE SCHEDULE VIEW
// ==========================================
class ClassScheduleDetail extends StatefulWidget {
  final String className;

  const ClassScheduleDetail({super.key, required this.className});

  @override
  State<ClassScheduleDetail> createState() => _ClassScheduleDetailState();
}

class _ClassScheduleDetailState extends State<ClassScheduleDetail> {
  // We keep Delete Day here for fine-grained control
  Future<void> deleteDay(String hari, int hariIndex) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text("Hapus Hari $hari?"),
            content: const Text("Semua slot hari ini akan dihapus permanen."),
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

    if (!confirm) return;

    final snapshot = await FirebaseFirestore.instance
        .collection("schedules")
        .where("kelas", isEqualTo: widget.className)
        .where("hariIndex", isEqualTo: hariIndex)
        .get();

    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Jadwal $hari dihapus")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Jadwal ${widget.className}")),
      floatingActionButton: FloatingActionButton(
        tooltip: "Tambah Slot Manual",
        child: const Icon(Icons.add),
        onPressed: () {
          // Just open the form without pre-filling class to keep it simple,
          // or you can update JadwalFormPage to accept initial class.
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JadwalFormPage()),
          );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("schedules")
              .where("kelas", isEqualTo: widget.className)
              .orderBy("hariIndex")
              .orderBy("jam")
              .snapshots(),
          builder: (context, snap) {
            if (snap.hasError)
              return Center(child: Text("Error: ${snap.error}"));
            if (!snap.hasData)
              return const Center(child: CircularProgressIndicator());

            final docs = snap.data!.docs;
            if (docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text("Belum ada jadwal."),
                  ],
                ),
              );
            }

            // GROUPING LOGIC
            Map<int, List<DocumentSnapshot>> groupedDocs = {};
            for (var doc in docs) {
              int hIndex = doc['hariIndex'];
              if (!groupedDocs.containsKey(hIndex)) groupedDocs[hIndex] = [];
              groupedDocs[hIndex]!.add(doc);
            }

            return ListView.builder(
              itemCount: groupedDocs.keys.length,
              itemBuilder: (context, index) {
                int hariIndex = groupedDocs.keys.elementAt(index);
                List<DocumentSnapshot> daySlots = groupedDocs[hariIndex]!;
                String hariName = daySlots.first['hari'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      // --- DAY HEADER ---
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              hariName.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blue,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_sweep,
                                color: Colors.red,
                              ),
                              tooltip: "Hapus Hari Ini",
                              onPressed: () => deleteDay(hariName, hariIndex),
                            ),
                          ],
                        ),
                      ),

                      // --- SLOTS LIST ---
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: daySlots.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final d = daySlots[i];
                          final mapel = d["mapel"];
                          final isBreak = mapel.toString().contains(
                            "Istirahat",
                          );

                          return ListTile(
                            tileColor: isBreak ? Colors.orange.shade50 : null,
                            leading: Text(
                              d["jam"].toString().split(" - ")[0],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            title: Text(
                              mapel,
                              style: TextStyle(
                                fontWeight: isBreak
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isBreak ? Colors.orange : Colors.black,
                              ),
                            ),
                            subtitle: isBreak
                                ? null
                                : Text(
                                    "Guru: ${d['guru']}",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: Colors.grey,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => JadwalFormPage(existing: d),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
