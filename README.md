# Duitin — Aplikasi Pencatat Keuangan Pribadi

Duitin adalah aplikasi pencatat keuangan pribadi berbasis Flutter yang digunakan untuk mencatat pemasukan dan pengeluaran, mengelola kategori transaksi, serta melihat ringkasan keuangan berdasarkan bulan. Data disimpan secara lokal menggunakan SQLite.

## 1. Identitas Proyek dan Kelompok

| Informasi | Keterangan                               |
|---|------------------------------------------|
| Nama produk | **Duitin**                               |
| Jenis produk | Aplikasi pencatat keuangan pribadi offline |
| Pilihan tugas | A - Pencatat Keuangan Pribadi            |
| Kelas | TRPL 2E                                  |
| Teknologi utama | Flutter, Dart, SQLite                    |
| Versi aplikasi | `1.0.0`                                  |

### Anggota dan kontribusi

| No. | Nama lengkap                                                                   | NIM            | Kontribusi spesifik                                                                                                                                                                                             |
|---:|--------------------------------------------------------------------------------|----------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1 | **Antoni Silha Indriyan Priyadi - akun Git: `AntoniSilha`**                    | `362558302006` | Menyiapkan struktur awal aplikasi dan dependensi inti; menghubungkan `DuitinApp` dengan Provider; membangun skema SQLite, foreign key, index, trigger, tema, formatter, shared widget, serta pengujian integritas database. Nama lengkap mengikuti identitas yang tersedia pada konteks proyek; NIM perlu dilengkapi. |
| 2 | **Jeni Kamayanti — akun Git: `jenoyyy`**                                       | `362558302004` | Mengembangkan model transaksi, halaman/form tambah dan ubah transaksi, validasi nominal dan kategori, serta konfigurasi dependensi Provider.                                                                    |
| 3 | **Nurin Albait — akun Git: `nurinalbait6`**                                   | `362558302005` | Mengembangkan model ringkasan bulanan, query transaksi dan ringkasan berdasarkan bulan, state transaksi pada ViewModel, pemilih bulan/tahun, kartu ringkasan, dan pengujian alur ringkasan.                     |
| 4 | **Wisnu Nugraha — akun Git: `Wisnugrahaw`**                           | `362558302080` | Mengembangkan fitur kategori: model, validator, repository CRUD, ViewModel, halaman pengelolaan kategori, dialog form kategori, serta pengujian repository dan ViewModel kategori.                              |
| 5 | **Farrelino Putra Setiawan  — identitas Git: `Farrelino P.S.` / `linodefontaine`** | `362558302013` | Mengembangkan daftar transaksi dan komponen tampilan transaksi, pencarian, filter jenis/kategori, state hasil kosong/tidak ditemukan, konfirmasi penghapusan transaksi, serta pengujian widget daftar transaksi. |

**Penting:** pastikan kembali jumlah anggota dan pembagian kontribusi sesuai kesepakatan kelompok. Nama di dalam tanda kurung siku harus diganti dengan nama lengkap resmi sebelum README dikumpulkan.

## 2. Deskripsi dan Fitur Produk

Duitin membantu pengguna mencatat arus uang pribadi dengan dua jenis transaksi:

- **Pemasukan (`income`)** — misalnya gaji, uang saku, bonus, atau pemasukan lainnya.
- **Pengeluaran (`expense`)** — misalnya makanan, transportasi, pendidikan, belanja, kesehatan, atau pengeluaran lainnya.

Fitur yang tersedia berdasarkan implementasi proyek:

1. Menampilkan ringkasan saldo, total pemasukan, dan total pengeluaran pada bulan terpilih.
2. Menambah, mengubah, dan menghapus transaksi.
3. Memilih jenis transaksi, kategori, nominal, tanggal, dan keterangan opsional.
4. Memilih bulan dan tahun untuk melihat transaksi pada periode berbeda.
5. Mencari transaksi berdasarkan teks pada kolom keterangan.
6. Memfilter transaksi berdasarkan jenis dan kategori.
7. Menambah, mengubah nama, dan menghapus kategori pemasukan maupun pengeluaran.
8. Menyimpan data pada database lokal sehingga aplikasi tidak membutuhkan layanan backend untuk proses pencatatan yang ada di source ini.

Rumus saldo bulanan:

```text
Saldo = Total Pemasukan - Total Pengeluaran
```

## 3. Teknologi dan Dependensi

| Teknologi / Paket | Kegunaan |
|---|---|
| Flutter | Framework antarmuka aplikasi |
| Dart | Bahasa pemrograman |
| `provider` | Dependency injection dan pengelolaan state melalui Provider/ChangeNotifier |
| `sqflite` | Penyimpanan data SQLite |
| `path` | Membentuk lokasi file database |
| `flutter_localizations` | Lokalisasi komponen Material ke Bahasa Indonesia |
| `sqflite_common_ffi_web` | Factory database untuk menjalankan SQLite pada Flutter Web |
| `sqflite_common_ffi` | Database SQLite FFI yang digunakan oleh pengujian |
| `flutter_test` | Unit test dan widget test |

Persyaratan Dart pada `pubspec.yaml` adalah `^3.13.1`.

## 4. Cara Menjalankan Proyek

### 4.1 Persiapan

Pastikan perangkat pengembangan sudah memiliki:

- Flutter SDK yang kompatibel dengan batas SDK Dart pada `pubspec.yaml`.
- Android Studio atau editor yang mendukung Flutter.
- Emulator Android atau perangkat Android dengan USB debugging aktif, atau browser Chrome untuk menjalankan versi Web.

Periksa instalasi Flutter dan perangkat yang terdeteksi:

```bash
flutter doctor
flutter devices
```

### 4.2 Mengunduh dependensi

Buka terminal pada folder utama proyek, yaitu folder yang berisi `pubspec.yaml`, lalu jalankan:

```bash
flutter pub get
```

### 4.3 Menjalankan aplikasi

Untuk menjalankan pada perangkat/emulator yang sedang dipilih:

```bash
flutter run
```

Untuk menjalankan pada Chrome:

```bash
flutter run -d chrome
```

Untuk memilih perangkat Android tertentu, lihat ID perangkat melalui `flutter devices`, kemudian jalankan:

```bash
flutter run -d <device-id>
```

Pada saat aplikasi dimulai, `main.dart` menginisialisasi Flutter binding dan membuka database. Pada Flutter Web, aplikasi memilih `databaseFactoryFfiWeb`. Jika database gagal dibuka, aplikasi menampilkan halaman **Database tidak dapat dibuka**.

### 4.4 Menjalankan analisis dan pengujian

Jalankan analisis statis:

```bash
flutter analyze
```

Jalankan seluruh pengujian:

```bash
flutter test
```

Jalankan satu berkas pengujian tertentu, misalnya:

```bash
flutter test test/database_schema_test.dart
flutter test test/transaction_repository_test.dart
flutter test test/transaction_view_model_test.dart
```

Berkas pengujian menggunakan database sementara/in-memory untuk menguji repository dan aturan database tanpa mengubah data aplikasi pengguna.

### 4.5 Database aplikasi

Nama file database adalah `duitin.db`. Database dibuat ketika pertama kali dibuka. Versi skema saat ini adalah `1`. Pada pembuatan awal, aplikasi membuat tabel `categories` dan `transactions`, menambahkan index dan trigger, mengaktifkan foreign key, kemudian memasukkan 10 kategori awal.

## 5. Diagram Arsitektur Aplikasi

Arsitektur menggunakan pemisahan tampilan, pengelolaan state, repository, dan database. `DuitinApp` mendaftarkan dependency menggunakan `MultiProvider`. Halaman membaca state dari ViewModel, sedangkan ViewModel memanggil repository untuk mengakses database.

```mermaid
flowchart TD
    A[main.dart] --> B[DuitinApp / MultiProvider]
    B --> C[HomePage]
    C --> D[TransactionFormPage]
    C --> E[TransactionListPage]
    C --> F[CategoryPage]

    D --> G[TransactionViewModel]
    E --> G
    F --> H[CategoryViewModel]

    G --> I[TransactionRepository]
    H --> J[CategoryRepository]
    I --> J
    I --> K[(AppDatabase / SQLite)]
    J --> K

    K --> L[(categories)]
    K --> M[(transactions)]
```

### Tanggung jawab lapisan

| Lapisan | Lokasi | Tanggung jawab |
|---|---|---|
| Entry point | `lib/main.dart` | Inisialisasi Flutter dan database, menentukan factory database untuk Web, lalu menjalankan aplikasi. |
| Application | `lib/app.dart` | Menyediakan dependency melalui `MultiProvider`, konfigurasi tema dan lokalisasi, serta halaman awal. |
| Views | `lib/features/**/views/` | Menampilkan halaman, form, dialog, dan menerima interaksi pengguna. |
| ViewModels | `lib/features/**/viewmodels/` | Menyimpan state, menjalankan aksi, memanggil repository, dan memberi notifikasi perubahan state. |
| Repositories | `lib/features/**/repositories/` | Menjalankan operasi baca/tambah/ubah/hapus dan query ke SQLite. |
| Models | `lib/features/**/models/` | Merepresentasikan data kategori, transaksi, dan ringkasan bulanan. |
| Core | `lib/core/` | Database, tipe transaksi, tema, exception, dan formatter umum. |
| Shared widgets | `lib/shared/widgets/` | Komponen tampilan yang digunakan ulang, seperti loading, error, pemilih bulan, kartu ringkasan, dan item transaksi. |

## 6. Skema Tabel dan Relasi Database

Database menggunakan SQLite. Seluruh nominal transaksi disimpan sebagai bilangan bulat (`INTEGER`) agar perhitungan nominal tidak menggunakan pecahan desimal.

### 6.1 Diagram relasi (ERD)

```mermaid
erDiagram
    categories ||--o{ transactions : "memiliki"

    categories {
        INTEGER id PK
        TEXT name
        TEXT type
        TEXT created_at
        TEXT updated_at
    }

    transactions {
        INTEGER id PK
        INTEGER category_id FK
        TEXT type
        INTEGER amount
        TEXT description
        TEXT transaction_date
        TEXT created_at
        TEXT updated_at
    }
```

Relasi: **satu kategori dapat digunakan oleh nol atau banyak transaksi, sedangkan satu transaksi harus terhubung ke satu kategori**. Hubungan tersebut diterapkan melalui `transactions.category_id` yang mereferensikan `categories.id`.

### 6.2 Tabel `categories`

| Kolom | Tipe | Aturan | Keterangan |
|---|---|---|---|
| `id` | `INTEGER` | Primary key, autoincrement | ID unik kategori. |
| `name` | `TEXT` | `NOT NULL`, `COLLATE NOCASE` | Nama kategori; perbandingan nama tidak membedakan huruf besar/kecil. |
| `type` | `TEXT` | `NOT NULL`, `CHECK` hanya `income` atau `expense` | Jenis kategori. |
| `created_at` | `TEXT` | `NOT NULL` | Waktu pembuatan kategori dalam format ISO 8601. |
| `updated_at` | `TEXT` | `NOT NULL` | Waktu perubahan terakhir dalam format ISO 8601. |

Constraint tambahan: kombinasi `(name, type)` harus unik. Karena itu, nama yang sama dapat digunakan sekali sebagai kategori pemasukan dan sekali sebagai kategori pengeluaran, tetapi tidak boleh duplikat pada jenis yang sama.

Kategori awal yang dimasukkan aplikasi:

| Jenis | Kategori awal |
|---|---|
| Pemasukan | Gaji, Uang Saku, Bonus, Lainnya |
| Pengeluaran | Makanan, Transportasi, Pendidikan, Belanja, Kesehatan, Lainnya |

### 6.3 Tabel `transactions`

| Kolom | Tipe | Aturan | Keterangan |
|---|---|---|---|
| `id` | `INTEGER` | Primary key, autoincrement | ID unik transaksi. |
| `category_id` | `INTEGER` | `NOT NULL`, foreign key | Mengacu ke `categories.id`. |
| `type` | `TEXT` | `NOT NULL`, `CHECK` hanya `income` atau `expense` | Jenis transaksi. |
| `amount` | `INTEGER` | `NOT NULL`, `CHECK (amount > 0)` | Nominal transaksi harus lebih besar dari nol. |
| `description` | `TEXT` | Boleh `NULL` | Keterangan opsional; input kosong dinormalisasi menjadi `NULL`. |
| `transaction_date` | `TEXT` | `NOT NULL` | Tanggal transaksi dalam format `YYYY-MM-DD`. |
| `created_at` | `TEXT` | `NOT NULL` | Waktu pembuatan data dalam format ISO 8601. |
| `updated_at` | `TEXT` | `NOT NULL` | Waktu perubahan terakhir dalam format ISO 8601. |

Aturan relasi dan integritas:

- Foreign key `category_id` mengarah ke `categories.id` dengan `ON UPDATE CASCADE` dan `ON DELETE RESTRICT`.
- Kategori tidak dapat dihapus selama masih digunakan oleh transaksi.
- Jenis transaksi harus sama dengan jenis kategorinya. Aturan ini diperiksa oleh validasi repository dan trigger database saat `INSERT` maupun `UPDATE`.
- Jenis kategori tidak dapat diubah apabila kategori tersebut sudah dipakai transaksi.
- Index `idx_transactions_date` dibuat untuk kolom `transaction_date` dan `idx_transactions_category` untuk kolom `category_id`.

### 6.4 Perhitungan ringkasan per bulan

Query ringkasan mengambil data pada rentang tanggal dengan batas awal inklusif dan awal bulan berikutnya eksklusif:

```text
transaction_date >= tanggal_awal_bulan
transaction_date <  tanggal_awal_bulan_berikutnya
```

Dengan demikian, transaksi pada bulan yang sedang dipilih tidak tercampur dengan bulan lain. Total pemasukan dihitung dari transaksi bertipe `income`, total pengeluaran dari transaksi bertipe `expense`, dan saldo merupakan selisih keduanya.

## 7. Dokumentasi State dan Alur Penggunaan

Bagian ini menjelaskan perubahan state aplikasi berdasarkan interaksi pengguna. Nama menu dan field mengacu pada implementasi halaman saat ini.

### 7.1 State awal — membuka aplikasi

1. Pengguna menjalankan aplikasi.
2. `main.dart` menginisialisasi Flutter dan membuka database `duitin.db`.
3. Jika database baru, aplikasi membuat tabel, index, trigger, dan 10 kategori bawaan.
4. `DuitinApp` membuat `CategoryViewModel` dan `TransactionViewModel`; ringkasan transaksi dimuat untuk bulan saat ini.
5. Halaman **Ringkasan** menampilkan saldo bulan ini, total pemasukan, total pengeluaran, dan daftar transaksi pada bulan tersebut.

Kemungkinan tampilan:

- **Loading:** indikator saat data sedang dimuat.
- **Berhasil dimuat:** kartu ringkasan dan daftar transaksi tampil.
- **Belum ada transaksi:** pesan `Belum ada transaksi` dan tombol `Tambah Transaksi` tampil.
- **Gagal membuka database:** halaman `Database tidak dapat dibuka` tampil.

### 7.2 State — menambah data pemasukan

1. Dari halaman **Ringkasan**, tekan tombol **Tambah**.
2. Pada halaman **Tambah Transaksi**, ubah pilihan jenis menjadi **Pemasukan**.
3. Pilih kategori pemasukan, misalnya **Gaji** atau **Uang Saku**.
4. Masukkan nominal lebih besar dari nol.
5. Pilih tanggal transaksi. Tanggal awal diisi dengan tanggal hari ini.
6. Isi keterangan bila diperlukan.
7. Tekan **Simpan**.

Hasil yang diharapkan setelah penyimpanan berhasil:

- Data transaksi tersimpan ke tabel `transactions` dengan `type = 'income'`.
- Kategori yang tersedia pada dropdown hanya kategori pemasukan.
- Form tertutup dan pesan keberhasilan ditampilkan.
- Daftar transaksi dan ringkasan bulan terkait dimuat ulang.
- Total pemasukan bertambah dan saldo berubah sesuai rumus saldo.

### 7.3 State — menambah data pengeluaran

1. Dari halaman **Ringkasan** atau **Daftar Transaksi**, tekan **Tambah**.
2. Pilih jenis **Pengeluaran**. Pada form transaksi baru, jenis awal yang dipilih aplikasi adalah pengeluaran.
3. Pilih kategori pengeluaran, misalnya **Makanan**, **Transportasi**, atau **Belanja**.
4. Masukkan nominal lebih besar dari nol.
5. Atur tanggal transaksi dan isi keterangan secara opsional.
6. Tekan **Simpan**.

Hasil yang diharapkan setelah penyimpanan berhasil:

- Data transaksi tersimpan dengan `type = 'expense'`.
- Dropdown hanya menampilkan kategori pengeluaran.
- Total pengeluaran bertambah.
- Saldo berkurang sebesar nominal pengeluaran.
- Daftar transaksi dan ringkasan bulan terkait diperbarui.

### 7.4 State — validasi form transaksi

Sebelum data disimpan, aplikasi memeriksa nominal dan kategori.

| Kondisi input | Hasil validasi yang diharapkan |
|---|---|
| Nominal kosong atau hanya spasi | `Nominal wajib diisi.` |
| Nominal berisi teks/non-angka | `Nominal harus berupa angka.` |
| Nominal nol atau negatif | `Nominal harus lebih besar dari nol.` |
| Nominal terlalu besar hingga gagal diparsing | `Nominal terlalu besar.` |
| Kategori belum dipilih | `Kategori wajib dipilih.` |
| Kategori tidak ditemukan atau jenis kategori tidak sesuai | Penyimpanan ditolak oleh repository/database dan pesan kesalahan ditampilkan. |

Input nominal pada form juga menggunakan penyaring digit. Validator dapat menerima pemisah titik sebagai format ribuan, misalnya `250.000`, kemudian mengubahnya menjadi bilangan `250000`.

### 7.5 State — melihat transaksi pada bulan berbeda

1. Pada halaman **Ringkasan** atau **Daftar Transaksi**, tekan pemilih bulan/tahun.
2. Pada dialog **Pilih bulan dan tahun**, gunakan panah kiri/kanan untuk mengganti tahun.
3. Pilih salah satu bulan.
4. Tekan **Pilih**.

Hasil yang diharapkan:

- Aplikasi memuat transaksi hanya pada bulan dan tahun yang dipilih.
- Kartu saldo, pemasukan, dan pengeluaran dihitung ulang untuk bulan tersebut.
- Jika bulan tidak memiliki transaksi, ringkasan bernilai nol dan tampilan kosong ditampilkan.
- Memilih bulan lain tidak menghapus transaksi pada bulan sebelumnya; aplikasi hanya mengganti periode data yang sedang ditampilkan.

### 7.6 State — mengubah transaksi

1. Buka daftar transaksi dari tombol ikon daftar pada AppBar atau tombol **Lihat semua**.
2. Tekan item transaksi atau pilih menu tindakan pada item lalu **Ubah**.
3. Form menampilkan nilai transaksi yang sudah tersimpan.
4. Ubah jenis, kategori yang sesuai, nominal, tanggal, atau keterangan.
5. Tekan **Simpan**.

Hasil yang diharapkan:

- Data transaksi dengan ID yang sama diperbarui.
- Ringkasan dan daftar pada bulan terpilih dimuat ulang.
- Jika tanggal dipindahkan ke bulan lain, transaksi tidak lagi muncul di bulan asal dan akan muncul ketika bulan tujuan dipilih.

### 7.7 State — menghapus transaksi

1. Buka **Daftar Transaksi**.
2. Tekan menu tindakan pada item transaksi.
3. Pilih **Hapus**.
4. Pada dialog konfirmasi, pilih **Batal** untuk mempertahankan data atau konfirmasi penghapusan untuk melanjutkan.

Hasil yang diharapkan:

- Jika dibatalkan, transaksi tetap ada.
- Jika dikonfirmasi, transaksi dihapus dari tabel `transactions`.
- Daftar dan ringkasan bulan terkait dimuat ulang.
- Pesan keberhasilan atau kegagalan ditampilkan.

### 7.8 State — pencarian dan filter transaksi

Pada halaman **Daftar Transaksi** tersedia:

- Kolom pencarian berdasarkan teks pada keterangan transaksi.
- Filter jenis: **Semua**, **Pemasukan**, dan **Pengeluaran**.
- Dropdown kategori: **Semua kategori** atau kategori tertentu.
- Tombol **Hapus filter** untuk mengembalikan seluruh filter ke kondisi awal.

Hasil yang diharapkan:

- Daftar hanya menampilkan transaksi yang cocok dengan pencarian dan seluruh filter aktif.
- Jumlah hasil ditampilkan di atas daftar.
- Jika tidak ada hasil, aplikasi menampilkan **Tidak ada hasil** dan tombol **Hapus filter**.
- Pencarian dan filter hanya mengubah daftar yang terlihat; nilai ringkasan bulanan tidak berubah.

### 7.9 State — mengelola kategori

1. Pada halaman **Ringkasan**, tekan ikon kategori di AppBar untuk membuka **Kelola Kategori**.
2. Pilih tab **Pemasukan** atau **Pengeluaran**.
3. Tekan **Tambah Kategori**, isi nama kategori, lalu tekan **Simpan**.
4. Untuk mengubah kategori, pilih item kategori dan ubah namanya.
5. Untuk menghapus kategori, pilih menu tindakan **Hapus** dan konfirmasi.

Aturan yang berlaku:

- Nama kategori wajib diisi dan otomatis di-trim dari spasi di awal/akhir.
- Nama yang sama tidak boleh didaftarkan dua kali pada jenis yang sama, tanpa membedakan huruf besar/kecil.
- Nama kategori yang sama masih diperbolehkan pada jenis transaksi yang berbeda.
- Jenis kategori ditampilkan terkunci ketika mengubah kategori.
- Kategori yang masih digunakan oleh transaksi tidak dapat dihapus.
- Jenis kategori yang sudah digunakan transaksi tidak dapat diubah.

### 7.10 State — kategori kosong, daftar kosong, dan pesan kesalahan

- Jika kategori untuk tab tertentu belum tersedia, halaman kategori menampilkan pesan bahwa kategori belum ada dan tombol tambah kategori.
- Jika daftar transaksi bulan terpilih kosong, aplikasi menampilkan pesan belum ada transaksi.
- Jika pencarian/filter tidak menemukan data, aplikasi menampilkan state tidak ada hasil.
- Saat proses pemuatan, indikator loading ditampilkan.
- Jika pemuatan atau penyimpanan gagal, pesan error ditampilkan dan pada beberapa halaman tersedia aksi untuk mencoba kembali.

## 8. Pengujian Otomatis

Di dalam folder `test/` terdapat **40 deklarasi test pada 10 file**. Cakupan pengujian yang terlihat dari source meliputi:

| File pengujian | Cakupan |
|---|---|
| `category_repository_test.dart` | Tambah kategori, trimming nama, duplikasi case-insensitive, kategori dengan nama sama pada tipe berbeda, pencarian berdasarkan tipe, ubah, dan hapus kategori. |
| `category_view_model_test.dart` | State awal kategori, tambah kategori, pesan sukses/error, duplikasi, dan penolakan hapus kategori terpakai. |
| `database_schema_test.dart` | Keberadaan tabel, aktivasi foreign key, 10 kategori awal, trigger pencocokan jenis, constraint nominal, dan foreign key penghapusan. |
| `month_picker_smoke_test.dart` | Dialog pemilih bulan/tahun. |
| `repository_integrity_test.dart` | Integritas kategori yang digunakan transaksi, termasuk larangan hapus dan ubah tipe kategori. |
| `transaction_list_widget_test.dart` | Pencarian daftar, ringkasan yang tidak berubah oleh filter, dan konfirmasi hapus transaksi. |
| `transaction_repository_test.dart` | Query periode bulanan, perhitungan ringkasan, bulan kosong, validasi nominal/jenis kategori, dan pemindahan transaksi ke bulan lain. |
| `transaction_validation_test.dart` | Validasi nominal kosong, bukan angka, nol, negatif, nominal positif, dan kategori wajib dipilih. |
| `transaction_view_model_test.dart` | Tambah pemasukan/pengeluaran, ringkasan, pencarian/filter, perpindahan bulan, dan validasi kategori. |
| `widget_test.dart` | Tampilan item transaksi dan kartu ringkasan. |

**Status eksekusi saat README disusun:** jumlah di atas merupakan jumlah test yang didefinisikan di source, bukan bukti bahwa semua test telah lulus. Flutter SDK tidak tersedia pada lingkungan penyusunan README ini, sehingga `flutter test` dan `flutter analyze` belum dijalankan di sini. Jalankan perintah pada bagian 4 untuk memperoleh hasil aktual.

## 9. Skenario dan Hasil Uji Manual

Tabel berikut merupakan lembar pencatatan uji manual untuk dijalankan pada emulator/perangkat. Kolom hasil aktual sengaja belum diisi karena ZIP proyek tidak menyertakan catatan eksekusi manual atau screenshot hasil pengujian.

| ID | Skenario | Langkah uji ringkas | Hasil yang diharapkan | Hasil aktual / status |
|---|---|---|---|---|
| MAN-01 | Membuka aplikasi pertama kali | Hapus data aplikasi atau gunakan instalasi bersih, lalu jalankan Duitin. | Database terbentuk, kategori awal tersedia, dan halaman Ringkasan tampil tanpa error. | **Success** |
| MAN-02 | Menambah pemasukan | Tambah transaksi bertipe Pemasukan, pilih Gaji, isi nominal `500000`, tanggal, dan keterangan, lalu Simpan. | Pemasukan bulan aktif bertambah Rp500.000 dan saldo bertambah Rp500.000. | **Success.** |
| MAN-03 | Menambah pengeluaran | Tambah transaksi bertipe Pengeluaran, pilih Makanan, isi nominal `50000`, lalu Simpan. | Pengeluaran bulan aktif bertambah Rp50.000 dan saldo berkurang Rp50.000. | **Success** |
| MAN-04 | Validasi nominal | Coba simpan nominal kosong atau nol. | Form menampilkan pesan validasi dan data tidak tersimpan. | **Success** |
| MAN-05 | Melihat bulan berbeda | Ganti pemilih bulan/tahun ke bulan yang berbeda. | Daftar transaksi dan tiga nilai ringkasan mengikuti bulan yang dipilih; bulan tanpa transaksi menampilkan nilai nol. | **Success** |
| MAN-06 | Mengubah transaksi | Ubah nominal atau tanggal transaksi yang sudah ada, lalu Simpan. | Data yang sama diperbarui dan ringkasan terkait diperbarui. | **Success** |
| MAN-07 | Menghapus transaksi | Pilih Hapus, coba Batal, lalu ulangi dan konfirmasi penghapusan. | Batal mempertahankan transaksi; konfirmasi menghapus transaksi serta memperbarui ringkasan. | **Success** |
| MAN-08 | Pencarian dan filter | Cari keterangan, filter pemasukan/pengeluaran, pilih kategori, lalu Hapus filter. | Daftar berubah sesuai kriteria; ringkasan tidak berubah hanya karena filter; Hapus filter mengembalikan daftar. | **Success** |
| MAN-09 | Menambah kategori | Tambahkan kategori baru pada tab pemasukan atau pengeluaran. | Kategori tampil di tab yang sesuai dan tersedia pada dropdown form transaksi dengan jenis sama. | **Success** |
| MAN-10 | Mencegah penghapusan kategori terpakai | Buat transaksi dengan kategori tertentu, lalu coba hapus kategori itu. | Penghapusan ditolak dan kategori tetap tersedia. | **Success** |
| MAN-11 | Data tetap ada setelah aplikasi dibuka ulang | Tambah transaksi, tutup aplikasi sepenuhnya, lalu jalankan kembali. | Transaksi tetap tersimpan pada database lokal dan tampil pada bulan yang sesuai. | **Success** |


## Dokumentasi Screenshot Aplikasi

### 1. Halaman Ringkasan
Menampilkan ringkasan saldo, total pemasukan, dan total pengeluaran.

![Halaman Ringkasan](docs/screenshots/01-home-ringkasan.png)

### 2. Form Pemasukan
Menampilkan formulir ketika pengguna memilih jenis transaksi pemasukan.

![Form Pemasukan](docs/screenshots/02-form-pemasukan.png)

### 3. Form Pengeluaran
Menampilkan formulir ketika pengguna memilih jenis transaksi pengeluaran.

![Form Pengeluaran](docs/screenshots/03-form-pengeluaran.png)

### 4. Ringkasan Bulan Berbeda
Menampilkan perubahan ringkasan berdasarkan bulan dan tahun yang dipilih.

![Ringkasan Bulan Berbeda](docs/screenshots/04-bulan-berbeda.png)

### 5. Daftar Transaksi dan Filter
Menampilkan daftar transaksi dengan fitur pencarian atau filter aktif.

![Daftar Transaksi dan Filter](docs/screenshots/05-daftar-filter.png)

### 6. Pengelolaan Kategori
Menampilkan tab pengelolaan kategori pemasukan dan pengeluaran.

![Pengelolaan Kategori](docs/screenshots/06-kelola-kategori.png)

### 7. Validasi Form
Menampilkan pesan validasi ketika pengguna memasukkan data transaksi yang tidak sesuai.

![Validasi Form](docs/screenshots/07-validasi-form.png)

### 8. Konfirmasi Hapus
Menampilkan dialog konfirmasi ketika pengguna akan menghapus transaksi.

![Konfirmasi Hapus](docs/screenshots/08-konfirmasi-hapus.png)



## 10. Struktur Direktori Utama

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── database/
│   │   └── app_database.dart
│   ├── errors/
│   ├── models/
│   ├── theme/
│   └── utils/
├── features/
│   ├── categories/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── validators/
│   │   ├── viewmodels/
│   │   └── views/
│   └── transactions/
│       ├── models/
│       ├── repositories/
│       ├── validators/
│       ├── viewmodels/
│       └── views/
└── shared/
    └── widgets/

test/
├── category_repository_test.dart
├── category_view_model_test.dart
├── database_schema_test.dart
├── month_picker_smoke_test.dart
├── repository_integrity_test.dart
├── transaction_list_widget_test.dart
├── transaction_repository_test.dart
├── transaction_validation_test.dart
├── transaction_view_model_test.dart
└── widget_test.dart
```

## 11. Catatan Implementasi dan Batasan

- Aplikasi menggunakan penyimpanan lokal SQLite; source yang tersedia tidak menunjukkan implementasi akun pengguna, sinkronisasi cloud, atau server backend.
- Data transaksi dipisahkan berdasarkan bulan dan tahun yang sedang dipilih.
- Pencarian transaksi saat ini memeriksa teks pada kolom keterangan (`description`), bukan seluruh kolom transaksi.
- Jenis kategori tidak dapat diganti melalui form edit kategori; form mengunci jenis kategori. Repository dan trigger database juga melindungi kategori yang sudah dipakai transaksi.
- Penghapusan kategori yang telah digunakan transaksi ditolak untuk menjaga integritas relasi.
- Folder platform lain yang terdapat pada proyek tidak otomatis berarti seluruh target platform telah diverifikasi. Pengujian perlu dilakukan pada target yang benar-benar digunakan untuk presentasi/pengumpulan.

---

