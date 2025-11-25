import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BukuPage extends StatefulWidget {
  const BukuPage({super.key});

  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  final TextEditingController judulC = TextEditingController();
  final TextEditingController kategoriC = TextEditingController();
  final TextEditingController penulisC = TextEditingController();
  final TextEditingController tahunC = TextEditingController();
  final TextEditingController searchC = TextEditingController();

  String searchQuery = "";
  bool isLoading = false;

  // Tambah buku
  Future<void> tambahBuku() async {
    if (judulC.text.isEmpty ||
        kategoriC.text.isEmpty ||
        penulisC.text.isEmpty ||
        tahunC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection("buku").add({
        "judul": judulC.text,
        "kategori": kategoriC.text,
        "penulis": penulisC.text,
        "tahun": tahunC.text,
        "timestamp": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data buku berhasil ditambahkan!")),
      );

      judulC.clear();
      kategoriC.clear();
      penulisC.clear();
      tahunC.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambah data: $e")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Stream<QuerySnapshot> bukuStream() {
    return FirebaseFirestore.instance.collection('buku').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Data Buku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data direfresh')),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Form tambah buku
            TextField(
              controller: judulC,
              decoration: InputDecoration(
                labelText: "Judul",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: kategoriC,
              decoration: InputDecoration(
                labelText: "Kategori",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: penulisC,
              decoration: InputDecoration(
                labelText: "Penulis",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: tahunC,
              decoration: InputDecoration(
                labelText: "Tahun",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            isLoading
                ? const CircularProgressIndicator(color: Colors.teal)
                : ElevatedButton.icon(
                    onPressed: tambahBuku,
                    icon: const Icon(Icons.save),
                    label: const Text("Simpan"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 149, 255, 244),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size.fromHeight(45),
                    ),
                  ),
            const SizedBox(height: 20),

            // Pencarian realtime
            TextField(
              controller: searchC,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                hintText: "Cari buku berdasarkan judul...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.teal, width: 2),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 16),

            // Daftar buku
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: bukuStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.teal));
                  }
                  if (snapshot.hasError) {
                    return Center(
                        child: Text(
                      "Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.red),
                    ));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("Belum ada data buku."));
                  }

                  final filteredDocs = snapshot.data!.docs.where((doc) {
                    final judul = doc['judul'].toString().toLowerCase();
                    return judul.contains(searchQuery);
                  }).toList();

                  filteredDocs.sort((a, b) {
                    final tA = a.data().toString().contains('timestamp')
                        ? a['timestamp'] as Timestamp?
                        : null;
                    final tB = b.data().toString().contains('timestamp')
                        ? b['timestamp'] as Timestamp?
                        : null;
                    if (tA != null && tB != null) return tB.compareTo(tA);
                    if (tA != null) return -1;
                    if (tB != null) return 1;
                    return 0;
                  });

                  if (filteredDocs.isEmpty) {
                    return const Center(child: Text("Data tidak ditemukan."));
                  }

                  return ListView.builder(
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      final doc = filteredDocs[index];
                      return Card(
                        color: Colors.teal[50],
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal,
                            child: Text('${index + 1}',
                                style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(doc['judul'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              "Kategori: ${doc['kategori']}\nPenulis: ${doc['penulis']}\nTahun: ${doc['tahun']}"),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
