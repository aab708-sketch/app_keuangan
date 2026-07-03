import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'tambah_data.dart';
import 'edit_data.dart'; 

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  
  Future<List> getCatatanKeuangan() async {
    try {
      var url = Uri.parse('http://10.0.2.2/app_keuangan_api/catatan_keuangan.php');
      var response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('gagal memuat data');
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> hapusData(String id) async {
    var url = Uri.parse('http://10.0.2.2/app_keuangan_api/catatan_keuangan.php');
    await http.post(url, body: {
      'action': 'delete',
      'id': id,
    });
    setState(() {}); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Keuangan CLS'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue,
      ),
      body: FutureBuilder<List>(
        future: getCatatanKeuangan(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return const Center(child: Text('Gagal terhubung ke server'));
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Data belum ada catatan transaksi'));

          List listData = snapshot.data!;
          return ListView.builder(
            itemCount: listData.length,
            itemBuilder: (context, index) {
              var catatan = listData[index];
              bool isPemasukan = catatan['jenis_transaksi'].toString().toLowerCase() == 'pemasukan';
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  isThreeLine: true, 
                  leading: CircleAvatar(
                    backgroundColor: isPemasukan ? Colors.green[100] : Colors.red[100],
                    child: Icon(
                      isPemasukan ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isPemasukan ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    'Rp ${catatan['nominal']}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      // 1. Judul
                      Text(catatan['judul'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                      // 2. Kategori Barang/Jasa
                      if (catatan['kategori'].toString().isNotEmpty) Text('Kategori: ${catatan['kategori']}'),
                      // 3. Keterangan
                      if (catatan['keterangan'].toString().isNotEmpty) Text('Ket: ${catatan['keterangan']}'),
                      // 4. Tanggal
                      Text('Tanggal: ${catatan['tanggal']}', style: const TextStyle(color: Colors.blueGrey)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          bool? hasil = await Navigator.push(context, MaterialPageRoute(builder: (context) => EditDataPage(data: catatan)));
                          if (hasil == true) setState(() {}); 
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => hapusData(catatan['id'].toString()),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          bool? hasil = await Navigator.push(context, MaterialPageRoute(builder: (context) => const TambahDataPage()));
          if (hasil == true) setState(() {}); 
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}