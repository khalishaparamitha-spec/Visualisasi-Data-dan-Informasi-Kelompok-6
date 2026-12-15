# Analisis Spasial dan Komparatif Kemiskinan Antarprovinsi di Indonesia (Maret 2026)

**Proyek Mata Kuliah Visualisasi Data dan Informasi**  
**Kelompok 6** — Program Studi Statistika, FMIPA Universitas Jenderal Soedirman  
**Dosen Pengampu:** Lutfiah Maharani Siniwi, S.Stat., M.Stat.

---

## 1. Deskripsi Singkat Proyek

Proyek ini menganalisis kondisi kemiskinan di **38 provinsi di Indonesia** pada periode **Semester 1 (Maret) 2026** menggunakan data resmi **Badan Pusat Statistik (BPS)** kategori wilayah **Kota+Desa** pada tiga indikator utama:

1. **Persentase Penduduk Miskin (P0, %):** Proporsi penduduk yang berada di bawah garis kemiskinan.
2. **Garis Kemiskinan Makanan (GKM, Rp/kapita/bulan):** Batas pengeluaran minimum kebutuhan pangan (setara 2.100 kkal/kapita/hari).
3. **Garis Kemiskinan Non-Makanan (GKNM, Rp/kapita/bulan):** Batas pengeluaran minimum kebutuhan non-pangan (perumahan, sandang, pendidikan, dan kesehatan).

Untuk memenuhi kecukupan sampel perbandingan antarwilayah (n ≥ 5 per kelompok), 38 provinsi dikelompokkan ke dalam **5 gugus pulau**: **Sulawesi** (n = 6), **Jawa–Bali** (n = 7), **Kalimantan** (n = 5), **Sumatera** (n = 10), dan **Nusa Tenggara–Maluku–Papua** (n = 10).

### Ringkasan Hasil Analisis (α = 0,05)
* **Uji Normalitas (Shapiro–Wilk):** Variabel P0 (p = 0,0001), GKM (p = 0,0016), dan selisih berpasangan GKM - GKNM (p < 0,0001) tidak berdistribusi normal, sedangkan GKNM berdistribusi normal (p = 0,0642). Karena itu, pengujian utama menggunakan metode **non-parametrik**.
* **Perbandingan Antar Gugus Pulau (Kruskal–Wallis):** Terdapat perbedaan signifikan pada distribusi GKM antar 5 gugus pulau (χ² = 14,947; p = 0,0048), dengan median tertinggi di gugus Nusa Tenggara–Maluku–Papua dan terendah di gugus Sulawesi.
* **Dominasi Komponen Pangan (Wilcoxon Signed-Rank):** GKM lebih tinggi secara signifikan dibandingkan GKNM di seluruh 38 provinsi (V = 741; p < 0,0001), dengan porsi rata-rata di atas 70%.
* **Hubungan GKM dan GKNM (Korelasi):** Terdapat korelasi positif yang sangat kuat antara GKM dan GKNM (Spearman ρ = 0,870; Pearson r = 0,845; p < 0,0001).
* **Catatan Peta Spasial:** Peta *choropleth* menggunakan batas administrasi **GADM 4.1** (34 poligon provinsi), sehingga provinsi pemekaran di Tanah Papua diagregasikan menggunakan nilai rata-rata ke poligon induknya (`papua` = 23,42% dan `papua barat` = 17,59%). Seluruh tabel deskriptif dan uji hipotesis tetap menghitung **38 provinsi secara penuh** (P0 tertinggi di Papua Tengah sebesar 30,41%).

---

## 2. Tujuan SDGs yang Dipilih

Proyek ini berfokus pada **SDGs Tujuan 1: Tanpa Kemiskinan (*No Poverty*)**, khususnya dalam memantau ketimpangan persentase penduduk yang hidup di bawah garis kemiskinan nasional serta disparitas biaya kebutuhan dasar pangan dan non-pangan antarwilayah di Indonesia.

---

## 3. Anggota Kelompok

**Kelompok 6 — Program Studi Statistika, FMIPA Universitas Jenderal Soedirman**

| No. | Nama Lengkap | NIM | Peran dalam Proyek |
| :---: | :--- | :---: | :--- |
| 1 | Khalisha Lidya Paramitha | K1D025010 | `[Isi Peran / Tugas]` |
| 2 | Danish Prasetya | K1D025011 | `[Isi Peran / Tugas]` |
| 3 | Violeta Maharani Putri | K1D025012 | `[Isi Peran / Tugas]` |
| 4 | Oktaviana Ramadhani | K1D025019 | `[Isi Peran / Tugas]` |
| 5 | Rizky Aulia Putri | K1D025029 | `[Isi Peran / Tugas]` |

---

## 4. Struktur Repositori

```text
.
├── Dataset_Projek.xlsx                        # Dataset BPS 38 provinsi (sheet: Data_38_Provinsi)
├── projek visdat final.R                      # Skrip R (cleaning, uji statistik, & 4 grafik ggplot2)
├── README.md                                  # Dokumentasi repositori proyek
├── Laporan_Projek_Visdat_SDG1.pdf             # Laporan akhir proyek
├── Presentasi_SDG1_Kelompok6.pptx             # Salindia presentasi proyek
├── Poster_Infografis_SDG1_A3.pdf              # Poster infografis ukuran A3
│
├── data_raw/                                  # Otomatis dibuat: cache batas peta GADM 4.1
├── data_clean/                                # Otomatis dibuat: dataset bersih (CSV)
│   └── dataset_sdg1_2026_bersih.csv
└── output/                                    # Otomatis dibuat: tabel hasil & 4 visualisasi (PNG)
    ├── tabel_deskriptif.csv
    ├── tabel_per_gugus_pulau.csv
    ├── ringkasan_uji_statistik.csv
    ├── visualisasi_1_peta_kemiskinan.png
    ├── visualisasi_2_boxplot_gk_makanan.png
    ├── visualisasi_3_histogram_gk_pulau.png
    └── visualisasi_4_korelasi_gk.png
```

---

## 5. Petunjuk Menjalankan Kode R

1. **Prasyarat:** Pastikan **R** (versi ≥ 4.2.0) dan **RStudio** sudah terpasang, serta tersedia koneksi internet saat pertama kali menjalankan skrip untuk mengunduh peta GADM 4.1.
2. **Instalasi Paket:** Jalankan perintah berikut satu kali di R Console:
   ```r
   install.packages(c("tidyverse", "readxl", "sf", "geodata"))
   ```
3. **Eksekusi Skrip:**
   * Pastikan file `Dataset_Projek.xlsx` berada satu folder dengan file `projek visdat final.R`.
   * Buka `projek visdat final.R` di RStudio, atur direktori kerja melalui menu `Session → Set Working Directory → To Source File Location`.
   * Jalankan seluruh kode dengan menekan **`Ctrl + Shift + S`** (Windows/Linux) atau **`Cmd + Shift + S`** (macOS).
   * Hasil tabel (`.csv`) dan empat grafik beresolusi 300 DPI (`.png`) akan tersimpan otomatis di folder `output/`.
