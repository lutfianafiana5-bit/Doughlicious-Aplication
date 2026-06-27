import 'package:flutter/material.dart';
import 'package:app_keuangan/keuangan_db_helper.dart';
import 'package:intl/intl.dart';

class BerandaPage extends StatefulWidget {
  final String username;
  const BerandaPage({super.key, required this.username});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final KeuanganDbHelper _dbHelper = KeuanganDbHelper();
  double _totalPemasukan = 0;
  double _totalBelanja = 0;
  List<CatatanKeuangan> _transaksiTerbaru = [];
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
    final pemasukan = await _dbHelper.totalPemasukan();
    final belanja = await _dbHelper.totalBelanja();
    final semua = await _dbHelper.semuaCatatan();
    setState(() {
      _totalPemasukan = pemasukan;
      _totalBelanja = belanja;
      _transaksiTerbaru = semua.take(5).toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final saldo = _totalPemasukan - _totalBelanja;
    final now = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Colors.orangeAccent))
        : RefreshIndicator(
            onRefresh: _loadData,
            color: Colors.orangeAccent,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header salam
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8F00), Color(0xFFFFA726)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.cake, color: Colors.white, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Halo, ${widget.username}!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          now,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Kartu Saldo
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: saldo >= 0
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: saldo >= 0
                            ? Colors.green.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saldo Bersih',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah.format(saldo),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: saldo >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pemasukan & Belanja
                  Row(
                    children: [
                      Expanded(
                        child: _kartuRingkasan(
                          label: 'Pemasukan',
                          jumlah: _totalPemasukan,
                          icon: Icons.arrow_upward,
                          warna: Colors.green,
                          bgWarna: const Color(0xFFE8F5E9),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _kartuRingkasan(
                          label: 'Belanja',
                          jumlah: _totalBelanja,
                          icon: Icons.arrow_downward,
                          warna: Colors.red,
                          bgWarna: const Color(0xFFFFEBEE),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Transaksi terbaru
                  const Text(
                    'Transaksi Terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _transaksiTerbaru.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(Icons.receipt_long,
                                    size: 48, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada transaksi',
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _transaksiTerbaru.length,
                          itemBuilder: (context, index) {
                            final item = _transaksiTerbaru[index];
                            final isPemasukan =
                                item.kategori.toLowerCase() == 'pemasukan';
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1,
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
                                subtitle: Text(
                                  item.keterangan.isNotEmpty
                                      ? item.keterangan
                                      : item.kategori,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Text(
                                  item.tanggal,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500),
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          );
  }

  Widget _kartuRingkasan({
    required String label,
    required double jumlah,
    required IconData icon,
    required Color warna,
    required Color bgWarna,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgWarna,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: warna, size: 18),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: warna,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah.format(jumlah),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: warna.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

extension on Color {
  Color get shade700 {
    if (this == Colors.green) return Colors.green.shade700;
    if (this == Colors.red) return Colors.red.shade700;
    return this;
  }
}
