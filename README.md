# MyPortfolio Mobile

[![CI](https://github.com/Arb00/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/Arb00/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi mobile Flutter untuk portofolio pribadi, bagian dari Proyek Individu mata kuliah Pemrograman Berbasis Platform (PBP) Fasilkom UI, Gasal 2026/2027. Aplikasi ini adalah klien mobile dari website portofolio Django dan terhubung ke API DRF di backend tersebut.

**Repositori backend Django:** https://github.com/Arb00/myportofolio

| | |
|---|---|
| **Nama** | Muhammad Sabri |
| **NPM** | 2506623793 |
| **Kelas** | PBP C |

## Fitur Saat Ini

- Halaman utama `MyHomePage` (StatelessWidget) di `lib/screens/menu.dart`, terpisah dari `lib/main.dart`.
- **Experience (Tugas 9):** daftar dan detail pengalaman bisa dibaca tanpa login. Menambah pengalaman butuh login dan token, lalu daftar dimuat ulang agar entri baru langsung terlihat. Bisa dibuka dari kartu aksi dan drawer.
- **Project (Tutorial 10):** daftar, detail, dan form tambah proyek yang terhubung ke API.
- Login dan logout dengan token DRF. Jika server membalas `401`, sesi dihapus dan pengguna diminta login lagi.
- Drawer menu (`lib/widgets/left_drawer.dart`) untuk berpindah halaman, serta Login atau Logout sesuai status.
- Halaman form edukasi (hanya lokal, belum terhubung ke API) (`lib/screens/education_form.dart`): institusi, jenjang, jurusan, tanggal mulai dan selesai (date picker), opsi "Masih berjalan", dan IPK opsional, dengan dialog ringkasan.
- Tiga `InfoCard` berisi NPM, nama, dan kelas.
- Enam tombol aksi `ItemCard` dengan warna latar berbeda: Lihat Proyek, Tambah Proyek, Tambah Edukasi, Lihat Pengalaman, Tambah Pengalaman, dan Logout.
- Setiap tombol memunculkan SnackBar "Kamu telah menekan tombol [Nama Tombol]!".
- **Fitur tambahan:** tombol Logout membuka dialog konfirmasi (Batal / Logout). Setelah memilih, SnackBar menampilkan "Logout berhasil." atau "Logout dibatalkan.". Konfirmasi diatur lewat atribut opsional `pesanKonfirmasi` di model `ItemHomepage`, jadi tombol lain bisa memakainya tanpa mengubah `ItemCard`.
- Unit test `ApiClient` dan widget test alur Experience dengan `MockClient` (`test/experience_test.dart`), serta widget test halaman lain (`test/widget_test.dart`).

## Cara Menjalankan

Prasyarat: Flutter SDK (Dart sudah termasuk) dan Google Chrome atau Android emulator. Pastikan `flutter doctor` tidak menunjukkan error untuk target yang dipakai.

### 1. Backend Django

```bash
git clone https://github.com/Arb00/myportofolio.git
cd myportofolio
python -m venv env
env\Scripts\activate          # macOS/Linux: source env/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Login di aplikasi memakai akun superuser ini. Semua orang bisa membaca data, tetapi hanya pemilik portofolio (superuser) yang bisa menambah data. Akun lain mendapat `403`.

### 2. Aplikasi Flutter

```bash
git clone https://github.com/Arb00/myportofolio_mobile.git
cd myportofolio_mobile
flutter pub get
# Wajib: berkas *.g.dart tidak ada di Git. Jalankan lagi setiap model berubah.
dart run build_runner build --delete-conflicting-outputs
```

Alamat backend diatur dengan `--dart-define=API_BASE_URL=...`, tanpa garis miring di akhir. Nilai bawaannya `http://10.0.2.2:8000`, yaitu `localhost` komputer jika dibuka dari emulator Android.

| Target | Perintah |
|---|---|
| Emulator Android | `flutter run` |
| Chrome | `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000` |
| HP Android (USB) | `adb reverse tcp:8000 tcp:8000`, lalu `flutter run --dart-define=API_BASE_URL=http://localhost:8000` |

Endpoint yang dipakai:

| Method | Endpoint | Akses |
|---|---|---|
| GET | `/api/v1/experience/`, `/api/v1/projects/` | Publik |
| POST | `/api/v1/experience/`, `/api/v1/projects/` | Token milik superuser |
| POST | `/api/v1/auth/token/` | Publik (login) |
| POST | `/api/v1/auth/logout/` | Token |

### 3. Pemeriksaan kualitas kode

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze   # harus "No issues found!"
flutter test
```

Pemeriksaan yang sama dijalankan oleh GitHub Actions. APK rilis bisa diunduh dari artifact `app-release-apk` di tab Actions. Alamat backend pada APK berasal dari repository variable `API_BASE_URL`; jika kosong, APK memakai alamat bawaan untuk emulator.

## Progres Mingguan

| Minggu | Pekerjaan |
|---|---|
| Tutorial 08 | Inisialisasi proyek, pemisahan `menu.dart`, `MyHomePage` jadi Stateless, `InfoCard`, `ItemCard`, SnackBar |
| Tugas 7 | Atribut `color` pada `ItemHomepage` agar tiap tombol punya warna sendiri, dialog konfirmasi Logout, widget test, README |
| Tutorial 09 | Drawer menu (`LeftDrawer`), form tambah proyek dengan validasi (`ProjectFormPage`), navigasi tombol Tambah Proyek, refactor ke `lib/screens/` dan `lib/widgets/` |
| Tugas 8 | Formulir edukasi dengan date picker dan validasi, kartu aksi dan opsi drawer baru, layout aman untuk layar sempit, unit test validator |
| Tutorial 10 | `ApiClient`, model `Project`, login token dengan `AuthState`, penjaga login, daftar dan detail proyek, CI/CD GitHub Actions |
| Tugas 9 | Integrasi Experience (model, GET, POST dengan token, daftar, detail, form), perbaikan tipe `id` proyek menjadi UUID, unit test `ApiClient` |

---

### Tugas 7

1. **Widget tree dan hubungan parent-child**

   Di Flutter, seluruh UI dibangun dari widget yang tersusun bertingkat seperti pohon. Widget paling atas (root) membungkus widget lain sebagai anak (`child` untuk satu anak, `children` untuk banyak anak), dan anak-anak itu bisa membungkus widget lain lagi. Di aplikasi ini urutannya kira-kira `MyApp → MaterialApp → MyHomePage → Scaffold → Padding → Column → Row/GridView → InfoCard/ItemCard → ...`.

   Hubungan parent-child bekerja dua arah:
   - **Parent memberi batasan dan data ke child.** Parent menentukan batas ukuran (constraints) yang boleh dipakai child, lalu menentukan posisinya. Contohnya `Padding` memberi jarak, `Column` menyusun anak secara vertikal, dan `Row` secara horizontal. Data juga diteruskan lewat konstruktor, seperti `InfoCard(title: 'NPM', content: npm)`.
   - **Child melaporkan ukurannya ke parent.** Prinsip layout Flutter: *constraints go down, sizes go up, parent sets position*.
   - **Child bisa membaca data dari leluhurnya** lewat `BuildContext`, misalnya `Theme.of(context)` mengambil tema dari `MaterialApp` di atasnya.

2. **Widget yang digunakan dan fungsinya**

   | Widget | Fungsi |
   |---|---|
   | `MyApp` | Root widget aplikasi (StatelessWidget) yang mengembalikan `MaterialApp`. |
   | `MaterialApp` | Menyediakan tema, navigasi, dan konfigurasi Material Design untuk seluruh aplikasi. |
   | `MyHomePage` | Halaman menu utama (StatelessWidget) yang berisi identitas dan tombol aksi. |
   | `Scaffold` | Kerangka halaman Material: tempat `AppBar`, `body`, dan tampilan SnackBar. |
   | `AppBar` | Bar judul "MyPortfolio" di bagian atas halaman. |
   | `Text` | Menampilkan teks (judul, isi kartu, pesan sambutan, label tombol). |
   | `Padding` | Memberi jarak di sekeliling widget anaknya. |
   | `Column` | Menyusun anak-anaknya secara vertikal. |
   | `Row` | Menyusun tiga `InfoCard` secara horizontal. |
   | `Center` | Menempatkan anaknya di tengah ruang yang tersedia. |
   | `SizedBox` | Memberi ruang kosong dengan ukuran tetap di antara widget. |
   | `InfoCard` | Widget buatan sendiri: kartu berisi judul dan isi (NPM, Name, Class). |
   | `Card` | Kartu Material dengan bayangan (elevation), dipakai di `InfoCard`. |
   | `Container` | Mengatur lebar dan padding isi kartu. |
   | `GridView.count` | Menyusun tombol aksi dalam grid 3 kolom. |
   | `ItemCard` | Widget buatan sendiri: tombol kartu berikon yang warnanya diambil dari model `ItemHomepage`. |
   | `Material` | Memberi warna latar dan sudut membulat pada `ItemCard`, sekaligus permukaan untuk efek ripple. |
   | `InkWell` | Membuat area kartu bisa ditekan (`onTap`) dengan efek ripple. |
   | `Icon` | Menampilkan ikon tombol (folder, add_circle, logout). |
   | `ScaffoldMessenger` | Mengelola SnackBar: menyembunyikan yang lama lalu menampilkan yang baru. |
   | `SnackBar` | Notifikasi singkat di bawah layar setelah tombol ditekan. |
   | `AlertDialog` | Dialog konfirmasi yang muncul saat tombol Logout ditekan. |
   | `TextButton` | Tombol "Batal" di dialog konfirmasi. |
   | `FilledButton` | Tombol "Logout" di dialog konfirmasi, berwarna sama dengan kartu Logout. |

   `ItemHomepage` bukan widget, melainkan kelas model data biasa (nama, ikon, warna) yang dipakai untuk membangun `ItemCard`.

3. **Fungsi `MaterialApp` dan alasannya dipakai sebagai root**

   `MaterialApp` adalah widget pembungkus aplikasi bergaya Material Design. Widget ini menyediakan:
   - tema global (`theme`, `ColorScheme`) yang bisa dibaca semua widget di bawahnya lewat `Theme.of(context)`;
   - sistem navigasi (`Navigator`, routes, halaman `home`);
   - lokalisasi, arah teks, judul aplikasi, dan konfigurasi dasar lain.

   Widget ini diletakkan di root karena banyak widget Material (`Scaffold`, `AppBar`, `SnackBar`, `InkWell`) membutuhkan data yang hanya disediakan leluhur seperti `MaterialApp`. Kalau dipasang di root, semua halaman otomatis mendapat tema dan navigasi yang sama.

4. **`StatelessWidget` vs `StatefulWidget`**

   - **`StatelessWidget`** tidak punya state yang berubah. Tampilannya hanya bergantung pada data dari konstruktor dan dari leluhurnya. Widget ini dibangun ulang hanya ketika parent-nya membangun ulang dengan data baru.
   - **`StatefulWidget`** dipasangkan dengan objek `State` yang menyimpan data yang bisa berubah selama widget hidup. Memanggil `setState()` memberi tahu Flutter agar menjalankan `build` lagi dengan data terbaru.

   Pilih `StatelessWidget` untuk tampilan statis yang hanya menampilkan data, seperti halaman menu ini (identitas dan tombol tidak berubah). Pilih `StatefulWidget` ketika widget harus mengingat dan mengubah data sendiri, misalnya counter, input form, checkbox, animasi, atau data hasil fetch API yang awalnya kosong lalu terisi.

5. **`BuildContext`**

   `BuildContext` adalah penanda posisi sebuah widget di dalam widget tree. Lewat context, sebuah widget bisa mencari data atau layanan dari leluhurnya. Inilah yang membuat widget bisa memakai tema, ukuran layar, atau Scaffold tanpa perlu dikirim manual lewat konstruktor.

   Di dalam `build(BuildContext context)`, context dipakai misalnya untuk:
   - `Theme.of(context).colorScheme.primary` untuk warna `AppBar`;
   - `MediaQuery.of(context).size.width` untuk lebar `InfoCard`;
   - `ScaffoldMessenger.of(context).showSnackBar(...)` untuk SnackBar di `ItemCard`.

   Context harus berada *di bawah* widget yang dicari. Contohnya `ScaffoldMessenger.of(context)` hanya bekerja jika context-nya berasal dari widget di dalam `MaterialApp`/`Scaffold`.

6. **Hot reload vs hot restart**

   - **Hot reload** (`r` di terminal) menyuntikkan kode Dart yang diubah ke Dart VM yang sedang berjalan, lalu membangun ulang widget tree. **State aplikasi tetap dipertahankan**, sehingga perubahan UI terlihat dalam hitungan milidetik.
   - **Hot restart** (`R`) memuat ulang seluruh kode dan menjalankan aplikasi dari `main()` lagi. **Semua state hilang**, tapi prosesnya tetap lebih cepat daripada build ulang penuh.

   Hot reload tidak cukup ketika perubahan tidak dijalankan ulang oleh `build`, misalnya:
   - mengubah fungsi `main()` atau isi `initState()`;
   - mengubah nilai awal variabel global/static atau field `final` yang sudah terinisialisasi;
   - mengubah struktur kelas, misalnya StatelessWidget menjadi StatefulWidget, atau mengubah tipe generic/enum.

   Dalam kasus tersebut perlu **hot restart**. **Full restart** (hentikan lalu jalankan ulang `flutter run`) diperlukan untuk perubahan di luar kode Dart, seperti menambah package di `pubspec.yaml`, menambah aset, atau mengubah kode native Android/iOS.

### Tugas 8

1. **`push()`, `pushReplacement()`, dan `pop()`**

   `Navigator` menyimpan halaman sebagai tumpukan (stack).
   - `Navigator.push()` menaruh halaman baru di atas tumpukan. Halaman lama tetap ada, jadi pengguna bisa kembali.
   - `Navigator.pushReplacement()` mengganti halaman teratas dengan halaman baru, jadi halaman lama tidak bisa dikunjungi lagi lewat Back.
   - `Navigator.pop()` membuang halaman teratas sehingga halaman di bawahnya tampil. Method ini juga dipakai untuk menutup dialog.

   Formulir dari kartu aksi dibuka dengan `Navigator.push()`, sehingga tumpukannya `[Home, Form]` dan tombol kembali perangkat membawa pengguna ke Home. Opsi Add Project dan Add Education di drawer memakai `pushReplacement()` agar halaman tidak terus menumpuk saat berpindah.

   Opsi **Home** memakai `Navigator.pushAndRemoveUntil(..., (route) => false)`, yaitu membuka `MyHomePage` dan menghapus semua halaman di bawahnya. Kalau hanya memakai `pushReplacement()` dari form yang dibuka lewat kartu, tumpukannya menjadi `[Home, Home]`.

2. **Struktur `Scaffold`, `AppBar`, dan `Drawer`**

   `Scaffold` menyediakan kerangka yang sama di setiap halaman: `appBar` di atas, `drawer` di sisi kiri, dan `body` untuk isi. `AppBar` membuat judul dan posisi tombol menu selalu konsisten, sedangkan satu widget `LeftDrawer` dipakai ulang di halaman menu, form proyek, dan form edukasi. Jika menu navigasi berubah, cukup satu berkas yang diedit.

   Contoh warna tema: `Theme.of(context).colorScheme.primary` (turunan warna dasar indigo di `main.dart`) dipakai untuk `AppBar` halaman utama, serta `AppBar` dan tombol **Simpan** di formulir edukasi. Jika warna dasar diganti di `main.dart`, semuanya ikut berubah.

3. **Tata letak formulir**

   Formulir disusun satu kolom karena urutan pengisiannya jelas dari atas ke bawah dan cocok untuk layar ponsel yang sempit. `Column` dengan `CrossAxisAlignment.stretch` membuat semua input selebar layar.

   - **Pengatur jarak:** `padding` pada `SingleChildScrollView` menjaga isi tidak menempel ke tepi layar, dan `spacing` pada `Column` memberi jarak seragam antar-input. Ruang bawah 88 piksel membuat tombol Simpan bisa digulir ke atas SnackBar.
   - **Penggulir:** `Column` sendiri tidak bisa digulir, jadi isinya akan meluap saat ruang terbatas. `SingleChildScrollView` membuat semua input dan tombol Simpan tetap terjangkau ketika layar pendek atau papan ketik tampil. `SafeArea` menjauhkan isi dari area sistem seperti notch.

4. **`GlobalKey<FormState>`, `validator`, dan `validate()`**

   `GlobalKey<FormState>` memberi akses ke state `Form` dari luar widget field, misalnya dari tombol Simpan. Setiap `validator` berisi aturan satu kolom dan mengembalikan pesan error, atau `null` jika valid. Saat Simpan ditekan, `_formKey.currentState!.validate()` menjalankan semua validator, menampilkan pesan error di kolom terkait, dan mengembalikan `true` hanya jika semuanya lolos. Dialog ringkasan baru dibuka setelah itu.

   Contoh nilai yang ditolak: IPK `4.5`, karena di luar rentang 0 sampai 4. Papan ketik angka tidak cukup untuk mencegahnya: `4.5` tetap bisa diketik dengan papan ketik angka, dan di Chrome pengguna bisa mengetik atau menempelkan teks apa pun seperti `abc`. `keyboardType` hanya mengatur papan ketik yang muncul, bukan memeriksa nilainya, sehingga aturan tetap harus ada di `validator`.

### Assignment 9

1. **`@JsonSerializable` dan `@JsonKey` dibanding `Map` mentah**

   Model `Experience` menyimpan bentuk data API di satu tempat. `FieldRename.snake` otomatis memetakan nama Dart ke nama JSON, misalnya `endedAt` ke `ended_at`, sehingga nama key tidak ditulis ulang di setiap widget. Tipe setiap field juga jelas, jadi salah nama atau salah tipe di kode Dart ketahuan oleh analyzer. `@JsonKey(includeToJson: false)` membuat field milik server (`id`, `started_at`, `star_count`, dan lainnya) hanya dibaca dan tidak ikut terkirim saat POST.

   **Contoh bug yang dicegah:** jika widget mengirim `Map` dengan key `endedAt`, DRF mengabaikan key yang tidak dikenal itu karena `ended_at` opsional. Server tetap membalas `201`, tetapi pengalaman yang sudah selesai tersimpan sebagai "masih berjalan". Bug ini sulit ditemukan karena tidak ada pesan error.

   Model tetap harus cocok dengan serializer. Pada Tutorial 10, `id` proyek sempat ditulis sebagai `int?`, padahal Django mengirim UUID. Kode hasil generate tidak bisa mengetahui hal itu dan baru gagal saat membaca data asli. Sekarang `id` bertipe `String?`.

2. **`Future` di `initState()` dan `ApiException`**

   `build()` bisa dipanggil berkali-kali, misalnya saat tema, ukuran layar, atau state berubah. Jika `getExperiences()` dipanggil di `build()`, setiap rebuild membuat `Future` dan request baru, lalu `FutureBuilder` kembali ke kondisi loading. `initState()` hanya berjalan sekali selama `State` hidup, jadi request pertama juga hanya sekali. Request baru dibuat dengan sengaja ketika pengguna menekan **Retry** atau menarik layar.

   Jika `ApiClient` mengembalikan `null`, pemanggil tidak tahu penyebab kegagalannya, dan error bisa disangka data kosong. `ApiException` membawa kode status. `FutureBuilder` menerimanya lewat `snapshot.hasError`, sedangkan form bisa membedakan `401` (hapus sesi dan login lagi), `403` (bukan pemilik), dan error lain. Error juga tidak terlewat hanya karena lupa memeriksa `null`.

3. **`SessionAuthentication` dan `TokenAuthentication`**

   | | `SessionAuthentication` | `TokenAuthentication` |
   |---|---|---|
   | Bukti login | Cookie `sessionid`, dikirim otomatis oleh browser | Header `Authorization: Token <key>`, ditambahkan oleh aplikasi |
   | Penyimpanan di server | Data session | Token di tabel `authtoken_token` |
   | CSRF | Request tulis butuh token CSRF karena cookie terkirim otomatis | Tidak butuh token CSRF karena browser tidak menambahkan header ini secara otomatis |
   | Cocok untuk | Halaman web Django | Aplikasi mobile dan klien API lain |

   Aplikasi Flutter memakai token karena tidak perlu mengelola cookie dan CSRF, dan caranya sama di Android maupun Chrome. Token disimpan di memori oleh `AuthState`, sehingga pengguna perlu login lagi setelah aplikasi ditutup. Token DRF bawaan tidak punya masa kedaluwarsa, jadi harus dijaga dan dikirim lewat HTTPS di production. Saat logout, token dihapus di server.

   `SessionAuthentication` tetap aktif karena halaman web memanggil API yang sama dengan session login dari browser. `TokenAuthentication` ditulis pertama di `DEFAULT_AUTHENTICATION_CLASSES`. DRF memakai kelas pertama untuk menentukan header `WWW-Authenticate`, sehingga request tanpa login atau dengan token salah mendapat `401`. Aplikasi memakai kode ini untuk meminta login lagi.

4. **Job `build`, `build_apk`, dan berkas `*.g.dart`**

   - **`build` (CI)** memakai workflow `flutter_package.yml` dari `very_good_workflows`. Urutannya: memasang Flutter dan dependensi, menjalankan `build_runner` lewat input `setup`, memeriksa format (`dart format --set-exit-if-changed`), `flutter analyze`, lalu menjalankan test dengan urutan acak dan laporan coverage lewat `very_good test`. Batas coverage diatur `0`, dan `*.g.dart` tidak ikut dihitung. Pemeriksaan Bloc Lint dan Cognitive Complexity tersedia tetapi tidak diaktifkan.
   - **`build_apk` (CD)** hanya berjalan jika `build` berhasil (`needs: build`). Job ini berjalan di mesin baru, jadi dependensi dan `*.g.dart` disiapkan lagi. Setelah itu APK rilis dibuat dan diunggah sebagai artifact `app-release-apk`.

   `*.g.dart` tidak disimpan di Git karena bisa dibuat ulang dari model. Dengan begitu, diff hanya berisi kode yang ditulis, konflik merge berkurang, dan tidak ada hasil generate lama yang berbeda dari modelnya. CI tetap membutuhkan berkas ini karena model memakai `part '*.g.dart'`. Karena itu, kedua job menjalankan `build_runner` sebelum memeriksa atau membangun aplikasi. Ini juga membuktikan bahwa proyek bisa dibangun dari clone yang bersih.

---

## AI Disclosure

- **Tools:** Claude Code (ekstensi VS Code, model Claude Opus).
- **Bagian yang dibantu AI:**
  - Mencocokkan kode Tutorial 08 dengan instruksi di PDF tutorial.
  - Menambahkan atribut `color` pada model `ItemHomepage` dan memakainya di `ItemCard` sesuai petunjuk implementasi di soal.
  - Menambahkan widget test untuk warna tombol.
  - Menambahkan dialog konfirmasi Logout (`AlertDialog`) beserta test-nya.
  - Tutorial 09: drawer, form tambah proyek, navigasi, dan refactor struktur folder.
  - Tugas 8: formulir edukasi, validator di `lib/utils/form_validators.dart`, navigasi dari kartu dan drawer, serta test-nya.
  - Tutorial 10: `ApiClient`, `AuthState`, login, daftar dan detail proyek, form proyek yang terhubung ke API, test, dan workflow CI/CD.
  - Tugas 9: model, method API, daftar, detail, dan form Experience, beserta unit test dan widget test. AI juga menguji `ApiClient` terhadap salinan backend Django dengan database kosong.
  - Menyusun draf README ini, termasuk draf jawaban pertanyaan reflektif.
- **Strategi prompting:** saya memberikan PDF tutorial dan soal tugas kepada AI, lalu meminta pengecekan checklist dan implementasi bagian yang belum ada. Hasilnya saya cek dengan `flutter analyze`, `flutter test`, dan menjalankan aplikasi.
- **Strategi prompting Tutorial 10 dan Tugas 9:** saya memberikan tautan soal, lalu meminta AI mencocokkan hasil Tutorial 10 dengan kriterianya dan menyelidiki CI yang gagal. Untuk Tugas 9, AI membaca kode backend dan menemukan bahwa API Tugas 6 (Experience) berbeda dari form Tugas 8 (Education). AI menjelaskan pilihannya, lalu saya memilih Experience.
- **Log chat AI:** [docs/ai-chat-log.md](docs/ai-chat-log.md) berisi ekspor percakapan dengan Claude Code sampai Tugas 8 (pesan saya, jawaban AI, dan aksi yang dijalankan AI). Percakapan Tutorial 10 dan Tugas 9 belum termasuk.
- **Yang tetap saya kerjakan sendiri:** setup Flutter SDK dan environment, mengikuti Tutorial 08, serta semua commit dan push ke GitHub.
- **Keterbatasan AI:** sampai Tugas 8, AI tidak menjalankan aplikasi di emulator/Chrome, jadi tampilan akhir saya periksa sendiri. Pada Tugas 9, AI menguji alur Experience (daftar tanpa login, login, tambah data, dan `401`) di Chrome dengan salinan backend dan akun uji. AI tidak mengujinya di emulator/HP Android atau dengan backend production. Jawaban reflektif dari AI saya baca ulang dan sesuaikan dengan pemahaman saya.
- **Kesalahan yang ditemukan selama pengerjaan:**
  - Kode awal mengikuti pola tutorial, tetapi test di lebar 360 piksel menunjukkan tiga `InfoCard` meluap 4,6 piksel. Perbaikannya memakai `Expanded`.
  - SnackBar dari kartu aksi sempat menutupi tombol Simpan di layar ponsel. Perbaikannya menambah ruang gulir di bawah form.
  - Opsi Home dengan `pushReplacement()` membuat tumpukan `[Home, Home]`, lalu diganti dengan `pushAndRemoveUntil()`.
  - Pada Tutorial 10, AI menganggap `id` proyek bertipe `int` tanpa memeriksa backend, padahal tipenya UUID. Semua test tetap lulus karena data palsunya juga memakai angka. Kesalahan ini baru terlihat saat AI membaca kode Django untuk Tugas 9. Perbaikannya mengubah tipe `id`, memakai UUID di data test, dan menguji `ApiClient` terhadap kode Django asli. Ini menunjukkan bahwa test dengan backend palsu bisa ikut salah jika asumsi AI salah.
  - Test Tutorial 10 menemukan dua bug pada kode dari AI: **Retry** memicu error karena callback `setState()` mengembalikan `Future`, dan tombol Save terus loading di belakang dialog. Keduanya sudah diperbaiki.
  - CI pertama gagal di tahap Analyze, padahal analisis lokal bersih. Versi Flutter di CI lalu disamakan dengan versi lokal (3.47.9), dan CI berhasil. Log error tidak bisa dibaca AI, jadi penyebab pastinya belum diketahui.
  - Pemeriksaan akhir menemukan request tanpa batas waktu, daftar proyek yang belum ada di drawer, batas panjang isian proyek yang berbeda dari Django, pesan `403` yang kurang jelas di form proyek, dan warna yang tidak mengikuti tema. Setelah penghitung karakter ditambahkan, test menunjukkan tombol Save di form proyek tertutup SnackBar, sehingga ruang gulir di bawah form ditambah.
  - Tanggal selesai dikirim sebagai tengah malam UTC. Jika memakai tengah malam WIB, tanggal di Django mundur satu hari.
  - AI pernah membuat dan mem-push commit kosong tanpa diminta, sehingga sejak itu commit dan push hanya saya lakukan sendiri.
