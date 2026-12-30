# ==============================================================================
# Stage 4 (Fixed): Machine Learning Models for Meteorological Drought Prediction
# Fix: Explicit .data$model filtering, safe bind_rows, zero-variance guard
# ==============================================================================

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

# 1. New output folder (Windows / OneDrive safe)
folder_tag <- paste0("Eastern_Turkiye_ML_Stage4_", format(Sys.time(), "%Y%m%d_%H%M%S"))

parent_dir <- if (interactive()) {
  sel <- tryCatch(
    choose.dir(default = getwd(), caption = "Select parent folder for new Stage 4 output"),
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

# 2. NASA POWER download (1981-2025) & SPI-3 / SPI-12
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

# 3. Leakage-free lagged features
lag_vars <- c("T2M", "T2M_MAX", "T2M_MIN", "PREC_TOTAL_MM", "RH2M", "SPI_3", "SPI_12")

panel_feat <- panel_spi %>%
  dplyr::group_by(province) %>%
  dplyr::arrange(date, .by_group = TRUE) %>%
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

eval_metrics <- function(obs, pred) {
  ok   <- !is.na(obs) & !is.na(pred)
  obs  <- obs[ok]
  pred <- pred[ok]
  rmse <- sqrt(mean((obs - pred)^2))
  mae  <- mean(abs(obs - pred))
  ssr  <- sum((obs - pred)^2)
  sst  <- sum((obs - mean(obs))^2)
  r2   <- if (sst > 0) 1 - ssr / sst else NA_real_
  tibble::tibble(RMSE = round(rmse, 4), MAE = round(mae, 4), R2 = round(r2, 4))
}

# 4. Per-province ML training (RF, XGBoost, SVR)
targets      <- c("SPI_3", "SPI_12")
metrics_all  <- list()
preds_all    <- list()
imp_all      <- list()
province_wbs <- list()

for (prov in provinces$province) {
  message(sprintf("Training ML models (RF, XGBoost, SVR) for %s...", prov))
  df_prov <- panel_feat %>% dplyr::filter(.data$province == prov)
  
  prov_metrics <- list()
  prov_preds   <- list()
  prov_imp     <- list()
  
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
    
    # (a) Random Forest
    set.seed(42)
    rf_fit  <- randomForest::randomForest(x = x_train, y = y_train, ntree = 500, importance = TRUE)
    rf_pred <- as.numeric(predict(rf_fit, newdata = x_test))
    
    rf_imp <- randomForest::importance(rf_fit, type = 1)
    rf_imp_tbl <- tibble::tibble(
      province   = as.character(prov),
      target     = as.character(tgt),
      model      = "Random Forest",
      metric     = "%IncMSE",
      feature    = rownames(rf_imp),
      importance = as.numeric(rf_imp[, 1])
    )
    prov_imp[[length(prov_imp) + 1]] <- rf_imp_tbl
    imp_all[[length(imp_all) + 1]]   <- rf_imp_tbl
    
    # (b) XGBoost
    set.seed(42)
    dtrain  <- xgboost::xgb.DMatrix(data = as.matrix(x_train), label = y_train)
    dtest   <- xgboost::xgb.DMatrix(data = as.matrix(x_test),  label = y_test)
    xgb_fit <- xgboost::xgb.train(
      params = list(
        objective        = "reg:squarederror",
        eta              = 0.05,
        max_depth        = 4,
        subsample        = 0.8,
        colsample_bytree = 0.8
      ),
      data    = dtrain,
      nrounds = 250,
      verbose = 0
    )
    xgb_pred <- as.numeric(predict(xgb_fit, newdata = dtest))
    
    xgb_imp <- xgboost::xgb.importance(model = xgb_fit)
    if (!is.null(xgb_imp) && nrow(xgb_imp) > 0) {
      xgb_imp_tbl <- tibble::tibble(
        province   = as.character(prov),
        target     = as.character(tgt),
        model      = "XGBoost",
        metric     = "Gain",
        feature    = as.character(xgb_imp$Feature),
        importance = as.numeric(xgb_imp$Gain)
      )
      prov_imp[[length(prov_imp) + 1]] <- xgb_imp_tbl
      imp_all[[length(imp_all) + 1]]   <- xgb_imp_tbl
    }
    
    # (c) SVR
    svr_fit  <- e1071::svm(x = x_train, y = y_train, kernel = "radial", cost = 1, scale = TRUE)
    svr_pred <- as.numeric(predict(svr_fit, newdata = x_test))
    
    for (m in list(
      list(name = "Random Forest", pred = rf_pred),
      list(name = "XGBoost",       pred = xgb_pred),
      list(name = "SVR",           pred = svr_pred)
    )) {
      sc <- eval_metrics(y_test, m$pred)
      m_row <- tibble::tibble(
        province = prov, target = tgt, model = m$name,
        n_train = nrow(train_df), n_test = nrow(test_df),
        RMSE = sc$RMSE, MAE = sc$MAE, R2 = sc$R2
      )
      prov_metrics[[length(prov_metrics) + 1]] <- m_row
      metrics_all[[length(metrics_all) + 1]]   <- m_row
    }
    
    p_tbl <- tibble::tibble(
      province = prov, target = tgt, date = test_df$date, YEAR = test_df$YEAR,
      Observed = y_test, RF_Pred = rf_pred, XGB_Pred = xgb_pred, SVR_Pred = svr_pred
    )
    prov_preds[[length(prov_preds) + 1]] <- p_tbl
    preds_all[[length(preds_all) + 1]]   <- p_tbl
  }
  
  province_wbs[[prov]] <- list(
    metrics = dplyr::bind_rows(prov_metrics),
    preds   = dplyr::bind_rows(prov_preds),
    imp     = dplyr::bind_rows(prov_imp)
  )
}

metrics_df <- dplyr::bind_rows(metrics_all)
preds_df   <- dplyr::bind_rows(preds_all)
imp_df     <- dplyr::bind_rows(imp_all)

# 5. Export Excel Workbook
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

add_sheet("Metrics_All_Provinces", metrics_df)
add_sheet("Predictions_All_Provinces", preds_df)
add_sheet("Feature_Importance_All", imp_df)

for (prov in names(province_wbs)) {
  add_sheet(paste0(prov, "_Metrics"), province_wbs[[prov]]$metrics)
  add_sheet(paste0(prov, "_Preds"),   province_wbs[[prov]]$preds)
  add_sheet(paste0(prov, "_Imp"),     province_wbs[[prov]]$imp)
}

xlsx_path <- file.path(excel_dir, "Eastern_Turkiye_Stage4_ML_Results.xlsx")
openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
readr::write_csv(metrics_df, file.path(excel_dir, "Stage4_Metrics_Summary.csv"))

# 6. Academic English Figures (New Windows + 300 DPI PNG)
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

p_rmse <- ggplot(metrics_df, aes(x = model, y = RMSE, fill = model)) +
  geom_col(width = 0.65, color = "grey25", show.legend = FALSE) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Test-Period RMSE Comparison Across ML Models (2017-2025)",
    subtitle = "Separate province-level models: Random Forest, XGBoost, and SVR",
    x = "Algorithm", y = "RMSE (SPI Units)"
  )

p_r2 <- ggplot(metrics_df, aes(x = model, y = R2, fill = model)) +
  geom_col(width = 0.65, color = "grey25", show.legend = FALSE) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Test-Period Coefficient of Determination (R??) by Province",
    subtitle = "Chronological holdout evaluation (Train: 1981-2016, Test: 2017-2025)",
    x = "Algorithm", y = "R??"
  )

preds_long <- preds_df %>%
  tidyr::pivot_longer(
    cols = c(Observed, RF_Pred, XGB_Pred, SVR_Pred),
    names_to = "Series", values_to = "Value"
  )

p_ts <- ggplot(preds_long, aes(x = date, y = Value, color = Series, linetype = Series)) +
  geom_line(linewidth = 0.7) +
  scale_linetype_manual(values = c(
    Observed = "solid", RF_Pred = "dashed", XGB_Pred = "dotdash", SVR_Pred = "dotted"
  )) +
  facet_grid(target ~ province) +
  theme_acad() +
  labs(
    title = "Observed vs. Predicted SPI Trajectories (Test Period: 2017-2025)",
    x = "Date", y = "SPI Value", color = NULL, linetype = NULL
  )

top_rf_imp <- imp_df %>%
  dplyr::filter(.data$model == "Random Forest") %>%
  dplyr::group_by(.data$province, .data$target, .data$feature) %>%
  dplyr::summarise(importance = mean(.data$importance, na.rm = TRUE), .groups = "drop") %>%
  dplyr::group_by(.data$province, .data$target) %>%
  dplyr::slice_max(order_by = .data$importance, n = 6, with_ties = FALSE) %>%
  dplyr::ungroup()

p_imp <- ggplot(top_rf_imp, aes(x = reorder(feature, importance), y = importance, fill = target)) +
  geom_col(color = "grey25", show.legend = FALSE) +
  coord_flip() +
  facet_grid(target ~ province, scales = "free_y") +
  theme_acad() +
  labs(
    title = "Top 6 Random Forest Predictors (%IncMSE) by Province",
    x = "Lagged Predictor", y = "%IncMSE"
  )

if (interactive()) {
  dev.new(); print(p_rmse)
  dev.new(); print(p_r2)
  dev.new(); print(p_ts)
  dev.new(); print(p_imp)
}

ggsave(file.path(fig_dir, "Fig1_ML_RMSE_Comparison_EN.png"),     p_rmse, width = 11, height = 6.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig2_ML_R2_Comparison_EN.png"),       p_r2,   width = 11, height = 6.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig3_ML_SPI_Predictions_EN.png"),      p_ts,   width = 13, height = 7.5, dpi = 300)
ggsave(file.path(fig_dir, "Fig4_RF_Feature_Importance_EN.png"), p_imp,  width = 12, height = 7.5, dpi = 300)

message("Stage 4 (Fixed) completed! New folder: ", out_root)
message("Excel output: ", xlsx_path)
message("Figures folder: ", fig_dir)