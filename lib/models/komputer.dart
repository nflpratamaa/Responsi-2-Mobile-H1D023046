// Model untuk data Komputer/Inventaris
class Komputer {
  final int? id;
  final String nama;
  final int harga;
  final int jumlah;
  final String tanggalMasuk;

  Komputer({
    this.id,
    required this.nama,
    required this.harga,
    required this.jumlah,
    required this.tanggalMasuk,
  });

  // Factory constructor untuk membuat object dari JSON
  factory Komputer.fromJson(Map<String, dynamic> json) {
    return Komputer(
      id: int.parse(json['id'].toString()),
      nama: json['nama'],
      harga: int.parse(json['harga'].toString()),
      jumlah: int.parse(json['jumlah'].toString()),
      tanggalMasuk: json['tanggal_masuk'],
    );
  }

  // Method untuk mengkonversi object ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'jumlah': jumlah,
      'tanggal_masuk': tanggalMasuk,
    };
  }
}
