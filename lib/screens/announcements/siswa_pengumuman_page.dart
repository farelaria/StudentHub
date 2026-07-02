import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class SiswaPengumumanPage extends StatelessWidget {
  const SiswaPengumumanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pengumuman")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("announcements")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var data = snap.data!.docs;

          if (data.isEmpty) {
            return const Center(child: Text("Tidak ada pengumuman."));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              var a = data[i];

              Timestamp? ts = a["timestamp"];
              String date = ts == null
                  ? "Tidak ada tanggal"
                  : DateFormat("dd MMM yyyy, HH:mm").format(ts.toDate());

              return Card(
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
