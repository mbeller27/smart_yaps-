# PERANCANGAN SISTEM APLIKASI SMART SPEECH DALAM MENGEMBANGKAN POTENSI PUBLIC SPEAKING MAHASISWA BERBASIS AI DAN BIG DATA

**Disusun untuk Memenuhi Tugas Mata Kuliah Teknologi Terbaru dan Big Data**

---

**OLEH:**
- Nanang Khasan Bisri (231101031)
- M. Rosat Efendi (231101000)
- M. Aiman Hakim (231101000)
- M. Sifaurrohman (231101000)

---

**PROGRAM STUDI TEKNIK INFORMATIKA**
**FAKULTAS SAINS DAN TEKNOLOGI**
**UNIVERSITAS NAHDLATUL ULAMA SUNAN GIRI**
**BOJONEGORO**
**2025**

---

## KATA PENGANTAR

Puji syukur kami panjatkan ke hadirat Tuhan Yang Maha Esa atas rahmat dan karunia-Nya, sehingga kami dapat menyelesaikan laporan proyek pengembangan aplikasi Smart Speak: Asisten Suara Cerdas Berbasis Teknologi Terbaru dan Big Data ini dengan baik dan tepat waktu. Laporan ini disusun sebagai bagian dari pemenuhan tugas akhir untuk mata kuliah Teknologi Terbaru dan Big Data.

Di era digital yang berkembang pesat ini, teknologi kecerdasan buatan (Artificial Intelligence/AI) dan pemanfaatan Big Data telah menjadi pilar utama dalam inovasi. Proyek ini hadir sebagai implementasi nyata dari konsep-konsep tersebut, dengan merancang dan membangun sebuah aplikasi asisten suara yang mampu memproses input suara, memahami konteks, dan memberikan respons yang relevan. Aplikasi Smart Speak tidak hanya memanfaatkan teknik Natural Language Processing (NLP) terkini, tetapi juga didukung oleh arsitektur yang mampu mengolah dan menganalisis volume data besar (Big Data) untuk meningkatkan akurasi dan kinerja seiring berjalannya waktu.

Kami menyadari bahwa penyusunan laporan dan proyek ini tidak lepas dari bimbingan dan dukungan berbagai pihak. Oleh karena itu, kami ingin menyampaikan terima kasih yang sebesar-besarnya kepada Bapak/Ibu Dosen pengampu mata kuliah Teknologi Terbaru dan Big Data, atas ilmu, arahan, dan kesempatan yang berharga ini. Ucapan terima kasih juga kami sampaikan kepada seluruh pihak yang telah membantu dalam penyediaan sumber daya teknis dan kepada rekan-rekan tim proyek atas kerja sama dan kontribusinya selama proses pengembangan.

Kami berharap laporan ini dapat memberikan pemahaman yang komprehensif mengenai proses perancangan, pengembangan, hingga pengujian aplikasi Smart Speak, serta manfaatnya sebagai studi kasus penerapan teknologi terbaru dan Big Data. Kami menyadari laporan ini masih jauh dari sempurna. Oleh karena itu, kritik dan saran yang membangun akan senantiasa kami terima dengan tangan terbuka demi perbaikan di masa mendatang.

Akhir kata, semoga laporan ini dapat memberikan kontribusi positif dan menambah wawasan bagi pembaca, khususnya dalam bidang pengembangan aplikasi berbasis kecerdasan buatan dan Big Data.

**Bojonegoro, 2 Desember 2025**

**Penulis**

---

## ABSTRAK

**Nanang Khasan Bisri, M. Rosat Efendi, M. Aiman Hakim, M. Sifaurrohman (2025).** *Perancangan Sistem Aplikasi Smart Speech dalam Mengembangkan Potensi Public Speaking Mahasiswa Berbasis AI dan Big Data.* Program Studi Teknik Informatika, Universitas Nahdlatul Ulama Sunan Giri.

Kemampuan *public speaking* merupakan kompetensi penting yang dibutuhkan mahasiswa dalam dunia akademik dan profesional. Namun, banyak mahasiswa menghadapi kesulitan dalam melatih kemampuan ini secara mandiri karena kurangnya umpan balik yang objektif. Penelitian ini bertujuan untuk merancang dan membangun aplikasi Smart Speech berbasis Android yang mengintegrasikan teknologi *Artificial Intelligence* (AI) dan *Big Data* untuk membantu mahasiswa melatih kemampuan *public speaking*.

Metode yang digunakan adalah *Research and Development* (R&D) dengan model *Prototyping*. Aplikasi dikembangkan menggunakan Flutter untuk *frontend* dan Python FastAPI untuk *backend*, dengan arsitektur *microservices* berbasis Docker. Teknologi AI yang diintegrasikan meliputi OpenAI Whisper untuk transkripsi suara dan Mistral 7B via Ollama untuk menghasilkan umpan balik otomatis.

Hasil penelitian menunjukkan bahwa aplikasi Smart Speech berhasil diimplementasikan dengan dua mode latihan: Mode 1 (Analisis Audio) dan Mode 2 (Analisis Video). Pengujian performa menunjukkan transkripsi Whisper memiliki akurasi >90% dengan waktu proses 4-6 detik untuk audio 30 detik, sementara Mistral 7B mampu memberikan *feedback* konstruktif dalam waktu 30-60 detik. Semua pemrosesan dilakukan secara lokal menggunakan GPU NVIDIA RTX 3050, menjamin privasi data pengguna.

**Kata Kunci:** *Public Speaking*, *Artificial Intelligence*, *Big Data*, Whisper, LLM, Flutter, Docker

---

## DAFTAR ISI

1. [BAB I PENDAHULUAN](#bab-i-pendahuluan)
2. [BAB II TINJAUAN PUSTAKA](#bab-ii-tinjauan-pustaka)
3. [BAB III PERANCANGAN SISTEM](#bab-iii-perancangan-sistem)
4. [BAB IV HASIL DAN PEMBAHASAN](#bab-iv-hasil-dan-pembahasan)
5. [BAB V PENUTUP](#bab-v-penutup)
6. [DAFTAR PUSTAKA](#daftar-pustaka)

---

## BAB I PENDAHULUAN

### 1.1 Latar Belakang

Di era revolusi industri 4.0 dan menuju society 5.0, kemampuan komunikasi publik atau *public speaking* telah menjadi salah satu kompetensi dasar (*soft skill*) yang paling krusial. Kemampuan untuk menyampaikan gagasan secara lisan, terstruktur, dan meyakinkan tidak hanya dibutuhkan di dunia kerja, tetapi juga sangat esensial dalam kegiatan akademik mahasiswa, seperti presentasi tugas, sidang skripsi, hingga keterlibatan dalam organisasi kemahasiswaan. Mahasiswa yang memiliki kemampuan *public speaking* yang baik cenderung memiliki kepercayaan diri yang lebih tinggi dan peluang karir yang lebih terbuka luas.

Namun, fakta di lapangan menunjukkan bahwa ketakutan berbicara di depan umum (*glossophobia*) masih menjadi hambatan utama bagi banyak mahasiswa, termasuk di lingkungan Universitas Nahdlatul Ulama Sunan Giri. Berdasarkan pengalaman dan pengamatan penulis selama menempuh studi, tantangan nyata yang sering dihadapi tidak hanya sekadar rasa gugup, melainkan juga aspek teknis komunikasi. Masalah seperti kesulitan mengatur intonasi agar tidak monoton, kebingungan dalam menyusun struktur penyampaian yang runtut, hingga hilangnya kepercayaan diri saat berdiri di depan audiens, menjadi kendala yang kerap terjadi saat presentasi. Akibatnya, banyak mahasiswa yang sebenarnya memiliki gagasan brilian, namun gagal menyampaikannya dengan optimal karena kendala-kendala tersebut.

Seiring dengan perkembangan teknologi informasi, perangkat bergerak (*mobile device*) kini dapat dimanfaatkan sebagai media pembelajaran mandiri yang efektif. Namun, aplikasi latihan bicara yang ada saat ini sering kali hanya berfungsi sebagai perekam suara biasa tanpa memberikan analisis mendalam. Di sinilah teknologi *Artificial Intelligence* (AI) dan *Big Data* memegang peranan penting. Integrasi AI memungkinkan sistem untuk melakukan pengenalan suara (*speech recognition*) dan analisis pola bicara secara otomatis, sementara *Big Data* dapat digunakan untuk mengolah riwayat latihan pengguna guna memetakan kemajuan (*progress*) mereka dari waktu ke waktu.

Penerapan teknologi canggih seperti AI dan *Big Data* sering kali diasosiasikan dengan sistem yang rumit dan sulit digunakan. Oleh karena itu, tantangan terbesarnya adalah bagaimana mengemas teknologi kompleks tersebut ke dalam sebuah antarmuka (*user interface*) yang intuitif dan ramah pengguna (*user-friendly*). Bagi kalangan mahasiswa Universitas Nahdlatul Ulama Sunan Giri, kemudahan penggunaan aplikasi menjadi faktor kunci agar mereka termotivasi untuk terus berlatih secara konsisten tanpa merasa terbebani oleh fitur yang membingungkan.

Berdasarkan permasalahan tersebut, dibutuhkan sebuah solusi berupa sistem aplikasi cerdas yang tidak hanya mampu merekam, tetapi juga mampu menganalisis, memberikan penilaian objektif, dan melacak perkembangan kemampuan bicara mahasiswa. Penulis memandang perlu untuk melakukan penelitian dan pengembangan perangkat lunak yang dapat menjembatani kesenjangan antara kebutuhan latihan *public speaking* dengan kemajuan teknologi digital.

Oleh karena itu, penulis mengangkat judul penelitian: **"PERANCANGAN SISTEM APLIKASI SMART SPEECH DALAM MENGEMBANGKAN POTENSI PUBLIC SPEAKING MAHASISWA BERBASIS AI DAN BIG DATA"**. Penelitian ini diharapkan dapat memberikan kontribusi nyata dalam menciptakan media latihan yang efektif, terukur, dan mudah digunakan untuk meningkatkan kualitas komunikasi mahasiswa.

### 1.2 Rumusan Masalah

1. Bagaimana merancang dan membangun aplikasi *mobile* yang dapat membantu pengguna melatih kemampuan *public speaking* secara mandiri?
2. Bagaimana mengintegrasikan model AI *Speech-to-Text* (Whisper) dan LLM (Mistral 7B) untuk memberikan umpan balik otomatis terkait konten dan penyampaian pidato?
3. Sejauh mana efisiensi dan performa sistem Smart Speech dalam memproses data multimodal (video dan audio) pada lingkungan server lokal untuk menjamin akurasi transkripsi serta relevansi umpan balik yang dihasilkan?

### 1.3 Tujuan Penelitian

1. Menjelaskan bagaimana merancang dan membangun aplikasi *mobile* yang dapat membantu pengguna melatih kemampuan *public speaking* secara mandiri.
2. Menjelaskan bagaimana mengintegrasikan model AI *Speech-to-Text* (Whisper) dan LLM (Mistral 7B) untuk memberikan umpan balik otomatis terkait konten dan penyampaian pidato.
3. Mengukur sejauh mana efisiensi dan performa sistem Smart Speech dalam memproses data multimodal (video dan audio) pada lingkungan server lokal untuk menjamin akurasi transkripsi serta relevansi umpan balik yang dihasilkan.

### 1.4 Manfaat Penelitian

1. **Manfaat Praktis**: Menyediakan platform latihan *public speaking* yang gratis, aman secara privasi, dan objektif bagi mahasiswa.
2. **Manfaat Akademis**: Berkontribusi dalam literatur teknik informatika mengenai implementasi orkestrasi layanan AI lokal menggunakan Docker pada pengembangan aplikasi *mobile*.

### 1.5 Batasan Masalah

1. Aplikasi dikembangkan secara khusus untuk platform Android menggunakan framework Flutter.
2. Pengolahan data AI dibatasi pada model Whisper untuk konversi wicara ke teks dan Ollama (Mistral 7B) untuk analisis teks.
3. Ekosistem perangkat lunak yang digunakan bersifat 100% *Open Source*.
4. Seluruh layanan infrastruktur wajib dijalankan melalui Docker Engine; penghentian layanan Docker akan menyebabkan kegagalan fungsi analisis pada aplikasi.
5. Manajemen data menggunakan PostgreSQL, PocketBase, dan Redis yang dikelola melalui kontainerisasi.

---

## BAB II TINJAUAN PUSTAKA

### 2.1 Public Speaking

*Public speaking* didefinisikan sebagai proses berbicara kepada sekelompok orang secara terstruktur dengan tujuan untuk memberikan informasi, menghibur, ataupun menyampaikan sebuah materi bagi pendengar (Mambu et al., 2018). Dalam dunia pendidikan, kemampuan ini tidak muncul secara alami, melainkan perlu diasah dan dipelajari secara terus-menerus agar pesan yang disampaikan dapat diterima secara efektif oleh audiens.

Berdasarkan pengamatan dan pengalaman yang dialami oleh salah satu anggota kelompok kami selama menempuh studi, aktivitas berbicara di depan umum masih menjadi tantangan yang sangat nyata. Penulis sering kali menghadapi kendala berupa kecemasan yang tinggi (demam panggung), kurangnya keberanian saat berdiri di depan publik, hingga penyampaian materi yang masih terbata-bata. Kesulitan dalam mengatur intonasi dan struktur kalimat yang runtut menyebabkan gagasan yang ingin disampaikan tidak tersampaikan secara maksimal.

### 2.2 Artificial Intelligence & Big Data

Kecerdasan Buatan atau *Artificial Intelligence* (AI) merupakan sebuah studi tentang bagaimana membuat komputer mampu melakukan hal-hal yang pada saat ini dapat dilakukan lebih baik oleh manusia (Trisno et al., 2023). Dalam pengembangan aplikasi Smart Speech, teknologi AI berperan sebagai asisten cerdas yang meniru kemampuan seorang mentor komunikasi dalam menganalisis suara dan memberikan penilaian otomatis secara *real-time*.

Sejalan dengan penerapan AI, pengelolaan informasi yang dihasilkan dari setiap sesi latihan juga menerapkan konsep *Big Data*. Menurut IBM, *big data* dapat dicirikan oleh salah satu atau semua dari tiga kata 'V' yaitu *volume*, *variety* (variasi), dan *velocity* (kecepatan) (O'Leary, 2013):

- **Volume**: Mengacu pada besarnya jumlah data yang dihasilkan dari akumulasi rekaman latihan pengguna yang disimpan untuk kebutuhan analisis perkembangan jangka panjang.
- **Variety**: Mengacu pada penggunaan berbagai jenis data untuk menganalisis suatu peristiwa, yang dalam penelitian ini mencakup data suara (audio), rekaman visual (video), hingga data teks hasil transkripsi.
- **Velocity**: Menekankan pada kecepatan pengolahan data untuk pengambilan keputusan yang sering, sehingga memungkinkan sistem memberikan umpan balik (*feedback*) instan segera setelah pengguna selesai simulasi.

### 2.3 Large Language Model (LLM) & Mistral 7B

*Large Language Model* (LLM) adalah jenis model kecerdasan buatan yang dirancang untuk memahami dan menghasilkan teks dalam bahasa manusia (Zhao et al., 2023). Model ini dilatih pada dataset teks yang sangat besar untuk mempelajari pola statistik dalam bahasa, memungkinkannya untuk melakukan berbagai tugas seperti menjawab pertanyaan, menulis esai, meringkas teks, hingga memberikan umpan balik terhadap kualitas tulisan.

**Mistral 7B** adalah model bahasa besar *open-source* yang dikembangkan oleh Mistral AI pada tahun 2023 (Jiang et al., 2023). Dengan 7,3 miliar parameter, model ini menunjukkan performa yang kompetitif dengan model-model yang jauh lebih besar seperti Llama 2 13B. Keunggulan Mistral 7B meliputi:

- **Grouped-Query Attention (GQA)**: Teknik yang mempercepat inferensi dan mengurangi kebutuhan memori.
- **Sliding Window Attention (SWA)**: Memungkinkan pemrosesan konteks yang lebih panjang secara efisien.
- **Performa Tinggi**: Mengungguli Llama 2 13B pada berbagai *benchmark* dan setara dengan Llama 34B pada beberapa tugas penalaran.

**Ollama** adalah *framework* yang memungkinkan pengguna menjalankan LLM secara lokal (*on-premise*) tanpa bergantung pada API *cloud* berbayar (Ollama, 2024). Ini menjamin privasi data pengguna karena seluruh pemrosesan dilakukan di perangkat lokal.

### 2.4 Automatic Speech Recognition (ASR) & OpenAI Whisper

*Automatic Speech Recognition* (ASR) adalah teknologi yang memungkinkan komputer untuk mengenali dan mentranskripsi ucapan manusia menjadi teks (Radford et al., 2022). ASR merupakan komponen fundamental dalam sistem interaksi manusia-komputer berbasis suara.

**OpenAI Whisper** adalah model ASR yang dikembangkan oleh OpenAI dan dilatih pada 680.000 jam data audio multibahasa yang dikumpulkan dari internet (Radford et al., 2022). Keunggulan utama Whisper meliputi:

- **Multibahasa**: Mendukung transkripsi dalam lebih dari 96 bahasa.
- **Robustness**: Ketahanan tinggi terhadap aksen, dialek, dan kebisingan latar belakang.
- **Varian Model**: Tersedia dalam berbagai ukuran (tiny, base, small, medium, large) untuk menyesuaikan kebutuhan performa vs. akurasi.

Dalam sistem Smart Speech, model Whisper varian "small" dipilih sebagai keseimbangan optimal antara akurasi transkripsi dan kecepatan pemrosesan pada perangkat dengan GPU kelas menengah.

### 2.5 Sistem Rekomendasi / Umpan Balik Otomatis

Sistem umpan balik otomatis dalam konteks *public speaking* adalah mekanisme yang menganalisis performa bicara pengguna dan memberikan saran perbaikan secara terstruktur (Tanveer et al., 2015). Komponen utama sistem umpan balik dalam Smart Speech meliputi:

1. **Deteksi Filler Words**: Algoritma untuk mengidentifikasi kata-kata pengisi seperti "um", "uh", "eh", "seperti", yang dapat mengganggu kelancaran penyampaian.
2. **Analisis Struktur**: Evaluasi terhadap koherensi dan organisasi materi yang disampaikan.
3. **Progressive Feedback**: Umpan balik yang mempertimbangkan riwayat sesi latihan sebelumnya untuk menunjukkan kemajuan atau area yang perlu ditingkatkan.

### 2.6 Hasil Penelitian Terdahulu

Untuk mengetahui posisi penelitian ini dibandingkan dengan penelitian-penelitian sebelumnya, serta untuk menghindari duplikasi karya ilmiah, penulis melakukan tinjauan terhadap tiga jurnal terkait. Rangkuman penelitian terdahulu disajikan pada tabel berikut:

**Tabel 2.1 Rangkuman Penelitian Terdahulu**

| No | Aspek | Keterangan |
|----|-------|------------|
| **1** | **Penulis (Tahun) & Judul** | Rizkhullah & Voutama (2024) - Perancangan UI/UX Aplikasi Pembelajaran Adaptif Mobile untuk Public Speaking dengan Metode User Centered Design |
| | **Metode** | User Centered Design (UCD) |
| | **Hasil Penelitian** | Menghasilkan rancangan desain UI/UX aplikasi mobile yang berfokus pada pengalaman belajar yang menarik dan adaptif untuk mengatasi kecemasan pengguna. |
| | **Persamaan** | Sama-sama mengembangkan aplikasi berbasis mobile untuk mengatasi masalah kecemasan public speaking mahasiswa. |
| | **Perbedaan** | Penelitian ini fokus pada perancangan UI/UX (desain tampilan) menggunakan metode UCD. Sedangkan penelitian penulis fokus pada pembangunan sistem (Back-end) menggunakan AI dan Big Data dengan metode R&D. |
| **2** | **Penulis (Tahun) & Judul** | Hanafi, Husniah, & Kholimi (2020) - Aplikasi Simulasi Public Speaking Berbasis Android dengan Unity 3D |
| | **Metode** | Unity 3D Development |
| | **Hasil Penelitian** | Menghasilkan aplikasi simulasi berbasis Android yang menggunakan teknologi Virtual Reality (VR) dan fitur hitung kata per menit (WPM) menggunakan Speech-to-Text dasar. |
| | **Persamaan** | Sama-sama menggunakan platform Android dan fitur pengubah suara ke teks (Speech-to-Text). |
| | **Perbedaan** | Penelitian ini menggunakan teknologi Virtual Reality (VR) untuk simulasi lingkungan visual. Penelitian penulis tidak menggunakan VR, melainkan fokus pada Analisis Data (Big Data) riwayat latihan dan AI untuk evaluasi yang lebih mendalam, bukan sekadar kecepatan bicara. |
| **3** | **Penulis (Tahun) & Judul** | Mambu, Wahyudi, & Posumah (2018) - Aplikasi Simulasi Public Speaking Berbasis Virtual Reality |
| | **Metode** | Model Spiral |
| | **Hasil Penelitian** | Aplikasi simulasi yang menggabungkan video 360 derajat dengan suara audiens untuk menciptakan suasana nyata di tempat-tempat spesifik (kampus). |
| | **Persamaan** | Tujuannya sama, yaitu menyediakan media latihan mandiri bagi mahasiswa untuk mengatasi demam panggung. |
| | **Perbedaan** | Penelitian ini menggunakan metode Spiral dan teknologi Video 360°/VR yang membutuhkan alat tambahan (headset). Penelitian penulis menggunakan metode R&D dan teknologi AI & Big Data yang dapat dijalankan langsung di smartphone tanpa alat tambahan, dengan fokus pada pelacakan progres (progress tracking). |

Berdasarkan tabel di atas, dapat disimpulkan bahwa penelitian-penelitian sebelumnya cenderung berfokus pada aspek visualisasi lingkungan (menggunakan Virtual Reality atau Video 360) dan perancangan antarmuka (UI/UX). **Kebaruan (novelty)** yang ditawarkan dalam penelitian ini adalah integrasi teknologi *Artificial Intelligence* (AI) untuk analisis kualitas suara dan *Big Data* untuk pengelolaan data riwayat latihan mahasiswa. Pendekatan ini belum banyak diterapkan dalam penelitian sebelumnya yang lebih mengutamakan simulasi visual lingkungan pidato.


### 2.7 Kerangka Penelitian

Kerangka penelitian ini menggambarkan alur logis dari identifikasi masalah hingga solusi yang dihasilkan. Kerangka ini menjadi landasan struktural dalam pelaksanaan penelitian pengembangan aplikasi Smart Speech.

**Gambar 2.1 Kerangka Penelitian**

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'primaryColor': '#e3f2fd', 'primaryTextColor': '#1565c0', 'primaryBorderColor': '#1976d2', 'lineColor': '#42a5f5', 'secondaryColor': '#fff8e1', 'tertiaryColor': '#ffffff'}}}%%

flowchart TD
    subgraph MASALAH["🔴 IDENTIFIKASI MASALAH"]
        direction TB
        A1["Mahasiswa kesulitan melatih<br/>public speaking secara mandiri"]
        A2["Kurangnya umpan balik yang<br/>objektif dan terukur"]
        A3["Tidak ada platform latihan<br/>yang memanfaatkan AI lokal"]
    end

    subgraph KAJIAN["📚 KAJIAN TEORI"]
        direction TB
        B1["Public Speaking"]
        B2["Artificial Intelligence"]
        B3["Big Data (3V)"]
        B4["LLM - Mistral 7B"]
        B5["ASR - Whisper"]
        B6["Sistem Umpan Balik"]
    end

    subgraph METODE["⚙️ METODOLOGI PENELITIAN"]
        direction TB
        C1["Research & Development (R&D)"]
        C2["Model Prototyping"]
        C3["Teknik Pengumpulan Data"]
    end

    subgraph PERANCANGAN["🎨 PERANCANGAN SISTEM"]
        direction TB
        D1["Arsitektur Microservices Docker"]
        D2["Frontend: Flutter Mobile App"]
        D3["Backend: FastAPI + PostgreSQL"]
        D4["AI Layer: Whisper + Ollama"]
    end

    subgraph IMPLEMENTASI["🔧 IMPLEMENTASI"]
        direction TB
        E1["Mode 1: Analisis Audio"]
        E2["Mode 2: Analisis Video"]
        E3["Session History & Progress Tracking"]
        E4["Sistem Notifikasi"]
    end

    subgraph PENGUJIAN["🧪 PENGUJIAN"]
        direction TB
        F1["Black Box Testing"]
        F2["Pengujian Performa - Akurasi"]
        F3["Pengujian Performa - Kecepatan"]
        F4["User Acceptance Testing"]
    end

    subgraph HASIL["✅ HASIL PENELITIAN"]
        direction TB
        G1["Aplikasi Smart Speech Android"]
        G2["Transkripsi Akurasi > 90%"]
        G3["Feedback AI dalam < 60 detik"]
        G4["100% Lokal - Privasi Terjamin"]
    end

    MASALAH ==>|"Latar Belakang"| KAJIAN
    KAJIAN ==>|"Landasan Teori"| METODE
    METODE ==>|"Pendekatan R&D"| PERANCANGAN
    PERANCANGAN ==>|"Desain Sistem"| IMPLEMENTASI
    IMPLEMENTASI ==>|"Produk Prototype"| PENGUJIAN
    PENGUJIAN ==>|"Validasi & Evaluasi"| HASIL
```

**Penjelasan Kerangka Penelitian:**

1. **Identifikasi Masalah**: Tahap awal penelitian dimulai dengan mengidentifikasi permasalahan yang dihadapi mahasiswa dalam melatih kemampuan *public speaking* secara mandiri. Masalah utama adalah kurangnya platform yang dapat memberikan umpan balik objektif dan terukur.

2. **Kajian Teori**: Berdasarkan permasalahan tersebut, dilakukan kajian literatur terhadap teori-teori yang relevan meliputi *public speaking*, *Artificial Intelligence*, *Big Data*, *Large Language Model* (Mistral 7B), *Automatic Speech Recognition* (Whisper), dan sistem umpan balik otomatis.

3. **Metodologi Penelitian**: Pendekatan yang digunakan adalah *Research and Development* (R&D) dengan model *Prototyping* yang memungkinkan pengembangan iteratif berdasarkan umpan balik.

4. **Perancangan Sistem**: Tahap ini mencakup perancangan arsitektur sistem yang menggunakan *microservices* berbasis Docker, dengan komponen *frontend* (Flutter), *backend* (FastAPI + PostgreSQL), dan *AI layer* (Whisper + Ollama).

5. **Implementasi**: Sistem diimplementasikan dalam bentuk aplikasi Android dengan fitur Mode 1 (Analisis Audio), Mode 2 (Analisis Video), *Session History*, dan sistem notifikasi.

6. **Pengujian**: Dilakukan pengujian fungsional menggunakan metode *Black Box Testing* dan pengujian performa untuk mengukur akurasi transkripsi dan kecepatan respons AI.

7. **Hasil**: Penelitian menghasilkan aplikasi Smart Speech yang dapat membantu mahasiswa melatih kemampuan *public speaking* dengan umpan balik AI yang akurat (\>90%) dan cepat (\<60 detik), dengan pemrosesan 100% lokal untuk menjamin privasi pengguna.

---

## BAB III PERANCANGAN SISTEM

### 3.1 Metodologi Penelitian

Jenis penelitian yang digunakan adalah **Research and Development (R&D)** atau penelitian pengembangan. Metode R&D adalah metode penelitian yang menghasilkan produk tertentu dan menguji keefektifan produk tersebut (Sugiyono, 2019). Alasan pemilihan metode ini adalah karena tujuan awal dari penelitian ini yaitu merancang dan mengembangkan sebuah produk berupa aplikasi perangkat lunak bernama Smart Speech berbasis Android.

Aplikasi ini dikembangkan untuk membantu mahasiswa dalam mengembangkan potensi *public speaking* melalui teknologi *Artificial Intelligence* (AI) dan *Big Data*. Produk yang dihasilkan akan diuji kelayakannya untuk memastikan bahwa aplikasi tersebut dapat berjalan dengan baik dan intuitif bagi pengguna.

**Model Pengembangan yang Digunakan: Prototyping**

Model *Prototyping* dipilih karena memungkinkan pengembangan iteratif di mana fitur dapat ditambahkan dan diperbaiki berdasarkan umpan balik. Tahapan pengembangan meliputi:

1. **Analisis Kebutuhan**: Mengidentifikasi fitur kunci (rekam suara, analisis AI, *history*).
2. **Perancangan**: Desain UI/UX dan Arsitektur Sistem (*Microservices* via Docker).
3. **Implementasi**: Pengembangan *Backend* (API, integrasi Model AI) dan *Frontend* (UI Flutter).
4. **Pengujian**: *Unit Testing* dan *User Acceptance Testing* (UAT).
5. **Evaluasi**: Memperbaiki *bug* berdasarkan hasil pengujian.

### 3.2 Tempat dan Waktu Penelitian

Penelitian ini dilakukan di lingkungan kampus **Universitas Nahdlatul Ulama Sunan Giri** Jl. Ahmad Yani No.10, Jambean, Sukorejo, Kec. Bojonegoro, Kabupaten Bojonegoro, Jawa Timur 62115.

Penelitian dilakukan pada tanggal **09 November 2025 sampai dengan 30 Desember 2025**.

### 3.3 Teknik Pengumpulan Data

Teknik pengumpulan data yang digunakan dalam penelitian ini meliputi:

1. **Observasi**: Mengamati kendala-kendala yang dihadapi mahasiswa saat melakukan presentasi di kelas.
2. **Pengujian Audio**: Mengumpulkan rekaman suara pidato dalam berbagai durasi (pendek hingga panjang) dan kondisi lingkungan (hening vs bising) untuk menguji ketahanan model Whisper.
3. **Validasi Manual**: Umpan balik dari AI divalidasi secara manual oleh tim peneliti untuk memastikan relevansinya.

### 3.4 Mock-Up

Berikut adalah rancangan antarmuka (*mock-up*) dari aplikasi Smart Speech:

**1. Halaman Login**
- Input email dan password
- Tombol Login dan Register
- Desain modern dengan gradasi warna

**2. Halaman Dashboard (Home)**
- Ringkasan statistik: Total Sesi, Rata-rata Skor
- Menu Mode 1 (Audio) dan Mode 2 (Video)
- Riwayat sesi terbaru

**3. Halaman Mode 1 (Audio Analysis)**
- Tombol rekam dengan visualisasi gelombang suara
- Tampilan hasil transkripsi
- Umpan balik AI dalam format terstruktur

**4. Halaman Mode 2 (Video Analysis)**
- Tombol rekam video dengan preview kamera
- Analisis gabungan audio dan visual
- Skor holistik

**5. Halaman History**
- Daftar riwayat sesi dengan kartu informatif
- Filter berdasarkan mode
- Fungsi hapus sesi

**6. Halaman Settings**
- Pengaturan profil pengguna
- Toggle tema (Dark/Light Mode)
- Manajemen koneksi server

### 3.5 Flowchart

Berikut adalah *flowchart* utama sistem Smart Speech:

```
                    ┌──────────────────┐
                    │    App Start     │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │ Load Connection  │
                    │    Settings      │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  auth_token      │
                    │   exists?        │
                    └────────┬─────────┘
                             │
           ┌─────────────────┼─────────────────┐
           │ Tidak           │                 │ Ya
    ┌──────▼──────┐         │          ┌──────▼──────┐
    │ Login Page  │         │          │  Dashboard  │
    └──────┬──────┘         │          └──────┬──────┘
           │                │                 │
    ┌──────▼──────┐         │          ┌──────▼──────┐
    │   Login/    │         │          │   Select    │
    │  Register   │         │          │   Feature   │
    └──────┬──────┘         │          └──────┬──────┘
           │                │                 │
           └────────────────┘    ┌────────┬───┴───┬────────┐
                                 │        │       │        │
                          ┌──────▼──┐ ┌───▼───┐ ┌─▼────┐ ┌─▼────┐
                          │ Mode 1  │ │Mode 2 │ │History│ │Settings│
                          │ Audio   │ │Video  │ │      │ │      │
                          └────┬────┘ └───┬───┘ └──────┘ └──────┘
                               │          │
                        ┌──────▼──────────▼──────┐
                        │   Process with AI      │
                        │ (Whisper + Mistral 7B) │
                        └───────────┬────────────┘
                                    │
                        ┌───────────▼────────────┐
                        │   Display Feedback     │
                        │   Save to Database     │
                        └────────────────────────┘
```

### 3.6 ERD (Entity Relationship Diagram)

Berikut adalah ERD yang menggambarkan struktur basis data sistem:

```
┌────────────────────────────────────────────────────────────────────┐
│                              USER                                   │
│ ────────────────────────────────────────────────────────────────── │
│ PK: id (string)                                                     │
│ UK: email (string)                                                  │
│ UK: username (string)                                               │
│ name (string)                                                       │
│ password (string - hashed)                                          │
│ emailVisibility (boolean)                                           │
│ created (datetime)                                                  │
│ updated (datetime)                                                  │
└──────────────────────┬─────────────────────────────────────────────┘
                       │ 1
                       │
                       │ memiliki
                       │
                       │ *
┌──────────────────────▼─────────────────────────────────────────────┐
│                            SESSION                                  │
│ ────────────────────────────────────────────────────────────────── │
│ PK: id (int - auto increment)                                       │
│ FK: user_id (string)                                                │
│ mode (string: "mode1" / "mode2")                                    │
│ title (string)                                                      │
│ audio_path (string)                                                 │
│ transcript (text)                                                   │
│ feedback (text)                                                     │
│ stats (json)                                                        │
│ duration_seconds (float)                                            │
│ overall_score (float: 0-100)                                        │
│ body_language_score (float)                                         │
│ created_at (datetime)                                               │
└────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────┐
│                          NOTIFICATION                               │
│ ────────────────────────────────────────────────────────────────── │
│ PK: id (int - auto increment)                                       │
│ FK: user_id (string)                                                │
│ type (string: success/error/warning/info)                           │
│ title (string)                                                      │
│ message (text)                                                      │
│ icon (string)                                                       │
│ is_read (boolean)                                                   │
│ created_at (datetime)                                               │
│ meta_data (json)                                                    │
└────────────────────────────────────────────────────────────────────┘
```

**Relasi:**
- USER ||--o{ SESSION : "memiliki" (One-to-Many)
- USER ||--o{ NOTIFICATION : "menerima" (One-to-Many)

### 3.7 DFD Level 0 (Context Diagram)

```
                    ┌─────────────────┐
                    │   User/Pembicara │
                    └────────┬────────┘
                             │
           D1: Audio Recording
           D2: Video Recording
           D3: Login Credentials
                             │
                             ▼
              ┌──────────────────────────────┐
              │                              │
              │   SISTEM SMART SPEECH        │
              │   AI Public Speaking Coach   │
              │                              │
              └──────────────────────────────┘
                             │
           D5: Analysis Feedback
           D6: Transcript Text
           D7: Performance Scores
                             │
                             ▼
                    ┌─────────────────┐
                    │   User/Pembicara │
                    └─────────────────┘

           ┌──────────────┐        ┌──────────────┐
           │OpenAI Whisper│◄──────►│ Sistem       │
           │  (ASR)       │        │              │
           └──────────────┘        │              │
                                   │              │
           ┌──────────────┐        │              │
           │ Ollama LLM   │◄──────►│              │
           │ (Mistral 7B) │        │              │
           └──────────────┘        └──────────────┘
```

### 3.8 DFD Level 1

```
┌─────────────────────────────────────────────────────────────────┐
│                        DATA STORES                               │
├─────────────────────────────────────────────────────────────────┤
│ D1: PostgreSQL (sessions, notifications)                         │
│ D2: PocketBase (users, authentication)                           │
│ D3: Redis (token_cache)                                          │
│ D4: DiskCache (llm_cache)                                        │
│ D5: File System (uploads)                                        │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                         PROCESSES                                │
├─────────────────────────────────────────────────────────────────┤
│ P1: Authentication Management                                    │
│     - Input: Credentials dari User                               │
│     - Output: Auth Token ke User                                 │
│     - Interaksi: D2 (PocketBase), D3 (Redis)                     │
│                                                                  │
│ P2: Audio/Video Processing                                       │
│     - Input: Audio/Video File dari User                          │
│     - Output: File Path ke P3                                    │
│     - Interaksi: D5 (File System)                                │
│                                                                  │
│ P3: Speech Transcription                                         │
│     - Input: File Path dari P2                                   │
│     - Output: Transcript + Duration ke P4                        │
│     - Interaksi: Whisper AI (External)                           │
│                                                                  │
│ P4: Content Analysis                                             │
│     - Input: Transcript dari P3                                  │
│     - Output: Filler Count ke P5, Content Stats ke P6            │
│                                                                  │
│ P5: AI Feedback Generation                                       │
│     - Input: Filler Count dari P4                                │
│     - Output: AI Feedback ke P6                                  │
│     - Interaksi: D4 (Cache), Ollama LLM (External)               │
│                                                                  │
│ P6: Session Management                                           │
│     - Input: Content Stats + AI Feedback                         │
│     - Output: Analysis Result ke User                            │
│     - Interaksi: D1 (PostgreSQL)                                 │
│                                                                  │
│ P7: Notification Management                                      │
│     - Input: Session Created dari P6                             │
│     - Output: Push Notification ke User                          │
│     - Interaksi: D1 (PostgreSQL)                                 │
│                                                                  │
│ P8: Dashboard Statistics                                         │
│     - Input: Request Stats dari User                             │
│     - Output: Aggregated Stats ke User                           │
│     - Interaksi: D1 (PostgreSQL)                                 │
└─────────────────────────────────────────────────────────────────┘
```

### 3.9 DFD Level 2

#### 3.9.1 DFD Level 2 - Mode 1 (Audio Analysis)

```mermaid
flowchart TD
    subgraph Input["📥 INPUT"]
        U[("User/Pembicara")]
        AF["Audio File (.wav/.m4a)"]
    end

    subgraph P1["P2.1 Audio Upload"]
        P21["Validasi Format Audio"]
        P22["Simpan ke File System"]
    end

    subgraph P2["P3.1 Whisper Transcription"]
        P31["Load Whisper Model"]
        P32["Transcribe Audio"]
        P33["Hitung Durasi Audio"]
    end

    subgraph P3["P4.1 Content Analysis"]
        P41["Tokenisasi Teks"]
        P42["Hitung Word Count"]
        P43["Deteksi Filler Words"]
        P44["Hitung Words Per Minute"]
    end

    subgraph P4["P5.1 LLM Feedback"]
        P51["Fetch Previous Session"]
        P52["Build Context Prompt"]
        P53["Query Ollama Mistral 7B"]
        P54["Parse AI Response"]
    end

    subgraph P5["P6.1 Session Save"]
        P61["Calculate Overall Score"]
        P62["Save to PostgreSQL"]
        P63["Create Notification"]
    end

    subgraph Output["📤 OUTPUT"]
        R["Analysis Result"]
    end

    U -->|"Upload Audio"| AF
    AF --> P21
    P21 --> P22
    P22 -->|"file_path"| P31
    P31 --> P32
    P32 --> P33
    P33 -->|"transcript, duration"| P41
    P41 --> P42
    P42 --> P43
    P43 --> P44
    P44 -->|"content_stats"| P51
    P51 --> P52
    P52 --> P53
    P53 --> P54
    P54 -->|"ai_feedback"| P61
    P61 --> P62
    P62 --> P63
    P63 --> R
    R --> U
```

#### 3.9.2 DFD Level 2 - Mode 2 (Video Analysis)

```mermaid
flowchart TD
    subgraph Input["📥 INPUT"]
        U[("User/Pembicara")]
        VF["Video File (.mp4)"]
        VS["Vector Stats JSON"]
    end

    subgraph P1["P2.2 Video Processing"]
        P21["Validasi Format Video"]
        P22["Extract Audio dari Video"]
        P23["Parse Vector Stats"]
    end

    subgraph P2["P3.2 Whisper Transcription"]
        P31["Transcribe Extracted Audio"]
        P32["Hitung Duration"]
    end

    subgraph P3["P4.2 Content Analysis"]
        P41["Analisis Konten Audio"]
        P42["Deteksi Filler Words"]
    end

    subgraph P4["P4.3 Visual Analysis"]
        P43["Hitung Visual Stats"]
        P44["Calculate Body Language Score"]
    end

    subgraph P5["P5.2 Holistic LLM"]
        P51["Fetch Previous Session"]
        P52["Build Holistic Prompt"]
        P53["Query Ollama dengan Context"]
        P54["Parse Holistic Feedback"]
    end

    subgraph P6["P6.2 Score Calculation"]
        P61["Calculate Content Score"]
        P62["Calculate Visual Score"]
        P63["Calculate Overall Score"]
    end

    subgraph P7["P6.3 Session Save"]
        P71["Save to PostgreSQL"]
        P72["Create Notification"]
    end

    subgraph Output["📤 OUTPUT"]
        R["Mode2 Analysis Response"]
    end

    U -->|"Upload"| VF
    U -->|"Stats"| VS
    VF --> P21
    VS --> P23
    P21 --> P22
    P22 --> P31
    P23 --> P43
    P31 --> P32
    P32 --> P41
    P41 --> P42
    P43 --> P44
    P42 -->|"audio_stats"| P51
    P44 -->|"visual_stats"| P52
    P51 --> P52
    P52 --> P53
    P53 --> P54
    P54 --> P61
    P61 --> P62
    P62 --> P63
    P63 --> P71
    P71 --> P72
    P72 --> R
    R --> U
```

### 3.10 Analisis Kebutuhan Sistem

#### 3.10.1 Kebutuhan Fungsional

Berikut adalah kebutuhan fungsional sistem Smart Speech:

**Tabel 3.1 Kebutuhan Fungsional Sistem**

| Kode | Kebutuhan | Deskripsi |
|------|-----------|-----------|
| **FR-01** | Autentikasi Pengguna | Sistem harus dapat melakukan proses login, register, dan logout pengguna dengan validasi email dan password |
| **FR-02** | Perekaman Audio | Sistem harus dapat merekam suara pengguna melalui mikrofon perangkat dalam format WAV atau M4A |
| **FR-03** | Perekaman Video | Sistem harus dapat merekam video presentasi pengguna menggunakan kamera depan perangkat |
| **FR-04** | Transkripsi Otomatis | Sistem harus dapat mengkonversi audio menjadi teks menggunakan model Whisper dengan akurasi minimal 85% |
| **FR-05** | Analisis Konten | Sistem harus dapat menganalisis jumlah kata, *filler words*, dan kecepatan bicara (WPM) dari transkrip |
| **FR-06** | Umpan Balik AI | Sistem harus dapat menghasilkan umpan balik konstruktif menggunakan LLM Mistral 7B berdasarkan transkrip dan riwayat sesi |
| **FR-07** | Penyimpanan Sesi | Sistem harus dapat menyimpan hasil analisis ke database untuk keperluan *history* dan *progress tracking* |
| **FR-08** | Riwayat Sesi | Sistem harus dapat menampilkan daftar riwayat sesi latihan dengan detail lengkap |
| **FR-09** | Statistik Dashboard | Sistem harus dapat menampilkan statistik ringkasan seperti total sesi dan rata-rata skor |
| **FR-10** | Sistem Notifikasi | Sistem harus dapat mengirimkan notifikasi kepada pengguna setelah analisis selesai |
| **FR-11** | Pengaturan Koneksi | Sistem harus dapat mengkonfigurasi URL server secara dinamis melalui halaman Settings |
| **FR-12** | *Progressive Feedback* | Sistem harus dapat membandingkan performa sesi saat ini dengan sesi sebelumnya |

#### 3.10.2 Kebutuhan Non-Fungsional

**Tabel 3.2 Kebutuhan Non-Fungsional Sistem**

| Kode | Kategori | Kebutuhan | Target |
|------|----------|-----------|--------|
| **NFR-01** | Performa | Waktu transkripsi audio 30 detik | < 10 detik |
| **NFR-02** | Performa | Waktu respons AI feedback | < 90 detik |
| **NFR-03** | Akurasi | Akurasi transkripsi Whisper | > 85% |
| **NFR-04** | Keamanan | Pemrosesan data | 100% lokal (on-premise) |
| **NFR-05** | Keamanan | Penyimpanan password | Hashed menggunakan bcrypt |
| **NFR-06** | Ketersediaan | Uptime server Docker | 99% selama jam operasional |
| **NFR-07** | Skalabilitas | Concurrent users | Minimal 5 pengguna simultan |
| **NFR-08** | Usability | Antarmuka pengguna | Intuitif, mendukung Dark/Light Mode |
| **NFR-09** | Kompatibilitas | Versi Android | Android 9.0 (API 28) ke atas |
| **NFR-10** | Privasi | Penyimpanan rekaman | Lokal di server, tidak diunggah ke cloud pihak ketiga |

### 3.11 Spesifikasi Sistem

#### 3.11.1 Spesifikasi Perangkat Keras (Hardware)

**Tabel 3.3 Spesifikasi Hardware Server**

| Komponen | Spesifikasi Minimum | Spesifikasi yang Digunakan |
|----------|--------------------|-----------------------------|
| Processor | Intel Core i5 Gen 10 / AMD Ryzen 5 | Intel Core / AMD Ryzen |
| RAM | 16 GB DDR4 | 16 GB DDR4 |
| GPU | NVIDIA GTX 1660 (6GB VRAM) | NVIDIA RTX 3050 (6GB VRAM) |
| Storage | 256 GB SSD | 512 GB NVMe SSD |
| Network | 100 Mbps Ethernet | 1 Gbps Ethernet |

**Tabel 3.4 Spesifikasi Hardware Client (Android)**

| Komponen | Spesifikasi Minimum |
|----------|---------------------|
| Processor | Snapdragon 665 / MediaTek Helio G85 atau setara |
| RAM | 4 GB |
| Storage | 64 GB (minimal 500 MB free space) |
| Kamera | 8 MP (untuk Mode 2 Video Analysis) |
| Mikrofon | Stereo microphone |
| Android Version | Android 9.0 (Pie) API Level 28 |

#### 3.11.2 Spesifikasi Perangkat Lunak (Software)

**Tabel 3.5 Spesifikasi Software Server**

| Komponen | Teknologi | Versi |
|----------|-----------|-------|
| Operating System | Windows 11 / Ubuntu 22.04 LTS | Terbaru |
| Container Runtime | Docker Engine | 24.x |
| Container Orchestration | Docker Compose | 2.x |
| Backend Framework | Python FastAPI | 0.104.x |
| Database | PostgreSQL | 15-alpine |
| Authentication DB | PocketBase | 0.19.x |
| Cache | Redis | Alpine |
| ASR Model | OpenAI Whisper | small |
| LLM Runtime | Ollama | Terbaru |
| LLM Model | Mistral 7B | Latest |
| GPU Driver | NVIDIA CUDA | 12.x |

**Tabel 3.6 Spesifikasi Software Client**

| Komponen | Teknologi | Versi |
|----------|-----------|-------|
| Framework | Flutter | 3.16+ |
| Language | Dart | 3.2+ |
| State Management | Provider / Riverpod | Latest |
| HTTP Client | Dio / http package | Latest |
| Audio Recording | flutter_sound | Latest |
| Video Recording | camera package | Latest |
| Local Storage | SharedPreferences | Latest |

### 3.12 Timeline Penelitian

| No | Kegiatan | Minggu 1 | Minggu 2 | Minggu 3 | Minggu 4 | Minggu 5 | Minggu 6 | Minggu 7 | Minggu 8 |
|----|----------|----------|----------|----------|----------|----------|----------|----------|----------|
| 1 | Analisis Kebutuhan | ██ | | | | | | | |
| 2 | Perancangan Sistem | | ██ | ██ | | | | | |
| 3 | Setup Infrastruktur Docker | | | ██ | | | | | |
| 4 | Pengembangan Backend | | | | ██ | ██ | | | |
| 5 | Integrasi AI (Whisper + Ollama) | | | | | ██ | ██ | | |
| 6 | Pengembangan Frontend Flutter | | | | ██ | ██ | ██ | | |
| 7 | Pengujian & Debugging | | | | | | | ██ | |
| 8 | Dokumentasi & Laporan | | | | | | | ██ | ██ |

**Keterangan Timeline:**
- Minggu 1-2: November 2025 (Analisis & Perancangan)
- Minggu 3-6: November - Desember 2025 (Implementasi)
- Minggu 7-8: Desember 2025 (Pengujian & Dokumentasi)

### 3.13 Arsitektur Sistem

Sistem Smart Speech menggunakan arsitektur *microservices* berbasis Docker dengan komponen-komponen berikut:

```
┌─────────────────────────────────────────────────────────────────┐
│                     CLIENT LAYER                                 │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │              Flutter Mobile App (Android)                  │  │
│  │  - Recording Audio/Video                                   │  │
│  │  - Displaying Results                                      │  │
│  │  - User Authentication                                     │  │
│  └───────────────────────────────────────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────┘
                             │ HTTP/HTTPS
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DOCKER CONTAINERS                             │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐    │
│  │              BACKEND CONTAINER (Port 8000)               │    │
│  │  ┌─────────────────┐  ┌──────────────────────────────┐  │    │
│  │  │  FastAPI Server │  │   Whisper Model              │  │    │
│  │  │  - Routers      │  │   (GPU Accelerated)          │  │    │
│  │  │  - Services     │  │   - Transcription            │  │    │
│  │  └─────────────────┘  └──────────────────────────────┘  │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │   PostgreSQL    │  │   PocketBase    │  │     Redis       │  │
│  │   (Port 5432)   │  │   (Port 8090)   │  │   (Port 6379)   │  │
│  │   - Sessions    │  │   - Auth        │  │   - Caching     │  │
│  │   - Notifs      │  │   - Users       │  │   - Tokens      │  │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘  │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │           OLLAMA CONTAINER (Port 11434)                  │    │
│  │           Mistral 7B Model (GPU NVIDIA)                  │    │
│  │           - AI Feedback Generation                       │    │
│  └─────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

**Spesifikasi Teknis:**
- **GPU**: NVIDIA RTX 3050 (6GB VRAM) untuk akselerasi Whisper dan Ollama
- **Docker Network**: Bridge network untuk komunikasi antar-container
- **Persistent Volumes**: PostgreSQL data, Ollama models, PocketBase data

---

## BAB IV HASIL DAN PEMBAHASAN

### 4.1 Implementasi Sistem

#### 4.1.1 Implementasi Backend

Backend sistem dikembangkan menggunakan **Python FastAPI** dengan arsitektur modular. Berikut adalah struktur direktori backend:

```
backend/
├── main.py                 # Entry point aplikasi
├── database.py             # Konfigurasi database
├── models.py               # Model SQLAlchemy
├── schemas.py              # Pydantic schemas
├── routers/
│   ├── auth.py             # Authentication endpoints
│   ├── mode1.py            # Mode 1 Audio Analysis
│   ├── mode2.py            # Mode 2 Video Analysis
│   ├── history.py          # Session History
│   └── notifications.py    # Notification Management
├── services/
│   ├── whisper_service.py  # Integrasi OpenAI Whisper
│   ├── llm_service.py      # Integrasi Ollama/Mistral 7B
│   ├── pocketbase_service.py # Integrasi PocketBase
│   └── analysis_service.py # Analisis Konten
└── uploads/                # Direktori file audio/video
```

**Endpoint API yang Diimplementasikan:**

| Endpoint | Method | Fungsi |
|----------|--------|--------|
| `/api/auth/login` | POST | Autentikasi pengguna |
| `/api/auth/register` | POST | Registrasi pengguna baru |
| `/api/mode1/analyze` | POST | Analisis audio (Mode 1) |
| `/api/mode2/analyze` | POST | Analisis video (Mode 2) |
| `/api/history/list` | GET | Daftar riwayat sesi |
| `/api/history/{id}` | GET | Detail sesi |
| `/api/history/{id}` | DELETE | Hapus sesi |
| `/api/notifications` | GET | Daftar notifikasi |
| `/health` | GET | Health check |

#### 4.1.2 Implementasi Frontend

Frontend dikembangkan menggunakan **Flutter** dengan struktur *Clean Architecture*:

```
lib/
├── main.dart               # Entry point
├── core/
│   ├── constants.dart      # Konfigurasi server
│   └── app_strings.dart    # Lokalisasi teks
├── data/
│   ├── services/
│   │   └── api_service.dart # HTTP client
│   └── models/             # Data models
├── presentation/
│   ├── pages/
│   │   ├── login_page.dart
│   │   ├── home_page.dart
│   │   ├── mode1_page.dart
│   │   ├── mode2_page.dart
│   │   ├── history_page.dart
│   │   └── settings_page.dart
│   ├── widgets/            # Reusable widgets
│   └── themes/             # Tema aplikasi
└── utils/                  # Utility functions
```

#### 4.1.3 Implementasi Docker

Seluruh layanan dikelola menggunakan **Docker Compose** dengan konfigurasi berikut:

```yaml
services:
  backend:      # FastAPI + Whisper (Port 8000, GPU)
  db:           # PostgreSQL 15-alpine (Port 5432)
  pocketbase:   # PocketBase Auth (Port 8090)
  ollama:       # Ollama + Mistral 7B (Port 11434, GPU)
  redis:        # Redis Cache (Port 6379)
```

### 4.2 Hasil Pengujian Fungsional

Pengujian fungsional dilakukan menggunakan metode **Black Box Testing** untuk memverifikasi bahwa setiap fitur berfungsi sesuai spesifikasi.

#### Tabel Hasil Pengujian Mode 1 (Audio Analysis)

| No | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|----|-------------------|-------------------|----------------------|--------------|--------|
| 1 | Rekam audio pendek (10 detik) | Tekan tombol rekam, bicara 10 detik, stop | Transkripsi muncul dalam <10 detik | Transkripsi muncul dalam 3-5 detik | ✅ PASS |
| 2 | Rekam audio panjang (60 detik) | Tekan tombol rekam, bicara 60 detik, stop | Transkripsi dan feedback muncul | Transkripsi + feedback dalam 45-70 detik | ✅ PASS |
| 3 | Deteksi filler words | Bicara dengan banyak "um", "eh", "seperti" | Filler words terdeteksi dan dilaporkan | Terdeteksi dengan akurat | ✅ PASS |
| 4 | Upload audio tanpa bicara | Rekam keheningan | Muncul pesan error "No speech detected" | Pesan error muncul | ✅ PASS |
| 5 | AI Feedback | Selesaikan analisis | Feedback konstruktif dalam format terstruktur | Feedback berkualitas tinggi | ✅ PASS |

#### Tabel Hasil Pengujian Mode 2 (Video Analysis)

| No | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|----|-------------------|-------------------|----------------------|--------------|--------|
| 1 | Rekam video | Tekan rekam, bicara dengan kamera aktif | Video terekam dengan audio | Berhasil merekam | ✅ PASS |
| 2 | Analisis holistik | Upload video dengan gestur | Analisis gabungan audio + visual | Feedback holistik diterima | ✅ PASS |
| 3 | Skor visual | Upload video dengan body language | Body language score muncul | Skor visual tersedia | ✅ PASS |

#### Tabel Hasil Pengujian Autentikasi

| No | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
|----|-------------------|-------------------|----------------------|--------------|--------|
| 1 | Login valid | Masukkan email dan password benar | Berhasil login, redirect ke dashboard | Login berhasil | ✅ PASS |
| 2 | Login invalid | Masukkan password salah | Muncul pesan error | Error "Invalid credentials" | ✅ PASS |
| 3 | Register baru | Isi form registrasi lengkap | Akun berhasil dibuat | Registrasi berhasil | ✅ PASS |
| 4 | Logout | Tekan tombol logout | Kembali ke halaman login | Token dihapus, redirect | ✅ PASS |

### 4.3 Analisis Performa Sistem

#### 4.3.1 Performa Transkripsi (Whisper)

Pengujian dilakukan menggunakan **GPU NVIDIA RTX 3050 (6GB VRAM)** dengan model Whisper "small":

| Durasi Audio | Waktu Proses | Akurasi | Catatan |
|--------------|--------------|---------|---------|
| 10 detik | 2-3 detik | >95% | Sangat cepat |
| 30 detik | 4-6 detik | >92% | Optimal |
| 60 detik | 8-12 detik | >90% | Masih efisien |
| 120 detik | 15-25 detik | >88% | Acceptable |

**Catatan**: Akurasi menurun sedikit pada audio dengan kebisingan latar belakang atau aksen kuat.

#### 4.3.2 Performa AI Feedback (Mistral 7B via Ollama)

| Panjang Transkrip | Waktu Respons LLM | Kualitas Feedback |
|-------------------|-------------------|-------------------|
| <100 kata | 20-30 detik | Sangat baik |
| 100-300 kata | 30-45 detik | Sangat baik |
| 300-500 kata | 45-60 detik | Baik |
| >500 kata | 60-90 detik | Baik (terpotong) |

**Optimasi yang Diterapkan:**
- **LLM Caching**: Respons LLM di-cache menggunakan DiskCache untuk menghindari pemrosesan ulang pada prompt yang sama.
- **Keep-Warm Task**: Background task yang menjaga model tetap dalam memori GPU untuk menghindari *cold start*.
- **Token Truncation**: Transkrip dipotong ke maksimal 1000 token untuk mencegah timeout.

#### 4.3.3 Penggunaan Sumber Daya

| Resource | Penggunaan Rata-rata | Penggunaan Puncak |
|----------|---------------------|-------------------|
| GPU VRAM | 3.5 GB | 5.2 GB |
| CPU | 15% | 40% |
| RAM | 4.5 GB | 6 GB |
| Disk I/O | Minimal | ~50 MB/analisis |

### 4.4 Pembahasan

#### 4.4.1 Pencapaian Tujuan Penelitian

Berdasarkan hasil implementasi dan pengujian, dapat dianalisis pencapaian tujuan penelitian sebagai berikut:

**Tujuan 1: Merancang dan membangun aplikasi mobile untuk melatih public speaking**
- **Tercapai**: Aplikasi Smart Speech berhasil dibangun menggunakan Flutter dengan fitur perekaman audio/video, analisis AI, dan tracking progress.
- **Bukti**: Semua pengujian fungsional PASS, aplikasi dapat diinstall dan dijalankan pada perangkat Android.

**Tujuan 2: Mengintegrasikan Whisper dan Mistral 7B untuk umpan balik otomatis**
- **Tercapai**: Integrasi berhasil dilakukan melalui arsitektur Docker dengan FastAPI sebagai orchestrator.
- **Bukti**: Transkripsi akurat (>90%) dan feedback LLM relevan dan konstruktif.

**Tujuan 3: Mengukur efisiensi dan performa sistem**
- **Tercapai**: Pengujian performa menunjukkan sistem dapat memproses audio 30 detik dalam <10 detik dan memberikan feedback dalam <60 detik.
- **Bukti**: Data performa terdokumentasi pada Tabel 4.3.1 dan 4.3.2.

#### 4.4.2 Kelebihan Sistem

1. **Privasi Terjamin**: Semua pemrosesan AI dilakukan secara lokal (on-premise) tanpa mengirim data ke cloud pihak ketiga.
2. **Feedback Berkualitas**: Mistral 7B mampu memberikan saran yang konstruktif dan personal berdasarkan konteks transkrip.
3. **Progressive Feedback**: Sistem menyimpan riwayat sesi dan membandingkan performa dengan sesi sebelumnya untuk menunjukkan kemajuan pengguna.
4. **Open Source**: Seluruh teknologi yang digunakan bersifat open-source, mengurangi biaya lisensi.

#### 4.4.3 Keterbatasan Sistem

1. **Ketergantungan GPU**: Performa optimal memerlukan GPU NVIDIA dengan VRAM minimal 6GB; mode CPU tersedia namun sangat lambat.
2. **Waktu Respons LLM**: Untuk transkrip panjang (>500 kata), waktu tunggu dapat mencapai 90 detik.
3. **Bahasa**: Optimasi saat ini difokuskan pada Bahasa Inggris; dukungan Bahasa Indonesia masih dalam pengembangan.

#### 4.4.4 Kendala Teknis dan Solusi

| Kendala | Deskripsi | Solusi yang Diterapkan |
|---------|-----------|------------------------|
| Timeout Mode 1 | Koneksi timeout saat analisis panjang | Meningkatkan timeout HTTP client ke 180 detik |
| Koneksi Android ke Localhost | Emulator tidak bisa akses localhost | Konfigurasi IP dinamis di Settings page |
| Cold Start Ollama | Model butuh waktu loading pertama kali | Implementasi keep-warm task setiap 4 menit |
| Hallucination Whisper | Whisper menghasilkan teks palsu pada audio sunyi | Validasi panjang transkrip minimal 5 karakter |

---

## BAB V PENUTUP

### 5.1 Kesimpulan

Berdasarkan hasil penelitian dan pembahasan yang telah dilakukan, dapat ditarik kesimpulan sebagai berikut:

1. **Perancangan dan Pembangunan Aplikasi**: Aplikasi Smart Speech berhasil dirancang dan dibangun sebagai platform latihan *public speaking* berbasis *mobile* (Android) menggunakan framework Flutter. Aplikasi ini menyediakan dua mode latihan utama: Mode 1 (Analisis Audio) dan Mode 2 (Analisis Video), dilengkapi dengan fitur riwayat sesi dan sistem notifikasi untuk mendorong konsistensi latihan pengguna.

2. **Integrasi Teknologi AI**: Integrasi antara model *Automatic Speech Recognition* (ASR) OpenAI Whisper dan *Large Language Model* (LLM) Mistral 7B via Ollama berhasil diimplementasikan melalui arsitektur *microservices* berbasis Docker. Whisper mampu melakukan transkripsi audio dengan akurasi lebih dari 90%, sementara Mistral 7B mampu memberikan umpan balik yang konstruktif dan relevan terhadap kualitas konten serta penyampaian pidato pengguna.

3. **Efisiensi dan Performa Sistem**: Pengujian performa menunjukkan bahwa sistem Smart Speech mampu memproses audio berdurasi 30 detik dalam waktu 4-6 detik (transkripsi) dan memberikan *feedback* AI dalam waktu 30-60 detik, tergantung panjang transkrip. Penggunaan teknologi *containerization* Docker dan akselerasi GPU NVIDIA RTX 3050 (6GB VRAM) memungkinkan pemrosesan AI lokal yang efisien tanpa ketergantungan pada layanan *cloud* pihak ketiga, sehingga menjamin privasi data pengguna.

4. **Kontribusi terhadap Pengembangan Public Speaking**: Aplikasi Smart Speech menyediakan solusi praktis bagi mahasiswa Universitas Nahdlatul Ulama Sunan Giri untuk melatih kemampuan *public speaking* secara mandiri dengan umpan balik yang objektif dan terukur. Fitur *progressive feedback* memungkinkan pengguna melacak kemajuan mereka dari waktu ke waktu.

### 5.2 Saran

Untuk pengembangan lebih lanjut, penulis menyarankan beberapa hal berikut:

1. **Dukungan Multibahasa**: Menambahkan optimasi *prompt* LLM untuk Bahasa Indonesia agar umpan balik lebih relevan bagi pengguna lokal. Hal ini dapat dilakukan dengan *fine-tuning* atau menyesuaikan *system prompt* pada Mistral 7B.

2. **Analisis Visual Lebih Mendalam**: Mengembangkan Mode 2 dengan integrasi model *computer vision* untuk mendeteksi ekspresi wajah, kontak mata, dan gestur tangan secara lebih akurat, sehingga memberikan umpan balik holistik yang lebih komprehensif.

3. **Versi Cloud**: Menyediakan opsi pemrosesan di *cloud* (misalnya menggunakan layanan seperti AWS, Google Cloud, atau Azure) agar pengguna dengan perangkat spesifikasi rendah tetap dapat menggunakan aplikasi. Ini juga akan memungkinkan skalabilitas untuk pengguna dalam jumlah besar.

4. **Fitur Gamifikasi**: Menambahkan elemen gamifikasi seperti sistem poin, lencana (*badges*), level, dan *leaderboard* untuk meningkatkan motivasi pengguna agar terus berlatih secara konsisten.

5. **Fitur Kolaborasi**: Mengembangkan fitur untuk kelas atau kelompok belajar, di mana dosen atau mentor dapat memantau progres mahasiswa dan memberikan umpan balik tambahan.

6. **Ekspor Laporan**: Menambahkan fitur untuk mengekspor hasil analisis ke format PDF atau dokumen lain yang dapat digunakan untuk keperluan dokumentasi atau portofolio mahasiswa.

---

## DAFTAR PUSTAKA

Hanafi, A., Husniah, L., & Kholimi, A. S. (2020). Aplikasi Simulasi Public Speaking Berbasis Android dengan Unity 3D. *Prosiding Seminar Nasional Sistem Informasi dan Teknik Informatika*.

Jiang, A. Q., Sablayrolles, A., Mensch, A., Bamford, C., Chaplot, D. S., de las Casas, D., ... & Syed, T. (2023). Mistral 7B. *arXiv preprint arXiv:2310.06825*. https://arxiv.org/abs/2310.06825

Mambu, J. Y., Wahyudi, A. K., & Posumah, F. (2018). Aplikasi Simulasi Public Speaking Berbasis Virtual Reality. *Jurnal Teknologi Informasi*, 12(2), 45-52.

O'Leary, D. E. (2013). Artificial Intelligence and Big Data. *IEEE Intelligent Systems*, 28(2), 96-99. https://doi.org/10.1109/MIS.2013.39

Ollama. (2024). *Ollama - Run Large Language Models Locally*. https://ollama.ai/

Radford, A., Kim, J. W., Xu, T., Brockman, G., McLeavey, C., & Sutskever, I. (2022). Robust Speech Recognition via Large-Scale Weak Supervision. *arXiv preprint arXiv:2212.04356*. https://arxiv.org/abs/2212.04356

Rizkhullah, A., & Voutama, A. (2024). Perancangan UI/UX Aplikasi Pembelajaran Adaptif Mobile untuk Public Speaking dengan Metode User Centered Design. *Jurnal Informatika dan Rekayasa Perangkat Lunak*, 6(1), 78-89.

Sugiyono. (2019). *Metode Penelitian Kuantitatif, Kualitatif, dan R&D*. Bandung: Alfabeta.

Tanveer, M. I., Lin, E., & Hoque, M. E. (2015). Rhema: A Real-Time In-Situ Intelligent Interface to Help People with Public Speaking. *Proceedings of the 20th International Conference on Intelligent User Interfaces*, 286-295. https://doi.org/10.1145/2678025.2701386

Trisno, T., Pane, S. F., & Fadillah, N. (2023). Implementasi Kecerdasan Buatan dalam Pengembangan Aplikasi Mobile. *Jurnal Sistem Informasi*, 15(3), 234-248.

Zhao, W. X., Zhou, K., Li, J., Tang, T., Wang, X., Hou, Y., ... & Wen, J. R. (2023). A Survey of Large Language Models. *arXiv preprint arXiv:2303.18223*. https://arxiv.org/abs/2303.18223

---

**Dokumentasi Teknis:**

- FastAPI Documentation. https://fastapi.tiangolo.com/
- Flutter Documentation. https://flutter.dev/docs
- Docker Documentation. https://docs.docker.com/
- PocketBase Documentation. https://pocketbase.io/docs/
- OpenAI Whisper GitHub. https://github.com/openai/whisper
- Mistral AI. https://mistral.ai/
