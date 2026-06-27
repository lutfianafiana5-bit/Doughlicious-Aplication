import 'package:flutter/material.dart';
import 'package:app_keuangan/keuangan_db_helper.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final KeuanganDbHelper _dbHelper = KeuanganDbHelper();
  List<CatatanKeuangan> _semuaCatatan = [];
  List<CatatanKeuangan> _filtered = [];
  String _filterAktif = 'Semua';
  bool _isLoading = true;

  final formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _dbHelper.semuaCatatan();
    setState(() {
      _semuaCatatan = data;
      _applyFilter(_filterAktif);
      _isLoading = false;
    });
  }

  void _applyFilter(String filter) {
    setState(() {
      _filterAktif = filter;
      if (filter == 'Semua') {
        _filtered = List.from(_semuaCatatan);
      } else {
        _filtered = _semuaCatatan
            .where((c) => c.kategori.toLowerCase() == filter.toLowerCase())
            .toList();
      }
    });
  }

  Future<void> _hapus(int id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child:
                  const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (konfirmasi == true) {
      await _dbHelper.hapusCatatan(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Catatan dihapus'),
            backgroundColor: Colors.redAccent),
      );
      _loadData();
    }
  }

  void _tampilkanFormEdit(CatatanKeuangan catatan) {
    final TextEditingController nominalCtrl =
        TextEditingController(text: catatan.nominal);
    final TextEditingController keteranganCtrl =
        TextEditingController(text: catatan.keterangan);
    String kategoriDipilih = catatan.kategori;
    final List<String> listKategori = ['Pemasukan', 'Belanja'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Edit Catatan',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: nominalCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
                    prefixText: 'Rp. ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: kategoriDipilih,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: listKategori
                      .map((v) =>
                          DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (val) =>
                      setModal(() => kategoriDipilih = val!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: keteranganCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      if (nominalCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nominal harus diisi')),
                        );
                        return;
                      }
                      final edited = CatatanKeuangan(
                        id: catatan.id,
                        nominal: nominalCtrl.text,
                        kategori: kategoriDipilih,
                        keterangan: keteranganCtrl.text,
                        tanggal: catatan.tanggal,
                      );
                      await _dbHelper.editCatatan(edited);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Catatan berhasil diperbarui'),
                            backgroundColor: Colors.green),
                      );
                      _loadData();
                    },
                    child: const Text('Simpan Perubahan'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: Colors.orangeAccent))
        : Column(
            children: [
              // Filter chips
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: ['Semua', 'Pemasukan', 'Belanja'].map((f) {
                    final aktif = _filterAktif == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(f),
                        selected: aktif,
                        onSelected: (_) => _applyFilter(f),
                        selectedColor: Colors.orangeAccent,
                        labelStyle: TextStyle(
                          color: aktif ? Colors.white : Colors.black87,
                          fontWeight: aktif
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        checkmarkColor: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
              // List
              Expanded(
                child: _filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long,
                                size: 60, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text('Belum ada catatan',
                                style:
                                    TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        color: Colors.orangeAccent,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final item = _filtered[index];
                            final isPemasukan =
                                item.kategori.toLowerCase() == 'pemasukan';
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 1.5,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isPemasukan
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  child: Icon(
                                    isPemasukan
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    color: isPemasukan
                                        ? Colors.green
                                        : Colors.red,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  formatRupiah.format(
                                      double.tryParse(item.nominal) ?? 0),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(item.kategori,
                                        style: TextStyle(
                                            color: isPemasukan
                                                ? Colors.green
                                                : Colors.red,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                    if (item.keterangan.isNotEmpty)
                                      Text(item.keterangan,
                                          style: const TextStyle(
                                              fontSize: 12)),
                                    Text(item.tanggal,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500)),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.orangeAccent,
                                          size: 20),
                                      onPressed: () =>
                                          _tampilkanFormEdit(item),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.redAccent, size: 20),
                                      onPressed: () => _hapus(item.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
  }
}
