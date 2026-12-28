# Anjuran Berhenti Merokok dan Upaya Berhenti: GATS Indonesia 2021

Apakah perokok yang dianjurkan berhenti oleh tenaga kesehatan lebih sering mencoba berhenti? Proyek ini menganalisis 838 perokok aktif berusia 15 tahun ke atas yang berkunjung ke layanan kesehatan, dengan data Global Adult Tobacco Survey (GATS) Indonesia 2021. Metodenya regresi logistik biner yang memperhitungkan bobot, strata, dan klaster survei. Hasilnya disajikan dalam dashboard interaktif.

- **Dashboard interaktif:** [https://rahiyangraja.github.io/Anjuran-Berhenti-Merokok-GATS-2021/](https://rahiyangraja.github.io/Anjuran-Berhenti-Merokok-GATS/)
- **Analisis:** [Analysis_Anjuran_Upaya_Berhenti_Merokok_GATS_2021.R](Analysis_Anjuran_Upaya_Berhenti_Merokok_GATS_2021.R)

## Temuan utama

- **Penerima anjuran lebih sering mencoba berhenti.** Odds melaporkan upaya berhenti pada penerima anjuran adalah **2,15 kali** odds pada pengunjung tanpa anjuran tercatat (IK 95% 1,52–3,06; p = 0,000035), setelah penyesuaian usia, jenis kelamin, pendidikan, dan wilayah.
- **Selisihnya sekitar 18 poin persentase.** Pada karakteristik yang disetarakan:

  | Status | Proporsi mencoba berhenti | IK 95% |
  |---|---:|---:|
  | Menerima anjuran | 61,91% | 55,72–68,10% |
  | Tanpa anjuran tercatat | 43,65% | 38,62–48,69% |
  | Selisih | 18,25 poin | 10,21–26,30 poin |

- **Lebih dari separuh tidak ditanya soal rokok.** Proporsi berbobot menurut status, sebelum penyesuaian:

  | Status | n | Bagian dari pengunjung | Mencoba berhenti |
  |---|---:|---:|---:|
  | Ditanya dan dianjurkan | 344 | 39,14% | 61,34% |
  | Ditanya, tidak dianjurkan | 62 | 6,70% | 20,94% |
  | Tidak ditanya | 432 | 54,16% | 46,89% |

- **Pendidikan tinggi juga berhubungan dengan upaya berhenti.** Lulusan perguruan tinggi punya aOR 3,58 terhadap SD atau kurang (IK 95% 1,73–7,40).
- **Besarnya hubungan bergantung pada pembanding.** aOR penerima anjuran adalah 1,93 terhadap yang tidak ditanya, dan 5,81 terhadap yang ditanya tetapi tidak dianjurkan. Angka kedua hanya bertumpu pada 62 responden pembanding.

Semua hasil adalah asosiasi, bukan bukti bahwa anjuran menyebabkan orang mencoba berhenti.

## Cara membaca dashboard

Titik menunjukkan estimasi dan garis menunjukkan interval kepercayaan (IK) 95%. Tombol **Ganti tema** mengganti tema terang atau gelap.

| Bagian | Isi |
|---|---|
| **Penapisan** | Pembagian 100 pengunjung menurut status penanyaan dan anjuran, serta alur pemilihan responden. |
| **Hasil utama** | Adjusted odds ratio (aOR) semua prediktor. |
| **Simulasi** | Perkiraan proporsi upaya berhenti menurut usia, jenis kelamin, pendidikan, dan wilayah. |
| **Per kelompok** | Proporsi upaya berhenti menurut karakteristik, dengan dan tanpa anjuran. |
| **Pembanding** | Perubahan hasil bila kelompok pembandingnya diganti. |
| **Hasil uji** | Koefisien, perbandingan model, dan pemeriksaan kecocokan. |
| **Batasan** | Hal yang tidak bisa disimpulkan dari data ini. |

## Data

Sumber: [GATS Indonesia 2021, katalog mikrodata WHO](https://extranet.who.int/ncdsmicrodata/index.php/catalog/955) (IDN_2021_GATS_v01).

**Mikrodata tidak disertakan di repo ini.** Unduh langsung dari katalog dan ikuti syarat pemakaiannya. Dashboard hanya memuat angka ringkasan, bukan data per responden.

**Pemilihan responden**

| Tahap | Jumlah |
|---|---:|
| Seluruh responden | 9.156 |
| Perokok tembakau aktif | 2.877 |
| Berkunjung ke tenaga kesehatan dalam 12 bulan terakhir | 840 |
| Data lengkap dan dianalisis | 838 |

**Variabel**

| Kode | Keterangan | Pengodean |
|---|---|---|
| `upaya` (D01) | Mencoba berhenti dalam 12 bulan terakhir, variabel respons | 1 = ya, 0 = tidak |
| `anjuran` (D06, D07) | Menerima anjuran berhenti dari tenaga kesehatan | 1 = ya, 0 = tanpa anjuran tercatat |
| `AGE` | Usia | Tahun |
| `jk` (A01) | Jenis kelamin | Acuan: laki-laki |
| `pendidikan` (A04) | Pendidikan tertinggi, empat jenjang | Acuan: SD atau kurang |
| `wilayah` (Residence) | Perkotaan atau perdesaan | Acuan: perkotaan |
| `gatsweight`, `gatsstrata`, `gatscluster` | Bobot, strata, dan klaster survei | – |

Pertanyaan anjuran (D07) hanya diajukan bila tenaga kesehatan menanyakan status merokok (D06 = 1). Karena itu, "tanpa anjuran tercatat" mencakup orang yang menjawab tidak dianjurkan (62) dan orang yang tidak ditanya (432).

## Metode

1. **Desain survei.** Desain dibentuk dari seluruh 9.156 responden, lalu dibatasi pada domain analisis, supaya galat bakunya tepat.
2. **Model.** Regresi logistik survei (`svyglm`, `quasibinomial`) dengan varians linearisasi Taylor.
3. **Pemeriksaan.** Kolinearitas, linearitas usia, dan kecocokan model.
4. **Pengujian.** Uji Wald per koefisien, uji Wald bersama untuk pendidikan, dan uji rasio likelihood Rao–Scott untuk model bersarang.
5. **Ukuran hubungan.** Odds ratio kasar, aOR, dan prediksi marginal berbobot.
6. **Sensitivitas.** Model tiga kategori D06/D07 dan analisis terbatas pada 406 orang yang ditanya status merokoknya.

**Hasil pengujian**

| Uji | Statistik | p-value | Kesimpulan |
|---|---:|---:|---|
| Model lengkap vs intersep (Rao–Scott) | 40,557 | 0,0000319 | Signifikan |
| Penambahan anjuran (Rao–Scott) | 19,310 | 0,0000314 | Signifikan |
| Pendidikan bersama (Wald) | F = 4,644 | 0,0045 | Signifikan |
| Usia kuadrat (Wald) | F = 0,004 | 0,9499 | Tidak ada bukti kelengkungan |
| Archer–Lemeshow | F = 0,660 | 0,7430 | Tidak ada bukti ketidakcocokan |

AUC berbobot 0,641 dan pseudo-R² Nagelkerke 0,083, jadi model ini cocok untuk membandingkan kelompok, bukan menebak perilaku satu orang.

## Kesimpulan

Di antara perokok aktif yang berkunjung ke layanan kesehatan, penerima anjuran lebih sering melaporkan upaya berhenti. Arahnya tetap positif pada semua kelompok pembanding yang diperiksa.

Celah terbesar ada pada tahap awal: 54% pengunjung tidak ditanya status merokoknya. Layanan kesehatan akan lebih mudah memantau bila penanyaan status merokok dan pemberian anjuran dicatat sebagai dua indikator terpisah.

## Menjalankan di komputer sendiri

### Dashboard

Unduh [`index.html`](index.html), lalu buka di browser. Tidak perlu memasang apa pun atau tersambung ke internet.

### Analisis

1. Pasang [R](https://www.r-project.org/), lalu jalankan `install.packages(c("survey", "car"))`.
2. Unduh mikrodata dari [katalog WHO](https://extranet.who.int/ncdsmicrodata/index.php/catalog/955), lalu simpan sebagai `ID_2021_GATS_Public_Use_20Mar2023.csv` di folder yang sama dengan [kode R](Analysis_Anjuran_Upaya_Berhenti_Merokok_GATS_2021.R).
3. Atur folder itu sebagai working directory, lalu jalankan seluruh kode.
4. Hasil tampil di konsol dan tersimpan sebagai `gats_aor.csv`, `gats_probabilitas.csv`, dan `gats_sensitivitas.csv`.

Kode ini mencakup model utama, pengujian, prediksi marginal, dan analisis terbatas. Model tiga kategori, uji Archer–Lemeshow, AUC, dan pseudo-R² tidak termasuk di dalamnya.

## Struktur berkas

| Berkas | Isi |
|---|---|
| [`index.html`](index.html) | Dashboard interaktif dalam satu berkas |
| [`Analysis_Anjuran_Upaya_Berhenti_Merokok_GATS_2021.R`](Analysis_Anjuran_Upaya_Berhenti_Merokok_GATS_2021.R) | Kode analisis utama |
| `README.md` | Penjelasan proyek |

## Keterbatasan

- **Urutan waktu tidak diketahui.** Anjuran dan upaya berhenti sama-sama ditanyakan untuk 12 bulan terakhir, tanpa tanggal. Upaya berhenti bisa saja terjadi lebih dulu.
- **Mengandalkan ingatan responden.** Orang yang sedang mencoba berhenti mungkin lebih mudah mengingat anjuran.
- **Hanya perokok aktif yang berkunjung.** Mantan perokok dan perokok yang tidak berobat tidak termasuk.
- **Faktor lain belum dikendalikan.** Motivasi, ketergantungan nikotin, frekuensi kunjungan, dan alasan berobat tidak masuk model.
- **Sampel perempuan kecil.** Hanya 36 responden, sehingga hasil menurut jenis kelamin sangat tidak pasti.
- **Sebagian angka dihitung terpisah.** Rincian per kelompok dan interval pada simulasi di dashboard dihitung dengan Python dari data dan desain survei yang sama.

## Tim

- Rahiyang Raja Niskala P.
- Rayyan Ilyas Fadani

## Referensi metode

- Archer, K. J., & Lemeshow, S. (2006). Goodness-of-fit test for a logistic regression model fitted using survey sample data. *The Stata Journal, 6*(1), 97–105.
- Binder, D. A. (1983). On the variances of asymptotically normal estimators from complex surveys. *International Statistical Review, 51*(3), 279–292.
- Graubard, B. I., & Korn, E. L. (1999). Predictive margins with survey data. *Biometrics, 55*(2), 652–659.
- Lumley, T. (2010). *Complex Surveys: A Guide to Analysis Using R*. John Wiley & Sons.
- Lumley, T., & Scott, A. (2014). Tests for regression models fitted to survey data. *Australian & New Zealand Journal of Statistics, 56*(1), 1–14.

## Sumber data dan pengakuan

National Institute for Health Research and Development, Ministry of Health. (2024). *Global Adult Tobacco Survey 2021: Indonesia* (IDN_2021_GATS_v01) [Data set]. WHO NCD Microdata Repository.

Proyek ini memakai data GATS, survei yang didukung WHO dan CDC Amerika Serikat. Analisis dan penafsirannya adalah tanggung jawab penyusun dan bukan pandangan resmi WHO, CDC, atau Kementerian Kesehatan RI.
