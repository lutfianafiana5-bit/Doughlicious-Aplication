import 'package:flutter/material.dart';
import 'package:app_keuangan/keuangan_db_helper.dart';
import 'package:intl/intl.dart';

class TambahPage extends StatefulWidget {
  final VoidCallback? onTambah;
  const TambahPage({super.key, this.onTambah});

  @override
  State<TambahPage> createState() => _TambahPageState();
}

class _TambahPageState extends State<TambahPage> {
  final KeuanganDbHelper _dbHelper = KeuanganDbHelper();
  final TextEditingController _nominalCtrl = TextEditingController();
  final TextEditingController _keteranganCtrl = TextEditingController();
  String _kategoriDipilih = 'Pemasukan';
  String _tanggalDipilih = DateFormat('dd-MM-yyyy').format(DateTime.now());
  bool _isSaving = false;

  final List<String> _listKategori = ['Pemasukan', 'Belanja'];

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.orangeAccent),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _tanggalDipilih = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _simpan() async {
    if (_nominalCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Nominal harus diisi!'),
            backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    setState(() => _isSaving = true);

    final catatan = CatatanKeuangan(
      nominal: _nominalCtrl.text,
      kategori: _kategoriDipilih,
      keterangan: _keteranganCtrl.text,
      tanggal: _tanggalDipilih,
    );

    await _dbHelper.tambahCatatan(catatan);

    setState(() {
      _isSaving = false;
      _nominalCtrl.clear();
      _keteranganCtrl.clear();
      _kategoriDipilih = 'Pemasukan';
      _tanggalDipilih = DateFormat('dd-MM-yyyy').format(DateTime.now());
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Catatan berhasil disimpan!'),
          backgroundColor: Colors.green),
    );

    if (widget.onTambah != null) widget.onTambah!();
  }

  @override
  void dispose() {
    _nominalCtrl.dispose();
    _keteranganCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tambah Catatan Keuangan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Catat pemasukan atau pengeluaran toko kue kamu',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),

          // Pilih Kategori dulu (toggle besar)
          Row(
            children: _listKategori.map((k) {
              final selected = _kategoriDipilih == k;
              final isPemasukan = k == 'Pemasukan';
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _kategoriDipilih = k),
                  child: Container(
                    margin: EdgeInsets.only(
                        right: isPemasukan ? 8 : 0,
                        left: isPemasukan ? 0 : 8),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? (isPemasukan
                              ? Colors.green.shade600
                              : Colors.red.shade600)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? (isPemasukan
                                ? Colors.green.shade600
                                : Colors.red.shade600)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isPemasukan
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: selected ? Colors.white : Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          k,
                          style: TextStyle(
                            color:
                                selected ? Colors.white : Colors.grey.shade700,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Input Nominal
          TextField(
            controller: _nominalCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp. ',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Colors.orangeAccent, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Input Keterangan
          TextField(
            controller: _keteranganCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Keterangan (opsional)',
              hintText: 'Contoh: Jual Birthday Cake, Beli Tepung...',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: Colors.orangeAccent, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Pilih Tanggal
          GestureDetector(
            onTap: _pilihTanggal,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      color: Colors.orangeAccent, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    _tanggalDipilih,
                    style: const TextStyle(fontSize: 15),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_drop_down,
                      color: Colors.grey.shade500),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Tombol Simpan
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isSaving ? null : _simpan,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text(
                      'Simpan Catatan',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
