import 'package:flutter/material.dart';
import 'package:app_keuangan/beranda_page.dart';
import 'package:app_keuangan/tambah_page.dart';
import 'package:app_keuangan/riwayat_page.dart';
import 'package:app_keuangan/profil_page.dart';

class Dashboard extends StatefulWidget {
  final String username;
  const Dashboard({super.key, required this.username});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _halamanAktif = 0;

  // Key untuk paksa rebuild Beranda & Riwayat saat data berubah
  Key _berandaKey = UniqueKey();
  Key _riwayatKey = UniqueKey();

  void _refreshSemuaHalaman() {
    setState(() {
      _berandaKey = UniqueKey();
      _riwayatKey = UniqueKey();
      _halamanAktif = 0; // kembali ke beranda setelah tambah
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> halaman = [
      BerandaPage(key: _berandaKey, username: widget.username),
      TambahPage(onTambah: _refreshSemuaHalaman),
      RiwayatPage(key: _riwayatKey),
      ProfilPage(username: widget.username),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.cake, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              'Doughlicious',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: IndexedStack(
        index: _halamanAktif,
        children: halaman,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _halamanAktif,
        onTap: (index) {
          setState(() {
            // Refresh beranda & riwayat setiap diklik
            if (index == 0) _berandaKey = UniqueKey();
            if (index == 2) _riwayatKey = UniqueKey();
            _halamanAktif = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orangeAccent,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Tambah',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
