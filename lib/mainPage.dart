import 'package:flutter/material.dart';
import 'package:app_keuangan/keuangan_db_helper.dart';
import 'package:intl/intl.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Menggunakan SQLite lokal — tidak perlu XAMPP/server/internet
  final KeuanganDbHelper _dbHelper = KeuanganDbHelper();

  final formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  Future<List<CatatanKeuangan>> getCatatanKeuangan() async {
    return await _dbHelper.semuaCatatan();
  }

  // fungsi simpan catatan keuangan ke SQLite lokal
  Future<void> postCatatanKeuangan(String nominal, String kategori) async {
    try {
      final catatan = CatatanKeuangan(
        nominal: nominal,
        kategori: kategori,
        keterangan: '',
        tanggal: DateFormat('dd-MM-yyyy').format(DateTime.now()),
      );
      await _dbHelper.tambahCatatan(catatan);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('data berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {}); // refresh list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('data gagal ditambahkan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void tampilkanForm(BuildContext context) {
    // deklarasi Controllers dan variable:
    final TextEditingController _nominal = TextEditingController();
    final List<String> _listKategori = ['Pemasukan', 'Belanja'];
    String _kategoriDipilih = 'Pemasukan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah Catatan Keuangan'),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nominal,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Nominal(Rp)',
                      prefixText: 'Rp. ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField(
                    value: _kategoriDipilih,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: _listKategori.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() {
                        _kategoriDipilih = newValue!;
                      });
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.all(12),
                    ),
                    onPressed: () async {
                      // validasi dulu: nominal tidak boleh kosong
                      if (_nominal.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('nominal harus diisi ya'),
                            backgroundColor: Colors.orangeAccent,
                          ),
                        );
                        return;
                      }
                      await postCatatanKeuangan(_nominal.text, _kategoriDipilih);
                      _nominal.clear();
                      setState(() {
                        _kategoriDipilih = 'Pemasukan';
                      });
                      Navigator.pop(context);
                    },
                    child: Text('Simpan'),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Doughlicious'),
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<CatatanKeuangan>>(
        future: getCatatanKeuangan(),
        builder: (context, snapshot) {
          // jika masih loading:
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          // jika terjadi error
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Belum ada catatan transaksi'));
          }
          // jika sukses, tampilkan data dalam bentuk ListView
          List<CatatanKeuangan> listData = snapshot.data!;
          return ListView.builder(
            itemCount: listData.length,
            itemBuilder: (context, index) {
              var catatan = listData[index];

              // agar warna dan icon pemasukan dan belanja berbeda
              bool isPemasukan =
                  catatan.kategori.toString().toLowerCase() == 'pemasukan';
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isPemasukan
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    child: Icon(
                      isPemasukan ? Icons.arrow_upward : Icons.arrow_downward,
                      color: isPemasukan ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text(
                    formatRupiah.format(double.tryParse(catatan.nominal) ?? 0),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text('Keterangan: ${catatan.kategori}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // menampilkan form input:
          tampilkanForm(context);
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.orangeAccent,
      ),
    );
  }
}
