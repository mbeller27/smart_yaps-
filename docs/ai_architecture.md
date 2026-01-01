# AI Architecture Deep Dive: Audio & Video Intelligence

Dokumen ini menjelaskan teori teknis di balik kecerdasan buatan (AI) yang digunakan dalam aplikasi SmartYaps, khususnya bagaimana Audio dan Video diproses.

## 1. Video AI: Computer Vision
**Teknologi**: Google ML Kit (Client-Side)
**Arsitektur**: Convolutional Neural Networks (CNNs) -> MobileNet

Mode 3 menggunakan **Computer Vision** untuk "melihat" pengguna. Ini bukan sekadar merekam video, tapi memahami isinya pixel demi pixel secara real-time.

### Cara Kerja (Step-by-Step):
1.  **Image Pre-processing**:
    *   Kamera mengambil gambar (frame) 30 kali per detik.
    *   Setiap frame diubah menjadi matriks angka (RGB/YUV).
2.  **Feature Extraction (CNN)**:
    *   AI menggunakan **CNN (Convolutional Neural Network)** untuk mendeteksi pola visual.
    *   *Analogi*: Seperti mata yang mengenali "ini garis hidung", "ini lengkungan bibir", "ini sudut bahu".
3.  **Landmark Detection**:
    *   **Face Mesh**: Memetakan 468 titik (landmarks) di wajah untuk mendeteksi rotasi kepala (geleng/angguk) dan ekspresi.
    *   **Pose Estimation**: Memetakan 33 titik sendi tubuh (bahu, siku, pergelangan tangan) untuk menganalisis bahasa tubuh (gesture).
4.  **Inference**:
    *   Dari titik-titik tersebut, algoritma menghitung **Vector Stats** (misal: simetri bahu, intensitas gerakan tangan).

---

## 2. Audio AI: CNN & Transformers
**Teknologi**: OpenAI Whisper (Backend) & SpeechToText (On-Device)
**Arsitektur**: Hybrid (CNN + Transformer)

Anda menyebutkan "CNC", yang kemungkinan besar adalah **CNN (Convolutional Neural Network)** atau **CTC (Connectionist Temporal Classification)**. Dalam pemrosesan audio modern, keduanya sering digunakan bersamaan.

### Bagaimana Audio Diubah Jadi Teks?
1.  **Spectrogram Conversion (Peran CNN)**:
    *   Suara (gelombang audio) diubah menjadi gambar visual yang disebut **Spectrogram** (grafik frekuensi vs waktu).
    *   Di sinilah **CNN** berperan: AI "melihat" gambar suara ini sama seperti Computer Vision melihat foto wajah. CNN sangat jago mengenali pola visual pada spectrogram (misal: pola suara "A" berbeda bentuknya dengan "S").
2.  **Sequence Modeling (Peran Transformer)**:
    *   Setelah CNN mengekstrak fitur dari spectrogram, data diteruskan ke **Transformer** (seperti otak ChatGPT).
    *   Transformer memahami *konteks* kalimat. Contoh: Jika terdengar "Saya makan...", Transformer memprediksi kata berikutnya kemungkinan "nasi" bukan "besi", meskipun bunyinya mirip.
3.  **Alignment (CTC)**:
    *   Memastikan sinkronisasi waktu antara kapan suara diucapkan dan kapan teks muncul (penting untuk fitur Pace Master di Mode 2).

### Ringkasan untuk Tesis/Laporan:
*   **Video**: Menggunakan **Computer Vision (CNN)** untuk mendeteksi geometri wajah dan tubuh secara real-time.
*   **Audio**: Menggunakan kombinasi **CNN** (untuk membaca fitur suara/spectrogram) dan **Transformer** (untuk memahami bahasa/konteks) guna menghasilkan transkripsi yang akurat.
