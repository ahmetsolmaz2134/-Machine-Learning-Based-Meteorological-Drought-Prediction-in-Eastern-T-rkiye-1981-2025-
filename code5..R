# ==============================================================================
# Stage 5: Model Performance Evaluation & Comparison (RMSE, MAE, R2)
# Models: Random Forest, XGBoost, SVR | Provinces: Van, Bitlis, Hakkari
# Self-contained: Downloads NASA POWER (1981-2025), computes SPI-3 & SPI-12
# ==============================================================================

rm(list = ls())

required_pkgs <- c(
  "nasapower", "dplyr", "tidyr", "purrr", "lubridate", "SPEI",
  "randomForest", "xgboost", "e1071", "ggplot2", "openxlsx", "readr"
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
})

# ------------------------------------------------------------------------------
# 1. Create New Output Folder (Windows / OneDrive safe)
# ------------------------------------------------------------------------------
folder_tag <- paste0("Eastern_Turkiye_Eval_Stage5_", format(Sys.time(), "%Y%m%d_%H%M%S"))

parent_dir <- if (interactive()) {
  sel <- tryCatch(
    choose.dir(default = getwd(), caption = "Select parent folder for new Stage 5 output"),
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
# 2. NASA POWER Monthly Download (1981-2025) & SPI-3 / SPI-12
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
      SPI_3  = spi3,
      SPI_12 = spi12,
      sin_m  = sin(2 * pi * month / 12),
      cos_m  = cos(2 * pi * month / 12)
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

predictor_cols <- setdiff(
  names(panel_feat),
  c("province", "lon", "lat", "date", "YEAR", "month", "days_in_month",
    "T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR", "PREC_TOTAL_MM", "RH2M",
    "SPI_3", "SPI_12")
)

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
# 4. Train & Evaluate RF, XGBoost, SVR (Chronological Holdout: 2017-2025)
# ------------------------------------------------------------------------------
targets     <- c("SPI_3", "SPI_12")
metrics_all <- list()
preds_all   <- list()
wilcox_all  <- list()

for (prov in provinces$province) {
  df_prov <- panel_feat %>% dplyr::filter(.data$province == prov)
  
  for (tgt in targets) {
    df_model <- df_prov %>%
      dplyr::mutate(target_y = .data[[tgt]]) %>%
      dplyr::select(province, date, YEAR, month, target_y, dplyr::all_of(predictor_cols)) %>%
      tidyr::drop_na()
    
    train_df <- df_model %>% dplyr::filter(.data$YEAR <= 2016)
    test_df  <- df_model %>% dplyr::filter(.data$YEAR >= 2017)
    
    x_train <- train_df %>% dplyr::select(dplyr::all_of(predictor_cols))
    y_train <- train_df$target_y
    x_test  <- test_df  %>% dplyr::select(dplyr::all_of(predictor_cols))
    y_test  <- test_df$target_y
    
    nzv <- vapply(x_train, function(col) stats::sd(col, na.rm = TRUE) > 0, logical(1))
    x_train <- x_train[, nzv, drop = FALSE]
    x_test  <- x_test[,  nzv, drop = FALSE]
    
    # Random Forest
    set.seed(42)
    rf_fit  <- randomForest::randomForest(x = x_train, y = y_train, ntree = 500, importance = FALSE)
    rf_pred <- as.numeric(predict(rf_fit, newdata = x_test))
    
    # XGBoost
    set.seed(42)
    dtrain  <- xgboost::xgb.DMatrix(data = as.matrix(x_train), label = y_train)
    dtest   <- xgboost::xgb.DMatrix(data = as.matrix(x_test),  label = y_test)
    xgb_fit <- xgboost::xgb.train(
      params = list(
        objective = "reg:squarederror", eta = 0.05, max_depth = 4,
        subsample = 0.8, colsample_bytree = 0.8
      ),
      data = dtrain, nrounds = 250, verbose = 0
    )
    xgb_pred <- as.numeric(predict(xgb_fit, newdata = dtest))
    
    # SVR
    svr_fit  <- e1071::svm(x = x_train, y = y_train, kernel = "radial", cost = 1, scale = TRUE)
    svr_pred <- as.numeric(predict(svr_fit, newdata = x_test))
    
    pred_map <- list("Random Forest" = rf_pred, "XGBoost" = xgb_pred, "SVR" = svr_pred)
    
    for (m_name in names(pred_map)) {
      sc <- calc_metrics(y_test, pred_map[[m_name]])
      metrics_all[[length(metrics_all) + 1]] <- tibble::tibble(
        province = prov, target = tgt, model = m_name,
        n_test = length(y_test), RMSE = sc$RMSE, MAE = sc$MAE, R2 = sc$R2
      )
    }
    
    # Paired Wilcoxon test on absolute errors (model comparisons)
    ae_rf  <- abs(y_test - rf_pred)
    ae_xgb <- abs(y_test - xgb_pred)
    ae_svr <- abs(y_test - svr_pred)
    
    pairs <- list(
      c("Random Forest", "XGBoost"),
      c("Random Forest", "SVR"),
      c("XGBoost", "SVR")
    )
    ae_list <- list("Random Forest" = ae_rf, "XGBoost" = ae_xgb, "SVR" = ae_svr)
    
    for (pr in pairs) {
      wt <- suppressWarnings(stats::wilcox.test(ae_list[[pr[1]]], ae_list[[pr[2]]], paired = TRUE))
      wilcox_all[[length(wilcox_all) + 1]] <- tibble::tibble(
        province = prov, target = tgt,
        model_A = pr[1], model_B = pr[2],
        p_value = round(wt$p.value, 4),
        sig_05  = wt$p.value < 0.05
      )
    }
    
    preds_all[[length(preds_all) + 1]] <- tibble::tibble(
      province = prov, target = tgt, date = test_df$date, YEAR = test_df$YEAR,
      Observed = y_test, RF_Pred = rf_pred, XGB_Pred = xgb_pred, SVR_Pred = svr_pred
    )
  }
}

metrics_df <- dplyr::bind_rows(metrics_all)
preds_df   <- dplyr::bind_rows(preds_all)
wilcox_df  <- dplyr::bind_rows(wilcox_all)

# ------------------------------------------------------------------------------
# 5. Ranking & Best Model Comparison Tables
# ------------------------------------------------------------------------------
ranked_df <- metrics_df %>%
  dplyr::group_by(.data$province, .data$target) %>%
  dplyr::mutate(
    Rank_RMSE = rank(.data$RMSE, ties.method = "min"),
    Rank_MAE  = rank(.data$MAE,  ties.method = "min"),
    Rank_R2   = rank(-.data$R2,  ties.method = "min"),
    Delta_RMSE_vs_Best = round(.data$RMSE - min(.data$RMSE), 4)
  ) %>%
  dplyr::ungroup() %>%
  dplyr::arrange(.data$province, .data$target, .data$Rank_RMSE)

best_models_df <- ranked_df %>%
  dplyr::filter(.data$Rank_RMSE == 1) %>%
  dplyr::select(province, target, Best_Model = model, RMSE, MAE, R2)

overall_model_avg <- metrics_df %>%
  dplyr::group_by(.data$target, .data$model) %>%
  dplyr::summarise(
    Mean_RMSE = round(mean(.data$RMSE), 4),
    Mean_MAE  = round(mean(.data$MAE), 4),
    Mean_R2   = round(mean(.data$R2), 4),
    .groups = "drop"
  ) %>%
  dplyr::arrange(.data$target, .data$Mean_RMSE)

# ------------------------------------------------------------------------------
# 6. Export Excel Workbook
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

add_sheet("Best_Models_Summary", best_models_df)
add_sheet("Overall_Model_Avg", overall_model_avg)
add_sheet("Ranked_Metrics", ranked_df)
add_sheet("Wilcoxon_AE_Tests", wilcox_df)
add_sheet("Test_Predictions", preds_df)

xlsx_path <- file.path(excel_dir, "Eastern_Turkiye_Stage5_Evaluation.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
readr::write_csv(ranked_df, file.path(excel_dir, "Stage5_Ranked_Metrics.csv"))

# ------------------------------------------------------------------------------
# 7. Academic English Figures (New Windows + 300 DPI PNG)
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

metrics_long <- metrics_df %>%
  tidyr::pivot_longer(cols = c(RMSE, MAE, R2), names_to = "Metric", values_to = "Value") %>%
  dplyr::mutate(Metric = factor(.data$Metric, levels = c("RMSE", "MAE", "R2")))

p_multi <- ggplot(metrics_long, aes(x = model, y = Value, fill = model)) +
  geom_col(width = 0.65, color = "grey25", show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.3f", Value)), vjust = -0.35, size = 2.8) +
  facet_grid(Metric ~ province + target, scales = "free_y") +
  theme_acad() +
  theme(axis.text.x = element_text(angle = 20, hjust = 1)) +
  labs(
    title = "Multi-Metric Model Comparison (RMSE, MAE, R??) ??? Test Period 2017-2025",
    subtitle = "Lower RMSE/MAE and higher R?? indicate stronger drought forecasting skill",
    x = NULL, y = "Metric Value"
  )

p_delta <- ggplot(ranked_df, aes(x = province, y = Delta_RMSE_vs_Best, fill = model)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.65, color = "grey25") +
  facet_wrap(~target, nrow = 1) +
  theme_acad() +
  labs(
    title = "RMSE Gap Relative to Best-Performing Model by Province",
    subtitle = "0.000 indicates the top-ranked algorithm for each province and horizon",
    x = "Province", y = "Delta RMSE (SPI Units)", fill = "Model"
  )

p_scatter <- preds_df %>%
  tidyr::pivot_longer(
    cols = c(RF_Pred, XGB_Pred, SVR_Pred),
    names_to = "Model", values_to = "Predicted"
  ) %>%
  ggplot(aes(x = Observed, y = Predicted, color = Model)) +
  geom_point(alpha = 0.55, size = 1.6) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "black", linewidth = 0.7) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Observed vs. Predicted SPI Scatter Evaluation (2017-2025)",
    subtitle = "Dashed 1:1 line represents ideal forecast agreement",
    x = "Observed SPI", y = "Predicted SPI", color = NULL
  )

if (interactive()) {
  dev.new(); print(p_multi)
  dev.new(); print(p_delta)
  dev.new(); print(p_scatter)
}

ggsave(file.path(fig_dir, "Fig1_MultiMetric_Comparison_EN.png"), p_multi,   width = 14, height = 8.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig2_Delta_RMSE_ByProvince_EN.png"),  p_delta,   width = 11, height = 5.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig3_Observed_vs_Predicted_EN.png"),  p_scatter, width = 12, height = 7.5, dpi = 300)

message("Stage 5 completed! New folder: ", out_root)
message("Excel workbook: ", xlsx_path)
message("Figures folder: ", fig_dir)