# ==============================================================================
# Stage 1-3 Self-Contained R Script (New Output Folder + Excel + Academic EN PNG)
# Study Area: Van, Bitlis, Hakkari | Period: 1981-2025 | NASA POWER + SPI-3/12
# ==============================================================================

required_pkgs <- c("nasapower", "dplyr", "tidyr", "purrr", "lubridate", "SPEI", "ggplot2", "openxlsx", "readr")
missing_pkgs  <- required_pkgs[!required_pkgs %in% installed.packages()[, "Package"]]
if (length(missing_pkgs) > 0) install.packages(missing_pkgs)

suppressPackageStartupMessages({
  library(nasapower)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(lubridate)
  library(SPEI)
  library(ggplot2)
  library(openxlsx)
  library(readr)
})

# ------------------------------------------------------------------------------
# 1. Create a Brand-New Output Folder (Excel_Results + Academic_Figures_EN)
# ------------------------------------------------------------------------------
folder_tag <- paste0("Eastern_Turkiye_SPI_Outputs_", format(Sys.time(), "%Y%m%d_%H%M%S"))

parent_dir <- if (interactive()) {
  sel <- tryCatch(choose.dir(default = getwd(), caption = "Yeni cikti klasoru icin ana dizini sec"), error = function(e) "")
  if (!is.na(sel) && nzchar(sel)) sel else tempdir()
} else {
  tempdir()
}

out_root  <- file.path(parent_dir, folder_tag)
excel_dir <- file.path(out_root, "Excel_Results")
fig_dir   <- file.path(out_root, "Academic_Figures_EN")

dir.create(excel_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,   recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 2. NASA POWER Monthly Download (1981-2025) & SPI-3 / SPI-12 Calculation
# ------------------------------------------------------------------------------
provinces <- tibble::tribble(
  ~province, ~lon,    ~lat,
  "Van",     43.3832, 38.4891,
  "Bitlis",  42.1095, 38.3938,
  "Hakkari", 43.7408, 37.5744
)

vars_nasa  <- c("T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR", "RH2M")
month_cols <- c("JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")

classify_spi <- function(x) {
  dplyr::case_when(
    is.na(x)   ~ NA_character_,
    x >=  2.00 ~ "Extremely Wet",
    x >=  1.50 ~ "Severely Wet",
    x >=  1.00 ~ "Moderately Wet",
    x >  -1.00 ~ "Near Normal",
    x >  -1.50 ~ "Moderately Dry",
    x >  -2.00 ~ "Severely Dry",
    TRUE       ~ "Extremely Dry"
  )
}

spi_levels <- c(
  "Extremely Wet", "Severely Wet", "Moderately Wet", "Near Normal",
  "Moderately Dry", "Severely Dry", "Extremely Dry"
)

fetch_clean_spi <- function(prov, lon, lat) {
  message(sprintf("Downloading NASA POWER data for %s...", prov))
  raw <- nasapower::get_power(
    community    = "AG",
    lonlat       = c(lon, lat),
    pars         = vars_nasa,
    dates        = c("1981-01-01", "2025-12-31"),
    temporal_api = "MONTHLY"
  )
  
  avail_m <- intersect(month_cols, names(raw))
  
  df_clean <- raw %>%
    dplyr::select(YEAR, PARAMETER, dplyr::all_of(avail_m)) %>%
    tidyr::pivot_longer(cols = dplyr::all_of(avail_m), names_to = "m_abbr", values_to = "val") %>%
    dplyr::mutate(
      month = match(m_abbr, month_cols),
      val   = dplyr::na_if(val, -999)
    ) %>%
    dplyr::filter(!is.na(month), month %in% 1:12) %>%
    dplyr::group_by(YEAR, month, PARAMETER) %>%
    dplyr::summarise(val = mean(val, na.rm = TRUE), .groups = "drop") %>%
    tidyr::pivot_wider(names_from = PARAMETER, values_from = val) %>%
    dplyr::arrange(YEAR, month) %>%
    dplyr::mutate(
      province      = prov,
      lon           = lon,
      lat           = lat,
      date          = as.Date(sprintf("%04d-%02d-01", YEAR, month)),
      days_in_month = lubridate::days_in_month(date),
      PREC_TOTAL_MM = PRECTOTCORR * days_in_month
    )
  
  prec_ts <- ts(df_clean$PREC_TOTAL_MM, start = c(1981, 1), frequency = 12)
  spi3    <- as.numeric(SPEI::spi(prec_ts, scale = 3)$fitted)
  spi12   <- as.numeric(SPEI::spi(prec_ts, scale = 12)$fitted)
  
  df_clean %>%
    dplyr::mutate(
      SPI_3          = spi3,
      SPI_12         = spi12,
      SPI_3_Class    = classify_spi(SPI_3),
      SPI_12_Class   = classify_spi(SPI_12),
      SPI_3_Drought  = !is.na(SPI_3)  & SPI_3  <= -1.00,
      SPI_12_Drought = !is.na(SPI_12) & SPI_12 <= -1.00
    )
}

spi_panel <- purrr::pmap_dfr(
  list(provinces$province, provinces$lon, provinces$lat),
  fetch_clean_spi
)

readr::write_csv(spi_panel, file.path(excel_dir, "All_Provinces_SPI_1981_2025.csv"))

# ------------------------------------------------------------------------------
# 3. Summary Tables for Excel
# ------------------------------------------------------------------------------
drought_overview <- spi_panel %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    Months_SPI3_Valid      = sum(!is.na(SPI_3)),
    Dry_Months_SPI3_le_m1  = sum(SPI_3 <= -1.00, na.rm = TRUE),
    Severe_Dry_SPI3_le_m15 = sum(SPI_3 <= -1.50, na.rm = TRUE),
    Min_SPI3               = round(min(SPI_3, na.rm = TRUE), 3),
    Months_SPI12_Valid     = sum(!is.na(SPI_12)),
    Dry_Months_SPI12_le_m1 = sum(SPI_12 <= -1.00, na.rm = TRUE),
    Severe_Dry_SPI12_le_m15= sum(SPI_12 <= -1.50, na.rm = TRUE),
    Min_SPI12              = round(min(SPI_12, na.rm = TRUE), 3),
    .groups = "drop"
  )

freq_spi3 <- spi_panel %>%
  dplyr::filter(!is.na(SPI_3_Class)) %>%
  dplyr::count(province, SPI_3_Class, name = "months") %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(pct = round(100 * months / sum(months), 2)) %>%
  dplyr::ungroup()

freq_spi12 <- spi_panel %>%
  dplyr::filter(!is.na(SPI_12_Class)) %>%
  dplyr::count(province, SPI_12_Class, name = "months") %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(pct = round(100 * months / sum(months), 2)) %>%
  dplyr::ungroup()

annual_spi <- spi_panel %>%
  dplyr::group_by(province, YEAR) %>%
  dplyr::summarise(
    PREC_ANNUAL_MM    = round(sum(PREC_TOTAL_MM, na.rm = TRUE), 1),
    SPI_3_Mean        = round(mean(SPI_3, na.rm = TRUE), 3),
    SPI_12_Mean       = round(mean(SPI_12, na.rm = TRUE), 3),
    Drought_Months_3  = sum(SPI_3_Drought, na.rm = TRUE),
    Drought_Months_12 = sum(SPI_12_Drought, na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------------------------
# 4. Export Excel Workbook
# ------------------------------------------------------------------------------
wb <- openxlsx::createWorkbook()
hdr_style <- openxlsx::createStyle(
  textDecoration = "bold", fgFill = "#1F4E78", fontColour = "#FFFFFF", halign = "center"
)

add_sheet <- function(name, df) {
  openxlsx::addWorksheet(wb, name)
  openxlsx::writeData(wb, name, df)
  openxlsx::addStyle(wb, name, hdr_style, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
  openxlsx::setColWidths(wb, name, cols = seq_len(ncol(df)), widths = "auto")
}

add_sheet("Drought_Overview", drought_overview)
add_sheet("SPI3_Class_Freq", freq_spi3)
add_sheet("SPI12_Class_Freq", freq_spi12)
add_sheet("Annual_SPI_Summary", annual_spi)
add_sheet("Monthly_SPI_Panel", spi_panel)

for (prov in provinces$province) {
  add_sheet(paste0("SPI_", prov), dplyr::filter(spi_panel, province == prov))
}

xlsx_path <- file.path(excel_dir, "Eastern_Turkiye_SPI_Results_1981_2025.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ------------------------------------------------------------------------------
# 5. Academic English Figures (Fixed geom_hline + Separate Windows + 300 DPI PNG)
# ------------------------------------------------------------------------------
ref_lines <- tibble::tibble(
  y   = c(-2, -1.5, -1, 0, 1, 1.5, 2),
  lty = c("dotted", "dashed", "twodash", "solid", "twodash", "dashed", "dotted")
)

theme_acad <- function() {
  theme_bw(base_size = 11) +
    theme(
      panel.grid.minor = element_blank(),
      strip.background = element_rect(fill = "#F2F4F8", color = "black"),
      strip.text = element_text(face = "bold"),
      plot.title = element_text(face = "bold", size = 13),
      legend.position = "bottom"
    )
}

spi3_df <- spi_panel %>%
  dplyr::filter(!is.na(SPI_3)) %>%
  dplyr::mutate(regime = ifelse(SPI_3 >= 0, "Wet (SPI-3 >= 0)", "Dry (SPI-3 < 0)"))

p_spi3 <- ggplot(spi3_df, aes(x = date, y = SPI_3, fill = regime)) +
  geom_col(width = 28, alpha = 0.9) +
  geom_hline(data = ref_lines, aes(yintercept = y, linetype = lty),
             color = "grey35", linewidth = 0.4, inherit.aes = FALSE) +
  scale_linetype_identity() +
  scale_fill_manual(values = c("Wet (SPI-3 >= 0)" = "#2B8CBE", "Dry (SPI-3 < 0)" = "#D95F02")) +
  facet_wrap(~province, ncol = 1) +
  theme_acad() +
  labs(
    title = "Short-Term Meteorological Drought Evolution (SPI-3) in Eastern Turkiye",
    subtitle = "NASA POWER monthly precipitation (1981-2025)",
    x = "Year", y = "SPI-3", fill = NULL
  )

spi12_df <- spi_panel %>%
  dplyr::filter(!is.na(SPI_12)) %>%
  dplyr::mutate(regime = ifelse(SPI_12 >= 0, "Wet (SPI-12 >= 0)", "Dry (SPI-12 < 0)"))

p_spi12 <- ggplot(spi12_df, aes(x = date, y = SPI_12, fill = regime)) +
  geom_col(width = 28, alpha = 0.9) +
  geom_hline(data = ref_lines, aes(yintercept = y, linetype = lty),
             color = "grey35", linewidth = 0.4, inherit.aes = FALSE) +
  scale_linetype_identity() +
  scale_fill_manual(values = c("Wet (SPI-12 >= 0)" = "#1B9E77", "Dry (SPI-12 < 0)" = "#B2182B")) +
  facet_wrap(~province, ncol = 1) +
  theme_acad() +
  labs(
    title = "Long-Term Meteorological Drought Evolution (SPI-12) in Eastern Turkiye",
    subtitle = "12-month Standardized Precipitation Index (1981-2025)",
    x = "Year", y = "SPI-12", fill = NULL
  )

class_df <- dplyr::bind_rows(
  freq_spi3  %>% dplyr::rename(Class = SPI_3_Class)  %>% dplyr::mutate(Index = "SPI-3"),
  freq_spi12 %>% dplyr::rename(Class = SPI_12_Class) %>% dplyr::mutate(Index = "SPI-12")
) %>%
  dplyr::mutate(Class = factor(Class, levels = spi_levels))

class_palette <- c(
  "Extremely Wet"  = "#08519C",
  "Severely Wet"   = "#3182BD",
  "Moderately Wet" = "#9ECAE1",
  "Near Normal"    = "#E5E5E5",
  "Moderately Dry" = "#FDBE85",
  "Severely Dry"   = "#FD8D3C",
  "Extremely Dry"  = "#A63603"
)

p_class <- ggplot(class_df, aes(x = Index, y = pct, fill = Class)) +
  geom_col(position = "stack", color = "grey25", linewidth = 0.25) +
  scale_fill_manual(values = class_palette) +
  facet_wrap(~province, nrow = 1) +
  theme_acad() +
  labs(
    title = "Drought Classification Share by Province (1981-2025)",
    x = "Index", y = "Share of Months (%)", fill = "Category"
  )

if (interactive()) {
  dev.new(); print(p_spi3)
  dev.new(); print(p_spi12)
  dev.new(); print(p_class)
}

ggsave(file.path(fig_dir, "Fig1_SPI3_TimeSeries_EN.png"),     p_spi3,  width = 12, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "Fig2_SPI12_TimeSeries_EN.png"),    p_spi12, width = 12, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "Fig3_SPI_Classification_EN.png"), p_class, width = 11, height = 6, dpi = 300)

message("Completed! New folder: ", out_root)
message("Excel file: ", xlsx_path)
message("Figures folder: ", fig_dir)