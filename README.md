# TextX-Ray — Pemindai Beban Kognitif & Pembaca Inklusif Berbasis AI

**TextX-Ray** adalah platform web berbasis kecerdasan buatan (*Artificial Intelligence*) dan pemrosesan bahasa alami (*Natural Language Processing*) yang memindai tingkat kerumitan sintaksis bacaan berbahasa Indonesia sekaligus menghadirkan ruang baca adaptif yang inklusif bagi seluruh pelajar.

---

## Latar Belakang

Kemampuan memahami bacaan merupakan fondasi utama dalam proses pembelajaran. Namun dalam praktiknya, kesulitan siswa dalam mencerna buku teks pelajaran maupun soal ujian sering kali bukan disebabkan oleh rendahnya kapasitas bernalar, melainkan oleh beban kognitif ekstrinsik (*extraneous cognitive load*) akibat penyusunan kalimat yang terlalu panjang, padat imbuhan kompleks, sarat konstruksi pasif, serta memiliki struktur klausa bertingkat yang membebani memori kerja.

Di sisi lain, instrumen pengukuran keterbacaan konvensional—seperti *Flesch-Kincaid*, *Gunning Fog*, maupun *SMOG*—dirancang berdasarkan karakteristik morfologi dan panjang suku kata Bahasa Inggris. Ketika diterapkan pada teks Bahasa Indonesia yang bersifat aglutinatif (kaya akan afiksasi dan pembentukan kata turunan), formula tersebut menghasilkan estimasi yang bias dan kurang akurat. Akibatnya, pendidik dan penulis modul ajar belum memiliki alat bantu diagnostik yang objektif untuk memastikan apakah tingkat kesulitan bahasa pada materi ajar telah selaras dengan jenjang kognitif peserta didik.

Permasalahan ini semakin kompleks ketika materi ajar disajikan dalam format visual yang kaku. Pelajar dengan disleksia, kelelahan visual (*visual stress*), maupun hambatan fokus baris sering mengalami kesulitan melacak alur kalimat pada paragraf yang rapat. TextX-Ray di ciptakan untuk menjembatani kedua kesenjangan tersebut, yaitu membedah struktur sintaksis teks Bahasa Indonesia secara objektif menggunakan *Machine Learning*, sekaligus mentransformasikan bacaan menjadi pengalaman membaca yang ramah bagi semua kalangan.

---

## Tujuan

1. **Mengukur Beban Kognitif Teks Bahasa Indonesia Secara Objektif:** Menyediakan sistem evaluasi keterbacaan berbasis *Machine Learning* yang dilatih khusus menggunakan korpus buku pelajaran Bahasa Indonesia (Kemendikdasmen) untuk mengklasifikasikan tingkat kerumitan tiap kalimat secara akurat.
2. **Membantu Kurasi Materi Ajar & Soal Evaluasi:** Memudahkan guru, dosen, dan penulis konten edukasi dalam mendeteksi kalimat yang terlalu padat secara sintaksis serta mengetahui faktor linguistik penyebabnya agar materi dapat disederhanakan secara tepat sasaran.
3. **Mempercepat Pemahaman Struktur Materi Secara Visual:** Menyajikan pemetaan konsep inti bacaan secara otomatis untuk membantu pembaca menangkap hubungan antar-istilah kunci dalam teks yang panjang.
4. **Mewujudkan Aksesibilitas Literasi yang Inklusif:** Menghadirkan ruang baca adaptif yang mendukung penyandang disleksia maupun pembaca dengan hambatan fokus visual melalui tipografi ramah disleksia, panduan fokus baris interaktif, ekstraksi teks buku cetak (OCR), serta pembaca suara berbahasa Indonesia yang tersinkronisasi.

---

## Fitur Utama

* **Pemindaian Beban Kognitif (*Sentence-Level X-Ray*):** Mengevaluasi setiap kalimat menggunakan model *Random Forest* berdasarkan 7 indikator morfologi dan sintaksis Bahasa Indonesia untuk menghasilkan klasifikasi beban kognitif (**Rendah**, **Sedang**, **Tinggi**) beserta indeks skor `0–100`.
* **Panel Bedah Kalimat & Gelombang Kesulitan:** Menampilkan grafik fluktuasi kerumitan antar-kalimat dari awal hingga akhir bacaan, dilengkapi rincian metrik penyebab kerumitan pada kalimat yang dipilih (jumlah kata, rasio imbuhan kompleks, konstruksi pasif, dan konjungsi bertingkat).
* **Input Multi-Format (Teks, Dokumen, & Foto Buku OCR):** Mendukung pemindaian langsung dari teks tempel, dokumen digital (`.pdf`), maupun foto halaman buku cetak/LKS menggunakan mesin OCR Tesseract Bahasa Indonesia.
* **Peta Konsep Otomatis (*TF-IDF Concept Graph*):** Mengekstrak istilah kunci paling dominan dalam bacaan dan memvisualisasikannya dalam jaringan graf interaktif untuk memetakan keterkaitan antar-konsep.
* **Suite Aksesibilitas Pembaca Inklusif:**
  * **Mode Ramah Disleksia:** Mengubah latar bacaan menjadi krem hangat anti-silau serta memperlebar jarak antar-huruf dan antar-kata guna mencegah gejala huruf bertumpuk.
  * **Garis Fokus Baca (*Reading Ruler*):** Sorotan horizontal dinamis yang mengikuti pergerakan kursor untuk menjaga fokus mata pada baris yang sedang dibaca.
  * **Tipografi Adaptif & Pembaca Suara (TTS):** Pengaturan ukuran huruf dinamis serta narasi suara Bahasa Indonesia (*Web Speech API*) yang menyorot dan menggulirkan layar secara otomatis mengikuti kalimat yang sedang dibacakan.
* **Arsitektur *Stateless* (Privasi Terjaga):** Seluruh file dokumen maupun gambar yang diunggah diproses sementara di direktori sistem (`tempdir()`) tanpa disimpan secara permanen ke dalam basis data.

---

## Tech Stack

### Bahasa Pemrograman & Antarmuka Web (*Frontend*)
* **R (`R 4.5`) & `shiny`:** Kerangka kerja utama pengembangan aplikasi web reaktif.
* **`bslib` (Bootstrap 5):** Sistem tata letak responsif modern berbasis *Bento Grid* dan *Glassmorphism*.
* **HTML5, CSS3, & JavaScript (jQuery, Intersection Observer, & Web Speech API):** Navigasi *Single Page Application* (SPA), animasi *scroll-reveal*, *Reading Ruler* interaktif, serta pembaca suara *Text-to-Speech* dengan *auto-scroll*.

### *Machine Learning* & Pemrosesan Bahasa Alami (NLP)
* **`tidymodels`, `ranger`, `recipes`, `workflows`:** Pelatihan dan inferensi model klasifikasi *Random Forest* untuk prediksi beban kognitif kalimat.
* **`stringr`, `dplyr`, `tibble`:** Segmentasi kalimat dan ekstraksi 7 fitur sintaksis Bahasa Indonesia secara *real-time*.
* **`visNetwork`:** Visualisasi jaringan peta konsep interaktif berbasis pembobotan TF-IDF.

### Ekstraksi Dokumen, OCR, & Manajemen Lingkungan
* **`tesseract`:** Mesin *Optical Character Recognition* (OCR) untuk mengenali teks Bahasa Indonesia dari gambar halaman buku.
* **`pdftools`:** Ekstraksi lapisan teks digital dari dokumen `.pdf`.
* **`renv`:** Isolasi dan reproduktibilitas seluruh dependensi paket R.

---

## Struktur Direktori Proyek

```text
TextX-Ray/
├── global.R                 # Inisialisasi paket, modul backend, dan pemuatan model
├── ui.R                     # Antarmuka Landing Page dan Ruang Analisis (SPA)
├── server.R                 # Logika reaktif, inferensi model, dan kontrol aksesibilitas
├── models/
│   └── textxray_model.rds   # Objek workflow Random Forest yang telah dilatih
├── function/
│   ├── nlp_features.R       # Ekstraksi 7 fitur sintaksis & segmentasi kalimat
│   ├── ocr_engine.R         # Ekstraksi teks dari PDF, DOCX, dan gambar OCR
│   └── concept_graph.R      # Pembentukan jaringan peta konsep TF-IDF
└── www/
    ├── custom.css           # Sistem desain modern, responsif, & mode disleksia
    └── custom.js            # Navigasi SPA, scroll-reveal, TTS auto-scroll, & ruler