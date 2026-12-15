/// Modul inti Smart Parking System.
/// Seluruh class domain, aturan bisnis, sensor, dan layanan didefinisikan di sini.
import 'dart:async';

/// Kemampuan kendaraan yang dapat mengisi daya.
abstract interface class DapatMengisiDaya {
  /// Mengembalikan kapasitas baterai dalam kWh.
  double get kapasitasBateraiKwh;
}

/// Kemampuan objek yang dapat memberikan potongan tarif.
abstract interface class DapatDiskon {
  /// Menghitung nominal potongan dari biaya awal.
  int hitungPotongan(int biayaAwal);
}

/// Mencatat aktivitas sederhana untuk keperluan demonstrasi.
mixin MixinPencatatan {
  /// Menampilkan pesan aktivitas dengan penanda waktu.
  void catat(String pesan) {
    print('[${DateTime.now().toIso8601String()}] $pesan');
  }
}

/// Exception dasar untuk kesalahan aturan bisnis parkir.
class ParkirException implements Exception {
  /// Membuat exception dengan pesan dan data kegagalan.
  ParkirException(this.pesan, {this.data});

  /// Pesan kesalahan yang dapat dibaca pengguna.
  final String pesan;

  /// Data tambahan yang menjelaskan objek atau input yang gagal.
  final Object? data;

  @override
  String toString() => 'ParkirException: $pesan (data: $data)';
}

/// Exception ketika tidak ada slot yang sesuai atau tersedia.
class SlotTidakTersediaException extends ParkirException {
  /// Membuat exception slot tidak tersedia.
  SlotTidakTersediaException(String pesan, {Object? data})
      : super(pesan, data: data);
}

/// Exception ketika aturan transaksi atau kendaraan dilanggar.
class AturanParkirException extends ParkirException {
  /// Membuat exception pelanggaran aturan parkir.
  AturanParkirException(String pesan, {Object? data})
      : super(pesan, data: data);
}

/// Exception ketika kendaraan tidak ditemukan.
class KendaraanTidakDitemukanException extends ParkirException {
  /// Membuat exception kendaraan tidak ditemukan.
  KendaraanTidakDitemukanException(String pesan, {Object? data})
      : super(pesan, data: data);
}

/// Superclass abstrak untuk seluruh kendaraan.
abstract class Kendaraan implements Comparable<Kendaraan> {
  /// Constructor untuk kendaraan umum.
  Kendaraan.umum({
    required this.nomorPolisi,
    required this.pemilik,
  }) : kategori = 'Umum';

  /// Named constructor kedua untuk kendaraan dinas.
  Kendaraan.dinas({
    required this.nomorPolisi,
    required this.pemilik,
  }) : kategori = 'Dinas';

  /// Nomor polisi kendaraan.
  final String nomorPolisi;

  /// Nama pemilik kendaraan.
  final String pemilik;

  /// Kategori kendaraan yang ditetapkan melalui constructor.
  final String kategori;

  /// Menghitung tarif per jam sesuai jenis kendaraan.
  int get tarifPerJam;

  /// Nama jenis kendaraan untuk tampilan.
  String get jenis;

  /// Menghitung biaya berdasarkan jumlah jam.
  int hitungTarif(int jam) {
    if (jam < 1) {
      throw AturanParkirException(
        'Durasi parkir minimal satu jam.',
        data: jam,
      );
    }
    return tarifPerJam * jam;
  }

  @override
  int compareTo(Kendaraan other) =>
      nomorPolisi.compareTo(other.nomorPolisi);

  @override
  String toString() => '$jenis - $nomorPolisi ($pemilik)';
}

/// Kendaraan motor.
class Motor extends Kendaraan {
  /// Membuat motor umum dengan kapasitas mesin bawaan 125 cc.
  Motor.reguler({
    required String nomorPolisi,
    required String pemilik,
  })  : kapasitasCc = 125,
        super.umum(nomorPolisi: nomorPolisi, pemilik: pemilik);

  /// Membuat motor dengan kapasitas mesin yang ditentukan.
  Motor.khusus({
    required String nomorPolisi,
    required String pemilik,
    required this.kapasitasCc,
  }) : super.dinas(nomorPolisi: nomorPolisi, pemilik: pemilik);

  /// Kapasitas mesin motor.
  final int kapasitasCc;

  @override
  int get tarifPerJam => 2000;

  @override
  String get jenis => 'Motor';
}

/// Kendaraan mobil.
class Mobil extends Kendaraan {
  /// Membuat mobil umum.
  Mobil({
    required String nomorPolisi,
    required String pemilik,
  }) : super.umum(nomorPolisi: nomorPolisi, pemilik: pemilik);

  @override
  int get tarifPerJam => 5000;

  @override
  String get jenis => 'Mobil';
}

/// Kendaraan listrik yang dapat mengisi daya.
class KendaraanListrik extends Kendaraan implements DapatMengisiDaya {
  /// Membuat kendaraan listrik dengan kapasitas baterai.
  KendaraanListrik({
    required String nomorPolisi,
    required String pemilik,
    required this.kapasitasBateraiKwh,
    this.inginMengisiDaya = true,
  }) : super.umum(nomorPolisi: nomorPolisi, pemilik: pemilik);

  @override
  final double kapasitasBateraiKwh;

  /// Menandakan apakah kendaraan meminta fasilitas pengisian daya.
  final bool inginMengisiDaya;

  @override
  int get tarifPerJam => 7000;

  @override
  String get jenis => 'Kendaraan Listrik';
}

/// Slot parkir yang menyimpan status keterisian.
class SlotParkir {
  /// Membuat slot parkir dengan kode dan jenis.
  SlotParkir({
    required this.kode,
    required this.jenisSlot,
    this.mendukungCharger = false,
  });

  /// Kode unik slot.
  final String kode;

  /// Jenis kendaraan yang didukung.
  final String jenisSlot;

  /// Menandakan slot memiliki fasilitas pengisian daya.
  final bool mendukungCharger;

  bool _terisi = false;
  String? _nomorPolisi;

  /// Status keterisian slot.
  bool get terisi => _terisi;

  /// Nomor polisi yang sedang menempati slot.
  String? get nomorPolisi => _nomorPolisi;

  /// Mengisi slot setelah memvalidasi statusnya.
  void tempati(Kendaraan kendaraan) {
    if (_terisi) {
      throw SlotTidakTersediaException(
        'Slot $kode sudah terisi.',
        data: kode,
      );
    }
    _terisi = true;
    _nomorPolisi = kendaraan.nomorPolisi;
  }

  /// Mengosongkan slot setelah memastikan slot memang terisi.
  void kosongkan() {
    if (!_terisi) {
      throw AturanParkirException(
        'Slot $kode sudah dalam keadaan kosong.',
        data: kode,
      );
    }
    _terisi = false;
    _nomorPolisi = null;
  }

  /// Memeriksa apakah kendaraan sesuai dengan jenis slot.
  bool cocokUntuk(Kendaraan kendaraan) {
    if (kendaraan is KendaraanListrik) {
      return kendaraan.inginMengisiDaya
          ? jenisSlot == 'Mobil' && mendukungCharger
          : jenisSlot == 'Mobil' && !mendukungCharger;
    }
    if (kendaraan is Motor) {
      return jenisSlot == 'Motor';
    }
    if (kendaraan is Mobil) {
      // Aturan tambahan: slot charger dikhususkan untuk kendaraan listrik.
      return jenisSlot == 'Mobil' && !mendukungCharger;
    }
    return false;
  }

  @override
  String toString() =>
      '$kode ($jenisSlot${mendukungCharger ? ', Charger' : ''}) - '
      '${_terisi ? 'Terisi' : 'Kosong'}';
}

/// Kartu langganan dengan diskon dan tanggal kedaluwarsa.
class KartuLangganan implements DapatDiskon {
  /// Membuat kartu langganan.
  KartuLangganan({
    required this.nomorKartu,
    required DateTime tanggalKedaluwarsa,
    int diskonPersen = 10,
  })  : _tanggalKedaluwarsa = tanggalKedaluwarsa,
        _diskonPersen = diskonPersen {
    _validasiDiskon(diskonPersen);
  }

  /// Nomor unik kartu langganan.
  final String nomorKartu;

  DateTime _tanggalKedaluwarsa;
  int _diskonPersen;

  /// Tanggal kedaluwarsa kartu.
  DateTime get tanggalKedaluwarsa => _tanggalKedaluwarsa;

  /// Persentase diskon; setter memvalidasi rentang 0 sampai 100.
  int get diskonPersen => _diskonPersen;

  /// Mengubah diskon setelah validasi.
  set diskonPersen(int nilai) {
    _validasiDiskon(nilai);
    _diskonPersen = nilai;
  }

  /// Getter terhitung untuk status aktif kartu.
  bool get aktif => DateTime.now().isBefore(_tanggalKedaluwarsa);

  void _validasiDiskon(int nilai) {
    if (nilai < 0 || nilai > 100) {
      throw AturanParkirException(
        'Diskon harus berada di antara 0 dan 100 persen.',
        data: nilai,
      );
    }
  }

  /// Memperpanjang kartu jika tanggal baru lebih jauh dari tanggal lama.
  void perpanjang(DateTime tanggalBaru) {
    if (!tanggalBaru.isAfter(_tanggalKedaluwarsa)) {
      throw AturanParkirException(
        'Tanggal perpanjangan harus setelah tanggal kedaluwarsa lama.',
        data: tanggalBaru,
      );
    }
    _tanggalKedaluwarsa = tanggalBaru;
  }

  @override
  int hitungPotongan(int biayaAwal) {
    if (!aktif) {
      return 0;
    }
    return (biayaAwal * _diskonPersen / 100).floor();
  }
}

/// Transaksi parkir dari kendaraan masuk sampai keluar.
class TransaksiParkir with MixinPencatatan implements Comparable<TransaksiParkir> {
  /// Membuat transaksi baru.
  TransaksiParkir({
    required this.kendaraan,
    required this.slot,
    required this.waktuMasuk,
    this.kartuLangganan,
  });

  /// Kendaraan pada transaksi.
  final Kendaraan kendaraan;

  /// Slot yang digunakan.
  final SlotParkir slot;

  /// Waktu kendaraan masuk.
  final DateTime waktuMasuk;

  /// Kartu langganan jika tersedia.
  final KartuLangganan? kartuLangganan;

  DateTime? _waktuKeluar;
  int? _biayaAkhir;

  /// Waktu keluar, null jika transaksi masih aktif.
  DateTime? get waktuKeluar => _waktuKeluar;

  /// Biaya akhir, null jika transaksi belum selesai.
  int? get biayaAkhir => _biayaAkhir;

  /// Status apakah transaksi masih aktif.
  bool get aktif => _waktuKeluar == null;

  /// Menghitung durasi parkir dengan pembulatan ke atas per jam.
  int hitungDurasiJam(DateTime waktuAkhir) {
    if (waktuAkhir.isBefore(waktuMasuk)) {
      throw AturanParkirException(
        'Waktu keluar tidak boleh sebelum waktu masuk.',
        data: waktuAkhir,
      );
    }
    final durasi = waktuAkhir.difference(waktuMasuk);
    final menit = durasi.inMinutes;
    if (menit == 0) {
      return 1;
    }
    return (menit / 60).ceil();
  }

  /// Menyelesaikan transaksi dan menghitung biaya setelah diskon.
  int selesaikan(DateTime waktuAkhir) {
    if (!aktif) {
      throw AturanParkirException(
        'Transaksi ini sudah selesai.',
        data: kendaraan.nomorPolisi,
      );
    }
    final durasiJam = hitungDurasiJam(waktuAkhir);

    final biayaAwal = kendaraan.hitungTarif(durasiJam);
    final potongan = kartuLangganan?.hitungPotongan(biayaAwal) ?? 0;
    _biayaAkhir = biayaAwal - potongan;
    _waktuKeluar = waktuAkhir;
    catat('Transaksi ${kendaraan.nomorPolisi} selesai: Rp$_biayaAkhir');
    return _biayaAkhir!;
  }

  @override
  int compareTo(TransaksiParkir other) =>
      waktuMasuk.compareTo(other.waktuMasuk);
}

/// Repository generik untuk menyimpan dan mencari data berdasarkan kunci.
class Repositori<T extends Comparable<T>> {
  /// Membuat repository kosong.
  Repositori();

  final Map<String, T> _data = <String, T>{};

  /// Jumlah data yang tersimpan.
  int get jumlah => _data.length;

  /// Menyimpan data menggunakan kunci unik.
  void simpan(String kunci, T nilai) {
    _data[kunci] = nilai;
  }

  /// Mengambil data berdasarkan kunci.
  T? cari(String kunci) => _data[kunci];

  /// Menghapus data berdasarkan kunci.
  void hapus(String kunci) {
    _data.remove(kunci);
  }

  /// Mengembalikan seluruh data.
  List<T> semua() => _data.values.toList();

  /// Mengembalikan data terurut berdasarkan urutan alami Comparable.
  List<T> semuaTerurut() {
    final hasil = semua();
    hasil.sort();
    return hasil;
  }
}

/// Abstraksi penyedia pembacaan sensor slot parkir.
abstract interface class PenyediaSensor {
  /// Membaca status sensor; true berarti slot terisi.
  Future<bool> bacaStatus(String kodeSlot);
}

/// Sensor simulasi dengan jeda respons.
class SensorSimulasi implements PenyediaSensor {
  /// Membuat sensor simulasi dengan data status.
  SensorSimulasi(this.status);

  /// Status sensor per kode slot.
  final Map<String, bool> status;

  @override
  Future<bool> bacaStatus(String kodeSlot) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!status.containsKey(kodeSlot)) {
      throw KendaraanTidakDitemukanException(
        'Sensor untuk slot $kodeSlot tidak ditemukan.',
        data: kodeSlot,
      );
    }
    return status[kodeSlot]!;
  }
}

/// Sensor palsu yang digunakan untuk pengujian.
class SensorPalsu implements PenyediaSensor {
  /// Membuat sensor palsu dengan data dan daftar sensor gagal.
  SensorPalsu({
    required this.status,
    this.kodeGagal = const <String>{},
  });

  /// Status yang dikembalikan sensor palsu.
  final Map<String, bool> status;

  /// Kode slot yang disimulasikan mengalami kegagalan.
  final Set<String> kodeGagal;

  @override
  Future<bool> bacaStatus(String kodeSlot) async {
    if (kodeGagal.contains(kodeSlot)) {
      throw ParkirException(
        'Sensor $kodeSlot gagal merespons.',
        data: kodeSlot,
      );
    }
    final nilai = status[kodeSlot];
    if (nilai == null) {
      throw KendaraanTidakDitemukanException(
        'Data sensor $kodeSlot tidak tersedia.',
        data: kodeSlot,
      );
    }
    return nilai;
  }
}

/// Hasil pembacaan sensor untuk satu slot.
class HasilSensor {
  /// Membuat hasil pembacaan.
  HasilSensor({
    required this.kodeSlot,
    required this.terisi,
    this.pesanError,
  });

  /// Kode slot yang dibaca.
  final String kodeSlot;

  /// Status keterisian, null jika pembacaan gagal.
  final bool? terisi;

  /// Pesan kegagalan jika ada.
  final String? pesanError;
}

/// Layanan utama untuk mengelola parkir.
class ManajemenParkir with MixinPencatatan {
  /// Membuat layanan dengan dependensi sensor yang disuntikkan.
  ManajemenParkir({
    required this.penyediaSensor,
    required List<SlotParkir> daftarSlot,
  }) : slot = daftarSlot;

  /// Abstraksi sensor yang diberikan dari luar (Dependency Injection).
  final PenyediaSensor penyediaSensor;

  /// Daftar slot parkir.
  final List<SlotParkir> slot;

  final Repositori<Kendaraan> _kendaraan = Repositori<Kendaraan>();
  final Repositori<TransaksiParkir> _transaksi =
      Repositori<TransaksiParkir>();

  /// Mendaftarkan kendaraan dan menempatkannya pada slot yang cocok.
  TransaksiParkir kendaraanMasuk({
    required Kendaraan kendaraan,
    required DateTime waktuMasuk,
    KartuLangganan? kartuLangganan,
  }) {
    final transaksiAktif = _transaksi.semua().any(
          (item) =>
              item.aktif &&
              item.kendaraan.nomorPolisi == kendaraan.nomorPolisi,
        );
    if (transaksiAktif) {
      throw AturanParkirException(
        'Kendaraan ${kendaraan.nomorPolisi} masih tercatat parkir.',
        data: kendaraan.nomorPolisi,
      );
    }

    SlotParkir? slotTerpilih;
    for (final kandidat in slot) {
      if (!kandidat.terisi && kandidat.cocokUntuk(kendaraan)) {
        slotTerpilih = kandidat;
        break;
      }
    }

    if (slotTerpilih == null) {
      throw SlotTidakTersediaException(
        'Tidak ada slot yang cocok untuk ${kendaraan.jenis}.',
        data: kendaraan.nomorPolisi,
      );
    }

    slotTerpilih.tempati(kendaraan);
    final transaksi = TransaksiParkir(
      kendaraan: kendaraan,
      slot: slotTerpilih,
      waktuMasuk: waktuMasuk,
      kartuLangganan: kartuLangganan,
    );
    _kendaraan.simpan(kendaraan.nomorPolisi, kendaraan);
    _transaksi.simpan(
      '${kendaraan.nomorPolisi}_${waktuMasuk.microsecondsSinceEpoch}',
      transaksi,
    );
    catat('${kendaraan.nomorPolisi} masuk ke ${slotTerpilih.kode}');
    return transaksi;
  }

  /// Memproses kendaraan keluar dan mengosongkan slot.
  int kendaraanKeluar({
    required String nomorPolisi,
    required DateTime waktuKeluar,
  }) {
    final transaksi = _transaksi.semua().where(
      (item) => item.aktif && item.kendaraan.nomorPolisi == nomorPolisi,
    );
    if (transaksi.isEmpty) {
      throw KendaraanTidakDitemukanException(
        'Tidak ada transaksi aktif untuk $nomorPolisi.',
        data: nomorPolisi,
      );
    }
    final aktif = transaksi.first;
    final biaya = aktif.selesaikan(waktuKeluar);
    aktif.slot.kosongkan();
    return biaya;
  }

  /// Mencari kendaraan berdasarkan nomor polisi melalui Map.
  Kendaraan cariKendaraan(String nomorPolisi) {
    final hasil = _kendaraan.cari(nomorPolisi);
    if (hasil == null) {
      throw KendaraanTidakDitemukanException(
        'Kendaraan $nomorPolisi tidak ditemukan.',
        data: nomorPolisi,
      );
    }
    return hasil;
  }

  /// Mengembalikan daftar kendaraan yang tersimpan.
  List<Kendaraan> semuaKendaraan() => _kendaraan.semuaTerurut();

  /// Mengembalikan transaksi yang sudah selesai.
  List<TransaksiParkir> transaksiSelesai() =>
      _transaksi.semua().where((item) => !item.aktif).toList();

  /// Menghitung pendapatan transaksi yang selesai pada tanggal tertentu.
  int pendapatanHarian(DateTime tanggal) {
    return _transaksi.semua()
        .where(
          (item) =>
              item.waktuKeluar != null &&
              item.waktuKeluar!.year == tanggal.year &&
              item.waktuKeluar!.month == tanggal.month &&
              item.waktuKeluar!.day == tanggal.day,
        )
        .fold<int>(0, (total, item) => total + (item.biayaAkhir ?? 0));
  }

  /// Menghitung jumlah slot yang sedang terisi.
  int get jumlahSlotTerisi => slot.where((item) => item.terisi).length;

  /// Menghitung jumlah seluruh slot.
  int get jumlahSlot => slot.length;

  /// Persentase keterisian slot.
  double get persentaseKeterisian =>
      jumlahSlot == 0 ? 0 : jumlahSlotTerisi / jumlahSlot * 100;

  /// Membuat ringkasan dashboard berisi kapasitas dan status setiap slot.
  String buatDashboard() {
    final jumlahTersedia = jumlahSlot - jumlahSlotTerisi;
    final rincianSlot = slot.map((item) => '- $item').join('\n');
    return 'DASHBOARD STATUS PARKIR\n'
        'Total slot: $jumlahSlot\n'
        'Slot terisi: $jumlahSlotTerisi\n'
        'Slot tersedia: $jumlahTersedia\n'
        'Persentase keterisian: '
        '${persentaseKeterisian.toStringAsFixed(1)}%\n'
        'Rincian slot:\n$rincianSlot';
  }

  /// Mengolah seluruh sensor secara bersamaan.
  ///
  /// Kegagalan satu sensor tidak menghentikan pembacaan sensor lainnya.
  Future<List<HasilSensor>> bacaSemuaSensor({
    Duration batasWaktu = const Duration(seconds: 2),
  }) async {
    final tugas = slot.map((item) async {
      try {
        final status = await penyediaSensor
            .bacaStatus(item.kode)
            .timeout(batasWaktu);
        return HasilSensor(kodeSlot: item.kode, terisi: status);
      } on TimeoutException catch (error) {
        return HasilSensor(
          kodeSlot: item.kode,
          terisi: null,
          pesanError: error.toString(),
        );
      } on Exception catch (error) {
        return HasilSensor(
          kodeSlot: item.kode,
          terisi: null,
          pesanError: error.toString(),
        );
      }
    });

    return Future.wait(tugas);
  }

  /// Menghasilkan aliran perubahan status slot secara berkala.
  Stream<String> pantauStatusSlot({int jumlahPutaran = 2}) async* {
    for (var putaran = 0; putaran < jumlahPutaran; putaran++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      for (final item in slot) {
        yield '${item.kode}: ${item.terisi ? 'Terisi' : 'Kosong'}';
      }
    }
  }

  /// Memproses daftar kendaraan secara polimorfis tanpa rantai pemeriksaan tipe.
  static List<String> ringkasanKendaraan(List<Kendaraan> daftar) {
    return daftar
        .map((kendaraan) =>
            '${kendaraan.jenis} ${kendaraan.nomorPolisi}: '
            'Rp${kendaraan.hitungTarif(1)}/jam')
        .toList();
  }

  /// Mengambil kendaraan listrik dari daftar melalui penyaringan kapabilitas.
  static List<Kendaraan> kendaraanDenganKemampuanIsiDaya(
    List<Kendaraan> daftar,
  ) {
    return daftar.whereType<DapatMengisiDaya>().cast<Kendaraan>().toList();
  }

  /// Mengambil jenis kendaraan unik dari koleksi.
  static Set<String> jenisKendaraanUnik(List<Kendaraan> daftar) {
    return daftar.map((item) => item.jenis).toSet();
  }
}

/// Menampilkan laporan parkir.
class LaporanParkir {
  /// Membuat laporan berdasarkan layanan manajemen parkir.
  LaporanParkir(this.manajemen);

  /// Layanan yang menjadi sumber data laporan.
  final ManajemenParkir manajemen;

  /// Menghasilkan teks laporan keterisian dan pendapatan.
  String buatLaporan(DateTime tanggal) {
    final pendapatan = manajemen.pendapatanHarian(tanggal);
    return 'LAPORAN PARKIR\n'
        'Tanggal: ${tanggal.year}-${tanggal.month}-${tanggal.day}\n'
        'Slot terisi: ${manajemen.jumlahSlotTerisi}/'
        '${manajemen.jumlahSlot}\n'
        'Keterisian: ${manajemen.persentaseKeterisian.toStringAsFixed(1)}%\n'
        'Pendapatan: Rp$pendapatan';
  }
}
