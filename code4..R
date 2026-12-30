# ==============================================================================
# Stage 6: Feature Importance Analysis (Temperature, Precipitation, Humidity)
# Models: Random Forest (%IncMSE) & XGBoost (Gain) | Van, Bitlis, Hakkari
# Self-contained: Downloads NASA POWER (1981-2025), computes SPI-3 & SPI-12
# Exogenous setup (meteorological lags only) so climate drivers are not masked
# ==============================================================================

rm(list = ls())

required_pkgs <- c(
  "nasapower", "dplyr", "tidyr", "purrr", "lubridate", "SPEI",
  "randomForest", "xgboost", "ggplot2", "openxlsx", "readr", "stringr"
)
missing_pkgs <- required_pkgs[!required_pkgs %in% installed.packages()[, "Package"]]
if (length(missing_pkgs) > 0) install.packages(missing_pkgs)

suppressPackageStartupMessages({
  library(nasapower)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(lubridate)
  library(SPEI)
  library(randomForest)
  library(xgboost)
  library(ggplot2)
  library(openxlsx)
  library(readr)
  library(stringr)
})

# ------------------------------------------------------------------------------
# 1. Create Brand-New Output Folder (Windows / OneDrive safe)
# ------------------------------------------------------------------------------
folder_tag <- paste0("Eastern_Turkiye_VarImp_Stage6_", format(Sys.time(), "%Y%m%d_%H%M%S"))

parent_dir <- if (interactive()) {
  sel <- tryCatch(
    choose.dir(default = getwd(), caption = "Select parent folder for new Stage 6 output"),
    error = function(e) ""
  )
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
# 2. Download NASA POWER (1981-2025) & Compute SPI-3 / SPI-12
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

fetch_province_spi <- function(prov, lon, lat) {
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
      date          = as.Date(sprintf("%04d-%02d-01", YEAR, month)),
      days_in_month = lubridate::days_in_month(date),
      PREC_TOTAL_MM = PRECTOTCORR * days_in_month
    )
  
  prec_ts <- ts(df_clean$PREC_TOTAL_MM, start = c(1981, 1), frequency = 12)
  spi3    <- as.numeric(SPEI::spi(prec_ts, scale = 3)$fitted)
  spi12   <- as.numeric(SPEI::spi(prec_ts, scale = 12)$fitted)
  
  df_clean %>%
    dplyr::mutate(SPI_3 = spi3, SPI_12 = spi12)
}

panel_spi <- purrr::pmap_dfr(
  list(provinces$province, provinces$lon, provinces$lat),
  fetch_province_spi
)

# ------------------------------------------------------------------------------
# 3. Exogenous Meteorological Lag Features (No SPI lags -> pure climate effect)
# ------------------------------------------------------------------------------
met_vars <- c("T2M", "T2M_MAX", "T2M_MIN", "PREC_TOTAL_MM", "RH2M")

panel_feat <- panel_spi %>%
  dplyr::group_by(.data$province) %>%
  dplyr::arrange(.data$date, .by_group = TRUE) %>%
  dplyr::mutate(
    dplyr::across(
      dplyr::all_of(met_vars),
      list(
        lag1  = ~dplyr::lag(.x, 1),
        lag2  = ~dplyr::lag(.x, 2),
        lag3  = ~dplyr::lag(.x, 3),
        lag6  = ~dplyr::lag(.x, 6),
        lag12 = ~dplyr::lag(.x, 12)
      ),
      .names = "{.col}_{.fn}"
    )
  ) %>%
  dplyr::ungroup()

predictor_cols <- setdiff(
  names(panel_feat),
  c("province", "date", "YEAR", "month", "days_in_month",
    "T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR", "PREC_TOTAL_MM", "RH2M",
    "SPI_3", "SPI_12")
)

classify_group <- function(feat) {
  dplyr::case_when(
    stringr::str_starts(feat, "PREC_TOTAL_MM") ~ "Precipitation",
    stringr::str_starts(feat, "RH2M")          ~ "Relative Humidity",
    stringr::str_starts(feat, "T2M")           ~ "Temperature",
    TRUE                                       ~ "Other"
  )
}

classify_var <- function(feat) {
  dplyr::case_when(
    stringr::str_starts(feat, "PREC_TOTAL_MM") ~ "PREC_TOTAL_MM",
    stringr::str_starts(feat, "RH2M")          ~ "RH2M",
    stringr::str_starts(feat, "T2M_MAX")       ~ "T2M_MAX",
    stringr::str_starts(feat, "T2M_MIN")       ~ "T2M_MIN",
    stringr::str_starts(feat, "T2M_")          ~ "T2M",
    TRUE                                       ~ "Other"
  )
}

# ------------------------------------------------------------------------------
# 4. Fit RF & XGBoost per Province & Target and Extract Importance
# ------------------------------------------------------------------------------
targets <- c("SPI_3", "SPI_12")
imp_all <- list()

for (prov in provinces$province) {
  message(sprintf("Computing meteorological feature importance for %s...", prov))
  df_prov <- panel_feat %>% dplyr::filter(.data$province == prov)
  
  for (tgt in targets) {
    df_model <- df_prov %>%
      dplyr::mutate(target_y = .data[[tgt]]) %>%
      dplyr::select(YEAR, target_y, dplyr::all_of(predictor_cols)) %>%
      tidyr::drop_na()
    
    train_df <- df_model %>% dplyr::filter(.data$YEAR <= 2016)
    x_train  <- train_df %>% dplyr::select(dplyr::all_of(predictor_cols))
    y_train  <- train_df$target_y
    
    nzv <- vapply(x_train, function(col) stats::sd(col, na.rm = TRUE) > 0, logical(1))
    x_train <- x_train[, nzv, drop = FALSE]
    
    # --- Random Forest (%IncMSE) ---
    set.seed(42)
    rf_fit <- randomForest::randomForest(x = x_train, y = y_train, ntree = 500, importance = TRUE)
    rf_imp <- randomForest::importance(rf_fit, type = 1)
    rf_raw <- pmax(as.numeric(rf_imp[, 1]), 0)
    rf_pct <- if (sum(rf_raw) > 0) 100 * rf_raw / sum(rf_raw) else rep(0, length(rf_raw))
    
    imp_all[[length(imp_all) + 1]] <- tibble::tibble(
      province     = prov,
      target       = tgt,
      model        = "Random Forest",
      feature      = rownames(rf_imp),
      var_name     = classify_var(rownames(rf_imp)),
      driver_group = classify_group(rownames(rf_imp)),
      raw_score    = round(as.numeric(rf_imp[, 1]), 4),
      norm_pct     = round(rf_pct, 3)
    )
    
    # --- XGBoost (Gain) ---
    set.seed(42)
    dtrain  <- xgboost::xgb.DMatrix(data = as.matrix(x_train), label = y_train)
    xgb_fit <- xgboost::xgb.train(
      params = list(
        objective = "reg:squarederror", eta = 0.05, max_depth = 4,
        subsample = 0.8, colsample_bytree = 0.8
      ),
      data = dtrain, nrounds = 250, verbose = 0
    )
    xgb_imp <- xgboost::xgb.importance(model = xgb_fit)
    if (!is.null(xgb_imp) && nrow(xgb_imp) > 0) {
      g_raw <- as.numeric(xgb_imp$Gain)
      g_pct <- if (sum(g_raw) > 0) 100 * g_raw / sum(g_raw) else rep(0, length(g_raw))
      imp_all[[length(imp_all) + 1]] <- tibble::tibble(
        province     = prov,
        target       = tgt,
        model        = "XGBoost",
        feature      = as.character(xgb_imp$Feature),
        var_name     = classify_var(as.character(xgb_imp$Feature)),
        driver_group = classify_group(as.character(xgb_imp$Feature)),
        raw_score    = round(g_raw, 4),
        norm_pct     = round(g_pct, 3)
      )
    }
  }
}

imp_df <- dplyr::bind_rows(imp_all)

# Aggregated by driver group (Temperature vs Precipitation vs Relative Humidity)
group_summary <- imp_df %>%
  dplyr::group_by(.data$province, .data$target, .data$model, .data$driver_group) %>%
  dplyr::summarise(Total_Share_Pct = round(sum(.data$norm_pct), 2), .groups = "drop") %>%
  dplyr::arrange(.data$province, .data$target, .data$model, dplyr::desc(.data$Total_Share_Pct))

# Aggregated by individual variable (T2M, T2M_MAX, T2M_MIN, PREC_TOTAL_MM, RH2M)
var_summary <- imp_df %>%
  dplyr::group_by(.data$province, .data$target, .data$model, .data$var_name, .data$driver_group) %>%
  dplyr::summarise(Total_Share_Pct = round(sum(.data$norm_pct), 2), .groups = "drop") %>%
  dplyr::arrange(.data$province, .data$target, .data$model, dplyr::desc(.data$Total_Share_Pct))

# Top individual lagged features per province/target/model
top_features <- imp_df %>%
  dplyr::group_by(.data$province, .data$target, .data$model) %>%
  dplyr::slice_max(order_by = .data$norm_pct, n = 8, with_ties = FALSE) %>%
  dplyr::ungroup()

# ------------------------------------------------------------------------------
# 5. Export Excel Workbook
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

add_sheet("Driver_Group_Summary", group_summary)
add_sheet("Variable_Summary", var_summary)
add_sheet("Top8_Lagged_Features", top_features)
add_sheet("All_Feature_Importance", imp_df)

xlsx_path <- file.path(excel_dir, "Eastern_Turkiye_Stage6_Variable_Importance.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
readr::write_csv(group_summary, file.path(excel_dir, "Stage6_Driver_Group_Summary.csv"))

# ------------------------------------------------------------------------------
# 6. Academic English Figures (New Windows + 300 DPI PNG)
# ------------------------------------------------------------------------------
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

driver_colors <- c(
  "Precipitation"     = "#2B8CBE",
  "Relative Humidity" = "#1B9E77",
  "Temperature"       = "#D95F02"
)

p_group <- ggplot(group_summary, aes(x = model, y = Total_Share_Pct, fill = driver_group)) +
  geom_col(position = "stack", color = "grey25", width = 0.65) +
  scale_fill_manual(values = driver_colors) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Relative Contribution of Meteorological Driver Groups to SPI Prediction",
    subtitle = "Normalized importance share (%) ??? Exogenous models (no SPI autocorrelation lags)",
    x = "Algorithm", y = "Contribution Share (%)", fill = "Driver Group"
  )

p_var <- ggplot(var_summary, aes(x = reorder(var_name, Total_Share_Pct), y = Total_Share_Pct, fill = driver_group)) +
  geom_col(color = "grey25", width = 0.65) +
  coord_flip() +
  scale_fill_manual(values = driver_colors) +
  facet_grid(target + model ~ province) +
  theme_acad() +
  labs(
    title = "Importance of Individual Meteorological Variables by Province and Model",
    x = "Meteorological Variable", y = "Normalized Importance (%)", fill = "Driver Group"
  )

p_top <- top_features %>%
  dplyr::filter(.data$model == "Random Forest") %>%
  ggplot(aes(x = reorder(feature, norm_pct), y = norm_pct, fill = driver_group)) +
  geom_col(color = "grey25") +
  coord_flip() +
  scale_fill_manual(values = driver_colors) +
  facet_grid(target ~ province, scales = "free_y") +
  theme_acad() +
  labs(
    title = "Top 8 Lagged Meteorological Predictors (Random Forest, %IncMSE Share)",
    x = "Lagged Predictor", y = "Normalized Importance (%)", fill = "Driver Group"
  )

if (interactive()) {
  dev.new(); print(p_group)
  dev.new(); print(p_var)
  dev.new(); print(p_top)
}

ggsave(file.path(fig_dir, "Fig1_Driver_Group_Share_EN.png"),  p_group, width = 11, height = 6.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig2_Variable_Importance_EN.png"), p_var,   width = 12, height = 9,   dpi = 300)
ggsave(file.path(fig_dir, "Fig3_Top8_RF_Lags_EN.png"),        p_top,   width = 12, height = 7.5, dpi = 300)

message("Stage 6 completed! New folder: ", out_root)
message("Excel workbook: ", xlsx_path)
message("Figures folder: ", fig_dir)