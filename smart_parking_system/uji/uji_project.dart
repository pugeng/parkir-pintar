import '../lib/smart_parking.dart';

/// Menjalankan pemeriksaan manual sesuai pola periksa() pada instruksi.
Future<void> main() async {
  var lulus = 0;
  var gagal = 0;

  Future<void> periksa(String nama, Future<bool> Function() aksi) async {
    try {
      final hasil = await aksi();
      if (hasil) {
        lulus++;
        print('[LULUS] $nama');
      } else {
        gagal++;
        print('[GAGAL] $nama');
      }
    } catch (error) {
      gagal++;
      print('[GAGAL] $nama: $error');
    }
  }

  final waktu = DateTime(2026, 12, 1, 10);
  final slot = <SlotParkir>[
    SlotParkir(kode: 'M-01', jenisSlot: 'Motor'),
    SlotParkir(kode: 'C-01', jenisSlot: 'Mobil'),
    SlotParkir(
      kode: 'EV-01',
      jenisSlot: 'Mobil',
      mendukungCharger: true,
    ),
  ];
  final layanan = ManajemenParkir(
    penyediaSensor: SensorPalsu(
      status: <String, bool>{
        'M-01': false,
        'C-01': true,
        'EV-01': false,
      },
    ),
    daftarSlot: slot,
  );
  final motor = Motor.reguler(nomorPolisi: 'P 1111 AA', pemilik: 'Ayu');
  final mobil = Mobil(nomorPolisi: 'P 2222 BB', pemilik: 'Bima');
  final listrik = KendaraanListrik(
    nomorPolisi: 'P 3333 CC',
    pemilik: 'Cici',
    kapasitasBateraiKwh: 40,
  );

  await periksa('Motor memiliki tarif Rp2.000 per jam', () async {
    return motor.hitungTarif(1) == 2000;
  });

  await periksa('Mobil memiliki tarif Rp5.000 per jam', () async {
    return mobil.hitungTarif(1) == 5000;
  });

  await periksa('Kendaraan listrik memiliki tarif Rp7.000 per jam', () async {
    return listrik.hitungTarif(1) == 7000;
  });

  await periksa('Durasi 61 menit dibulatkan menjadi 2 jam', () async {
    final transaksi = TransaksiParkir(
      kendaraan: motor,
      slot: slot.first,
      waktuMasuk: waktu,
    );
    return transaksi.hitungDurasiJam(
          waktu.add(const Duration(minutes: 61)),
        ) ==
        2;
  });

  await periksa('Kendaraan listrik memperoleh slot charger', () async {
    final transaksi = layanan.kendaraanMasuk(
      kendaraan: listrik,
      waktuMasuk: waktu,
    );
    return transaksi.slot.mendukungCharger;
  });

  await periksa('Pencarian kendaraan berdasarkan nomor polisi', () async {
    return layanan.cariKendaraan('P 3333 CC').nomorPolisi == 'P 3333 CC';
  });

  await periksa('Kendaraan yang sudah tercatat tidak boleh masuk dua kali',
      () async {
    try {
      layanan.kendaraanMasuk(
        kendaraan: listrik,
        waktuMasuk: waktu.add(const Duration(minutes: 1)),
      );
      return false;
    } on AturanParkirException {
      return true;
    }
  });

  await periksa('Kendaraan listrik ditolak pada slot tanpa charger',
      () async {
    final layananBaru = ManajemenParkir(
      penyediaSensor: SensorPalsu(status: const <String, bool>{}),
      daftarSlot: <SlotParkir>[
        SlotParkir(kode: 'C-02', jenisSlot: 'Mobil'),
      ],
    );
    try {
      layananBaru.kendaraanMasuk(
        kendaraan: KendaraanListrik(
          nomorPolisi: 'P 4444 DD',
          pemilik: 'Dodi',
          kapasitasBateraiKwh: 50,
        ),
        waktuMasuk: waktu,
      );
      return false;
    } on SlotTidakTersediaException {
      return true;
    }
  });

  await periksa('Kendaraan keluar tanpa transaksi aktif ditolak', () async {
    try {
      layanan.kendaraanKeluar(
        nomorPolisi: 'P 9999 ZZ',
        waktuKeluar: waktu.add(const Duration(hours: 1)),
      );
      return false;
    } on KendaraanTidakDitemukanException {
      return true;
    }
  });

  await periksa('Diskon kartu langganan dihitung 10 persen', () async {
    final kartu = KartuLangganan(
      nomorKartu: 'SUB-TEST',
      tanggalKedaluwarsa: waktu.add(const Duration(days: 30)),
      diskonPersen: 10,
    );
    return kartu.hitungPotongan(10000) == 1000;
  });

  await periksa('Persentase diskon di luar rentang ditolak', () async {
    final kartu = KartuLangganan(
      nomorKartu: 'SUB-ERR',
      tanggalKedaluwarsa: waktu.add(const Duration(days: 30)),
    );
    try {
      kartu.diskonPersen = 150;
      return false;
    } on AturanParkirException {
      return true;
    }
  });

  await periksa('Slot kosong tidak dapat dikosongkan lagi', () async {
    try {
      slot.first.kosongkan();
      return false;
    } on AturanParkirException {
      return true;
    }
  });

  await periksa('Sensor yang gagal tidak menghentikan sensor lain', () async {
    final layananSensor = ManajemenParkir(
      penyediaSensor: SensorPalsu(
        status: const <String, bool>{'A': true, 'B': false},
        kodeGagal: const <String>{'B'},
      ),
      daftarSlot: <SlotParkir>[
        SlotParkir(kode: 'A', jenisSlot: 'Motor'),
        SlotParkir(kode: 'B', jenisSlot: 'Motor'),
      ],
    );
    final hasil = await layananSensor.bacaSemuaSensor();
    return hasil.length == 2 &&
        hasil.first.terisi == true &&
        hasil.last.terisi == null;
  });

  await periksa('Kartu langganan menolak tanggal perpanjangan yang mundur',
      () async {
    final kartu = KartuLangganan(
      nomorKartu: 'SUB-DATE',
      tanggalKedaluwarsa: waktu.add(const Duration(days: 30)),
    );
    try {
      kartu.perpanjang(waktu.add(const Duration(days: 2)));
      return false;
    } on AturanParkirException {
      return true;
    }
  });

  await periksa('Stream menghasilkan status slot', () async {
    final hasil = <String>[];
    await for (final item in layanan.pantauStatusSlot(jumlahPutaran: 1)) {
      hasil.add(item);
    }
    return hasil.isNotEmpty;
  });


  await periksa(
    'Slot charger hanya dapat digunakan kendaraan listrik yang meminta pengisian',
    () async {
    final layananCharger = ManajemenParkir(
      penyediaSensor: SensorPalsu(status: const <String, bool>{}),
      daftarSlot: <SlotParkir>[
        SlotParkir(
          kode: 'EV-KHUSUS',
          jenisSlot: 'Mobil',
          mendukungCharger: true,
        ),
      ],
    );
    try {
      layananCharger.kendaraanMasuk(
        kendaraan: Mobil(nomorPolisi: 'P 5555 EE', pemilik: 'Eka'),
        waktuMasuk: waktu,
      );
      return false;
    } on SlotTidakTersediaException {
      // Mobil biasa tidak boleh memakai slot charger.
    }
    try {
      layananCharger.kendaraanMasuk(
        kendaraan: KendaraanListrik(
          nomorPolisi: 'P 5656 FF',
          pemilik: 'Fira',
          kapasitasBateraiKwh: 40,
          inginMengisiDaya: false,
        ),
        waktuMasuk: waktu,
      );
      return false;
    } on SlotTidakTersediaException {
      return true;
    }
    },
  );

  await periksa('Kartu kedaluwarsa tidak memberikan potongan tarif', () async {
    final kartuKedaluwarsa = KartuLangganan(
      nomorKartu: 'SUB-EXPIRED',
      tanggalKedaluwarsa: DateTime.now().subtract(const Duration(days: 1)),
      diskonPersen: 10,
    );
    return kartuKedaluwarsa.hitungPotongan(10000) == 0;
  });

  await periksa(
    'Dashboard menampilkan total, slot terisi, dan slot tersedia',
    () async {
      final dashboard = layanan.buatDashboard();
      return dashboard.contains('Total slot: 3') &&
          dashboard.contains('Slot terisi: 1') &&
          dashboard.contains('Slot tersedia: 2');
    },
  );


  await periksa(
    'Pendapatan harian hanya menghitung transaksi selesai pada tanggal laporan',
    () async {
    final layananLaporan = ManajemenParkir(
      penyediaSensor: SensorPalsu(status: const <String, bool>{}),
      daftarSlot: <SlotParkir>[
        SlotParkir(kode: 'L-01', jenisSlot: 'Motor'),
        SlotParkir(kode: 'L-02', jenisSlot: 'Motor'),
      ],
    );
    final motorHariIni = Motor.reguler(
      nomorPolisi: 'P 6161 AA',
      pemilik: 'Fani',
    );
    final motorKemarin = Motor.reguler(
      nomorPolisi: 'P 6262 BB',
      pemilik: 'Gani',
    );
    layananLaporan.kendaraanMasuk(
      kendaraan: motorHariIni,
      waktuMasuk: waktu.subtract(const Duration(hours: 1)),
    );
    layananLaporan.kendaraanKeluar(
      nomorPolisi: motorHariIni.nomorPolisi,
      waktuKeluar: waktu,
    );
    final kemarin = waktu.subtract(const Duration(days: 1));
    layananLaporan.kendaraanMasuk(
      kendaraan: motorKemarin,
      waktuMasuk: kemarin.subtract(const Duration(hours: 1)),
    );
    layananLaporan.kendaraanKeluar(
      nomorPolisi: motorKemarin.nomorPolisi,
      waktuKeluar: kemarin,
    );
      return layananLaporan.pendapatanHarian(waktu) == 2000;
    },
  );

  print('\nHasil pengujian: $lulus LULUS, $gagal GAGAL');
  if (gagal > 0) {
    throw StateError('Masih ada pemeriksaan yang gagal.');
  }
}
