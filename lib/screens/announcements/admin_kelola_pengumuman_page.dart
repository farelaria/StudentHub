import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_announcement_page.dart';

class AdminKelolaPengumumanPage extends StatelessWidget {
  const AdminKelolaPengumumanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Pengumuman")),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminAnnouncementPage()),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("announcements")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var anns = snapshot.data!.docs;

          if (anns.isEmpty) {
            return const Center(child: Text("Belum ada pengumuman."));
          }

          return ListView.builder(
            itemCount: anns.length,
            itemBuilder: (context, i) {
              var a = anns[i];
              Timestamp? ts = a["timestamp"];
              String date = ts == null
                  ? "Tidak ada tanggal"
                  : "${ts.toDate().day}-${ts.toDate().month}-${ts.toDate().year}";

              return Card(
                child: ListTile(
                  title: Text(a["title"]),
                  subtitle: Text(date),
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

// =============================
// Edit Announcement Page
// =============================

class EditAnnouncementPage extends StatefulWidget {
  final DocumentSnapshot doc;

  const EditAnnouncementPage({super.key, required this.doc});

  @override
  State<EditAnnouncementPage> createState() => _EditAnnouncementPageState();
}

class _EditAnnouncementPageState extends State<EditAnnouncementPage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    titleController.text = widget.doc["title"];
    contentController.text = widget.doc["content"];
  }

  Future<void> save() async {
    await widget.doc.reference.update({
      "title": titleController.text.trim(),
      "content": contentController.text.trim(),
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Pengumuman")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Judul"),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: "Isi"),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: save,
              child: const Text("Simpan Perubahan"),
            ),
          ],
        ),
      ),
    );
  }
}
