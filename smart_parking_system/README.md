# Smart Parking System — Domain A: Parkir Pintar Kampus

Aplikasi konsol berbasis Dart untuk mencatat kendaraan masuk dan keluar, mengelola slot parkir, menghitung tarif, mengelola kartu langganan, mencari kendaraan, menampilkan laporan, dan menyimulasikan pemantauan sensor parkir.

## 1. Cara Menjalankan

Pastikan Dart SDK versi 3 atau lebih baru sudah terpasang. Jalankan perintah berikut dari folder utama proyek:

```bash
dart --version
dart run lib/main.dart
dart run uji/uji_project.dart
dart format .
dart analyze
```

Program menggunakan pustaka bawaan Dart dan tidak membutuhkan Flutter, database, atau server.

## 2. Fitur Fungsional Domain A

1. Mencatat tiga jenis kendaraan: motor, mobil, dan kendaraan listrik, dengan tarif berbeda.
2. Mengelola slot motor, slot mobil, dan slot mobil yang dilengkapi charger.
3. Memproses kendaraan masuk dan keluar serta menghitung biaya parkir.
4. Mendukung kartu langganan dan potongan tarif.
5. Mencari kendaraan berdasarkan nomor polisi menggunakan `Map`.
6. Menampilkan laporan keterisian slot dan pendapatan harian.
7. Membaca status slot melalui simulasi sensor secara asinkron.

## 3. Tarif Simulasi

- Motor: Rp2.000 per jam.
- Mobil: Rp5.000 per jam.
- Kendaraan listrik: Rp7.000 per jam.
- Diskon kartu langganan: 10% secara bawaan.

Tarif tersebut merupakan nilai simulasi dan dapat diubah berdasarkan kesepakatan kelompok.

## 4. Aturan Bisnis Wajib dari Instruksi

1. Kendaraan listrik yang ingin mengisi daya hanya boleh menempati slot yang mendukung charger. Implementasi: `KendaraanListrik.inginMengisiDaya` dan `SlotParkir.cocokUntuk()`.
2. Durasi parkir dibulatkan ke atas per jam. Implementasi: `TransaksiParkir.hitungDurasiJam()`.
3. Kendaraan yang sama tidak boleh tercatat masuk dua kali sebelum keluar. Implementasi: `ManajemenParkir.kendaraanMasuk()`.

## 5. Tiga Aturan Bisnis Tambahan Kelompok

Aturan tambahan berikut dirancang untuk kelompok Parkir Pintar Kampus dan diterapkan pada kode program.

1. **Slot charger dikhususkan untuk kendaraan listrik yang meminta pengisian daya.** Kendaraan motor, mobil biasa, dan kendaraan listrik yang tidak meminta pengisian daya tidak dapat menggunakan slot charger. Implementasi: `SlotParkir.cocokUntuk()`.
2. **Kartu langganan yang telah kedaluwarsa tidak memperoleh potongan tarif.** Jika kartu tidak aktif, nilai potongan yang diberikan adalah Rp0. Implementasi: `KartuLangganan.aktif` dan `KartuLangganan.hitungPotongan()`.
3. **Pendapatan harian hanya menghitung transaksi yang telah selesai pada tanggal laporan.** Transaksi yang masih aktif atau selesai pada tanggal lain tidak dimasukkan ke pendapatan tanggal tersebut. Implementasi: `ManajemenParkir.pendapatanHarian()`.

## 6. Dua Fitur Khas Kelompok

### 6.1 Dashboard Status Parkir

Dashboard menampilkan jumlah seluruh slot, jumlah slot terisi, jumlah slot tersedia, persentase keterisian, serta rincian setiap slot (kode, jenis, fasilitas charger, dan status). Fitur ini membantu pengelola melihat kondisi parkir melalui satu ringkasan.

Implementasi utama: `ManajemenParkir.buatDashboard()`, getter `jumlahSlot`, `jumlahSlotTerisi`, `persentaseKeterisian`, dan pemanggilannya pada `lib/main.dart`.

### 6.2 Monitoring Sensor Parkir Asinkron

Sistem menyimulasikan pembacaan sensor pada beberapa slot secara bersamaan. Setiap pembacaan memiliki batas waktu (*timeout*). Jika satu sensor gagal atau terlambat, hasil sensor lain tetap dapat ditampilkan. Sistem juga menyediakan pemantauan status slot berkala menggunakan `Stream`.

Implementasi utama:
- `PenyediaSensor`: abstraksi sensor.
- `SensorSimulasi`: implementasi sensor untuk demonstrasi.
- `SensorPalsu`: implementasi sensor untuk pengujian.
- `ManajemenParkir.bacaSemuaSensor()`: menggunakan `Future.wait`, timeout, dan penanganan kegagalan per sensor.
- `ManajemenParkir.pantauStatusSlot()`: menghasilkan aliran status menggunakan `async*`.

**Catatan:** pembacaan sensor dalam proyek ini masih berupa simulasi, belum terhubung ke perangkat sensor fisik.

## 7. Peta Konsep ke Kode

| No. | Konsep | Lokasi implementasi | Alasan penggunaan |
|---|---|---|---|
| 1 | Kelas dan objek | Seluruh class pada `lib/smart_parking.dart` | Kendaraan, slot, transaksi, sensor, dan laporan memiliki data serta perilaku masing-masing. |
| 2 | Constructor | `Kendaraan.umum`, `Kendaraan.dinas`, `Motor.reguler`, `Motor.khusus` | Named constructor membedakan cara pembuatan objek dan initializer list memberi nilai awal. |
| 3 | Enkapsulasi | `SlotParkir._terisi`, `_nomorPolisi`; `KartuLangganan._tanggalKedaluwarsa`, `_diskonPersen` | Data internal diubah melalui operasi tervalidasi; `aktif` merupakan getter terhitung. |
| 4 | Pewarisan | `Kendaraan` → `Motor`, `Mobil`, `KendaraanListrik` | Setiap jenis kendaraan berbagi identitas dasar, tetapi memiliki tarif dan jenis berbeda. |
| 5 | Abstract, interface, mixin | `Kendaraan`, `DapatMengisiDaya`, `DapatDiskon`, `MixinPencatatan` | Kemampuan khusus dipisahkan dari superclass dan pencatatan digunakan oleh beberapa class. |
| 6 | Polimorfisme | `ManajemenParkir.ringkasanKendaraan(List<Kendaraan>)` | Daftar bertipe superclass memanggil perilaku subclass tanpa rantai `if` berdasarkan jenis. |
| 7 | Generic dan koleksi | `Repositori<T extends Comparable<T>>`, `Map`, `where`, `map`, `whereType`, `fold`, `toSet`, `Comparable` | Repository dapat digunakan ulang, pencarian berdasarkan kunci cepat, dan data dapat diolah dengan operasi koleksi. |
| 8 | Exception | `ParkirException` dan tiga exception turunannya | Kesalahan aturan bisnis membawa pesan serta data kegagalan. |
| 9 | SOLID dan Dependency Injection | `ManajemenParkir(PenyediaSensor ...)`, `SensorSimulasi`, `SensorPalsu` | Layanan bergantung pada abstraksi sensor sehingga implementasi dapat diganti untuk demonstrasi atau pengujian. |
| 10 | Coding standard | `analysis_options.yaml`, `dart format .` | Menjaga konsistensi format dan pemeriksaan kode. Aturan lint harus dicocokkan dengan Modul Praktikum 11. |
| 11 | Asinkron | `bacaStatus`, `bacaSemuaSensor`, `pantauStatusSlot` | Pembacaan sensor berjalan bersamaan, memiliki timeout, dan dapat dipantau sebagai aliran. |
| 12 | Dokumentasi | Doc comment `///`, README, diagram Mermaid | Menjelaskan API, cara menjalankan program, keputusan desain, dan hubungan class. |
| 13 | Pengujian | `uji/uji_project.dart` | Memeriksa perilaku normal, aturan bisnis, serta skenario kegagalan. |

## 8. Diagram Kelas

```mermaid
classDiagram
    class Kendaraan {
      <<abstract>>
      +nomorPolisi
      +pemilik
      +tarifPerJam*
      +hitungTarif(jam)
    }
    class Motor
    class Mobil
    class KendaraanListrik
    class DapatMengisiDaya {
      <<interface>>
    }
    class DapatDiskon {
      <<interface>>
    }
    class SlotParkir {
      -terisi
      -nomorPolisi
      +tempati()
      +kosongkan()
      +cocokUntuk()
    }
    class KartuLangganan
    class TransaksiParkir
    class Repositori~T~
    class PenyediaSensor {
      <<interface>>
      +bacaStatus()
    }
    class SensorSimulasi
    class SensorPalsu
    class ManajemenParkir
    class LaporanParkir
    class MixinPencatatan {
      <<mixin>>
      +catat()
    }

    Kendaraan <|-- Motor
    Kendaraan <|-- Mobil
    Kendaraan <|-- KendaraanListrik
    DapatMengisiDaya <|.. KendaraanListrik
    DapatDiskon <|.. KartuLangganan
    PenyediaSensor <|.. SensorSimulasi
    PenyediaSensor <|.. SensorPalsu
    MixinPencatatan <|.. TransaksiParkir
    MixinPencatatan <|.. ManajemenParkir
    ManajemenParkir --> SlotParkir
    ManajemenParkir --> TransaksiParkir
    ManajemenParkir --> PenyediaSensor
    TransaksiParkir --> Kendaraan
    TransaksiParkir --> KartuLangganan
    LaporanParkir --> ManajemenParkir
```

## 9. Pembagian Tugas Kelompok

Isi nama anggota berdasarkan pembagian kerja dan kontribusi sebenarnya.

| Anggota | Tanggung jawab utama |
|---|---|
| Anggota 1 — [I_Komang_Agus_Saputra] | Hierarki kendaraan, tarif, dan kartu langganan. |
| Anggota 2 — [Sandyka_Dirga_Widianto] | Slot parkir, transaksi, aturan bisnis, dan exception. |
| Anggota 3 — [Ageng_Maulana_Mursyd] | Sensor, generic repository, laporan, integrasi, dan pengujian. |

Seluruh anggota tetap perlu memahami keseluruhan program karena setiap anggota dapat ditanya mengenai bagian mana pun.

## 10. Catatan Sebelum Pengumpulan

- Pastikan seluruh anggota menyetujui tiga aturan bisnis tambahan dan dua fitur khas.
- Cocokkan `analysis_options.yaml` dengan aturan lint pada Modul Praktikum 11 dari dosen.
- Jalankan `dart format .` dan `dart analyze` sampai tidak ada error maupun warning.
- Jalankan `dart run uji/uji_project.dart` dan pastikan semua pemeriksaan lulus.
- Perbarui diagram dan peta konsep jika kode mengalami perubahan.
- Isi `LOG-AI.md` secara jujur berdasarkan penggunaan AI yang benar-benar terjadi.
- Refleksi individu ditulis sendiri oleh masing-masing anggota sesuai instruksi dosen.
