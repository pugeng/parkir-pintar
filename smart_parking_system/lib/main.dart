import 'smart_parking.dart';

/// Menjalankan demonstrasi fitur Smart Parking System.
Future<void> main() async {
  print('======================================');
  print('       SMART PARKING SYSTEM');
  print('======================================');

  final daftarSlot = <SlotParkir>[
    SlotParkir(kode: 'M-01', jenisSlot: 'Motor'),
    SlotParkir(kode: 'M-02', jenisSlot: 'Motor'),
    SlotParkir(kode: 'C-01', jenisSlot: 'Mobil'),
    SlotParkir(
      kode: 'EV-01',
      jenisSlot: 'Mobil',
      mendukungCharger: true,
    ),
  ];

  final sensor = SensorSimulasi(<String, bool>{
    'M-01': true,
    'M-02': false,
    'C-01': true,
    'EV-01': false,
  });

  final parkir = ManajemenParkir(
    penyediaSensor: sensor,
    daftarSlot: daftarSlot,
  );

  final sekarang = DateTime.now();
  final kartu = KartuLangganan(
    nomorKartu: 'SUB-001',
    tanggalKedaluwarsa: sekarang.add(const Duration(days: 90)),
    diskonPersen: 10,
  );

  final motor = Motor.reguler(
    nomorPolisi: 'P 1234 AB',
    pemilik: 'Andi',
  );
  final mobil = Mobil(
    nomorPolisi: 'P 5678 CD',
    pemilik: 'Budi',
  );
  final listrik = KendaraanListrik(
    nomorPolisi: 'P 9000 EV',
    pemilik: 'Citra',
    kapasitasBateraiKwh: 45,
  );

  print('\n1. DAFTAR KENDARAAN');
  final kendaraan = <Kendaraan>[motor, mobil, listrik];
  for (final baris in ManajemenParkir.ringkasanKendaraan(kendaraan)) {
    print('- $baris');
  }

  print('\n2. KENDARAAN MASUK');
  parkir.kendaraanMasuk(
    kendaraan: motor,
    waktuMasuk: sekarang.subtract(const Duration(minutes: 95)),
    kartuLangganan: kartu,
  );
  parkir.kendaraanMasuk(
    kendaraan: mobil,
    waktuMasuk: sekarang.subtract(const Duration(minutes: 35)),
  );
  parkir.kendaraanMasuk(
    kendaraan: listrik,
    waktuMasuk: sekarang.subtract(const Duration(minutes: 125)),
  );

  print('\n3. KENDARAAN KELUAR');
  final biayaMotor = parkir.kendaraanKeluar(
    nomorPolisi: motor.nomorPolisi,
    waktuKeluar: sekarang,
  );
  final biayaMobil = parkir.kendaraanKeluar(
    nomorPolisi: mobil.nomorPolisi,
    waktuKeluar: sekarang,
  );
  final biayaListrik = parkir.kendaraanKeluar(
    nomorPolisi: listrik.nomorPolisi,
    waktuKeluar: sekarang,
  );
  print('Biaya motor: Rp$biayaMotor');
  print('Biaya mobil: Rp$biayaMobil');
  print('Biaya kendaraan listrik: Rp$biayaListrik');

  print('\n4. PENCARIAN KENDARAAN');
  print(parkir.cariKendaraan('P 1234 AB'));

  print('\n5. DASHBOARD STATUS PARKIR');
  print(parkir.buatDashboard());

  print('\n6. LAPORAN HARIAN');
  print(LaporanParkir(parkir).buatLaporan(sekarang));

  print('\n7. PEMBACAAN SENSOR ASINKRON');
  final hasilSensor = await parkir.bacaSemuaSensor();
  for (final hasil in hasilSensor) {
    final status = hasil.terisi == null
        ? 'Gagal: ${hasil.pesanError}'
        : (hasil.terisi! ? 'Terisi' : 'Kosong');
    print('- ${hasil.kodeSlot}: $status');
  }

  print('\n8. STREAM PEMANTAUAN SLOT');
  await for (final status in parkir.pantauStatusSlot(jumlahPutaran: 1)) {
    print('- $status');
  }

  print('\n9. FITUR KOLEKSI');
  print(
    'Jenis kendaraan unik: '
    '${ManajemenParkir.jenisKendaraanUnik(kendaraan).join(', ')}',
  );
  print(
    'Jumlah kendaraan dengan kemampuan isi daya: '
    '${ManajemenParkir.kendaraanDenganKemampuanIsiDaya(kendaraan).length}',
  );

  print('\n======================================');
  print(' DEMONSTRASI SELESAI');
  print('======================================');
}
