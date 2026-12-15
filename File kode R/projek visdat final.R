# ==============================================================================
# PROYEK VISUALISASI DATA DAN INFORMASI (SDG 1: TANPA KEMISKINAN)
# Kelompok 6 — Program Studi Statistika, FMIPA Universitas Jenderal Soedirman
# Dataset Final: 38 Provinsi di Indonesia — Semester 1 (Maret) 2026 (BPS)
# ==============================================================================

library(tidyverse)
library(readxl)
library(sf)
library(geodata)

options(timeout = 300) # Mencegah timeout saat mengunduh batas peta GADM
dir.create("data_raw", showWarnings = FALSE)
dir.create("data_clean", showWarnings = FALSE)
dir.create("output", showWarnings = FALSE)

# ==============================================================================
# 1. PEMBACAAN, PEMBERSIHAN, DAN VALIDASI DATASET 
# ==============================================================================
raw_gabungan <- read_excel("Dataset_Projek.xlsx", sheet = "Data_38_Provinsi")

# Fungsi standarisasi nama provinsi untuk pencocokan peta GADM 4.1
rapikan_nama <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("\\s+", " ", x)
  x[x == "dki jakarta"]                <- "jakarta raya"
  x[x == "daerah istimewa yogyakarta"] <- "yogyakarta"
  x[x == "di yogyakarta"]              <- "yogyakarta"
  x[x == "kep. bangka belitung"]       <- "bangka belitung"
  x[x == "kep. riau"]                  <- "kepulauan riau"
  return(x)
}

# Merapikan nama variabel (hanya 3 indikator utama Kota+Desa; GK Total tidak digunakan)
data_sdg1 <- raw_gabungan |>
  rename(
    provinsi          = `Provinsi`,
    periode           = `Periode`,
    gugus_pulau       = `Gugus Pulau`,
    p0_total          = `Persen Miskin P0 Kota+Desa (%)`,
    gk_makan_total    = `GK Makanan Kota+Desa (Rp/kapita/bulan)`,
    gk_nonmakan_total = `GK Non-Makanan Kota+Desa (Rp/kapita/bulan)`
  ) |>
  mutate(
    kode_wilayah = rapikan_nama(provinsi),
    # Urutkan faktor gugus pulau berdasarkan median GK Makanan terendah ke tertinggi
    gugus_pulau  = factor(
      gugus_pulau,
      levels = c(
        "Sulawesi",
        "Jawa-Bali",
        "Kalimantan",
        "Sumatera",
        "Nusa Tenggara-Maluku-Papua"
      )
    )
  ) |>
  select(
    provinsi, periode, any_of("Kepulauan Asal"), gugus_pulau, kode_wilayah,
    p0_total, gk_makan_total, gk_nonmakan_total
  )

# Validasi ketat: 38 provinsi, tanpa baris INDONESIA, tanpa duplikat, dan tanpa NA
cat("\n=== CEK MISSING VALUES ===\n")
print(colSums(is.na(data_sdg1)))

stopifnot(
  nrow(data_sdg1) == 38,
  n_distinct(data_sdg1$provinsi) == 38,
  !("INDONESIA" %in% data_sdg1$provinsi),
  !anyNA(data_sdg1$p0_total),
  !anyNA(data_sdg1$gk_makan_total),
  !anyNA(data_sdg1$gk_nonmakan_total)
)

# Cek tabel silang Kepulauan Asal (8) -> Gugus Pulau Analisis (5) jika kolom tersedia
if ("Kepulauan Asal" %in% names(data_sdg1)) {
  print(table(data_sdg1$`Kepulauan Asal`, data_sdg1$gugus_pulau))
}

# Simpan dataset bersih
write_csv(data_sdg1, "data_clean/dataset_sdg1_2026_bersih.csv")

# ==============================================================================
# 2. STATISTIKA DESKRIPTIF & EKSPLORASI DATA 
# ==============================================================================
vars_utama <- data_sdg1 |>
  select(p0_total, gk_makan_total, gk_nonmakan_total)

tabel_deskriptif <- tibble(
  Variabel = c(
    "Persen Miskin P0 Kota+Desa (%)",
    "GK Makanan Kota+Desa (Rp/kapita/bulan)",
    "GK Non-Makanan Kota+Desa (Rp/kapita/bulan)"
  ),
  n            = sapply(vars_utama, function(x) sum(!is.na(x))),
  Mean         = round(sapply(vars_utama, mean, na.rm = TRUE), 2),
  Median       = round(sapply(vars_utama, median, na.rm = TRUE), 2),
  SD           = round(sapply(vars_utama, sd, na.rm = TRUE), 2),
  IQR          = round(sapply(vars_utama, IQR, na.rm = TRUE), 2),
  Min          = round(sapply(vars_utama, min, na.rm = TRUE), 2),
  Provinsi_Min = sapply(vars_utama, function(x) data_sdg1$provinsi[which.min(x)]),
  Max          = round(sapply(vars_utama, max, na.rm = TRUE), 2),
  Provinsi_Max = sapply(vars_utama, function(x) data_sdg1$provinsi[which.max(x)])
)

cat("\n=== TABEL STATISTIKA DESKRIPTIF (n = 38 PROVINSI) ===\n")
print(tabel_deskriptif, n = Inf, width = Inf)
write_csv(tabel_deskriptif, "output/tabel_deskriptif.csv")

# 2.1 Ringkasan Deskriptif per Gugus Pulau (Mendukung Interpretasi Vis 2 & Vis 3)
tabel_gugus_pulau <- data_sdg1 |>
  group_by(gugus_pulau) |>
  summarise(
    n           = n(),
    p0_mean     = round(mean(p0_total), 2),
    p0_median   = round(median(p0_total), 2),
    gkm_mean    = round(mean(gk_makan_total), 0),
    gkm_median  = round(median(gk_makan_total), 0),
    gkm_iqr     = round(IQR(gk_makan_total), 0),
    gknm_mean   = round(mean(gk_nonmakan_total), 0),
    gknm_median = round(median(gk_nonmakan_total), 0),
    gknm_iqr    = round(IQR(gk_nonmakan_total), 0),
    .groups     = "drop"
  )

cat("\n=== RINGKASAN DESKRIPTIF PER GUGUS PULAU ===\n")
print(tabel_gugus_pulau, n = Inf, width = Inf)
write_csv(tabel_gugus_pulau, "output/tabel_per_gugus_pulau.csv")

# 2.2 Eksplorasi Provinsi Ekstrem & Dominasi Komponen Pangan
p0_nasional <- 8.07
n_di_atas_nasional <- sum(data_sdg1$p0_total > p0_nasional)
cat(sprintf(
  "\nProvinsi dengan P0 > %.2f%% (Nasional): %d dari 38 provinsi (%.1f%%)\n",
  p0_nasional, n_di_atas_nasional, (n_di_atas_nasional / 38) * 100
))

cat("\n--- 5 Provinsi dengan P0 Tertinggi ---\n")
print(data_sdg1 |> slice_max(p0_total, n = 5) |> select(provinsi, gugus_pulau, p0_total))

cat("\n--- 5 Provinsi dengan P0 Terendah ---\n")
print(data_sdg1 |> slice_min(p0_total, n = 5) |> select(provinsi, gugus_pulau, p0_total))

cat("\n--- 3 Provinsi dengan GK Makanan Tertinggi & Terendah ---\n")
print(data_sdg1 |> slice_max(gk_makan_total, n = 3) |> select(provinsi, gugus_pulau, gk_makan_total))
print(data_sdg1 |> slice_min(gk_makan_total, n = 3) |> select(provinsi, gugus_pulau, gk_makan_total))

# Selisih dan porsi dominasi GK Makanan terhadap jumlah (GKM + GKNM)
eksplorasi_selisih <- data_sdg1 |>
  mutate(
    selisih_gk       = gk_makan_total - gk_nonmakan_total,
    porsi_gkm_persen = (gk_makan_total / (gk_makan_total + gk_nonmakan_total)) * 100,
    rasio_gkm_gknm   = gk_makan_total / gk_nonmakan_total
  )

cat("\n=== RINGKASAN DOMINASI GK MAKANAN ATAS GK NON-MAKANAN ===\n")
cat("Seluruh 38 provinsi memiliki GKM > GKNM? :", all(eksplorasi_selisih$selisih_gk > 0), "\n")
cat(sprintf(
  "Porsi GKM: Mean = %.2f%% | Median = %.2f%% | Min = %.2f%% (%s) | Max = %.2f%% (%s)\n",
  mean(eksplorasi_selisih$porsi_gkm_persen),
  median(eksplorasi_selisih$porsi_gkm_persen),
  min(eksplorasi_selisih$porsi_gkm_persen),
  eksplorasi_selisih$provinsi[which.min(eksplorasi_selisih$porsi_gkm_persen)],
  max(eksplorasi_selisih$porsi_gkm_persen),
  eksplorasi_selisih$provinsi[which.max(eksplorasi_selisih$porsi_gkm_persen)]
))
cat(sprintf(
  "Selisih (GKM - GKNM): Median = Rp%.0f | Min = Rp%.0f (%s) | Max = Rp%.0f (%s)\n",
  median(eksplorasi_selisih$selisih_gk),
  min(eksplorasi_selisih$selisih_gk),
  eksplorasi_selisih$provinsi[which.min(eksplorasi_selisih$selisih_gk)],
  max(eksplorasi_selisih$selisih_gk),
  eksplorasi_selisih$provinsi[which.max(eksplorasi_selisih$selisih_gk)]
))

# ==============================================================================
# 3. PENGUJIAN STATISTIK NON-PARAMETRIK & KORELASI 
# ==============================================================================

# --- 3.1 Uji Normalitas Shapiro-Wilk (Indikator Utama, Selisih Berpasangan, & Per Grup) ---
cat("\n=== 3.1 UJI NORMALITAS SHAPIRO-WILK (alpha = 0,05) ===\n")
sw_p0      <- shapiro.test(data_sdg1$p0_total)
sw_gkm     <- shapiro.test(data_sdg1$gk_makan_total)
sw_gknm    <- shapiro.test(data_sdg1$gk_nonmakan_total)
sw_selisih <- shapiro.test(data_sdg1$gk_makan_total - data_sdg1$gk_nonmakan_total)

print(sw_p0)
print(sw_gkm)
print(sw_gknm)
print(sw_selisih) # Dasar validasi uji Wilcoxon Signed-Rank vs Paired t-Test

# Uji normalitas GKM pada masing-masing gugus pulau (Dasar validasi Kruskal-Wallis vs ANOVA)
cat("\n--- Uji Normalitas Shapiro-Wilk GK Makanan per Gugus Pulau ---\n")
sw_per_gugus <- data_sdg1 |>
  group_by(gugus_pulau) |>
  summarise(
    n         = n(),
    W         = round(shapiro.test(gk_makan_total)$statistic, 4),
    p_value   = round(shapiro.test(gk_makan_total)$p.value, 4),
    Keputusan = if_else(p_value > 0.05, "Normal", "Tidak Normal"),
    .groups   = "drop"
  )
print(sw_per_gugus, n = Inf)

# --- 3.2 Uji Kruskal-Wallis & Uji Lanjut Post-Hoc (Mendampingi Vis 2) ---
cat("\n=== 3.2 UJI KRUSKAL-WALLIS: GK MAKANAN ANTAR 5 GUGUS PULAU ===\n")
uji_kw_makan <- kruskal.test(gk_makan_total ~ gugus_pulau, data = data_sdg1)
print(uji_kw_makan)

cat("\n--- Uji Lanjut (Post-Hoc): Pairwise Wilcoxon dengan Koreksi Bonferroni ---\n")
uji_posthoc_kw <- pairwise.wilcox.test(
  data_sdg1$gk_makan_total,
  data_sdg1$gugus_pulau,
  p.adjust.method = "bonferroni"
)
print(uji_posthoc_kw)

# --- 3.3 Uji Wilcoxon Signed-Rank Berpasangan (Mendampingi Vis 3) ---
cat("\n=== 3.3 UJI WILCOXON SIGNED-RANK: GK MAKANAN VS GK NON-MAKANAN ===\n")
uji_wilcox_gk <- wilcox.test(
  data_sdg1$gk_makan_total,
  data_sdg1$gk_nonmakan_total,
  paired = TRUE
)
print(uji_wilcox_gk)

# --- 3.4 Uji Korelasi Spearman (Utama) & Pearson (Pendamping) (Mendampingi Vis 4) ---
cat("\n=== 3.4 UJI KORELASI SPEARMAN & PEARSON: GK MAKANAN VS GK NON-MAKANAN ===\n")
uji_spearman <- cor.test(
  data_sdg1$gk_makan_total,
  data_sdg1$gk_nonmakan_total,
  method = "spearman"
)
uji_pearson <- cor.test(
  data_sdg1$gk_makan_total,
  data_sdg1$gk_nonmakan_total,
  method = "pearson"
)
print(uji_spearman)
print(uji_pearson)

# --- 3.5 Tabel Rangkuman Terpadu Seluruh Uji Statistik ---
ringkasan_uji <- tibble(
  Uji_Statistik = c(
    "Shapiro-Wilk (P0)",
    "Shapiro-Wilk (GK Makanan)",
    "Shapiro-Wilk (GK Non-Makanan)",
    "Shapiro-Wilk (Selisih GKM - GKNM)",
    "Kruskal-Wallis (GKM ~ Gugus Pulau)",
    "Wilcoxon Signed-Rank (GKM vs GKNM)",
    "Korelasi Spearman (GKM vs GKNM)",
    "Korelasi Pearson (GKM vs GKNM)"
  ),
  Statistik = c(
    paste0("W = ", round(sw_p0$statistic, 4)),
    paste0("W = ", round(sw_gkm$statistic, 4)),
    paste0("W = ", round(sw_gknm$statistic, 4)),
    paste0("W = ", round(sw_selisih$statistic, 4)),
    paste0("chi2 = ", round(uji_kw_makan$statistic, 3), " (df = ", uji_kw_makan$parameter, ")"),
    paste0("V = ", round(uji_wilcox_gk$statistic, 0)),
    paste0("rho = ", round(uji_spearman$estimate, 4)),
    paste0("r = ", round(uji_pearson$estimate, 4))
  ),
  p_value = signif(c(
    sw_p0$p.value,
    sw_gkm$p.value,
    sw_gknm$p.value,
    sw_selisih$p.value,
    uji_kw_makan$p.value,
    uji_wilcox_gk$p.value,
    uji_spearman$p.value,
    uji_pearson$p.value
  ), 4),
  Keputusan_alpha_0.05 = c(
    if_else(sw_p0$p.value > 0.05, "Normal", "Tidak Normal"),
    if_else(sw_gkm$p.value > 0.05, "Normal", "Tidak Normal"),
    if_else(sw_gknm$p.value > 0.05, "Normal", "Tidak Normal"),
    if_else(sw_selisih$p.value > 0.05, "Normal", "Tidak Normal"),
    if_else(uji_kw_makan$p.value < 0.05, "Tolak H0 (Berbeda Signifikan)", "Gagal Tolak H0"),
    if_else(uji_wilcox_gk$p.value < 0.05, "Tolak H0 (Berbeda Signifikan)", "Gagal Tolak H0"),
    if_else(uji_spearman$p.value < 0.05, "Tolak H0 (Korelasi Signifikan)", "Gagal Tolak H0"),
    if_else(uji_pearson$p.value < 0.05, "Tolak H0 (Korelasi Signifikan)", "Gagal Tolak H0")
  )
)

cat("\n=== RINGKASAN TERPADU HASIL UJI STATISTIK ===\n")
print(ringkasan_uji, n = Inf, width = Inf)
write_csv(ringkasan_uji, "output/ringkasan_uji_statistik.csv")

# ==============================================================================
# 4. PEMBUATAN 4 VISUALISASI DATA DENGAN GGPLOT2 
# ==============================================================================
warna_pulau <- c(
  "Sulawesi"                   = "#2A9D8F",
  "Jawa-Bali"                  = "#D91D62",
  "Kalimantan"                 = "#42529B",
  "Sumatera"                   = "#DB8802",
  "Nusa Tenggara-Maluku-Papua" = "#6A4C93"
)

# --- VISUALISASI 2: GROUPED BOXPLOT + JITTER GK MAKANAN PER GUGUS PULAU ---
set.seed(123)
p2 <- ggplot(data_sdg1,
             aes(x = gugus_pulau,
                 y = gk_makan_total / 1000,
                 fill = gugus_pulau)) +
  geom_boxplot(
    alpha = 0.55,
    width = 0.52,
    outlier.shape = NA,
    show.legend = FALSE
  ) +
  geom_jitter(
    aes(colour = gugus_pulau),
    width = 0.14,
    size = 2.6,
    alpha = 0.9,
    show.legend = FALSE
  ) +
  scale_fill_manual(values = warna_pulau) +
  scale_colour_manual(values = warna_pulau) +
  scale_x_discrete(
    labels = c(
      "Sulawesi\n(n = 6)",
      "Jawa-Bali\n(n = 7)",
      "Kalimantan\n(n = 5)",
      "Sumatera\n(n = 10)",
      "Nusa Tenggara-\nMaluku-Papua (n = 10)"
    )
  ) +
  scale_y_continuous(
    limits = c(0, 1100),
    breaks = seq(0, 1000, by = 200),
    expand = expansion(mult = c(0, 0.05))
  ) +
  labs(
    title = "Sebaran Garis Kemiskinan Makanan Menurut Gugus Pulau",
    subtitle = "Distribusi 38 provinsi di Indonesia pada Semester 1 (Maret) 2026",
    x = "Gugus Pulau",
    y = "Garis Kemiskinan Makanan (Ribu Rp/kapita/bulan)",
    caption = "Sumber: Badan Pusat Statistik (BPS), Maret 2026"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(size = 14, face = "bold", colour = "#26336B"),
    plot.subtitle = element_text(size = 10.5, colour = "gray40"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(colour = "gray25"),
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    plot.caption = element_text(colour = "gray50", hjust = 1)
  )

print(p2)
ggsave("output/visualisasi_2_boxplot_gk_makanan.png", p2, width = 9.5, height = 5.2, dpi = 300, bg = "white")

# --- VISUALISASI 3: HISTOGRAM PERBANDINGAN GK MAKANAN VS NON-MAKANAN TIAP GUGUS PULAU ---
data_gk_long <- data_sdg1 |>
  select(provinsi, gugus_pulau, gk_makan_total, gk_nonmakan_total) |>
  pivot_longer(
    cols = c(gk_makan_total, gk_nonmakan_total),
    names_to = "komponen_gk",
    values_to = "nilai_rp"
  ) |>
  mutate(
    komponen_gk = factor(
      komponen_gk,
      levels = c("gk_makan_total", "gk_nonmakan_total"),
      labels = c("GK Makanan", "GK Non-Makanan")
    )
  )

p3 <- ggplot(data_gk_long,
             aes(x = nilai_rp / 1000,
                 fill = komponen_gk)) +
  geom_histogram(
    bins = 12,
    alpha = 0.78,
    position = "identity",
    colour = "white"
  ) +
  facet_wrap(~ gugus_pulau, ncol = 3) +
  scale_fill_manual(
    values = c("GK Makanan" = "#42529B", "GK Non-Makanan" = "#DB8802"),
    name = "Komponen Garis Kemiskinan"
  ) +
  scale_y_continuous(breaks = seq(0, 10, by = 2)) +
  labs(
    title = "Perbandingan Distribusi GK Makanan dan Non-Makanan Tiap Gugus Pulau",
    subtitle = "Sebaran nominal garis kemiskinan 38 provinsi pada Semester 1 (Maret) 2026",
    x = "Garis Kemiskinan (Ribu Rp/kapita/bulan)",
    y = "Jumlah Provinsi",
    caption = "Sumber: Badan Pusat Statistik (BPS), Maret 2026"
  ) +
  theme_minimal(base_size = 11.5) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(size = 14, face = "bold", colour = "#26336B"),
    plot.subtitle = element_text(size = 10.5, colour = "gray40"),
    strip.text = element_text(face = "bold", size = 10.5, colour = "#26336B"),
    axis.title = element_text(face = "bold"),
    legend.position = "top",
    legend.title = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    plot.caption = element_text(colour = "gray50", hjust = 1)
  )

print(p3)
ggsave("output/visualisasi_3_histogram_gk_pulau.png", p3, width = 10, height = 5.8, dpi = 300, bg = "white")

# --- VISUALISASI 4: SCATTER PLOT KORELASI GK MAKANAN VS NON-MAKANAN ---
p4 <- ggplot(data_sdg1,
             aes(x = gk_makan_total / 1000,
                 y = gk_nonmakan_total / 1000)) +
  geom_smooth(
    method = "lm",
    se = TRUE,
    colour = "#26336B",
    fill = "#DCE6F5",
    linewidth = 0.9
  ) +
  geom_point(
    aes(colour = gugus_pulau),
    size = 3.2,
    alpha = 0.9
  ) +
  annotate(
    "label",
    x = 995, y = 118,
    label = "Korelasi Spearman: rho = 0,87 (p < 0,001)\nKorelasi Pearson: r = 0,84 (p < 0,001)",
    hjust = 1, vjust = 0,
    size = 3.5, fontface = "bold",
    colour = "#26336B",
    fill = "#F4F7FC",
    label.padding = unit(0.45, "lines")
  ) +
  scale_x_continuous(limits = c(380, 1010)) +
  scale_colour_manual(values = warna_pulau, name = "Gugus Pulau") +
  labs(
    title = "Korelasi Garis Kemiskinan Makanan dan Non-Makanan Tiap Provinsi",
    subtitle = "Hubungan komponen garis kemiskinan pada 38 provinsi di Indonesia (Maret 2026)",
    x = "Garis Kemiskinan Makanan (Ribu Rp/kapita/bulan)",
    y = "Garis Kemiskinan Non-Makanan (Ribu Rp/kapita/bulan)",
    caption = "Sumber: Badan Pusat Statistik (BPS), Maret 2026"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(size = 13.5, face = "bold", colour = "#26336B"),
    plot.subtitle = element_text(size = 10, colour = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "right",
    legend.title = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    plot.caption = element_text(colour = "gray50", hjust = 1)
  )

print(p4)
ggsave("output/visualisasi_4_korelasi_gk.png", p4, width = 9.5, height = 5.5, dpi = 300, bg = "white")

# --- VISUALISASI 1: CHOROPLETH MAP SEBARAN KEMISKINAN (P0) TIAP PROVINSI ---
indo_gadm <- geodata::gadm(
  country = "IDN",
  level = 1,
  path = "data_raw",
  version = "4.1",
  resolution = 2
)

indo_sf <- st_as_sf(indo_gadm) |>
  mutate(kode_gadm = rapikan_nama(NAME_1))

data_peta_agregat <- data_sdg1 |>
  mutate(
    kode_gadm = case_when(
      kode_wilayah %in% c("papua tengah", "papua pegunungan", "papua selatan") ~ "papua",
      kode_wilayah == "papua barat daya"                                       ~ "papua barat",
      TRUE                                                                     ~ kode_wilayah
    )
  ) |>
  group_by(kode_gadm) |>
  summarise(p0_total_peta = mean(p0_total), .groups = "drop")

# Dokumentasi nilai agregasi poligon Papua pada GADM 4.1 (untuk catatan keterbatasan laporan)
cat("\n=== CATATAN AGREGASI POLIGON PAPUA PADA PETA GADM 4.1 ===\n")
print(data_peta_agregat |> filter(kode_gadm %in% c("papua", "papua barat")))

peta_kemiskinan_sf <- indo_sf |>
  select(NAME_1, kode_gadm) |>
  left_join(data_peta_agregat, by = "kode_gadm")

stopifnot(!anyNA(peta_kemiskinan_sf$p0_total_peta))

p1 <- ggplot(peta_kemiskinan_sf) +
  geom_sf(
    aes(fill = p0_total_peta),
    colour = "white",
    linewidth = 0.35
  ) +
  scale_fill_gradient(
    low = "#DCE6F5",
    high = "#42529B",
    name = "Penduduk Miskin\nP0 (%)"
  ) +
  labs(
    title = "Sebaran Persentase Penduduk Miskin (P0) Tiap Provinsi di Indonesia",
    subtitle = "Kondisi Semester 1 (Maret) 2026 menurut provinsi",
    caption = "Sumber: BPS (Maret 2026) & Batas Administrasi GADM 4.1"
  ) +
  theme_void(base_size = 12) +
  theme(
    plot.title = element_text(size = 14.5, face = "bold", colour = "#26336B"),
    plot.subtitle = element_text(size = 10.5, colour = "gray40"),
    legend.position = "right",
    legend.title = element_text(face = "bold", size = 10),
    plot.caption = element_text(colour = "gray50", hjust = 1, size = 9),
    plot.margin = margin(12, 12, 12, 12)
  )

print(p1)
ggsave("output/visualisasi_1_peta_kemiskinan.png", p1, width = 10, height = 5.2, dpi = 300, bg = "white")