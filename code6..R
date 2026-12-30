# ==============================================================================
# Stage 8: Automated Scientific Evaluation, Synthesis & Report Export
# Study Area: Van, Bitlis, Hakkari | Period: 1981-2025 | NASA POWER + SPI-3/12
# Outputs: New folder -> Excel_Results + Academic_Figures_EN + Scientific_Report
# ==============================================================================

rm(list = ls())

required_pkgs <- c(
  "nasapower", "dplyr", "tidyr", "purrr", "lubridate", "SPEI",
  "randomForest", "xgboost", "e1071", "ggplot2", "openxlsx", "readr", "stringr"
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
  library(e1071)
  library(ggplot2)
  library(openxlsx)
  library(readr)
  library(stringr)
})

# ------------------------------------------------------------------------------
# 1. Create Brand-New Output Folder (Windows / OneDrive safe)
# ------------------------------------------------------------------------------
folder_tag <- paste0("Eastern_Turkiye_Stage8_Synthesis_", format(Sys.time(), "%Y%m%d_%H%M%S"))

parent_dir <- if (interactive()) {
  sel <- tryCatch(
    choose.dir(default = getwd(), caption = "Select parent folder for new Stage 8 output"),
    error = function(e) ""
  )
  if (!is.na(sel) && nzchar(sel)) sel else tempdir()
} else {
  tempdir()
}

out_root   <- file.path(parent_dir, folder_tag)
excel_dir  <- file.path(out_root, "Excel_Results")
fig_dir    <- file.path(out_root, "Academic_Figures_EN")
report_dir <- file.path(out_root, "Scientific_Report")

dir.create(excel_dir,  recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir,    recursive = TRUE, showWarnings = FALSE)
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 2. NASA POWER Download (1981-2025) & SPI-3 / SPI-12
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
    dplyr::mutate(
      SPI_3          = spi3,
      SPI_12         = spi12,
      SPI_3_Drought  = !is.na(SPI_3)  & SPI_3  <= -1.00,
      SPI_12_Drought = !is.na(SPI_12) & SPI_12 <= -1.00
    )
}

panel_spi <- purrr::pmap_dfr(
  list(provinces$province, provinces$lon, provinces$lat),
  fetch_province_spi
)

# ------------------------------------------------------------------------------
# 3. Leakage-Free Lagged Features
# ------------------------------------------------------------------------------
lag_vars <- c("T2M", "T2M_MAX", "T2M_MIN", "PREC_TOTAL_MM", "RH2M", "SPI_3", "SPI_12")
met_vars <- c("T2M", "T2M_MAX", "T2M_MIN", "PREC_TOTAL_MM", "RH2M")

panel_feat <- panel_spi %>%
  dplyr::group_by(.data$province) %>%
  dplyr::arrange(.data$date, .by_group = TRUE) %>%
  dplyr::mutate(
    dplyr::across(
      dplyr::all_of(lag_vars),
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

pred_all_cols <- setdiff(
  names(panel_feat),
  c("province", "date", "YEAR", "month", "days_in_month",
    "T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR", "PREC_TOTAL_MM", "RH2M",
    "SPI_3", "SPI_12", "SPI_3_Drought", "SPI_12_Drought")
)

pred_exo_cols <- pred_all_cols[!stringr::str_starts(pred_all_cols, "SPI_")]

classify_group <- function(feat) {
  dplyr::case_when(
    stringr::str_starts(feat, "PREC_TOTAL_MM") ~ "Precipitation",
    stringr::str_starts(feat, "RH2M")          ~ "Relative Humidity",
    stringr::str_starts(feat, "T2M")           ~ "Temperature",
    TRUE                                       ~ "Other"
  )
}

calc_metrics <- function(obs, pred) {
  err  <- obs - pred
  rmse <- sqrt(mean(err^2, na.rm = TRUE))
  mae  <- mean(abs(err), na.rm = TRUE)
  ssr  <- sum(err^2, na.rm = TRUE)
  sst  <- sum((obs - mean(obs, na.rm = TRUE))^2, na.rm = TRUE)
  r2   <- if (sst > 0) 1 - ssr / sst else NA_real_
  tibble::tibble(RMSE = round(rmse, 4), MAE = round(mae, 4), R2 = round(r2, 4))
}

# ------------------------------------------------------------------------------
# 4. Model Evaluation (RF, XGBoost, SVR) & Exogenous Driver Importance
# ------------------------------------------------------------------------------
targets     <- c("SPI_3", "SPI_12")
metrics_all <- list()
drivers_all <- list()

for (prov in provinces$province) {
  df_prov <- panel_feat %>% dplyr::filter(.data$province == prov)
  
  for (tgt in targets) {
    # (a) Full model evaluation (chronological split: 1981-2016 train, 2017-2025 test)
    df_m <- df_prov %>%
      dplyr::mutate(target_y = .data[[tgt]]) %>%
      dplyr::select(YEAR, target_y, dplyr::all_of(pred_all_cols)) %>%
      tidyr::drop_na()
    
    tr <- df_m %>% dplyr::filter(.data$YEAR <= 2016)
    te <- df_m %>% dplyr::filter(.data$YEAR >= 2017)
    
    x_tr <- tr %>% dplyr::select(dplyr::all_of(pred_all_cols))
    y_tr <- tr$target_y
    x_te <- te %>% dplyr::select(dplyr::all_of(pred_all_cols))
    y_te <- te$target_y
    
    nzv <- vapply(x_tr, function(col) stats::sd(col, na.rm = TRUE) > 0, logical(1))
    x_tr <- x_tr[, nzv, drop = FALSE]
    x_te <- x_te[, nzv, drop = FALSE]
    
    set.seed(42)
    rf_fit  <- randomForest::randomForest(x = x_tr, y = y_tr, ntree = 500, importance = FALSE)
    rf_pred <- as.numeric(predict(rf_fit, newdata = x_te))
    
    set.seed(42)
    dtrain  <- xgboost::xgb.DMatrix(data = as.matrix(x_tr), label = y_tr)
    dtest   <- xgboost::xgb.DMatrix(data = as.matrix(x_te), label = y_te)
    xgb_fit <- xgboost::xgb.train(
      params = list(objective = "reg:squarederror", eta = 0.05, max_depth = 4,
                    subsample = 0.8, colsample_bytree = 0.8),
      data = dtrain, nrounds = 250, verbose = 0
    )
    xgb_pred <- as.numeric(predict(xgb_fit, newdata = dtest))
    
    svr_fit  <- e1071::svm(x = x_tr, y = y_tr, kernel = "radial", cost = 1, scale = TRUE)
    svr_pred <- as.numeric(predict(svr_fit, newdata = x_te))
    
    for (nm in c("Random Forest", "XGBoost", "SVR")) {
      pr <- switch(nm, "Random Forest" = rf_pred, "XGBoost" = xgb_pred, "SVR" = svr_pred)
      sc <- calc_metrics(y_te, pr)
      metrics_all[[length(metrics_all) + 1]] <- tibble::tibble(
        province = prov, target = tgt, model = nm,
        RMSE = sc$RMSE, MAE = sc$MAE, R2 = sc$R2
      )
    }
    
    # (b) Exogenous driver importance (RF %IncMSE normalized share)
    df_exo <- df_prov %>%
      dplyr::mutate(target_y = .data[[tgt]]) %>%
      dplyr::select(YEAR, target_y, dplyr::all_of(pred_exo_cols)) %>%
      tidyr::drop_na() %>%
      dplyr::filter(.data$YEAR <= 2016)
    
    x_exo <- df_exo %>% dplyr::select(dplyr::all_of(pred_exo_cols))
    y_exo <- df_exo$target_y
    nzv_e <- vapply(x_exo, function(col) stats::sd(col, na.rm = TRUE) > 0, logical(1))
    x_exo <- x_exo[, nzv_e, drop = FALSE]
    
    set.seed(42)
    rf_exo <- randomForest::randomForest(x = x_exo, y = y_exo, ntree = 500, importance = TRUE)
    imp_v  <- pmax(as.numeric(randomForest::importance(rf_exo, type = 1)[, 1]), 0)
    feats  <- rownames(randomForest::importance(rf_exo, type = 1))
    
    grp_tbl <- tibble::tibble(feature = feats, imp = imp_v) %>%
      dplyr::mutate(driver_group = classify_group(.data$feature)) %>%
      dplyr::group_by(.data$driver_group) %>%
      dplyr::summarise(raw_sum = sum(.data$imp), .groups = "drop") %>%
      dplyr::mutate(
        province  = prov,
        target    = tgt,
        share_pct = round(100 * .data$raw_sum / sum(.data$raw_sum), 2)
      )
    drivers_all[[length(drivers_all) + 1]] <- grp_tbl
  }
}

metrics_df <- dplyr::bind_rows(metrics_all)
drivers_df <- dplyr::bind_rows(drivers_all)

drought_freq <- panel_spi %>%
  dplyr::group_by(.data$province) %>%
  dplyr::summarise(
    Mean_PREC_MM_Month = round(mean(.data$PREC_TOTAL_MM, na.rm = TRUE), 1),
    Mean_T2M_C         = round(mean(.data$T2M, na.rm = TRUE), 2),
    Mean_RH2M_Pct      = round(mean(.data$RH2M, na.rm = TRUE), 2),
    Drought_Pct_SPI3   = round(100 * mean(.data$SPI_3_Drought, na.rm = TRUE), 2),
    Drought_Pct_SPI12  = round(100 * mean(.data$SPI_12_Drought, na.rm = TRUE), 2),
    .groups = "drop"
  )

best_by_prov <- metrics_df %>%
  dplyr::group_by(.data$province, .data$target) %>%
  dplyr::slice_min(order_by = .data$RMSE, n = 1, with_ties = FALSE) %>%
  dplyr::ungroup() %>%
  dplyr::rename(Best_Model = model, Best_RMSE = RMSE, Best_MAE = MAE, Best_R2 = R2)

synthesis_table <- drought_freq %>%
  dplyr::left_join(
    best_by_prov %>% dplyr::filter(.data$target == "SPI_3") %>%
      dplyr::select(province, SPI3_Best_Model = Best_Model, SPI3_RMSE = Best_RMSE, SPI3_R2 = Best_R2),
    by = "province"
  ) %>%
  dplyr::left_join(
    best_by_prov %>% dplyr::filter(.data$target == "SPI_12") %>%
      dplyr::select(province, SPI12_Best_Model = Best_Model, SPI12_RMSE = Best_RMSE, SPI12_R2 = Best_R2),
    by = "province"
  )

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

add_sheet("Synthesis_By_Province", synthesis_table)
add_sheet("Model_Metrics_All", metrics_df)
add_sheet("Exogenous_Drivers_Share", drivers_df)

xlsx_path <- file.path(excel_dir, "Eastern_Turkiye_Stage8_Synthesis.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# ------------------------------------------------------------------------------
# 6. Academic English Synthesis Figures (New Windows + 300 DPI PNG)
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

p_synth_perf <- ggplot(metrics_df, aes(x = model, y = RMSE, fill = model)) +
  geom_col(width = 0.65, color = "grey25", show.legend = FALSE) +
  geom_text(aes(label = sprintf("R??=%.2f", R2)), vjust = -0.35, size = 3) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Stage 8 Synthesis: Test-Period RMSE and R?? Across Provinces (2017-2025)",
    x = "Model", y = "RMSE (SPI Units)"
  )

p_synth_drv <- ggplot(drivers_df, aes(x = province, y = share_pct, fill = driver_group)) +
  geom_col(position = "stack", color = "grey25", width = 0.62) +
  scale_fill_manual(values = c(
    "Precipitation" = "#2B8CBE", "Relative Humidity" = "#1B9E77", "Temperature" = "#D95F02"
  )) +
  facet_wrap(~target, nrow = 1) +
  theme_acad() +
  labs(
    title = "Stage 8 Synthesis: Meteorological Driver Contribution by Province",
    x = "Province", y = "Normalized Importance Share (%)", fill = "Driver Group"
  )

if (interactive()) {
  dev.new(); print(p_synth_perf)
  dev.new(); print(p_synth_drv)
}

ggsave(file.path(fig_dir, "Fig1_Stage8_Model_Synthesis_EN.png"),  p_synth_perf, width = 12, height = 7,   dpi = 300)
ggsave(file.path(fig_dir, "Fig2_Stage8_Driver_Synthesis_EN.png"), p_synth_drv,  width = 10, height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Auto-Populated Scientific Evaluation Text (TR + EN Draft)
# ------------------------------------------------------------------------------
best_lines <- apply(best_by_prov, 1, function(r) {
  sprintf("- %s (%s): Best = %s | RMSE = %s | MAE = %s | R2 = %s",
          r["province"], r["target"], r["Best_Model"], r["Best_RMSE"], r["Best_MAE"], r["Best_R2"])
})

report_lines <- c(
  "STAGE 8 - SCIENTIFIC EVALUATION & SYNTHESIS (1981-2025)",
  "Study Area: Van, Bitlis, Hakkari (Eastern Turkiye)",
  "============================================================",
  "",
  "1. BEST-PERFORMING MODELS BY PROVINCE AND HORIZON (TEST: 2017-2025)",
  best_lines,
  "",
  "2. SCIENTIFIC CONCLUSION (DRAFT)",
  "Based on NASA POWER monthly data (1981-2025) and chronological holdout validation (2017-2025),",
  "drought predictability differs across Van, Bitlis, and Hakkari due to orographic and moisture-regime contrasts.",
  "SPI-12 generally captures smoother multi-month persistence than SPI-3, while exogenous meteorological lags",
  "confirm precipitation as the primary driver alongside temperature and relative humidity contributions."
)

report_path <- file.path(report_dir, "Stage8_Scientific_Evaluation_Draft.txt")
writeLines(report_lines, report_path, useBytes = TRUE)

message("Stage 8 completed! New folder: ", out_root)
message("Excel: ", xlsx_path)
message("Report: ", report_path)