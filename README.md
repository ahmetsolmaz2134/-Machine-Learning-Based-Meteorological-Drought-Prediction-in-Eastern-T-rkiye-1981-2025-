# Machine Learning-Based Meteorological Drought Prediction in Eastern Türkiye (1981–2025)

### A Comparative Assessment of SPI-3 and SPI-12 Prediction Using Random Forest, XGBoost, and Support Vector Regression

**Author:** Ahmet Solmaz  
**Research Fields:** Geography | Climatology | Hydroclimatology | Machine Learning

---

## 1. Abstract

Meteorological drought is a major hydroclimatic hazard in Eastern Türkiye, where precipitation variability, temperature conditions, and atmospheric moisture influence the frequency and severity of dry periods. This study investigates the historical characteristics of meteorological drought and evaluates the predictive performance of machine learning algorithms in Van, Bitlis, and Hakkâri during 1981–2025.

Monthly meteorological data obtained from NASA POWER were used to calculate the Standardized Precipitation Index at 3-month (SPI-3) and 12-month (SPI-12) accumulation periods. Three machine learning algorithms—Random Forest (RF), Extreme Gradient Boosting (XGBoost), and Support Vector Regression (SVR)—were evaluated.

Model performance was assessed using Root Mean Square Error (RMSE), Mean Absolute Error (MAE), and the coefficient of determination (R²). Variable-importance analysis was also conducted to examine the relative contributions of precipitation, temperature, and relative humidity.

The results indicate that SPI-12 was generally predicted more accurately than SPI-3. XGBoost achieved the strongest overall performance for long-term drought prediction, with a mean RMSE of 0.3675 and an average R² of 0.8438. The strongest individual result was obtained for Van SPI-12, where XGBoost achieved an RMSE of 0.3065 and an R² of 0.9115.

These findings demonstrate the potential of machine learning approaches for modelling meteorological drought variability across contrasting climatic environments in Eastern Türkiye.

## 2. Research Objectives

The principal objectives are:

1. To evaluate meteorological drought variability in Van, Bitlis, and Hakkâri between 1981 and 2025.
2. To compare short-term and long-term drought characteristics using SPI-3 and SPI-12.
3. To evaluate the predictive performance of Random Forest, XGBoost, and SVR.
4. To identify the most suitable machine learning algorithm for each province and drought timescale.
5. To investigate the relative importance of precipitation, temperature, and relative humidity.
6. To examine differences in drought prediction performance among the three provinces.

## 3. Study Area

The study covers three provinces in Eastern Türkiye:

- Van
- Bitlis
- Hakkâri

These provinces represent different topographic and climatic conditions. Their geographical and climatic contrasts provide an appropriate setting for evaluating the spatial variability of meteorological drought and the transferability of machine learning approaches.

## 4. Study Period and Meteorological Data

The research covers the period 1981–2025 at monthly temporal resolution.

**Data source:** NASA Prediction of Worldwide Energy Resources (NASA POWER).

### 4.1. Meteorological Variables

| Variable | Description | Unit |
|---|---|---|
| T2M | Mean air temperature | °C |
| T2M_MAX | Maximum air temperature | °C |
| T2M_MIN | Minimum air temperature | °C |
| PREC_TOTAL_MM | Total precipitation | mm |
| RH2M | Relative humidity at 2 m | % |

The meteorological variables were used as explanatory predictors in the machine learning models.

## 5. Drought Indices

### 5.1. Standardized Precipitation Index (SPI-3)

SPI-3 represents short-term precipitation variability and is useful for identifying seasonal meteorological drought conditions.

### 5.2. Standardized Precipitation Index (SPI-12)

SPI-12 represents longer-term precipitation variability and provides information about persistent meteorological drought conditions.

### 5.3. Drought Classification

| SPI value | Drought / moisture category |
|---|---|
| ≥ 2.00 | Extremely wet |
| 1.50 to 1.99 | Very wet |
| 1.00 to 1.49 | Moderately wet |
| -0.99 to 0.99 | Near normal |
| -1.00 to -1.49 | Moderate drought |
| -1.50 to -1.99 | Severe drought |
| ≤ -2.00 | Extreme drought |

## 6. Machine Learning Algorithms

Three algorithms were evaluated.

### 6.1. Random Forest (RF)

Random Forest is an ensemble learning method based on multiple decision trees. It can represent nonlinear relationships between meteorological predictors and drought indices.

### 6.2. Extreme Gradient Boosting (XGBoost)

XGBoost is a gradient-boosting algorithm that builds sequential decision trees to improve predictive performance. It is particularly useful for identifying complex nonlinear relationships in meteorological datasets.

### 6.3. Support Vector Regression (SVR)

SVR is a regression-based machine learning method that estimates nonlinear relationships through kernel functions.

## 7. Model Evaluation

Model performance was evaluated using three statistical metrics.

**Root Mean Square Error (RMSE)**

Lower RMSE values indicate smaller prediction errors.

**Mean Absolute Error (MAE)**

Lower MAE values indicate smaller average absolute prediction errors.

**Coefficient of Determination (R²)**

Higher R² values indicate a greater proportion of observed variability explained by the model.

A chronological training and testing strategy was used. The Stage 4 and Stage 5 results report 409 training observations and 108 testing observations for each province–index combination.

---

# 8. Meteorological Drought Characteristics

## 8.1. Drought Summary by Province

The drought summary results indicate differences in drought characteristics among the three provinces.

### SPI-3 and SPI-12 Drought Statistics

| Province | SPI-3 Minimum | SPI-3 Drought (%) | SPI-12 Minimum | SPI-12 Drought (%) |
|---|---:|---:|---:|---:|
| Bitlis | -3.29 | 14.26 | -2.13 | 12.96 |
| Hakkâri | -2.72 | 13.15 | -2.50 | 13.52 |
| Van | -3.23 | 14.63 | -2.58 | 15.74 |

The minimum SPI values indicate that all three provinces experienced exceptionally dry conditions during the study period.

Bitlis recorded the lowest SPI-3 value (-3.29), followed by Van (-3.23). For SPI-12, Hakkâri recorded the lowest value (-2.50), indicating substantial long-term drought intensity.

Van exhibited the highest SPI-12 drought percentage in the drought-summary table (15.74%), suggesting a comparatively important long-term drought signal.

## 8.2. SPI-3 Classification Distribution

| Drought / Moisture Class | Bitlis (%) | Hakkâri (%) | Van (%) |
|---|---:|---:|---:|
| Extremely wet | 0.22 | 0.22 | 1.49 |
| Very wet | 0.44 | 0.44 | 4.65 |
| Moderately wet | 0.88 | 0.88 | 10.97 |
| Near normal | 69.14 | 70.82 | 68.22 |
| Moderate drought | 8.18 | 9.11 | 8.36 |
| Severe drought | 4.65 | 2.60 | 4.46 |
| Extreme drought | 1.49 | 1.49 | 1.86 |

Near-normal conditions represented the largest proportion of the SPI-3 classification in all three provinces.

Hakkâri had the largest near-normal share (70.82%), while Van had a comparatively higher share of wet categories. Bitlis and Van also showed notable severe drought contributions.

## 8.3. SPI-12 Classification Distribution

| Drought / Moisture Class | Bitlis (%) | Hakkâri (%) | Van (%) |
|---|---:|---:|---:|
| Extremely wet | 3.02 | 2.46 | 0.38 |
| Very wet | 5.48 | 3.59 | 5.48 |
| Moderately wet | 7.75 | 10.02 | 13.42 |
| Near normal | 70.51 | 70.13 | 64.65 |
| Moderate drought | 8.51 | 9.45 | 12.29 |
| Severe drought | 4.35 | 3.59 | 3.40 |
| Extreme drought | 0.38 | 0.76 | 0.38 |

SPI-12 results show that near-normal conditions remained dominant. However, Van had the highest moderate drought share (12.29%) and the largest moderately wet share (13.42%).

The distribution indicates that the long-term drought and wetness characteristics differ between the provinces.

## 8.4. SPI-3 Temporal Variability

![SPI-3 Temporal Variability](Fig1_SPI3_Timeseries_Eastern_Turkiye_1981_2025.png)

**Figure 1.** Temporal variability of SPI-3 in Eastern Türkiye during 1981–2025.

This figure presents the short-term drought index through the study period. SPI-3 provides a basis for examining fluctuations in seasonal precipitation conditions and identifying periods of meteorological dryness and wetness.

## 8.5. SPI-12 Temporal Variability

![SPI-12 Temporal Variability](Fig2_SPI12_Timeseries_Eastern_Turkiye_1981_2025.png)

**Figure 2.** Temporal variability of SPI-12 in Eastern Türkiye during 1981–2025.

SPI-12 represents longer-term precipitation conditions. Compared with SPI-3, this index is intended to capture more persistent hydroclimatic variability.

---

# 9. Machine Learning Model Performance

## 9.1. Overall Model Comparison

The consolidated Stage 8 synthesis results indicate that XGBoost achieved the best average performance for both drought indices.

### Average Model Performance

| Target | Model | Mean RMSE | Mean MAE | Mean R² |
|---|---|---:|---:|---:|
| SPI-12 | XGBoost | 0.3675 | 0.2684 | 0.8438 |
| SPI-12 | Random Forest | 0.4019 | 0.2883 | 0.8168 |
| SPI-12 | SVR | 0.4444 | 0.3187 | 0.7547 |
| SPI-3 | XGBoost | 0.6880 | 0.5317 | 0.5320 |
| SPI-3 | SVR | 0.6928 | 0.5374 | 0.5319 |
| SPI-3 | Random Forest | 0.7120 | 0.5573 | 0.4983 |

XGBoost obtained the lowest average RMSE and MAE and the highest average R² for SPI-12.

For SPI-3, XGBoost also achieved the lowest average RMSE and MAE, although its average R² was almost identical to SVR.

These results suggest that the models were more successful in predicting long-term drought variability than short-term fluctuations.

## 9.2. Overall RMSE Comparison

![Machine Learning RMSE Comparison](Fig1_ML_RMSE_Comparison_EN.png)

**Figure 3.** Comparison of RMSE values among Random Forest, XGBoost, and SVR.

Lower RMSE values indicate better predictive accuracy. The comparison highlights the generally stronger performance of the models for SPI-12.

## 9.3. Overall R² Comparison

![Machine Learning R2 Comparison](Fig2_ML_R2_Comparison_EN.png)

**Figure 4.** Comparison of R² values among machine learning algorithms.

The figure illustrates the differences in explained variability across provinces, drought indices, and model types.

## 9.4. Multi-Metric Model Comparison

![Multi-Metric Comparison](Fig1_MultiMetric_Comparison_EN.png)

**Figure 5.** Comparative evaluation of machine learning algorithms using RMSE, MAE, and R².

The multi-metric comparison provides a broader assessment of predictive performance. Considering multiple metrics avoids relying on a single measure of model accuracy.

## 9.5. Consolidated Model Synthesis

![Stage 8 Model Synthesis](Fig1_Stage8_Model_Synthesis_EN.png)

**Figure 6.** Consolidated model-performance synthesis for the three provinces.

The synthesis highlights the differences between short-term and long-term drought prediction. XGBoost is the strongest overall candidate, particularly for SPI-12.

---

# 10. Province-Based Model Performance

## 10.1. Bitlis

| Drought Index | Best Model | RMSE | MAE | R² |
|---|---|---:|---:|---:|
| SPI-3 | SVR | 0.6271 | 0.4739 | 0.5513 |
| SPI-12 | XGBoost | 0.2472 | 0.1930 | 0.9051 |

For Bitlis, SVR produced the strongest SPI-3 prediction, whereas XGBoost achieved the best SPI-12 performance.

The SPI-12 model explained approximately 90.51% of the observed variability, indicating a strong relationship between the meteorological predictors and long-term drought conditions.

## 10.2. Hakkâri

| Drought Index | Best Model | RMSE | MAE | R² |
|---|---|---:|---:|---:|
| SPI-3 | XGBoost | 0.7597 | 0.5753 | 0.5346 |
| SPI-12 | XGBoost | 0.5492 | 0.3598 | 0.7168 |

XGBoost achieved the best performance for both drought indices in Hakkâri.

However, the SPI-12 performance remained weaker than the corresponding results for Bitlis and Van. This indicates that the predictive relationships represented in the meteorological dataset may differ among the study provinces.

## 10.3. Van

| Drought Index | Best Model | RMSE | MAE | R² |
|---|---|---:|---:|---:|
| SPI-3 | XGBoost | 0.5990 | 0.4710 | 0.6276 |
| SPI-12 | XGBoost | 0.3065 | 0.2476 | 0.9115 |

Van demonstrated the strongest SPI-12 prediction performance among the three provinces.

The XGBoost model achieved an R² of 0.9115, indicating that approximately 91.15% of the observed SPI-12 variability was explained by the model within the evaluation dataset.

For SPI-3, Van also recorded the highest R² among the three provincial best-model results.

## 10.4. Provincial Model Synthesis

![Stage 8 Model Synthesis by Province](Fig1_Stage8_Model_Synthesis_EN.png)

**Figure 7.** Provincial synthesis of machine learning model performance.

The results demonstrate that the optimal algorithm depends on both the province and the drought timescale. Although XGBoost dominated the SPI-12 results, SVR provided the strongest SPI-3 result for Bitlis.

---

# 11. Observed and Predicted SPI Values

![Observed vs Predicted](Fig3_Observed_vs_Predicted_EN.png)

**Figure 8.** Comparison between observed and predicted drought index values.

Observed-versus-predicted comparisons provide a visual assessment of model agreement. The degree of correspondence between observed and predicted values helps evaluate the models' ability to reproduce the variability of the drought indices.

![Machine Learning SPI Predictions](Fig3_ML_SPI_Predictions_EN.png)

**Figure 9.** Machine learning-based SPI predictions across the study provinces.

This figure presents the prediction results for the drought indices and enables a visual comparison of model behaviour across different provincial settings.

---

# 12. Model Error and Performance Differences

## 12.1. Difference in RMSE Relative to the Best Model

![Delta RMSE by Province](Fig2_Delta_RMSE_ByProvince_EN.png)

**Figure 10.** Difference in RMSE relative to the best-performing model for each province and drought index.

The RMSE difference provides an indication of how far each alternative model is from the best-performing model in a given province and drought timescale.

A value closer to zero indicates a smaller performance difference.

## 12.2. Model Performance Synthesis

![Multi-Model Synthesis](Fig1_Stage8_Model_Synthesis_EN.png)

**Figure 11.** Comparative synthesis of model performance across SPI-3 and SPI-12.

The results emphasize that model performance should be evaluated separately for short-term and long-term drought prediction.

---

# 13. Variable Importance Analysis

Variable-importance analysis was used to identify the relative contribution of precipitation, temperature, and relative humidity to drought prediction.

The results are expressed as percentages within each model and province.

## 13.1. Driver Group Contributions

### Bitlis

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 38.73 | 45.90 | 15.37 |
| SPI-3 | XGBoost | 56.46 | 34.77 | 8.77 |
| SPI-12 | Random Forest | 42.01 | 41.50 | 16.49 |
| SPI-12 | XGBoost | 52.97 | 32.43 | 14.60 |

For Bitlis, precipitation was the dominant driver in the XGBoost models for both drought indices. Temperature had the largest contribution in the SPI-3 Random Forest model.

### Hakkâri

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 35.87 | 47.50 | 16.64 |
| SPI-3 | XGBoost | 55.04 | 36.68 | 8.28 |
| SPI-12 | Random Forest | 35.06 | 40.84 | 24.10 |
| SPI-12 | XGBoost | 45.65 | 31.58 | 22.77 |

In Hakkâri, temperature was the most influential driver in the Random Forest models, while precipitation was dominant in the XGBoost models.

Relative humidity had a comparatively larger contribution to the SPI-12 models than to the SPI-3 XGBoost model.

### Van

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 36.52 | 47.84 | 15.64 |
| SPI-3 | XGBoost | 55.48 | 34.29 | 10.23 |
| SPI-12 | Random Forest | 33.04 | 44.74 | 22.22 |
| SPI-12 | XGBoost | 43.36 | 36.07 | 20.56 |

In Van, temperature was the leading driver in both Random Forest models. Precipitation was the most influential variable group in the XGBoost models.

## 13.2. Driver Group Share

![Driver Group Share](Fig1_Driver_Group_Share_EN.png)

**Figure 12.** Relative contributions of precipitation, temperature, and relative humidity.

This figure compares the contribution of the three meteorological driver groups across the study provinces and drought indices.

## 13.3. Variable Importance

![Variable Importance](Fig2_Variable_Importance_EN.png)

**Figure 13.** Meteorological variable importance in the machine learning models.

The variable-level results show that precipitation was consistently important, while temperature and relative humidity also contributed to model predictions.

## 13.4. Driver Group Synthesis

![Driver Group Synthesis](Fig2_Stage8_Driver_Synthesis_EN.png)

**Figure 14.** Synthesis of meteorological driver contributions across the provinces.

The figure provides a comparative overview of the relative importance of meteorological driver groups in the drought prediction models.

## 13.5. Random Forest Feature Importance

![Random Forest Feature Importance](Fig4_RF_Feature_Importance_EN.png)

**Figure 15.** Feature importance derived from Random Forest models.

The figure provides additional information on the relative importance of predictor variables in the Random Forest framework.

## 13.6. Top Eight Random Forest Lag Features

![Top Eight RF Lags](Fig3_Top8_RF_Lags_EN.png)

**Figure 16.** The eight most influential lag-related features in the Random Forest analysis.

The lag-feature analysis provides information about the contribution of temporally structured predictors to drought-index estimation.

---

# 14. Comparative Interpretation

The combined results reveal three major patterns.

### 14.1. Differences Between SPI-3 and SPI-12

The machine learning algorithms achieved substantially better average performance for SPI-12 than for SPI-3.

The overall average R² of XGBoost was 0.8438 for SPI-12, compared with 0.5320 for SPI-3.

This difference suggests that the longer accumulation period was more effectively represented by the meteorological predictors used in this study.

### 14.2. Provincial Differences

The strongest SPI-12 performance was obtained in Van (R² = 0.9115), followed by Bitlis (R² = 0.9051).

Hakkâri recorded a comparatively lower SPI-12 R² of 0.7168.

For SPI-3, the strongest provincial result was observed in Van (R² = 0.6276), while Bitlis achieved its best result using SVR (R² = 0.5513).

These differences demonstrate that drought prediction performance is spatially dependent.

### 14.3. Meteorological Driver Contributions

Precipitation was the dominant driver in all three SPI-3 XGBoost models.

Its contribution ranged from 55.04% in Hakkâri to 56.46% in Bitlis.

For SPI-12 XGBoost, precipitation remained the most influential driver, with contributions of 52.97% in Bitlis, 45.65% in Hakkâri, and 43.36% in Van.

Temperature and relative humidity also contributed to the predictive structure, with their relative importance varying by province and model.

These feature-importance values describe model-based contributions and should not be interpreted as proof of causal relationships.

---

# 15. Statistical Evaluation and Interpretation

The model comparison indicates that:

- XGBoost achieved the best average SPI-12 performance.
- XGBoost achieved the best average SPI-3 RMSE and MAE.
- SVR performed best for SPI-3 prediction in Bitlis.
- Van showed the strongest SPI-12 prediction performance.
- Hakkâri showed comparatively lower SPI-12 predictive performance.
- Precipitation was the leading driver in the XGBoost models.

The evaluation results should be interpreted in relation to the temporal structure of the data, the selected predictors, and the model-specific assumptions.

---

# 16. Limitations

Several limitations should be considered when interpreting the findings.

1. NASA POWER is a gridded meteorological data source and does not represent direct measurements from every local meteorological station.
2. The study focuses on three provinces and should not be generalized to all of Eastern Türkiye without additional analysis.
3. Model performance may depend on the selected predictors, temporal features, and training–testing strategy.
4. Feature importance indicates model contribution rather than causal influence.
5. SPI represents precipitation-based meteorological drought and does not directly measure agricultural, hydrological, or socioeconomic drought.
6. The results represent model evaluation over the historical study period and should not be interpreted as a validated future climate projection.

---

# 17. Main Scientific Findings

The principal findings can be summarized as follows:

1. All three provinces experienced substantial variability in short-term and long-term meteorological drought conditions.
2. Near-normal conditions represented the largest share of both SPI-3 and SPI-12 classifications.
3. Bitlis recorded the lowest SPI-3 minimum value (-3.29).
4. Hakkâri recorded the lowest SPI-12 minimum value (-2.50).
5. Van had the highest SPI-12 drought percentage in the drought-summary table (15.74%).
6. XGBoost achieved the strongest overall average performance for SPI-12, with RMSE = 0.3675 and R² = 0.8438.
7. Van had the strongest provincial SPI-12 result, with RMSE = 0.3065 and R² = 0.9115.
8. Bitlis achieved its best SPI-3 result using SVR, with RMSE = 0.6271 and R² = 0.5513.
9. Precipitation was the leading driver in all three SPI-3 XGBoost models.
10. The relative importance of temperature and relative humidity varied among provinces and drought timescales.

---

# 18. Conclusion

This study evaluated the potential of machine learning algorithms for meteorological drought prediction in Van, Bitlis, and Hakkâri during 1981–2025.

The comparative analysis demonstrated that prediction accuracy varied according to the drought accumulation period, province, and algorithm. XGBoost provided the strongest overall results, particularly for SPI-12, while SVR achieved the best SPI-3 result in Bitlis.

The high R² values obtained for SPI-12 in Van and Bitlis indicate that the selected meteorological predictors represented a substantial proportion of the observed long-term drought-index variability.

Variable-importance analysis further demonstrated that precipitation was a major predictor, although temperature and relative humidity also contributed to model performance.

Overall, the findings support the use of machine learning as a complementary approach to conventional meteorological drought assessment. The study also highlights the importance of evaluating drought prediction models separately across different climatic environments and accumulation periods.

---

# 19. Software and Reproducibility

All analyses were conducted using the R programming language.

The project includes R scripts, meteorological datasets, drought-index outputs, model evaluation tables, and graphical results.

The repository is structured to document the analytical workflow and provide access to the results used in the study.

## 20. Data and Repository Contents

The repository contains:

- NASA POWER-based meteorological datasets.
- SPI-3 and SPI-12 drought-index results.
- Machine learning model evaluation tables.
- Model-ranking and statistical comparison outputs.
- Variable-importance results.
- Provincial synthesis tables.
- Graphical visualizations.
- R scripts used in the analytical workflow.

## 21. Author

**Ahmet Solmaz**

Geography | Climatology | Hydroclimatology | Machine Learning

This repository documents an R-based scientific research project on meteorological drought assessment and machine learning-based prediction in Eastern Türkiye.

--- 

**Keywords:** Meteorological Drought, Machine Learning, SPI-3, SPI-12, Random Forest, XGBoost, Support Vector Regression, NASA POWER, Eastern Türkiye, Van, Bitlis, Hakkâri, Hydroclimatology.
