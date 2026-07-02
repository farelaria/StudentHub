import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../announcements/admin_kelola_pengumuman_page.dart';
// (We import this because EditAnnouncementPage is inside it)

class AllAnnouncementsPage extends StatelessWidget {
  const AllAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Semua Pengumuman")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("announcements")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final anns = snapshot.data!.docs;

          if (anns.isEmpty) {
            return const Center(child: Text("Belum ada pengumuman."));
          }

          return ListView.builder(
            itemCount: anns.length,
            itemBuilder: (context, i) {
              var a = anns[i];

              Timestamp? ts = a["timestamp"];
              String date = (ts == null)
                  ? "Tanggal tidak tersedia"
                  : "${ts.toDate().day}-${ts.toDate().month}-${ts.toDate().year}";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(a["title"]),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a["content"]),
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  // allow admin to edit announcement
                  trailing: PopupMenuButton(
                    onSelected: (value) async {
                      if (value == "edit") {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditAnnouncementPage(doc: a),
                          ),
                        );
                      } else if (value == "delete") {
                        await a.reference.delete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: "edit", child: Text("Edit")),
                      const PopupMenuItem(
                        value: "delete",
                        child: Text("Hapus"),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
