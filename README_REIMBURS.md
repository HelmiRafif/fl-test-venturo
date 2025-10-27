# Aplikasi Reimburs Flutter

Aplikasi CRUD sederhana untuk mengelola pengajuan reimburs dengan menggunakan Flutter dan local storage.

## Fitur Aplikasi

### 1. **Halaman Utama (Main Page)**
- Dashboard utama aplikasi
- Tombol untuk membuat pengajuan baru
- Tombol untuk melihat daftar reimburs

### 2. **Form Pengajuan Reimburs**
- **Detail Pengajuan:**
  - Pilih tanggal dengan date picker
  - Dropdown jenis klaim (Alat Kantor, Transport, Makan, Hotel, Lainnya)
  - Text area untuk detail pengajuan
  
- **Lampiran Bukti:**
  - Upload file bukti (semua jenis file)
  - Input nominal dalam Rupiah
  - Text area untuk keterangan tambahan
  - Widget "Tambah Item" untuk ekspansi di masa depan

### 3. **Daftar Reimburs**
- Menampilkan semua data reimburs yang tersimpan
- Card design dengan informasi ringkas:
  - Jenis klaim (badge)
  - Tanggal
  - Detail pengajuan
  - Nominal dalam format Rupiah
  - Indikator lampiran file
- Pull-to-refresh untuk memperbarui data
- Empty state ketika belum ada data

### 4. **Detail Reimburs**
- Menampilkan informasi lengkap reimburs
- Informasi waktu pembuatan dan update terakhir
- Tombol Edit dan Delete
- Modal edit yang menggunakan form yang sama

## Struktur Kode

### Models
- `ReimbursModel`: Model data untuk reimburs dengan semua field yang diperlukan

### Services  
- `ReimbursService`: Service untuk mengelola data di SharedPreferences (local storage)

### Pages
- `MainPage`: Halaman utama aplikasi
- `ReimbursFormPage`: Form untuk membuat/edit reimburs
- `ReimbursListPage`: Daftar semua reimburs
- `ReimbursDetailPage`: Detail reimburs dengan opsi edit/delete

### Widgets
- `AddItemWidget`: Widget untuk menambah item (siap untuk ekspansi fitur)

## Teknologi yang Digunakan

- **Flutter**: Framework utama
- **SharedPreferences**: Local storage untuk menyimpan data
- **FilePicker**: Untuk upload file lampiran
- **Intl**: Format tanggal dan angka
- **ImagePicker**: Support untuk gambar (optional)

## Cara Menjalankan

1. Pastikan Flutter SDK sudah terinstall
2. Clone atau download project ini
3. Jalankan `flutter pub get` untuk install dependencies
4. Jalankan `flutter run` untuk menjalankan aplikasi

## Catatan Penting

- Data tersimpan secara lokal menggunakan SharedPreferences
- File yang diupload hanya menyimpan path, bukan file itu sendiri
- Aplikasi responsive dan mengikuti Material Design 3
- Support untuk semua platform Flutter (iOS, Android, Web, Desktop)

## Design Pattern

Aplikasi ini menggunakan:
- **State Management**: Stateful Widgets untuk UI state
- **Service Pattern**: Untuk business logic dan data access
- **Model Pattern**: Untuk struktur data yang konsisten
- **Component-based Architecture**: Widget yang dapat digunakan kembali

## Peningkatan yang Dapat Dilakukan

1. **State Management**: Implementasi Provider/Riverpod untuk state management yang lebih baik
2. **Database**: Migrasi ke SQLite untuk performa yang lebih baik
3. **File Storage**: Upload file ke cloud storage
4. **Validation**: Validasi yang lebih kompleks
5. **Search & Filter**: Fitur pencarian dan filter data
6. **Export**: Export data ke PDF/Excel
7. **Approval Workflow**: Sistem persetujuan reimburs
8. **Authentication**: Login dan user management