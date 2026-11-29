# GodDataX iOS OB55 - Flutter Edition

Edisi Flutter untuk **GodDataX iOS OB55**. Dibuat agar Anda dapat melihat dan menguji tampilan UI/UX serta alur aplikasi secara langsung di PC (via Browser Chrome / Desktop) tanpa harus repot install atau sideload `.ipa` ke iPhone terlebih dahulu.

---

### Cara Menjalankan di PC (Tanpa Perlu iPhone)

1. Buka terminal di folder `goddatax_flutter`:
   ```bash
   cd "goddatax_flutter"
   ```

2. Jalankan langsung di browser (Chrome / Edge):
   ```bash
   flutter run -d chrome
   ```
   *atau sebagai aplikasi Windows Desktop:*
   ```bash
   flutter run -d windows
   ```

3. Lisensi bawaan untuk login:
   - `OB55VIP`
   - `OB55GODDATAX`

---

### Fitur yang Tersedia di Versi Flutter

1. **Dynamic Island Banner**: Menampilkan `GODDATAX SECURED • OB55` dengan indikator status aktif hijau.
2. **Login View**: Input lisensi yang bersih (bebas error), validasi otomatis, dan proteksi expired menuju OB56.
3. **Dashboard View**: Library Free Fire & Free Fire MAX lengkap dengan trigger launch via URL scheme.
4. **Status & Profil View**:
   - Random User ID (`user-7842a`)
   - Device HWID
   - **Waktu Kedaluwarsa Otomatis**: Hitung mundur aktif menuju rilis global Free Fire OB56 (16 Desember 2026).
5. **Fitur View**:
   - Touch Matrix slider sumbu X & Y.
   - GDX Drag Inertia switch.
   - Touch Sampling Boost switch.
   - Thermal Guard & Anti-Panas switch.
