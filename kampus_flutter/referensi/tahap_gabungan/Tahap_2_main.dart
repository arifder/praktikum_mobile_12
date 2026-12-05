import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
    home: const HomeShell(),
  ),
);

const barangApiUrl = 'http://127.0.0.1:8000/barang.php';
const mahasiswaApiUrl = 'http://127.0.0.1:8000/mahasiswa.php';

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

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class RestClient {
  final http.Client client;
  RestClient(this.client);

  Future<dynamic> request(
    String baseUrl,
    String method, {
    int? id,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse(
      baseUrl,
    ).replace(queryParameters: id == null ? null : {'id': '$id'});
    late http.Response response;
    try {
      response = await client
          .send(
            http.Request(method, uri)
              ..headers['Content-Type'] = 'application/json'
              ..body = body == null ? '' : jsonEncode(body),
          )
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      throw ApiException('Tidak dapat menghubungi server: $e');
    }
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        throw ApiException('Respons server bukan JSON yang valid');
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final pesan = data is Map ? data['error']?.toString() : null;
      throw ApiException(
        'HTTP ${response.statusCode}: ${pesan ?? 'Permintaan gagal'}',
      );
    }
    return data;
  }
}

class BarangApi {
  final RestClient rest;
  BarangApi(http.Client client) : rest = RestClient(client);

  void close() => rest.client.close();

  Future<List<Barang>> semua() async {
    final data = await rest.request(barangApiUrl, 'GET');
    if (data is! List) throw ApiException('Format daftar tidak sesuai');
    return data.map((x) => Barang.fromJson(x as Map<String, dynamic>)).toList();
  }
}

class MahasiswaApi {
  final RestClient rest;
  MahasiswaApi(http.Client client) : rest = RestClient(client);

  void close() => rest.client.close();

  Future<List<Mahasiswa>> semua() async {
    final data = await rest.request(mahasiswaApiUrl, 'GET');
    if (data is! List) throw ApiException('Format daftar tidak sesuai');
    return data
        .map((x) => Mahasiswa.fromJson(x as Map<String, dynamic>))
        .toList();
  }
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

  void _pindahMenu(int index) => setState(() => _index = index);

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

class BarangPage extends StatefulWidget {
  final VoidCallback onBukaMahasiswa;
  const BarangPage({super.key, required this.onBukaMahasiswa});

  @override
  State<BarangPage> createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  final BarangApi api = BarangApi(http.Client());
  List<Barang> daftar = [];
  bool loading = false;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    muat();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  Future<void> muat() async {
    setState(() {
      loading = true;
      pesanError = null;
    });
    try {
      final hasil = await api.semua();
      if (!mounted) return;
      setState(() => daftar = hasil);
    } catch (e) {
      if (!mounted) return;
      setState(() => pesanError = '$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventaris Laboratorium'),
        actions: [
          TextButton.icon(
            onPressed: widget.onBukaMahasiswa,
            icon: const Icon(Icons.school),
            label: const Text('Data Mahasiswa'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(child: Text('Data Inventaris dari PHP + MySQL')),
                IconButton(
                  onPressed: loading ? null : muat,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          if (pesanError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(pesanError!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: Text(
                      loading
                          ? 'Memuat...'
                          : 'Belum ada data atau gagal dimuat',
                    ),
                  )
                : ListView.builder(
                    itemCount: daftar.length,
                    itemBuilder: (context, i) {
                      final b = daftar[i];
                      return Card(
                        child: ListTile(
                          title: Text(b.nama),
                          subtitle: Text('${b.kode} | Stok: ${b.stok}'),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class MahasiswaPage extends StatefulWidget {
  final VoidCallback onBukaInventaris;
  const MahasiswaPage({super.key, required this.onBukaInventaris});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final MahasiswaApi api = MahasiswaApi(http.Client());
  List<Mahasiswa> daftar = [];
  bool loading = false;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    muat();
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  Future<void> muat() async {
    setState(() {
      loading = true;
      pesanError = null;
    });
    try {
      final hasil = await api.semua();
      if (!mounted) return;
      setState(() => daftar = hasil);
    } catch (e) {
      if (!mounted) return;
      setState(() => pesanError = '$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Mahasiswa Prodi'),
        actions: [
          TextButton.icon(
            onPressed: widget.onBukaInventaris,
            icon: const Icon(Icons.inventory_2),
            label: const Text('Inventaris'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(child: Text('Data Mahasiswa dari PHP + MySQL')),
                IconButton(
                  onPressed: loading ? null : muat,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          if (pesanError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(pesanError!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: Text(
                      loading
                          ? 'Memuat...'
                          : 'Belum ada data atau gagal dimuat',
                    ),
                  )
                : ListView.builder(
                    itemCount: daftar.length,
                    itemBuilder: (context, i) {
                      final m = daftar[i];
                      return Card(
                        child: ListTile(
                          leading: FotoMahasiswa(
                            fotoUrl: m.fotoUrl,
                            nama: m.nama,
                          ),
                          title: Text('${m.nama} (${m.nim})'),
                          subtitle: Text(
                            '${m.prodi} - ${m.fakultas}\nAngkatan: ${m.angkatan}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
