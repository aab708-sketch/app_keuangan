import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart'; // Tambahan import untuk Formatter

class EditDataPage extends StatefulWidget {
  final Map data; 
  const EditDataPage({super.key, required this.data});

  @override
  State<EditDataPage> createState() => _EditDataPageState();
}

class _EditDataPageState extends State<EditDataPage> {
  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();
  String _jenisTransaksi = 'Pemasukan';
  DateTime _tanggalDipilih = DateTime.now();

  @override
  void initState() {
    super.initState();
    _nominalController.text = widget.data['nominal'].toString();
    _judulController.text = widget.data['judul'].toString();
    _kategoriController.text = widget.data['kategori'].toString();
    _keteranganController.text = widget.data['keterangan'].toString();
    _jenisTransaksi = widget.data['jenis_transaksi'].toString();
    _tanggalDipilih = DateTime.parse(widget.data['tanggal']);
  }

  Future<void> _pilihTanggal(BuildContext context) async {
    final DateTime? kalender = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (kalender != null) setState(() => _tanggalDipilih = kalender);
  }

  Future<void> _updateData() async {
    var url = Uri.parse('http://10.0.2.2/app_keuangan_api/catatan_keuangan.php');
    String tanggalFormat = "${_tanggalDipilih.year}-${_tanggalDipilih.month.toString().padLeft(2, '0')}-${_tanggalDipilih.day.toString().padLeft(2, '0')}";

    await http.post(url, body: {
      'action': 'update',
      'id': widget.data['id'].toString(),
      'jenis_transaksi': _jenisTransaksi,
      'nominal': _nominalController.text, // Akan terkirim beserta titiknya
      'judul': _judulController.text,
      'kategori': _kategoriController.text,
      'tanggal': tanggalFormat,
      'keterangan': _keteranganController.text,
    });

    if (mounted) Navigator.pop(context, true); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text("Tanggal: ${_tanggalDipilih.day}-${_tanggalDipilih.month}-${_tanggalDipilih.year}", style: const TextStyle(fontSize: 16))),
                ElevatedButton(onPressed: () => _pilihTanggal(context), child: const Icon(Icons.calendar_today)),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _jenisTransaksi,
              decoration: const InputDecoration(labelText: 'Jenis Transaksi'),
              items: ['Pemasukan', 'Pengeluaran'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
              onChanged: (val) => setState(() => _jenisTransaksi = val!),
            ),
            // Penambahan inputFormatters pada TextField Nominal
            TextField(
              controller: _nominalController, 
              keyboardType: TextInputType.number, 
              inputFormatters: [_CurrencyFormat()], // <--- INI KUNCI AGAR OTOMATIS ADA TITIK
              decoration: const InputDecoration(labelText: 'Jumlah (Nominal Rp)')
            ),
            TextField(controller: _judulController, decoration: const InputDecoration(labelText: 'Judul Transaksi')),
            TextField(controller: _kategoriController, decoration: const InputDecoration(labelText: 'Kategori (Misal: Sparepart, Token, Jasa)')),
            TextField(controller: _keteranganController, maxLines: 2, decoration: const InputDecoration(labelText: 'Keterangan (Opsional)')),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _updateData,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.orange),
              child: const Text('Update Data'),
            ),
          ],
        ),
      ),
    );
  }
}

// Logika untuk mengubah format angka secara otomatis
class _CurrencyFormat extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');
    String value = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    String formatted = '';
    int count = 0;
    for (int i = value.length - 1; i >= 0; i--) {
      if (count != 0 && count % 3 == 0) formatted = '.$formatted';
      formatted = value[i] + formatted;
      count++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}