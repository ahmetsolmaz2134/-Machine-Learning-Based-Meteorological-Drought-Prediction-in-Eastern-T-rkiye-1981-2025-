# ==============================================================================
# Stage 1 & 2: NASA POWER Data Download, Cleaning & Quality Control
# Study Area: Van, Bitlis, Hakkari | Period: 1981-2025 (Monthly)
# ==============================================================================

required_pkgs <- c("nasapower", "dplyr", "tidyr", "purrr", "ggplot2", "openxlsx", "readr")
missing_pkgs <- required_pkgs[!required_pkgs %in% installed.packages()[, "Package"]]
if (length(missing_pkgs) > 0) install.packages(missing_pkgs)

suppressPackageStartupMessages({
  library(nasapower)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(ggplot2)
  library(openxlsx)
  library(readr)
})

# --- Output Directories (Windows / OneDrive safe) ---
# Kendi klasorunu secmek istersen asagidaki yorumu kaldir:
# base_dir <- choose.dir(default = getwd(), caption = "Select output folder")
base_dir <- file.path(getwd(), "Eastern_Turkiye_Drought_Stage1_2")
raw_dir  <- file.path(base_dir, "01_Raw_Data")
qc_dir   <- file.path(base_dir, "02_Clean_QC_Data")
fig_dir  <- file.path(base_dir, "03_QC_Figures")

dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(qc_dir,  recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# ==============================================================================
# STAGE 1: NASA POWER Monthly Data Download (1981-2025)
# ==============================================================================

provinces <- tibble::tribble(
  ~province, ~lon,    ~lat,
  "Van",     43.3832, 38.4891,
  "Bitlis",  42.1095, 38.3938,
  "Hakkari", 43.7408, 37.5744
)

vars_nasa <- c("T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR", "RH2M")
month_cols <- c("JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")

download_nasa_monthly <- function(prov, lon, lat) {
  message(sprintf("Downloading NASA POWER data for %s (lon=%.4f, lat=%.4f)...", prov, lon, lat))
  
  raw <- nasapower::get_power(
    community    = "AG",
    lonlat       = c(lon, lat),
    pars         = vars_nasa,
    dates        = c("1981-01-01", "2025-12-31"),
    temporal_api = "MONTHLY"
  )
  
  # Save untouched raw table per province (CSV)
  readr::write_csv(raw, file.path(raw_dir, paste0(prov, "_NASA_POWER_Raw_1981_2025.csv")))
  
  # Reshape JAN..DEC columns to tidy monthly format (excludes ANN / month 13)
  available_months <- intersect(month_cols, names(raw))
  
  tidy_df <- raw %>%
    dplyr::select(YEAR, PARAMETER, dplyr::all_of(available_months)) %>%
    tidyr::pivot_longer(
      cols      = dplyr::all_of(available_months),
      names_to  = "month_abbr",
      values_to = "value"
    ) %>%
    dplyr::mutate(
      month = match(month_abbr, month_cols),
      value = dplyr::na_if(value, -999)
    ) %>%
    dplyr::filter(!is.na(month), month %in% 1:12) %>%
    dplyr::group_by(YEAR, month, PARAMETER) %>%
    dplyr::summarise(value = mean(value, na.rm = TRUE), .groups = "drop") %>%
    tidyr::pivot_wider(names_from = PARAMETER, values_from = value) %>%
    dplyr::arrange(YEAR, month) %>%
    dplyr::mutate(
      province = prov,
      lon      = lon,
      lat      = lat,
      date     = as.Date(sprintf("%04d-%02d-01", YEAR, month))
    ) %>%
    dplyr::select(province, lon, lat, date, YEAR, month, dplyr::all_of(vars_nasa))
  
  return(tidy_df)
}

panel_raw <- purrr::pmap_dfr(
  list(provinces$province, provinces$lon, provinces$lat),
  download_nasa_monthly
)

# Save combined raw tidy dataset (CSV)
readr::write_csv(panel_raw, file.path(raw_dir, "All_Provinces_NASA_POWER_Monthly_Raw.csv"))

# ==============================================================================
# STAGE 2: Data Cleaning, Date Integrity, Missing Values & Outlier QC
# ==============================================================================

# 2.1 Complete monthly calendar grid (1981-01 to 2025-12 = 540 months/province)
full_dates <- seq.Date(as.Date("1981-01-01"), as.Date("2025-12-01"), by = "month")

panel_qc <- tidyr::expand_grid(
  province = provinces$province,
  date     = full_dates
) %>%
  dplyr::left_join(panel_raw, by = c("province", "date")) %>%
  dplyr::mutate(
    YEAR  = as.integer(format(date, "%Y")),
    month = as.integer(format(date, "%m"))
  ) %>%
  dplyr::left_join(provinces, by = "province", suffix = c("", "_ref")) %>%
  dplyr::mutate(
    lon = dplyr::coalesce(lon, lon_ref),
    lat = dplyr::coalesce(lat, lat_ref)
  ) %>%
  dplyr::select(province, lon, lat, date, YEAR, month, dplyr::all_of(vars_nasa)) %>%
  dplyr::arrange(province, date)

# 2.2 Missing value summary per province and variable
missing_summary <- panel_qc %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    total_months = dplyr::n(),
    across(
      all_of(vars_nasa),
      list(
        na_count = ~sum(is.na(.x)),
        na_pct   = ~round(100 * mean(is.na(.x)), 2)
      ),
      .names = "{.col}_{.fn}"
    ),
    .groups = "drop"
  )

# 2.3 Physical / logical consistency flags
consistency_flags <- panel_qc %>%
  dplyr::mutate(
    flag_temp_order = !is.na(T2M_MIN) & !is.na(T2M) & !is.na(T2M_MAX) &
      (T2M_MIN > T2M | T2M > T2M_MAX),
    flag_neg_precip = !is.na(PRECTOTCORR) & (PRECTOTCORR < 0),
    flag_rh_bounds  = !is.na(RH2M) & (RH2M < 0 | RH2M > 100)
  ) %>%
  dplyr::filter(flag_temp_order | flag_neg_precip | flag_rh_bounds)

# 2.4 Outlier detection (1.5 * IQR per province x month x variable)
outlier_records <- panel_qc %>%
  tidyr::pivot_longer(cols = dplyr::all_of(vars_nasa), names_to = "variable", values_to = "value") %>%
  dplyr::group_by(province, month, variable) %>%
  dplyr::mutate(
    q1    = quantile(value, 0.25, na.rm = TRUE),
    q3    = quantile(value, 0.75, na.rm = TRUE),
    iqr   = q3 - q1,
    lower = q1 - 1.5 * iqr,
    upper = q3 + 1.5 * iqr,
    is_outlier = !is.na(value) & (value < lower | value > upper)
  ) %>%
  dplyr::ungroup() %>%
  dplyr::filter(is_outlier) %>%
  dplyr::select(province, date, YEAR, month, variable, value, lower, upper)

outlier_summary <- outlier_records %>%
  dplyr::count(province, variable, name = "outlier_count") %>%
  tidyr::pivot_wider(names_from = variable, values_from = outlier_count, values_fill = 0)

# 2.5 Descriptive statistics per province
desc_stats <- panel_qc %>%
  tidyr::pivot_longer(cols = dplyr::all_of(vars_nasa), names_to = "variable", values_to = "value") %>%
  dplyr::group_by(province, variable) %>%
  dplyr::summarise(
    n      = sum(!is.na(value)),
    mean   = round(mean(value, na.rm = TRUE), 2),
    sd     = round(sd(value, na.rm = TRUE), 2),
    min    = round(min(value, na.rm = TRUE), 2),
    median = round(median(value, na.rm = TRUE), 2),
    max    = round(max(value, na.rm = TRUE), 2),
    .groups = "drop"
  )

# ==============================================================================
# Export Clean CSVs (per province + combined) & Excel QC Workbook
# ==============================================================================

for (prov in provinces$province) {
  df_p <- panel_qc %>% dplyr::filter(province == prov)
  readr::write_csv(df_p, file.path(qc_dir, paste0(prov, "_Monthly_Clean_1981_2025.csv")))
}
readr::write_csv(panel_qc, file.path(qc_dir, "All_Provinces_Monthly_Clean_1981_2025.csv"))

wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Coordinates")
openxlsx::writeData(wb, "Coordinates", provinces)

openxlsx::addWorksheet(wb, "Clean_Panel_All")
openxlsx::writeData(wb, "Clean_Panel_All", panel_qc)

for (prov in provinces$province) {
  openxlsx::addWorksheet(wb, paste0("Data_", prov))
  openxlsx::writeData(wb, paste0("Data_", prov), panel_qc %>% dplyr::filter(province == prov))
}

openxlsx::addWorksheet(wb, "Missing_Summary")
openxlsx::writeData(wb, "Missing_Summary", missing_summary)

openxlsx::addWorksheet(wb, "Descriptive_Stats")
openxlsx::writeData(wb, "Descriptive_Stats", desc_stats)

openxlsx::addWorksheet(wb, "Consistency_Flags")
openxlsx::writeData(wb, "Consistency_Flags", consistency_flags)

openxlsx::addWorksheet(wb, "Outlier_Summary")
openxlsx::writeData(wb, "Outlier_Summary", outlier_summary)

openxlsx::addWorksheet(wb, "Outlier_Records")
openxlsx::writeData(wb, "Outlier_Records", outlier_records)

xlsx_path <- file.path(qc_dir, "Eastern_Turkiye_Stage1_2_Data_QC.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ==============================================================================
# QC Visualization (English publication-grade figures)
# ==============================================================================

p_temp <- ggplot(panel_qc, aes(x = date, y = T2M, color = province)) +
  geom_line(linewidth = 0.45, alpha = 0.85) +
  facet_wrap(~province, ncol = 1) +
  theme_bw(base_size = 11) +
  theme(legend.position = "none") +
  labs(
    title = "Monthly Mean Air Temperature (T2M), 1981-2025",
    x = "Year", y = "Temperature (??C)"
  )

p_prec_box <- ggplot(panel_qc, aes(x = factor(month), y = PRECTOTCORR, fill = province)) +
  geom_boxplot(outlier.size = 0.8, alpha = 0.7) +
  facet_wrap(~province, ncol = 1, scales = "free_y") +
  theme_bw(base_size = 11) +
  theme(legend.position = "none") +
  labs(
    title = "Monthly Precipitation Distribution & Outliers (1981-2025)",
    x = "Month", y = "PRECTOTCORR (mm/day or monthly avg)"
  )

if (interactive()) {
  dev.new(); print(p_temp)
  dev.new(); print(p_prec_box)
}

ggsave(file.path(fig_dir, "01_T2M_QC_timeseries.png"), p_temp, width = 10, height = 7, dpi = 300)
ggsave(file.path(fig_dir, "02_PRECTOTCORR_monthly_boxplots.png"), p_prec_box, width = 10, height = 7, dpi = 300)

message("Stage 1 & 2 completed successfully!")
message("Excel QC Workbook saved to: ", xlsx_path)