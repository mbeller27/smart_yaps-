# ✅ Checklist Validasi Sistem (2-Mode Architecture)

Doc ini panduan untuk memastikan seluruh fitur yang telah dimigrasi bekerja dengan sempurna pada perangkat Anda.

## 1. 🏠 Home Page & Navigasi
- [ ] **Visual**: Pastikan background Aurora bergerak mulus dan responsif terhadap tema (Dark/Light).
- [ ] **Stats Cards**: Pastikan kartu "Mode 1 Avg" dan "Mode 2 Avg" muncul dengan angka (bisa 0 jika belum ada data).
- [ ] **Drawer Menu**: Cek tombol menu di pojok kiri atas. Pastikan navigasi ke "Mode 1", "Mode 2", "History", dan "Settings" berjalan lancar.

## 2. 🎥 Mode 2 (Video Holistic Analysis) - **FOKUS UTAMA**
Fitur ini paling kompleks. Lakukan tes berikut:
- [ ] **Kamera Preview**: Saat masuk Mode 2, pastikan wajah Anda muncul di layar.
- [ ] **Recording**: Tekan tombol **START**.
  - [ ] Pastikan timer berjalan ⏱️.
  - [ ] Lakukan gerakan tangan (gesture) dan ubah ekspresi/arah kepala untuk memberi data pada sensor.
- [ ] **Stop & Analisis**: Tekan tombol **STOP**.
  - [ ] Progress Dialog harus muncul dengan tahapan: "Ekstrak Audio" -> "Transkripsi" -> "Analisis Bahasa Tubuh" -> "Feedback AI".
  - [ ] **Feedback Sheet**: Pastikan Bottom Sheet muncul menampilkan:
    - Overall Score (0-100).
    - Feedback Narasi dari AI (dalam Bahasa Indonesia).
    - Detail Metrik: Vector Stats (Head Rotation, dll).
- [ ] **Penyelamatan Daya (Resource Check)**:
  - [ ] Coba minimize aplikasi saat kamera nyala, lalu buka lagi. Kamera harus pause & resume dengan benar (tidak crash).

## 3. 🎙️ Mode 1 (Audio Content)
- [ ] **Rekam Audio**: Cobalah bicara 10-20 detik.
- [ ] **Analisis**: Pastikan AI memberikan feedback fokus pada *konten* pidato (bukan bahasa tubuh).

## 4. ⚙️ Settings (Pengaturan)
- [ ] **Update Profil**: Coba ganti nama user. Cek apakah nama di Sidebar Drawer berubah.
- [ ] **Ganti Password**: Tes fitur ganti password (opsional).
- [ ] **Tema**: Coba toggle Dark/Light mode di halaman Home atau Drawer.

## 5. 📜 History & Data
- [ ] **List History**: Buka halaman History. Pastikan sesi Mode 2 yang baru saja dites muncul paling atas.
- [ ] **Detail**: Klik salah satu item history. Pastikan transkrip dan feedback AI tersimpan lengkap.
- [ ] **Hapus**: Coba hapus satu sesi latihan. Cek apakah list ter-refresh.

## 6. 🚀 Performance & Resilience (NEW)
- [ ] **Instant Login**: Saat tekan "Login", halaman harus berpindah ke Home dalam < 0.1 detik (Instant).
- [ ] **Stress Test Mode 1 (Mistral)**:
  - [ ] Rekam selama 30-60 detik.
  - [ ] Biarkan loading "Analisis Mendalam AI".
  - [ ] Pastikan tidak ada pesan "Network Error" sebelum 4 menit.
  - [ ] Estimasi waktu tunggu: ~2 menit (Normal untuk laptop ini).
- [ ] **Background Upload (Mode 2)**:
  - [ ] Start analisis video.
  - [ ] Sambil menunggu, coba buka History atau Settings. Aplikasi harus tetap responsif (tidak macet) karena upload berjalan di background.

---
**Catatan Penting**:
Jika semua checklist di atas **tercentang [v]**, maka migrasi sistem ke arsitektur "2-Mode Privacy-First" telah **SUKSES 100%**. 🚀
