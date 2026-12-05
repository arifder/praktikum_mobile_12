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

  Future<void> tambah(String kode, String nama, int stok) async {
    await rest.request(
      barangApiUrl,
      'POST',
      body: {'kode': kode, 'nama': nama, 'stok': stok},
    );
  }

  Future<void> ubah(Barang barang, String kode, String nama, int stok) async {
    await rest.request(
      barangApiUrl,
      'PUT',
      id: barang.id,
      body: {'kode': kode, 'nama': nama, 'stok': stok},
    );
  }

  Future<void> ubahStok(Barang barang, int stok) async {
    await rest.request(
      barangApiUrl,
      'PATCH',
      id: barang.id,
      body: {'stok': stok},
    );
  }

  Future<void> hapus(Barang barang) async {
    await rest.request(barangApiUrl, 'DELETE', id: barang.id);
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

  Future<void> tambah(Map<String, dynamic> payload) async {
    await rest.request(mahasiswaApiUrl, 'POST', body: payload);
  }

  Future<void> ubah(Mahasiswa mhs, Map<String, dynamic> payload) async {
    await rest.request(mahasiswaApiUrl, 'PUT', id: mhs.id, body: payload);
  }

  Future<void> ubahAngkatan(Mahasiswa mhs, int angkatan) async {
    await rest.request(
      mahasiswaApiUrl,
      'PATCH',
      id: mhs.id,
      body: {'angkatan': angkatan},
    );
  }

  Future<void> hapus(Mahasiswa mhs) async {
    await rest.request(mahasiswaApiUrl, 'DELETE', id: mhs.id);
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

  Future<void> aksi(Future<void> Function() fn) async {
    try {
      await fn();
      if (!mounted) return;
      await muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> bukaForm({Barang? barang}) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => BarangFormPage(barang: barang)),
    );
    if (hasil == null || !mounted) return;
    await aksi(
      () => barang == null
          ? api.tambah(
              hasil['kode'] as String,
              hasil['nama'] as String,
              hasil['stok'] as int,
            )
          : api.ubah(
              barang,
              hasil['kode'] as String,
              hasil['nama'] as String,
              hasil['stok'] as int,
            ),
    );
  }

  Future<void> tambahSatuStok(Barang barang) async {
    await aksi(() => api.ubahStok(barang, barang.stok + 1));
  }

  Future<void> konfirmasiHapus(Barang barang) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('Hapus ${barang.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju == true) await aksi(() => api.hapus(barang));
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
                          trailing: Wrap(
                            spacing: 1,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: 'Edit',
                                onPressed: () => bukaForm(barang: b),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                tooltip: 'Tambah stok',
                                onPressed: () => tambahSatuStok(b),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Hapus',
                                onPressed: () => konfirmasiHapus(b),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BarangFormPage extends StatefulWidget {
  final Barang? barang;
  const BarangFormPage({super.key, this.barang});
  @override
  State<BarangFormPage> createState() => _BarangFormPageState();
}

class _BarangFormPageState extends State<BarangFormPage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController kode;
  late final TextEditingController nama;
  late final TextEditingController stok;

  @override
  void initState() {
    super.initState();
    kode = TextEditingController(text: widget.barang?.kode ?? '');
    nama = TextEditingController(text: widget.barang?.nama ?? '');
    stok = TextEditingController(text: widget.barang?.stok.toString() ?? '0');
  }

  @override
  void dispose() {
    kode.dispose();
    nama.dispose();
    stok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.barang == null ? 'Tambah Barang' : 'Edit Barang'),
    ),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: kode,
            decoration: const InputDecoration(labelText: 'Kode'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Kode wajib diisi' : null,
          ),
          TextFormField(
            controller: nama,
            decoration: const InputDecoration(labelText: 'Nama'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
          ),
          TextFormField(
            controller: stok,
            decoration: const InputDecoration(labelText: 'Stok'),
            keyboardType: TextInputType.number,
            validator: (v) => int.tryParse(v ?? '') == null || int.parse(v!) < 0
                ? 'Stok harus bilangan bulat >= 0'
                : null,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(context, {
                'kode': kode.text.trim(),
                'nama': nama.text.trim(),
                'stok': int.parse(stok.text),
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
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

  Future<void> aksi(Future<void> Function() fn) async {
    try {
      await fn();
      if (!mounted) return;
      await muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> bukaForm({Mahasiswa? mhs}) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => MahasiswaFormPage(mahasiswa: mhs)),
    );
    if (hasil == null || !mounted) return;
    await aksi(() => mhs == null ? api.tambah(hasil) : api.ubah(mhs, hasil));
  }

  Future<void> tambahSatuAngkatan(Mahasiswa mhs) async {
    await aksi(() => api.ubahAngkatan(mhs, mhs.angkatan + 1));
  }

  Future<void> konfirmasiHapus(Mahasiswa mhs) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus mahasiswa?'),
        content: Text('Hapus ${mhs.nama} (${mhs.nim})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju == true) await aksi(() => api.hapus(mhs));
  }

  void lihatDetail(Mahasiswa m) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(m.nama),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FotoMahasiswa(fotoUrl: m.fotoUrl, nama: m.nama, size: 110),
            const SizedBox(height: 12),
            Text('NIM: ${m.nim}'),
            Text('Prodi: ${m.prodi}'),
            Text('Fakultas: ${m.fakultas}'),
            Text('Angkatan: ${m.angkatan}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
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
                          onTap: () => lihatDetail(m),
                          leading: FotoMahasiswa(
                            fotoUrl: m.fotoUrl,
                            nama: m.nama,
                          ),
                          title: Text('${m.nama} (${m.nim})'),
                          subtitle: Text(
                            '${m.prodi} - ${m.fakultas}\nAngkatan: ${m.angkatan}',
                          ),
                          isThreeLine: true,
                          trailing: Wrap(
                            spacing: 1,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: 'Edit',
                                onPressed: () => bukaForm(mhs: m),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                tooltip: 'Angkatan +1 (PATCH)',
                                onPressed: () => tambahSatuAngkatan(m),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Hapus',
                                onPressed: () => konfirmasiHapus(m),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class MahasiswaFormPage extends StatefulWidget {
  final Mahasiswa? mahasiswa;
  const MahasiswaFormPage({super.key, this.mahasiswa});
  @override
  State<MahasiswaFormPage> createState() => _MahasiswaFormPageState();
}

class _MahasiswaFormPageState extends State<MahasiswaFormPage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nim;
  late final TextEditingController nama;
  late final TextEditingController prodi;
  late final TextEditingController fakultas;
  late final TextEditingController angkatan;
  late final TextEditingController fotoUrl;

  @override
  void initState() {
    super.initState();
    nim = TextEditingController(text: widget.mahasiswa?.nim ?? '');
    nama = TextEditingController(text: widget.mahasiswa?.nama ?? '');
    prodi = TextEditingController(text: widget.mahasiswa?.prodi ?? '');
    fakultas = TextEditingController(text: widget.mahasiswa?.fakultas ?? '');
    angkatan = TextEditingController(
      text: widget.mahasiswa?.angkatan.toString() ?? '2024',
    );
    fotoUrl = TextEditingController(text: widget.mahasiswa?.fotoUrl ?? '');
  }

  @override
  void dispose() {
    nim.dispose();
    nama.dispose();
    prodi.dispose();
    fakultas.dispose();
    angkatan.dispose();
    fotoUrl.dispose();
    super.dispose();
  }

  String? _validasiUrl(String? v) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'URL harus diawali http:// atau https://';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.mahasiswa == null ? 'Tambah Mahasiswa' : 'Edit Mahasiswa',
      ),
    ),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: FotoMahasiswa(
              fotoUrl: fotoUrl.text,
              nama: nama.text,
              size: 84,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: nim,
            decoration: const InputDecoration(labelText: 'NIM'),
            validator: (v) =>
                v == null || v.trim().length < 4 ? 'NIM minimal 4 karakter' : null,
          ),
          TextFormField(
            controller: nama,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            onChanged: (_) => setState(() {}),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
          ),
          TextFormField(
            controller: prodi,
            decoration: const InputDecoration(labelText: 'Program Studi (Prodi)'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Prodi wajib diisi' : null,
          ),
          TextFormField(
            controller: fakultas,
            decoration: const InputDecoration(labelText: 'Fakultas'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Fakultas wajib diisi' : null,
          ),
          TextFormField(
            controller: angkatan,
            decoration: const InputDecoration(labelText: 'Angkatan'),
            keyboardType: TextInputType.number,
            validator: (v) {
              final tahun = int.tryParse(v ?? '');
              if (tahun == null || tahun < 1990 || tahun > 2100) {
                return 'Angkatan harus angka 1990 - 2100';
              }
              return null;
            },
          ),
          TextFormField(
            controller: fotoUrl,
            decoration: const InputDecoration(
              labelText: 'URL Gambar / Foto (opsional)',
              hintText: 'https://contoh.com/foto.jpg',
            ),
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() {}),
            validator: _validasiUrl,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final urlText = fotoUrl.text.trim();
              Navigator.pop(context, {
                'nim': nim.text.trim(),
                'nama': nama.text.trim(),
                'prodi': prodi.text.trim(),
                'fakultas': fakultas.text.trim(),
                'angkatan': int.parse(angkatan.text),
                'foto_url': urlText.isEmpty ? null : urlText,
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
