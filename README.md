# BACA mobile

Aplikasi mobile banking Flutter **BACA mobile** dengan tampilan modern bergaya *fintech*, menggunakan komponen UI `shadcn_ui`, tipografi global **Plus Jakarta Sans** (`google_fonts`), ikon `phosphoricons_flutter`, animasi kartu 3D interaktif di dalam dompet, serta transisi halaman berlogo dengan *asset precaching*.

---

## Teknologi & Library

| Package | Fungsi |
| :--- | :--- |
| `shadcn_ui` | Komponen UI (`ShadApp`, `ShadButton`, `ShadCard`, `ShadSheet`, `ShadInputFormField`, `ShadDialog`, `ShadToaster`, `ShadTheme`) |
| `google_fonts` | Tipografi global **Plus Jakarta Sans** untuk seluruh halaman |
| `phosphoricons_flutter` | Ikon *Fill*, *Bold*, *Regular*, dan *Duotone* |
| `cupertino_icons` | Ikon standar iOS |

---

## Struktur Proyek

```text
baca_mobile/
├── assets/
│   ├── background_apps/
│   │   └── bg.jpeg                     # Background gradien halaman Beranda
│   ├── banner_login/
│   │   ├── BANNER1.png
│   │   ├── BANNER2.png
│   │   └── BANNER3.png
│   ├── homepage/
│   │   ├── kartu1.png                  # BACA Debit
│   │   ├── kartu2.png                  # BACA Platinum
│   │   ├── kartu3.png                  # BACA Virtual
│   │   └── wallet.png                  # Dompet kulit biru
│   └── logo/
│       ├── cardless.png
│       ├── flazz.png
│       ├── logo.png                    # Logo utama & launcher icon multi-platform
│       ├── order.png
│       └── QRIS.png
├── lib/
│   ├── core/
│   │   ├── navigation/
│   │   │   └── app_transitions.dart    # Transisi lembut + loading logo & precacheImage
│   │   ├── theme/
│   │   │   ├── app_scroll_behavior.dart # Global smooth inertial scroll (BouncingScrollPhysics)
│   │   │   └── app_theme.dart          # Palet warna (AppColors) & tema Plus Jakarta Sans
│   │   └── widgets/
│   │       ├── app_background.dart     # Wrapper background gambar global (bg.jpeg)
│   │       ├── fabric_background.dart  # Alternatif background bertekstur kain
│   │       └── navy_glow_background.dart # Alternatif background gradien navy
│   ├── screens/
│   │   ├── home/
│   │   │   ├── home_page.dart          # Halaman utama Beranda
│   │   │   ├── models/
│   │   │   │   └── bank_card_model.dart # Model kartu & format Rupiah
│   │   │   └── widgets/
│   │   │       ├── home_header.dart              # Header profil, notifikasi, & keluar
│   │   │       ├── home_notched_bottom_bar.dart  # Bottom bar biru berlekuk + tombol QRIS tengah
│   │   │       ├── home_quick_menu.dart          # 4 menu utama (Transfer, Bayar, QRIS, E-Wallet)
│   │   │       ├── home_recent_transactions.dart # Kartu transaksi terakhir (ShadCard)
│   │   │       ├── wallet_card_pocket.dart       # Dompet & animasi 3D kartu interaktif
│   │   │       └── wallet_pocket_parts.dart      # Visual kartu, saldo count-up, & kontrol dompet
│   │   └── login/
│   │       ├── login_page.dart         # Halaman Login (latar putih bersih)
│   │       └── widgets/
│   │           ├── login_banner_carousel.dart # Carousel banner gambar + dot indicator
│   │           ├── login_form_sheet.dart      # Bottom sheet form login (siap pakai)
│   │           ├── login_header.dart          # Logo, tombol CS, & pemilih bahasa ID/EN berbendera
│   │           └── login_quick_actions.dart   # 4 akses cepat (Cardless, Flazz, Order & Pay, Scan QRIS)
│   └── main.dart                       # Entry point aplikasi (ShadApp + AppTheme + AppScrollBehavior)
├── test/
│   └── widget_test.dart                # Widget test navigasi Login → HomePage
└── pubspec.yaml                        # Konfigurasi dependencies & asset
```

---

## Fitur yang Sudah Diterapkan

1. **Branding & Ikon Aplikasi Multi-Platform**
   - Logo `assets/logo/logo.png` diterapkan sebagai *launcher icon* untuk **Android**, **iOS** (latar putih solid), **macOS**, **Web**, dan **Windows** (`app_icon.ico`).
2. **Tema Global, Tipografi & Smooth Scroll**
   - Font **Plus Jakarta Sans** diterapkan secara global melalui `AppTheme` (`ShadThemeData` & `ThemeData`), dilengkapi `FontFeature.tabularFigures()` pada angka saldo & transaksi.
   - `AppScrollBehavior` menerapkan *smooth inertial bouncing scroll* di seluruh halaman tanpa efek *overscroll glow* kaku.
3. **Transisi Halaman & Precaching Aset (`app_transitions.dart`)**
   - Perpindahan **Login → Beranda** dan **Beranda → Login** menggunakan animasi *fade + slide* lembut disertai layar loading logo `BACA mobile` berdenyut.
   - Seluruh aset besar (`bg.jpeg`, `wallet.png`, `kartu1-3.png`, banner login) di-*precache* terlebih dahulu dengan `precacheImage` agar tidak berkedip (*glitch*) saat halaman dibuka.
4. **Halaman Login (`lib/screens/login/`)**
   - Latar putih bersih dengan header logo `BACA mobile`, tombol bantuan pelanggan, dan pemilih bahasa **ID / EN** berbendera `CustomPaint`.
   - Carousel gambar promo (`BANNER1.png`–`BANNER3.png`), kartu 4 menu cepat (`Cardless`, `Flazz`, `Order & Pay`, `Scan QRIS`), tombol **Masuk** bergradien biru, tautan registrasi, serta dialog **Tentang BACA mobile**.
5. **Halaman Beranda (`lib/screens/home/`)**
   - **Dompet Kartu Interaktif 3D**:
     - 3 kartu (`BACA Debit`, `BACA Platinum`, `BACA Virtual`) tersusun bertingkat seperti anak tangga di dalam `wallet.png` dengan skala presisi per gambar dan bayangan bibir kantong.
     - **Tap kartu** → kartu naik menyembul (*peek*) dan langsung memperbarui saldo dompet dengan animasi angka berhitung (*count-up*).
     - **Swipe ke atas** → dompet & kartu lain menghilang, kartu terpilih terbang keluar sambil berputar 3D 360° menampilkan nomor kartu, `Valid Thru`, dan saldo *count-up* langsung di atas kartu.
     - **Swipe ke atas lagi** → kartu melambung (*parabolic throw arc*) kembali ke slotnya di dalam dompet.
   - **Menu Cepat & Transaksi Terakhir**: 4 tombol ikon biru solid (`Transfer`, `Bayar`, `QRIS`, `E-Wallet`) serta daftar transaksi terakhir menggunakan `ShadCard`.
   - **Notched Bottom Navigation Bar**: Bar gradien navy-biru berlekuk dengan tombol bulat **QRIS** bercincin putih di tengah dan 4 tab (`Beranda`, `Mutasi`, `Kartu`, `Profil`).

---

## Cara Menjalankan Proyek

Pastikan Flutter SDK sudah terpasang, lalu jalankan di root proyek:

```powershell
# 1. Unduh dependencies & sinkronisasi aset
flutter pub get

# 2. Jalankan widget test
flutter test

# 3. Jalankan aplikasi di emulator atau perangkat
flutter run
```

---

## Konvensi Pengembangan

- **Modularisasi**: Pisahkan widget spesifik fitur ke dalam `lib/screens/<fitur>/widgets/` dan jaga setiap file tetap ringkas (< 500 baris).
- **Konsistensi Tema**: Gunakan token warna `AppColors`, `ShadTheme.of(context).textTheme`, dan komponen `shadcn_ui`.
- **Aset Baru**: Daftarkan folder aset baru di `pubspec.yaml` pada bagian `flutter: assets:`, lalu hentikan aplikasi dan jalankan ulang `flutter pub get` + `flutter run` (bukan sekadar hot reload).
