import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_flutter/main.dart';

void main() {
  test('Model Barang dan Mahasiswa parsing JSON', () {
    final barang = Barang.fromJson({
      'id': 1,
      'kode': 'B001',
      'nama': 'Laptop',
      'stok': 5,
    });
    expect(barang.kode, 'B001');
    expect(barang.stok, 5);

    final mhs = Mahasiswa.fromJson({
      'id': 1,
      'nim': '2201001',
      'nama': 'Andi Pratama',
      'prodi': 'Teknik Informatika',
      'fakultas': 'Fakultas Teknik',
      'angkatan': 2022,
      'foto_url': 'https://i.pravatar.cc/200?img=12',
    });
    expect(mhs.nim, '2201001');
    expect(mhs.angkatan, 2022);
  });
}
