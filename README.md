
# Machine Learning-Based Meteorological Drought Prediction in Eastern Türkiye (1981–2025)

## 1. Overview

This study aims to predict meteorological drought conditions in Van, Bitlis, and Hakkâri provinces in Eastern Türkiye using machine learning algorithms.

Monthly meteorological data obtained from NASA POWER will be analysed to identify drought characteristics and evaluate the predictive performance of different machine learning models.

The study focuses on the application of Random Forest, XGBoost, and Support Vector Regression (SVR) for meteorological drought prediction.

## 2. Study Area

The research covers three provinces in Eastern Türkiye:

- Van
- Bitlis
- Hakkâri

## 3. Study Period and Data

**Study period:** 1981–2025

**Temporal resolution:** Monthly

**Data source:** NASA POWER

### Meteorological Variables

| Variable | Description |
|---|---|
| T2M | Mean air temperature |
| T2M_MAX | Maximum air temperature |
| T2M_MIN | Minimum air temperature |
| PRECTOTCORR | Corrected precipitation |
| RH2M | Relative humidity |

## 4. Drought Indices

Meteorological drought conditions will be evaluated using:

- Standardized Precipitation Index (SPI-3)
- Standardized Precipitation Index (SPI-12)

These indices will represent short-term and long-term meteorological drought variability.

## 5. Machine Learning Methods

Three machine learning algorithms will be applied:

1. Random Forest (RF)
2. Extreme Gradient Boosting (XGBoost)
3. Support Vector Regression (SVR)

The models will be trained using historical meteorological observations to predict subsequent drought index values.

## 6. Model Evaluation

Model performance will be assessed using:

- Root Mean Square Error (RMSE)
- Mean Absolute Error (MAE)
- Coefficient of Determination (R²)

A chronological training and testing strategy will be applied to prevent information leakage.

## 7. Feature Importance

Feature importance analysis will be conducted to identify the meteorological variables that contribute most to drought prediction.

The results will help explain the relationships between meteorological conditions and drought variability.

## 8. Expected Results

The study is expected to provide:

- SPI-3 and SPI-12 drought assessments.
- Machine learning-based drought predictions.
- Comparative evaluation of prediction algorithms.
- Identification of influential meteorological variables.
- Assessment of differences among the three provinces.

## 9. Software and Packages

All analyses will be performed using the R programming language.

Main R packages:

`nasapower`, `dplyr`, `ggplot2`, `SPEI`, `randomForest`, `xgboost`, `e1071`, `caret`.

## 10. Research Significance

This research will contribute to the application of machine learning techniques in meteorological drought prediction in Eastern Türkiye.

By comparing different algorithms, the study aims to identify reliable approaches for understanding and predicting drought variability across different climatic environments.

## 11. Author

**Prepared by:** Ahmet Solmaz

**Research Fields:** Geography | Climatology | Hydroclimatology | Machine Learning

---

*This repository documents an R-based scientific research project.*
