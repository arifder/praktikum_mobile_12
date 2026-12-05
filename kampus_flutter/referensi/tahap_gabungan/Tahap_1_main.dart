import 'dart:convert';

import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
    home: const HomeShell(),
  ),
);

class Barang {
  final int id;
  final String kode;
  final String nama;
  final int stok;

  const Barang({
    required this.id,
    required this.kode,
    required this.nama,
    required this.stok,
  });

  factory Barang.fromJson(Map<String, dynamic> json) => Barang(
    id: (json['id'] as num).toInt(),
    kode: json['kode'] as String,
    nama: json['nama'] as String,
    stok: (json['stok'] as num).toInt(),
  );
}

class Mahasiswa {
  final int id;
  final String nim;
  final String nama;
  final String prodi;
  final String fakultas;
  final int angkatan;
  final String? fotoUrl;

  const Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.fakultas,
    required this.angkatan,
    this.fotoUrl,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: (json['id'] as num).toInt(),
    nim: json['nim'] as String,
    nama: json['nama'] as String,
    prodi: json['prodi'] as String,
    fakultas: json['fakultas'] as String,
    angkatan: (json['angkatan'] as num).toInt(),
    fotoUrl: json['foto_url'] as String?,
  );
}

class FotoMahasiswa extends StatelessWidget {
  final String? fotoUrl;
  final String nama;
  final double size;

  const FotoMahasiswa({
    super.key,
    required this.fotoUrl,
    required this.nama,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    final url = fotoUrl?.trim() ?? '';
    final inisial = nama.trim().isNotEmpty ? nama.trim()[0].toUpperCase() : '?';

    Widget fallback() => CircleAvatar(
      radius: size / 2,
      child: Text(inisial, style: const TextStyle(fontWeight: FontWeight.bold)),
    );

    if (url.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: size,
            height: size,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (_, __, ___) => fallback(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _pindahMenu(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _index == 0
          ? BarangPage(onBukaMahasiswa: () => _pindahMenu(1))
          : MahasiswaPage(onBukaInventaris: () => _pindahMenu(0)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pindahMenu,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventaris',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Data Mahasiswa',
          ),
        ],
      ),
    );
  }
}

class BarangPage extends StatelessWidget {
  final VoidCallback onBukaMahasiswa;
  const BarangPage({super.key, required this.onBukaMahasiswa});

  @override
  Widget build(BuildContext context) {
    const jsonLokal = '[{"id":1,"kode":"B001","nama":"Laptop","stok":5}]';
    final daftar = (jsonDecode(jsonLokal) as List)
        .map((item) => Barang.fromJson(item as Map<String, dynamic>))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris Laboratorium'),
        actions: [
          TextButton.icon(
            onPressed: onBukaMahasiswa,
            icon: const Icon(Icons.school),
            label: const Text('Data Mahasiswa'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: daftar.length,
        itemBuilder: (context, index) {
          final barang = daftar[index];
          return Card(
            child: ListTile(
              title: Text(barang.nama),
              subtitle: Text('${barang.kode} | Stok: ${barang.stok}'),
            ),
          );
        },
      ),
    );
  }
}

class MahasiswaPage extends StatelessWidget {
  final VoidCallback onBukaInventaris;
  const MahasiswaPage({super.key, required this.onBukaInventaris});

  @override
  Widget build(BuildContext context) {
    // JSON lokal untuk memahami model Mahasiswa dan gambar URL sebelum koneksi HTTP.
    const jsonLokal =
        '[{"id":1,"nim":"2201001","nama":"Andi Pratama","prodi":"Teknik Informatika","fakultas":"Fakultas Teknik","angkatan":2022,"foto_url":"https://i.pravatar.cc/200?img=12"}]';
    final daftar = (jsonDecode(jsonLokal) as List)
        .map((item) => Mahasiswa.fromJson(item as Map<String, dynamic>))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa Prodi'),
        actions: [
          TextButton.icon(
            onPressed: onBukaInventaris,
            icon: const Icon(Icons.inventory_2),
            label: const Text('Inventaris'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: daftar.length,
        itemBuilder: (context, index) {
          final m = daftar[index];
          return Card(
            child: ListTile(
              leading: FotoMahasiswa(fotoUrl: m.fotoUrl, nama: m.nama),
              title: Text('${m.nama} (${m.nim})'),
              subtitle: Text('${m.prodi} - ${m.fakultas}\nAngkatan: ${m.angkatan}'),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}
