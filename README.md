# Machine Learning-Based Meteorological Drought Prediction in Eastern Türkiye (1981–2025)

### A Comparative and Explainable Machine Learning Framework for Short- and Long-Term Meteorological Drought Prediction Using SPI-3 and SPI-12

**Author:** Ahmet Solmaz  
**Research Area:** Geography | Climatology | Hydroclimatology | Machine Learning  
**Study Region:** Van, Bitlis and Hakkâri, Eastern Türkiye  
**Study Period:** 1981–2025  
**Programming Environment:** R

---

## Abstract

Meteorological drought represents a major hydroclimatic hazard in Eastern Türkiye, where precipitation variability, temperature conditions, atmospheric moisture and complex topography contribute to substantial spatial and temporal differences in drought behaviour. Reliable prediction of drought conditions is therefore important for understanding regional hydroclimatic variability and supporting drought-monitoring activities.

This study investigates meteorological drought characteristics and evaluates the predictive capability of three machine learning algorithms across Van, Bitlis and Hakkâri during 1981–2025. Monthly meteorological data were obtained from the National Aeronautics and Space Administration Prediction of Worldwide Energy Resources (NASA POWER) database. The Standardized Precipitation Index was calculated at 3-month and 12-month accumulation periods (SPI-3 and SPI-12) to represent short-term and longer-term meteorological drought variability.

The modelling framework compares Random Forest (RF), Extreme Gradient Boosting (XGBoost) and Support Vector Regression (SVR). Lagged meteorological and drought-index predictors were constructed at 1-, 2-, 3-, 6- and 12-month intervals. Model evaluation was conducted using a chronological training–testing design, with observations up to 2016 used for model development and the 2017–2025 period reserved for testing.

Predictive performance was evaluated using Root Mean Square Error (RMSE), Mean Absolute Error (MAE) and the coefficient of determination (R²). A separate variable-importance assessment was conducted to investigate the relative contributions of precipitation, temperature and relative humidity.

The results demonstrate a clear difference between short-term and longer-term drought predictability. Based on the consolidated Stage 8 results, XGBoost achieved the strongest mean performance for SPI-12, with an average RMSE of 0.3676, MAE of 0.2668 and R² of 0.8445 across the three provinces. For SPI-3, XGBoost also achieved the lowest mean RMSE (0.6842) and MAE (0.5258), although its predictive performance was considerably weaker than for SPI-12.

At the provincial scale, the strongest result was obtained for Van SPI-12, where XGBoost achieved an RMSE of 0.3065, MAE of 0.2476 and R² of 0.9115. Bitlis also exhibited strong SPI-12 predictability, with an R² of 0.9051. In contrast, Hakkâri showed comparatively lower long-term prediction performance (R² = 0.7168).

Variable-importance analysis indicated that precipitation was the dominant predictor group in the XGBoost models. Its normalized contribution ranged from 55.04% to 56.46% for SPI-3 and from 43.36% to 52.97% for SPI-12. Temperature and relative humidity also contributed to model performance, although their relative importance varied among provinces and drought timescales.

The findings demonstrate the potential of machine learning algorithms for representing regional meteorological drought variability while highlighting the importance of temporal scale, geographical differences, predictor selection and rigorous out-of-sample validation.

**Keywords:** Meteorological drought; machine learning; SPI-3; SPI-12; Random Forest; XGBoost; Support Vector Regression; NASA POWER; drought prediction; Eastern Türkiye; Van; Bitlis; Hakkâri; hydroclimatology.

---

# 1. Introduction

Drought is a complex natural hazard characterized by prolonged deficiencies in water availability relative to climatological conditions. Unlike sudden hydrometeorological hazards, drought generally develops gradually and may persist over several months or years. Its characteristics are influenced by precipitation deficits, atmospheric conditions, temperature variability and the temporal persistence of climatic anomalies.

Meteorological drought is commonly identified through precipitation-based indicators. Among these indicators, the Standardized Precipitation Index (SPI) has become an established approach because it enables precipitation anomalies to be expressed on a standardized scale and evaluated across different climatic environments.

The temporal accumulation period is particularly important in drought assessment. Shorter accumulation periods, such as SPI-3, represent relatively rapid changes in precipitation conditions, whereas longer accumulation periods, such as SPI-12, capture more persistent precipitation anomalies.

Although conventional drought indices are useful for monitoring historical conditions, their temporal evolution can also be examined using predictive modelling approaches. Machine learning algorithms offer opportunities to represent nonlinear relationships between meteorological variables and drought indices without requiring a predefined linear relationship.

However, machine learning-based drought prediction involves several methodological challenges. Model performance may vary according to the selected predictors, temporal structure, geographical setting, drought accumulation period and validation strategy. High statistical performance alone does not necessarily demonstrate reliable forecasting capability, particularly when temporal dependence is strong.

This research therefore adopts a comparative machine learning framework to investigate drought prediction in three provinces of Eastern Türkiye.

The study combines historical SPI assessment, lagged meteorological predictors, chronological model evaluation and variable-importance analysis. The purpose is not simply to identify the algorithm with the lowest prediction error, but also to investigate how drought predictability changes between provinces and accumulation periods.

## 1.1. Research Problem

The principal research problem concerns the extent to which meteorological variables and their previous temporal values can represent the subsequent evolution of standardized precipitation anomalies.

Three related questions guide the research:

1. Do machine learning algorithms predict SPI-12 more accurately than SPI-3?
2. Does the relative performance of Random Forest, XGBoost and SVR differ among Van, Bitlis and Hakkâri?
3. Which meteorological predictor groups contribute most strongly to drought-index estimation?

## 1.2. Research Objectives

The main objectives are:

1. To investigate the temporal characteristics of meteorological drought between 1981 and 2025.
2. To calculate and compare SPI-3 and SPI-12.
3. To identify differences in drought classification distributions among the three provinces.
4. To develop machine learning models using lagged meteorological predictors.
5. To compare Random Forest, XGBoost and SVR using a chronological testing framework.
6. To quantify model performance using RMSE, MAE and R².
7. To examine the relative contributions of precipitation, temperature and relative humidity.
8. To identify the geographical and temporal conditions under which drought prediction performance is strongest.
9. To establish a reproducible R-based analytical framework for regional meteorological drought prediction.

## 1.3. Scientific Contribution

The principal contribution of this study is its integrated comparison of drought characteristics and machine learning prediction performance across three geographically distinct provinces.

The research combines:

- Two drought accumulation periods.
- Three machine learning algorithms.
- Five meteorological predictor variables.
- Five temporal lag intervals.
- Chronological training and testing.
- Provincial model-performance comparisons.
- Model-based meteorological variable-importance assessment.

The framework provides an opportunity to distinguish the performance of short-term and longer-term drought prediction rather than evaluating a single drought index or algorithm in isolation.

---

# 2. Study Area

The study area comprises Van, Bitlis and Hakkâri in Eastern Türkiye.

The provinces were selected to examine drought prediction under different geographical and climatic conditions. Their topographic and climatic contrasts provide an appropriate basis for evaluating the spatial variability of meteorological drought and the predictive behaviour of machine learning algorithms.

The analysis represents each province using a selected NASA POWER geographic coordinate rather than a spatial average of the entire provincial territory.

### 2.1. Geographic Coordinates

| Province | Longitude | Latitude |
|---|---:|---:|
| Van | 43.3832° E | 38.4891° N |
| Bitlis | 42.1095° E | 38.3938° N |
| Hakkâri | 43.7408° E | 37.5744° N |

### 2.2. Climatic and Geographical Context

The selected provinces are characterized by substantial topographic variability and differences in precipitation and thermal conditions.

Van represents an important eastern highland climatic environment, while Bitlis and Hakkâri provide additional geographical contrasts associated with their mountainous settings.

These differences are relevant because drought-index predictability may depend on the persistence of precipitation anomalies and the relationships between precipitation, temperature and atmospheric moisture.

The research therefore evaluates each province independently before developing a comparative regional interpretation.

---

# 3. Data and Meteorological Variables

## 3.1. Data Source

The primary meteorological dataset was obtained from the NASA Prediction of Worldwide Energy Resources (NASA POWER) platform.

**Data portal:** https://power.larc.nasa.gov/

The analysis uses monthly meteorological data covering January 1981 to December 2025.

The complete monthly calendar contains 540 months for each provincial representative location.

NASA POWER provides spatially continuous meteorological information derived from satellite observations and atmospheric data-assimilation systems. The use of gridded meteorological information allows a consistent data-processing framework to be applied across the three locations.

However, the selected coordinates represent individual grid locations and should not be interpreted as complete province-wide spatial averages.

## 3.2. Meteorological Variables

Five meteorological variables were obtained.

| Variable | Description | Unit | Analytical role |
|---|---|---|---|
| T2M | Mean air temperature at 2 m | °C | Thermal conditions |
| T2M_MAX | Maximum air temperature at 2 m | °C | Maximum thermal conditions |
| T2M_MIN | Minimum air temperature at 2 m | °C | Minimum thermal conditions |
| PRECTOTCORR | Corrected precipitation | mm/day in the source representation | Precipitation input |
| RH2M | Relative humidity at 2 m | % | Atmospheric moisture conditions |

## 3.3. Monthly Precipitation Conversion

The NASA POWER precipitation variable was converted into monthly precipitation totals.

The conversion applied in the R scripts is:

\[
P_m = PRECTOTCORR_m \times D_m
\]

where:

- \(P_m\) represents monthly precipitation in millimetres.
- \(PRECTOTCORR_m\) represents the monthly precipitation rate used by the script.
- \(D_m\) represents the number of days in the corresponding month.

The calculation accounts for differences in the number of days among calendar months.

The resulting variable, `PREC_TOTAL_MM`, was used in the calculation of SPI-3 and SPI-12 and as a meteorological predictor in the machine learning framework.

## 3.4. Data Quality Control

The initial data-processing stages included:

- Construction of a complete monthly calendar.
- Identification of missing observations.
- Detection of duplicate or inconsistent temporal records.
- Examination of temperature ordering.
- Identification of negative precipitation values.
- Examination of relative-humidity values outside the physically meaningful 0–100% range.
- Detection of statistical outliers using the interquartile-range approach.
- Calculation of descriptive statistics for each province and variable.

Outlier identification was treated as a quality-control procedure. Statistical outliers were not automatically interpreted as erroneous observations because extreme meteorological conditions may represent genuine climatic events.

Missing observations and invalid values must be distinguished from genuine zero precipitation.

---

# 4. Drought Index Methodology

## 4.1. Standardized Precipitation Index

The Standardized Precipitation Index was used to characterize meteorological drought.

SPI transforms precipitation observations into standardized values relative to the historical precipitation distribution.

For a selected accumulation period, precipitation is accumulated over the corresponding number of months. A probability distribution is fitted to the accumulated precipitation series, and the cumulative probability is transformed into a standardized normal variate.

The resulting SPI series is centered approximately around zero.

Negative values indicate precipitation deficits, whereas positive values indicate wetter-than-normal conditions.

The index was calculated in R using the `SPEI` package.

## 4.2. SPI-3: Short-Term Meteorological Drought

SPI-3 represents precipitation conditions accumulated over a three-month period.

It is particularly useful for identifying short-term fluctuations and seasonal precipitation deficits.

The SPI-3 analysis was used to investigate:

- Short-term precipitation anomalies.
- Seasonal drought variability.
- The occurrence of moderate, severe and extreme drought conditions.
- The temporal behaviour of short-term meteorological dryness.
- The predictive capability of machine learning models for short-term drought conditions.

## 4.3. SPI-12: Longer-Term Meteorological Drought

SPI-12 represents precipitation accumulated over a twelve-month period.

It provides information about persistent precipitation anomalies and longer-term meteorological drought conditions.

The SPI-12 analysis was used to examine:

- Persistent precipitation deficits.
- Longer-term drought variability.
- The distribution of wet and dry conditions.
- Differences between short-term and longer-term drought predictability.

SPI-12 is not treated as a direct measurement of groundwater, reservoir storage or streamflow drought. Such interpretations would require independent hydrological observations.

## 4.4. SPI Classification

The following classification thresholds were used.

| SPI range | Classification |
|---|---|
| SPI ≥ 2.00 | Extremely wet |
| 1.50 to 1.99 | Very wet |
| 1.00 to 1.49 | Moderately wet |
| -0.99 to 0.99 | Near normal |
| -1.00 to -1.49 | Moderate drought |
| -1.50 to -1.99 | Severe drought |
| SPI ≤ -2.00 | Extreme drought |

The same classification framework was applied to both SPI-3 and SPI-12.

---

# 5. Machine Learning Framework

## 5.1. General Modelling Strategy

The modelling framework was designed to evaluate the ability of machine learning algorithms to estimate monthly drought-index values using previous meteorological and drought observations.

Separate models were developed for:

- Van SPI-3.
- Van SPI-12.
- Bitlis SPI-3.
- Bitlis SPI-12.
- Hakkâri SPI-3.
- Hakkâri SPI-12.

This design produced 18 model evaluations:

\[
3\ provinces \times 2\ indices \times 3\ algorithms = 18
\]

Each province and drought-index combination was evaluated independently.

## 5.2. Temporal Lag Structure

The study constructed lagged predictors at five temporal intervals:

\[
L = \{1,2,3,6,12\}
\]

The selected lag intervals represent information from the preceding month, two months, three months, six months and twelve months.

The meteorological lag variables included:

- T2M.
- T2M_MAX.
- T2M_MIN.
- PREC_TOTAL_MM.
- RH2M.

The predictive models also incorporated previous SPI-3 and SPI-12 values.

The general predictor structure can be represented as:

\[
X_t =
\left[
M_{t-1},M_{t-2},M_{t-3},M_{t-6},M_{t-12},
SPI_{t-1},SPI_{t-2},SPI_{t-3},SPI_{t-6},SPI_{t-12}
\right]
\]

where \(M\) represents the meteorological variables.

The target variable is the corresponding SPI value at time \(t\).

Thus, the model estimates the current month's drought index using information from previous months.

## 5.3. Random Forest

Random Forest is an ensemble learning algorithm that combines multiple decision trees.

The model generates predictions through an ensemble of regression trees, reducing dependence on a single decision tree and allowing nonlinear relationships to be represented.

The implementation used:

- 500 trees.
- Regression modelling.
- Lagged meteorological and SPI predictors.

Random Forest was selected because it can represent nonlinear relationships and interactions among meteorological variables without requiring a strictly linear functional form.

## 5.4. Extreme Gradient Boosting

Extreme Gradient Boosting (XGBoost) is a gradient-boosting algorithm that constructs sequential decision trees to reduce prediction errors.

The implementation used the following principal parameters:

| Parameter | Value |
|---|---:|
| Objective | `reg:squarederror` |
| Learning rate (`eta`) | 0.05 |
| Maximum tree depth | 4 |
| Subsample | 0.80 |
| Column sampling (`colsample_bytree`) | 0.80 |
| Number of boosting rounds | 250 |

XGBoost was included because of its ability to represent complex nonlinear relationships and interactions within structured meteorological datasets.

## 5.5. Support Vector Regression

Support Vector Regression is a supervised learning approach that estimates a continuous response variable through a support-vector framework.

The implementation used a radial basis function kernel.

Principal settings included:

| Parameter | Setting |
|---|---|
| Kernel | Radial |
| Cost | 1 |
| Scaling | Enabled |

SVR was selected as a complementary nonlinear regression method to compare kernel-based prediction against tree-based ensemble algorithms.

## 5.6. Chronological Training and Testing

The study adopted a chronological holdout validation strategy.

| Dataset | Period | Role |
|---|---|---|
| Training | 1981–2016 | Model development |
| Testing | 2017–2025 | Out-of-sample temporal evaluation |

The Stage 4 evaluation workbook records 409 training observations and 108 testing observations for each province–index task.

This chronological design is preferable to randomly distributing monthly observations between training and testing because it preserves temporal ordering and evaluates model performance on a later period.

The test period represents approximately nine years of monthly observations.

---

# 6. Model Performance Evaluation

Three statistical metrics were used.

## 6.1. Root Mean Square Error

RMSE measures the square root of the average squared prediction error.

\[
RMSE =
\sqrt{
\frac{1}{n}
\sum_{i=1}^{n}
(y_i-\hat{y}_i)^2
}
\]

where:

- \(y_i\) represents the observed SPI value.
- \(\hat{y}_i\) represents the predicted SPI value.
- \(n\) represents the number of testing observations.

Lower RMSE values indicate smaller prediction errors.

## 6.2. Mean Absolute Error

MAE measures the average absolute difference between observed and predicted values.

\[
MAE =
\frac{1}{n}
\sum_{i=1}^{n}
|y_i-\hat{y}_i|
\]

Lower MAE values indicate better average predictive accuracy.

## 6.3. Coefficient of Determination

The coefficient of determination was calculated as:

\[
R^2 =
1 -
\frac{
\sum_{i=1}^{n}(y_i-\hat{y}_i)^2
}{
\sum_{i=1}^{n}(y_i-\bar{y})^2
}
\]

where \(\bar{y}\) represents the mean observed SPI value in the evaluation sample.

Higher R² values indicate that the model explains a larger proportion of the observed variability relative to the test-sample mean benchmark.

The R² values reported here follow the residual-based calculation implemented in the R scripts.

---

# 7. Results: Historical Meteorological Drought Characteristics

## 7.1. Minimum SPI Values and Drought Occurrence

The drought summary results reveal differences in the minimum observed SPI values and drought occurrence among the three provinces.

| Province | SPI-3 Minimum | SPI-3 Drought (%) | SPI-12 Minimum | SPI-12 Drought (%) |
|---|---:|---:|---:|---:|
| Bitlis | -3.29 | 14.26 | -2.13 | 12.96 |
| Hakkâri | -2.72 | 13.15 | -2.50 | 13.52 |
| Van | -3.23 | 14.63 | -2.58 | 15.74 |

Bitlis recorded the lowest SPI-3 minimum (-3.29), indicating the strongest short-term standardized precipitation deficit among the three locations.

For SPI-12, Hakkâri recorded the lowest minimum value (-2.50). This indicates that the strongest minimum long-term standardized deficit occurred in Hakkâri.

Van recorded the highest SPI-12 drought percentage in the supplied summary table (15.74%).

These results demonstrate that the province exhibiting the strongest minimum drought intensity is not necessarily the province with the highest reported drought frequency.

**Interpretive note:** The drought percentages in the summary output are calculated from Boolean drought indicators in the R workflow. Because unavailable SPI values at the beginning of the accumulation series are coded as `FALSE` in those indicators, these percentages use the complete monthly calendar rather than exclusively valid SPI observations. They should therefore be distinguished from the class-distribution percentages below, which are calculated after removing unavailable SPI values.

## 7.2. SPI-3 Classification Distribution

The SPI-3 classification results indicate that near-normal conditions dominate the monthly distribution in all three provinces.

| SPI-3 Class | Bitlis (%) | Hakkâri (%) | Van (%) |
|---|---:|---:|---:|
| Extremely wet | 2.79 | 2.79 | 1.49 |
| Very wet | 4.65 | 5.02 | 4.65 |
| Moderately wet | 9.11 | 8.18 | 10.97 |
| Near normal | 69.14 | 70.82 | 68.22 |
| Moderate drought | 8.18 | 9.11 | 8.36 |
| Severe drought | 4.65 | 2.60 | 4.46 |
| Extreme drought | 1.49 | 1.49 | 1.86 |

Hakkâri recorded the highest near-normal share (70.82%), followed by Bitlis (69.14%) and Van (68.22%).

Van showed the highest moderately wet proportion (10.97%) and the highest extreme-drought proportion (1.86%) among the three provinces.

Bitlis exhibited a relatively high severe-drought share (4.65%), while Hakkâri recorded a lower severe-drought share (2.60%).

The SPI-3 classification results demonstrate that short-term drought and wetness conditions are not uniformly distributed across the study region.

## 7.3. SPI-12 Classification Distribution

The SPI-12 classification distribution reveals a different pattern.

| SPI-12 Class | Bitlis (%) | Hakkâri (%) | Van (%) |
|---|---:|---:|---:|
| Extremely wet | 3.02 | 2.46 | 0.38 |
| Very wet | 5.48 | 3.59 | 5.48 |
| Moderately wet | 7.75 | 10.02 | 13.42 |
| Near normal | 70.51 | 70.13 | 64.65 |
| Moderate drought | 8.51 | 9.45 | 12.29 |
| Severe drought | 4.35 | 3.59 | 3.40 |
| Extreme drought | 0.38 | 0.76 | 0.38 |

Near-normal conditions remained dominant in all provinces.

However, Van recorded the highest moderately wet share (13.42%) and moderate-drought share (12.29%).

This simultaneous representation of moderately wet and moderate-drought conditions indicates substantial variability in the long-term precipitation regime rather than a uniformly dry or wet condition.

Bitlis showed the highest near-normal share (70.51%), while Hakkâri had the highest extreme-drought share (0.76%).

The SPI-12 distribution therefore indicates meaningful differences in the longer-term precipitation characteristics of the three locations.

## 7.4. Temporal Evolution of SPI-3

![Figure 1. SPI-3 temporal evolution](Fig1_SPI3_Timeseries_Eastern_Turkiye_1981_2025.png)

**Figure 1.** Temporal evolution of the 3-month Standardized Precipitation Index (SPI-3) in Van, Bitlis and Hakkâri during 1981–2025.

Figure 1 illustrates the temporal variability of short-term meteorological drought.

The SPI-3 series provides a basis for identifying fluctuations in seasonal precipitation conditions. Negative values represent precipitation deficits, whereas positive values indicate wetter-than-normal conditions.

The temporal structure of the index is important for the machine learning component because it represents the variability that the predictive models are expected to reproduce.

## 7.5. Temporal Evolution of SPI-12

![Figure 2. SPI-12 temporal evolution](Fig2_SPI12_Timeseries_Eastern_Turkiye_1981_2025.png)

**Figure 2.** Temporal evolution of the 12-month Standardized Precipitation Index (SPI-12) in the three study provinces.

SPI-12 represents longer-term precipitation variability and provides a smoother representation of accumulated precipitation conditions.

Compared with SPI-3, its longer accumulation period reduces the influence of individual monthly fluctuations and provides information about more persistent precipitation anomalies.

This temporal characteristic is relevant to the subsequent finding that SPI-12 was predicted more accurately than SPI-3.

## 7.6. Drought Classification Comparison

![Figure 3. SPI drought classification shares](Fig3_SPI_Classification_Shares_1981_2025.png)

**Figure 3.** Comparative distribution of SPI drought and wetness classes across Van, Bitlis and Hakkâri.

The classification figure provides a comparative representation of the frequency of different drought and wetness categories.

The dominance of near-normal conditions is consistent across both accumulation periods. However, the relative contribution of moderate, severe and extreme drought categories differs among provinces.

The comparison also demonstrates why the assessment of drought should consider both the accumulation period and the geographical setting.

---

# 8. Results: Machine Learning Model Performance

## 8.1. Overall Model Performance

The consolidated Stage 8 model-performance results were used to calculate the average performance of each algorithm across the three provinces.

The following values are arithmetic means of the corresponding provincial Stage 8 results.

### SPI-12 Model Performance

| Model | Mean RMSE | Mean MAE | Mean R² |
|---|---:|---:|---:|
| XGBoost | 0.3676 | 0.2668 | 0.8445 |
| Random Forest | 0.4041 | 0.2895 | 0.8149 |
| SVR | 0.4498 | 0.3220 | 0.7481 |

XGBoost achieved the strongest average SPI-12 performance across all three provinces.

Its mean RMSE was 0.3676, while the mean R² reached 0.8445.

Random Forest also demonstrated relatively strong SPI-12 performance, with an average R² of 0.8149.

SVR produced the highest average error and the lowest average R² among the three algorithms for SPI-12.

### SPI-3 Model Performance

| Model | Mean RMSE | Mean MAE | Mean R² |
|---|---:|---:|---:|
| XGBoost | 0.6842 | 0.5258 | 0.5375 |
| SVR | 0.6967 | 0.5404 | 0.5266 |
| Random Forest | 0.7117 | 0.5620 | 0.4985 |

For SPI-3, XGBoost achieved the lowest average RMSE and MAE.

Its average R² was also slightly higher than the corresponding SVR result.

Random Forest showed comparatively weaker average performance for short-term drought prediction.

## 8.2. Comparison Between SPI-3 and SPI-12

A major result of the study is the substantial difference between SPI-3 and SPI-12 prediction performance.

For XGBoost:

| Metric | SPI-3 | SPI-12 |
|---|---:|---:|
| Mean RMSE | 0.6842 | 0.3676 |
| Mean MAE | 0.5258 | 0.2668 |
| Mean R² | 0.5375 | 0.8445 |

The average RMSE for SPI-12 was considerably lower than the corresponding SPI-3 value.

Similarly, the average R² increased from 0.5375 for SPI-3 to 0.8445 for SPI-12.

This difference indicates that the selected predictors and model configuration represented longer-term drought-index variability more effectively than short-term variability.

A plausible explanation is the temporal persistence introduced by longer precipitation accumulation periods. SPI-12 may contain smoother and more persistent signals than SPI-3, making its evolution more predictable using lagged meteorological information.

Nevertheless, this explanation should be regarded as a methodological interpretation rather than a demonstrated physical causal mechanism.

## 8.3. RMSE Comparison

![Figure 4. Machine learning RMSE comparison](Fig1_ML_RMSE_Comparison_EN.png)

**Figure 4.** Comparison of test-period RMSE values for Random Forest, XGBoost and SVR across the three provinces and both drought indices.

The figure demonstrates the differences in prediction error among algorithms.

Lower RMSE values indicate stronger predictive accuracy.

The results show that the models generally achieved lower prediction errors for SPI-12 than for SPI-3.

XGBoost was particularly competitive for longer-term drought prediction, while SVR produced the strongest SPI-3 result for Bitlis.

## 8.4. R² Comparison

![Figure 5. Machine learning R2 comparison](Fig2_ML_R2_Comparison_EN.png)

**Figure 5.** Comparison of the coefficient of determination across the three machine learning algorithms.

The R² comparison provides information about the relative ability of each model to reproduce observed SPI variability.

The highest provincial R² value was obtained for Van SPI-12 using XGBoost (0.9115).

Bitlis also demonstrated strong SPI-12 performance (0.9051).

Hakkâri recorded a comparatively lower SPI-12 R² of 0.7168.

For SPI-3, Van achieved the highest provincial best-model R² (0.6276).

## 8.5. Predicted SPI Trajectories

![Figure 6. Machine learning SPI predictions](Fig3_ML_SPI_Predictions_EN.png)

**Figure 6.** Machine learning-based SPI predictions across the study provinces.

The prediction trajectories provide a temporal comparison between modelled drought-index behaviour and the observed SPI series.

The visual comparison is important because aggregate performance metrics cannot fully describe the ability of a model to reproduce the timing and magnitude of individual drought fluctuations.

In particular, a model may achieve a relatively low average error while failing to reproduce some of the strongest negative SPI anomalies.

For this reason, the prediction trajectories should be considered alongside RMSE, MAE and R².

---

# 9. Provincial Model Performance

## 9.1. Complete Model Evaluation

The following table presents the consolidated Stage 8 performance values for all 18 model evaluations.

### SPI-3 Results

| Province | Model | RMSE | MAE | R² |
|---|---|---:|---:|---:|
| Bitlis | Random Forest | 0.7310 | 0.5761 | 0.3903 |
| Bitlis | XGBoost | 0.6940 | 0.5311 | 0.4504 |
| Bitlis | SVR | 0.6271 | 0.4739 | 0.5513 |
| Hakkâri | Random Forest | 0.7824 | 0.6200 | 0.5064 |
| Hakkâri | XGBoost | 0.7597 | 0.5753 | 0.5346 |
| Hakkâri | SVR | 0.8362 | 0.6415 | 0.4362 |
| Van | Random Forest | 0.6218 | 0.4900 | 0.5987 |
| Van | XGBoost | 0.5990 | 0.4710 | 0.6276 |
| Van | SVR | 0.6267 | 0.5058 | 0.5924 |

### SPI-12 Results

| Province | Model | RMSE | MAE | R² |
|---|---|---:|---:|---:|
| Bitlis | Random Forest | 0.2711 | 0.2031 | 0.8859 |
| Bitlis | XGBoost | 0.2472 | 0.1930 | 0.9051 |
| Bitlis | SVR | 0.2535 | 0.2012 | 0.9002 |
| Hakkâri | Random Forest | 0.5862 | 0.3998 | 0.6774 |
| Hakkâri | XGBoost | 0.5492 | 0.3598 | 0.7168 |
| Hakkâri | SVR | 0.7690 | 0.5011 | 0.4447 |
| Van | Random Forest | 0.3550 | 0.2657 | 0.8814 |
| Van | XGBoost | 0.3065 | 0.2476 | 0.9115 |
| Van | SVR | 0.3270 | 0.2636 | 0.8993 |

## 9.2. Best-Performing Model by Province

| Province | Target | Best Model | RMSE | MAE | R² |
|---|---|---|---:|---:|---:|
| Bitlis | SPI-3 | SVR | 0.6271 | 0.4739 | 0.5513 |
| Bitlis | SPI-12 | XGBoost | 0.2472 | 0.1930 | 0.9051 |
| Hakkâri | SPI-3 | XGBoost | 0.7597 | 0.5753 | 0.5346 |
| Hakkâri | SPI-12 | XGBoost | 0.5492 | 0.3598 | 0.7168 |
| Van | SPI-3 | XGBoost | 0.5990 | 0.4710 | 0.6276 |
| Van | SPI-12 | XGBoost | 0.3065 | 0.2476 | 0.9115 |

The provincial comparison demonstrates that XGBoost achieved the best performance in five of the six province–index combinations.

The exception was Bitlis SPI-3, where SVR achieved the lowest RMSE and MAE and the highest R².

## 9.3. Bitlis: Short-Term and Long-Term Drought Prediction

Bitlis exhibited a substantial difference between SPI-3 and SPI-12 prediction performance.

For SPI-3, SVR achieved the strongest result, with RMSE = 0.6271, MAE = 0.4739 and R² = 0.5513.

For SPI-12, XGBoost achieved a substantially stronger result, with RMSE = 0.2472, MAE = 0.1930 and R² = 0.9051.

The SPI-12 result indicates that the selected lagged predictors represented a substantial proportion of the observed long-term drought-index variability during the testing period.

The relatively weaker SPI-3 result suggests that short-term precipitation fluctuations were more difficult to reproduce using the selected predictor structure.

## 9.4. Hakkâri: Comparative Prediction Performance

Hakkâri demonstrated the lowest SPI-12 prediction performance among the three provinces.

XGBoost achieved the best SPI-3 result, with RMSE = 0.7597 and R² = 0.5346.

For SPI-12, XGBoost achieved RMSE = 0.5492 and R² = 0.7168.

Although SPI-12 was predicted more accurately than SPI-3, the performance remained below the corresponding values obtained for Van and Bitlis.

This result indicates that the temporal relationships represented in the selected meteorological predictors may differ among the three geographical environments.

## 9.5. Van: Strongest Long-Term Prediction Performance

Van exhibited the strongest SPI-12 prediction result.

XGBoost achieved:

- RMSE = 0.3065.
- MAE = 0.2476.
- R² = 0.9115.

This represents the highest R² among all province–index combinations in the consolidated Stage 8 results.

For SPI-3, XGBoost also achieved the strongest provincial result, with RMSE = 0.5990 and R² = 0.6276.

These results suggest that the selected predictors were particularly effective in representing the longer-term drought-index variability at the Van location.

## 9.6. Provincial Model Synthesis

![Figure 7. Stage 8 model synthesis](Fig1_Stage8_Model_Synthesis_EN.png)

**Figure 7.** Consolidated comparison of model prediction errors and R² across provinces and drought accumulation periods.

The synthesis provides an integrated view of the 18 model evaluations.

The strongest model performance is concentrated in the SPI-12 results for Van and Bitlis.

Hakkâri presents a comparatively more challenging prediction environment, particularly for SPI-3 and SVR-based SPI-12 estimation.

The provincial differences emphasize that a single model-performance value should not be generalized across all geographical environments.

---

# 10. Model Error Analysis and Observed–Predicted Agreement

## 10.1. Multi-Metric Evaluation

![Figure 8. Multi-metric comparison](Fig1_MultiMetric_Comparison_EN.png)

**Figure 8.** Multi-metric comparison of machine learning algorithms using RMSE, MAE and R².

The multi-metric evaluation provides a more complete assessment of model performance than any single statistical indicator.

RMSE and MAE measure prediction error, whereas R² evaluates the relative representation of observed variability.

The comparison indicates that XGBoost generally provides a favourable balance between prediction error and explained variability, particularly for SPI-12.

## 10.2. RMSE Difference Relative to the Best Model

![Figure 9. Delta RMSE comparison](Fig2_Delta_RMSE_ByProvince_EN.png)

**Figure 9.** Difference between each model's RMSE and the lowest RMSE obtained for the corresponding province and drought index.

The RMSE difference is calculated as:

\[
\Delta RMSE_i =
RMSE_i - RMSE_{best}
\]

A value of zero represents the best-performing model within the corresponding province–index combination.

Larger positive values indicate a greater prediction-error difference relative to the best model.

This comparison is useful because it identifies whether the performance difference between algorithms is substantial or relatively small.

For example, the Bitlis SPI-12 results indicate very similar RMSE values for XGBoost (0.2472) and SVR (0.2535). Consequently, although XGBoost achieved the lowest RMSE, the difference between these two algorithms was comparatively small.

## 10.3. Observed Versus Predicted Values

![Figure 10. Observed versus predicted SPI](Fig3_Observed_vs_Predicted_EN.png)

**Figure 10.** Observed-versus-predicted SPI values during the testing period.

The observed-versus-predicted scatter comparison provides information about the agreement between the measured SPI series and model estimates.

The 1:1 reference line represents ideal prediction agreement.

Points close to this line indicate relatively small prediction errors, whereas larger deviations indicate underestimation or overestimation.

The scatter distribution should be interpreted together with the temporal prediction plots because aggregate scatter agreement does not independently demonstrate that the timing of drought onset and recovery has been accurately reproduced.

---

# 11. Meteorological Driver Importance

## 11.1. Purpose of Variable-Importance Analysis

The variable-importance analysis was designed to identify the relative contribution of meteorological predictors to drought-index estimation.

The analysis focused on three principal predictor groups:

1. Precipitation.
2. Temperature.
3. Relative humidity.

An important methodological distinction was maintained between the complete prediction models and the driver-importance models.

The prediction models incorporated lagged SPI values as well as lagged meteorological variables.

For the meteorological driver analysis, the predictor set was restricted to lagged meteorological variables. Previous SPI values were excluded so that the relative contributions of the meteorological drivers would not be obscured by the strong temporal persistence of the drought indices.

The Stage 6 analysis included Random Forest and XGBoost importance outputs.

The normalized contribution percentages represent relative model importance, not causal effects.

## 11.2. Driver-Group Importance: Bitlis

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 38.73 | 45.90 | 15.37 |
| SPI-3 | XGBoost | 56.46 | 34.77 | 8.77 |
| SPI-12 | Random Forest | 42.01 | 41.50 | 16.49 |
| SPI-12 | XGBoost | 52.97 | 32.43 | 14.60 |

For Bitlis, temperature was the leading predictor group in the SPI-3 Random Forest model, contributing 45.90%.

However, precipitation dominated the XGBoost models for both SPI-3 and SPI-12.

The precipitation contribution reached 56.46% for SPI-3 and 52.97% for SPI-12.

This difference demonstrates that variable-importance rankings can depend on the algorithm used.

## 11.3. Driver-Group Importance: Hakkâri

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 35.87 | 47.50 | 16.64 |
| SPI-3 | XGBoost | 55.04 | 36.68 | 8.28 |
| SPI-12 | Random Forest | 35.06 | 40.84 | 24.10 |
| SPI-12 | XGBoost | 45.65 | 31.58 | 22.77 |

In Hakkâri, temperature was the dominant driver in the Random Forest models for both drought indices.

In contrast, precipitation was the leading predictor in the XGBoost models.

Relative humidity contributed 22.77% to the SPI-12 XGBoost driver-group importance, indicating a comparatively larger contribution than in the corresponding SPI-3 model.

## 11.4. Driver-Group Importance: Van

| Target | Model | Precipitation (%) | Temperature (%) | Relative Humidity (%) |
|---|---|---:|---:|---:|
| SPI-3 | Random Forest | 36.52 | 47.84 | 15.64 |
| SPI-3 | XGBoost | 55.48 | 34.29 | 10.23 |
| SPI-12 | Random Forest | 33.04 | 44.74 | 22.22 |
| SPI-12 | XGBoost | 43.36 | 36.07 | 20.56 |

For Van, temperature was the leading driver in the Random Forest models.

Precipitation was the dominant predictor in the XGBoost models, contributing 55.48% to SPI-3 and 43.36% to SPI-12.

Relative humidity had a larger contribution to SPI-12 than to SPI-3 in both model-based driver assessments.

## 11.5. Cross-Provincial Interpretation

The variable-importance results reveal a consistent pattern within the XGBoost models: precipitation was the dominant meteorological predictor in all three provinces and for both drought indices.

For SPI-3, precipitation contributions ranged from 55.04% to 56.46%.

For SPI-12, the corresponding values ranged from 43.36% to 52.97%.

Temperature remained an important predictor, particularly in the Random Forest models.

Relative humidity generally had a smaller contribution in SPI-3 XGBoost models, while its contribution increased in several SPI-12 model configurations.

These findings suggest that the relative contribution of meteorological predictors varies according to both the model structure and the drought accumulation period.

## 11.6. Driver-Group Contribution Figure

![Figure 11. Driver-group contribution](Fig1_Driver_Group_Share_EN.png)

**Figure 11.** Relative contributions of precipitation, temperature and relative humidity to drought-index estimation.

The figure compares the normalized importance of the three meteorological driver groups.

The results show the dominant contribution of precipitation in XGBoost, while temperature plays a particularly important role in Random Forest.

The figure also illustrates the increasing relative contribution of humidity in some SPI-12 configurations.

## 11.7. Individual Variable Importance

![Figure 12. Variable importance](Fig2_Variable_Importance_EN.png)

**Figure 12.** Importance of individual meteorological predictor variables.

The individual-variable analysis distinguishes the contributions of:

- Total precipitation.
- Mean air temperature.
- Maximum air temperature.
- Minimum air temperature.
- Relative humidity.

The results provide a more detailed examination of the meteorological information represented by the grouped driver analysis.

The contribution of the three temperature variables should be interpreted together because they represent related aspects of the same thermal regime and may contain correlated information.

## 11.8. Lagged Feature Importance

![Figure 13. Top eight Random Forest lagged features](Fig3_Top8_RF_Lags_EN.png)

**Figure 13.** Eight leading lagged features identified in the Random Forest importance analysis.

The lagged-feature analysis provides information about the temporal structure of the predictor relationships.

It helps identify which previous meteorological conditions and temporal intervals contributed most strongly to the model's estimation process.

The importance of a lagged variable indicates predictive usefulness within the fitted model. It does not establish a causal influence on drought development.

## 11.9. Random Forest Feature Importance

![Figure 14. Random Forest feature importance](Fig4_RF_Feature_Importance_EN.png)

**Figure 14.** Random Forest feature-importance results across the study provinces and drought indices.

Random Forest importance provides an additional perspective on the relative contribution of individual lagged predictors.

The results can be used to investigate whether the most influential meteorological variables remain consistent across the three provinces or vary according to the drought accumulation period.

---

# 12. Integrated Model and Driver Synthesis

## 12.1. Consolidated Model Performance

![Figure 15. Stage 8 model synthesis](Fig1_Stage8_Model_Synthesis_EN.png)

**Figure 15.** Consolidated model-performance synthesis for Van, Bitlis and Hakkâri.

The synthesis combines the model-performance results across provinces and drought indices.

The figure demonstrates that SPI-12 generally produced lower prediction errors than SPI-3.

XGBoost achieved the strongest overall performance, although the best SPI-3 model in Bitlis was SVR.

The differences between provinces indicate that the performance of machine learning algorithms is geographically dependent.

## 12.2. Consolidated Meteorological Driver Synthesis

![Stage 8 driver synthesis](Fig2_Stage8_Driver_Synthesis_EN.png)

**Additional synthesis figure.** Comparative representation of meteorological driver contributions across provinces and drought accumulation periods.

The driver synthesis provides a regional overview of the relative importance of precipitation, temperature and relative humidity.

The results reinforce the dominant contribution of precipitation in XGBoost and the comparatively strong contribution of temperature in several Random Forest models.

The differences between SPI-3 and SPI-12 also indicate that the relative importance of meteorological predictors changes with the accumulation period.

---

# 13. Discussion

## 13.1. Why Was SPI-12 Predicted More Accurately?

One of the most important findings is the higher predictive performance obtained for SPI-12 compared with SPI-3.

The average XGBoost R² increased from 0.5375 for SPI-3 to 0.8445 for SPI-12.

Similarly, mean RMSE decreased from 0.6842 to 0.3676.

A possible explanation is the temporal smoothing associated with longer precipitation accumulation periods. SPI-12 represents accumulated precipitation conditions over a longer interval and may therefore contain more persistent temporal signals than SPI-3.

The lagged predictor structure may be particularly effective at representing these persistent relationships.

By contrast, SPI-3 is more sensitive to short-term precipitation fluctuations. These fluctuations may be more difficult to estimate using a limited set of monthly meteorological predictors.

This interpretation is consistent with the observed model-performance differences, although further analysis would be required to isolate the contribution of temporal persistence from other factors.

## 13.2. Why Did Prediction Performance Differ Among Provinces?

The strongest SPI-12 result was obtained in Van, followed by Bitlis.

Hakkâri showed lower prediction performance for the same drought index.

These differences may reflect variations in local precipitation regimes, topographic influences, atmospheric conditions and the temporal structure of the meteorological predictors.

However, the present research does not independently test the physical mechanisms responsible for these differences.

The results should therefore be interpreted as geographical variation in model predictability rather than direct evidence of a specific climatic process.

## 13.3. Precipitation as the Dominant XGBoost Predictor

Precipitation was the leading predictor group in all three XGBoost SPI-3 models.

Its contribution ranged from 55.04% in Hakkâri to 56.46% in Bitlis.

The same pattern was observed for SPI-12, where precipitation contributions ranged from 43.36% in Van to 52.97% in Bitlis.

This result is consistent with the construction of SPI as a precipitation-based drought index.

Nevertheless, the importance of temperature and relative humidity demonstrates that meteorological predictors beyond precipitation also contain information useful for estimating the temporal evolution of SPI.

## 13.4. Differences Between Random Forest and XGBoost Importance

The variable-importance analysis also reveals differences between the two tree-based algorithms.

Random Forest frequently assigned a larger contribution to temperature, whereas XGBoost emphasized precipitation.

This difference should not be interpreted as a contradiction.

Random Forest and XGBoost use different importance calculations and optimize their tree structures differently. Correlated predictors may also distribute importance differently among variables.

Consequently, the importance percentages should be interpreted within each algorithm rather than treated as directly interchangeable measures of physical influence.

## 13.5. Predictive Accuracy and Drought Extremes

The evaluation metrics summarize average prediction errors over the test period.

However, drought-monitoring applications also require accurate representation of the strongest negative SPI values.

A model may reproduce near-normal conditions relatively well while underestimating the magnitude of extreme drought events.

For this reason, RMSE, MAE and R² should not be regarded as sufficient measures of operational drought-warning performance.

Future evaluation should include drought-category accuracy, extreme-event recall, false-alarm rates and event-onset detection.

---

# 14. Methodological Considerations and Limitations

The results should be interpreted in the context of the following methodological considerations.

## 14.1. Spatial Representation

Each province is represented by a selected NASA POWER grid location.

The results therefore describe the selected representative locations rather than spatially averaged provincial conditions.

The complex topography of Eastern Türkiye may produce substantial climatic variability within individual provinces.

Future research should incorporate multiple grid cells or meteorological station observations to evaluate within-province spatial heterogeneity.

## 14.2. NASA POWER Data Characteristics

NASA POWER provides gridded meteorological information derived from satellite and modelling systems.

Although this source enables consistent regional analysis, its values should not be treated as identical to direct meteorological station observations.

Independent validation against Turkish State Meteorological Service observations would strengthen the reliability of the results.

## 14.3. SPI Calibration and Temporal Information Leakage

The current R workflow calculates SPI using the complete 1981–2025 precipitation series before constructing the training and testing datasets.

Consequently, the distribution used to standardize SPI incorporates information from the testing period.

Although the machine learning predictors are constructed using lagged values, the SPI calibration itself is not completely independent of the testing period.

This distinction is important when interpreting the reported results as out-of-sample prediction performance.

A stricter forecasting experiment should estimate the SPI calibration parameters using only the training period or a predefined reference climatology and then apply those fixed parameters to the test period.

The resulting test SPI series should be evaluated without recalibrating the distribution using future observations.

## 14.4. Temporal Dependence

SPI is a temporally dependent index, particularly at longer accumulation periods.

The use of lagged SPI values allows the machine learning models to represent this persistence.

However, high predictive performance may partly reflect the autocorrelation structure of the target variable.

Future studies should compare the machine learning models with simple persistence and autoregressive benchmarks.

## 14.5. Hyperparameter Optimization

The models were implemented using fixed parameter settings.

A systematic hyperparameter optimization procedure was not conducted in the current workflow.

Future work could incorporate time-series cross-validation and rolling-origin validation to evaluate whether alternative parameter configurations improve generalization.

## 14.6. Statistical Significance of Model Differences

Differences in RMSE, MAE and R² describe predictive performance but do not automatically establish statistically significant differences between algorithms.

The earlier Stage 5 evaluation includes paired Wilcoxon comparisons of absolute prediction errors. However, the Stage 4, Stage 5 and Stage 8 output tables contain differences in some model metrics.

The consolidated Stage 8 results are used as the primary descriptive comparison in this README. The earlier pairwise tests should be regenerated from the same final prediction outputs before they are used to support definitive statistical claims.

## 14.7. Feature Importance and Causality

Variable importance measures the contribution of predictors to a fitted model.

It does not demonstrate that a variable directly causes drought conditions.

The importance of correlated temperature variables may be distributed across several predictors, and different algorithms may assign different importance values.

The driver analysis should therefore be interpreted as a model-based assessment of predictive contribution.

## 14.8. Forecasting Scope

The current research evaluates historical one-step-ahead monthly SPI estimation using lagged predictors.

It does not constitute a validated multi-year drought projection or a future climate-change scenario analysis.

The results should not be interpreted as predictions of future drought conditions beyond the historical testing period.

---

# 15. Recommendations for Further Research

The present framework provides several opportunities for methodological development.

Future research could incorporate:

1. Rolling-origin time-series validation.
2. Training-period-only SPI calibration.
3. Persistence and autoregressive benchmark models.
4. Seasonal and extreme-drought-specific performance metrics.
5. Prediction uncertainty and confidence intervals.
6. SHAP-based explainability.
7. Additional nonlinear algorithms, subject to computational feasibility.
8. Independent validation using meteorological station observations.
9. Multi-grid-cell analysis to represent provincial spatial variability.
10. Separate evaluation of drought onset, duration and recovery.

These extensions would help distinguish genuine forecasting skill from the temporal persistence inherent in standardized drought indices.

---

# 16. Main Scientific Findings

The principal findings of the research can be summarized as follows:

**First**, near-normal conditions represented the largest share of both SPI-3 and SPI-12 classifications across the three study provinces.

**Second**, Bitlis recorded the lowest SPI-3 minimum value (-3.29), while Hakkâri recorded the lowest SPI-12 minimum value (-2.50).

**Third**, Van had the highest reported SPI-12 drought percentage in the supplied drought-summary table (15.74%).

**Fourth**, machine learning algorithms generally achieved substantially stronger performance for SPI-12 than for SPI-3.

**Fifth**, XGBoost achieved the strongest average performance for SPI-12, with a mean RMSE of 0.3676, mean MAE of 0.2668 and mean R² of 0.8445.

**Sixth**, XGBoost also achieved the lowest average RMSE and MAE for SPI-3, although its average R² was only marginally higher than that of SVR.

**Seventh**, Van exhibited the strongest individual model performance, with an SPI-12 XGBoost R² of 0.9115.

**Eighth**, Bitlis achieved its best SPI-3 performance using SVR, demonstrating that the optimal algorithm can vary according to the drought accumulation period and geographical setting.

**Ninth**, precipitation was the dominant predictor group in all three SPI-3 XGBoost models and remained the leading group in all three SPI-12 XGBoost models.

**Tenth**, temperature and relative humidity also contributed to drought-index estimation, although their relative importance varied among provinces and algorithms.

---

# 17. Conclusion

This study developed a comparative machine learning framework to investigate meteorological drought prediction in Van, Bitlis and Hakkâri during 1981–2025.

The analysis combined NASA POWER monthly meteorological information, SPI-3 and SPI-12 drought indices, lagged predictor construction, three machine learning algorithms and model-based variable-importance assessment.

The results demonstrate that drought prediction performance is strongly dependent on the accumulation period and geographical setting.

SPI-12 was predicted more accurately than SPI-3 across the three provinces. XGBoost achieved the strongest average performance for both drought indices, while SVR provided the best SPI-3 result for Bitlis.

The strongest individual prediction was obtained for Van SPI-12, where XGBoost achieved an R² of 0.9115. Bitlis also demonstrated strong SPI-12 performance, whereas Hakkâri exhibited comparatively lower predictability.

The variable-importance analysis identified precipitation as the leading predictor group in the XGBoost models. Temperature and relative humidity also contributed to the estimation of drought-index variability, with their relative contributions changing across provinces and accumulation periods.

The findings indicate that machine learning provides a useful complementary approach to conventional meteorological drought assessment. Nevertheless, the interpretation of predictive performance must account for temporal dependence, SPI calibration, spatial representation and the distinction between predictive association and physical causality.

Overall, the research provides a reproducible R-based framework for examining the temporal and geographical variability of meteorological drought prediction in Eastern Türkiye.

---

# 18. Data Availability and Reproducibility

The repository contains the principal data products, analytical scripts, model evaluation outputs and graphical visualizations generated during the research.

The R scripts are organized into sequential analytical stages.

| Script | Main analytical function |
|---|---|
| `code1..R` | NASA POWER data acquisition and quality control |
| `code2..R` | SPI-3 and SPI-12 calculation and drought classification |
| `code3..R` | Machine learning model development and initial importance analysis |
| `code4..R` | Meteorological driver-importance analysis |
| `code5..R` | Model evaluation, ranking and statistical comparison |
| `code6..R` | Consolidated model-performance synthesis |

The main result files include:

- `Eastern_Turkiye_SPI3_SPI12_1981_2025.xlsx`
- `Eastern_Turkiye_Stage4_ML_Results.xlsx`
- `Eastern_Turkiye_Stage5_Evaluation.xlsx`
- `Eastern_Turkiye_Stage6_Variable_Importance.xlsx`
- `Eastern_Turkiye_Stage8_Synthesis.xlsx`

The repository also provides CSV versions of selected result tables.

## 18.1. Software Environment

The analysis was conducted in R.

Principal packages include:

- `nasapower`
- `dplyr`
- `tidyr`
- `purrr`
- `lubridate`
- `SPEI`
- `randomForest`
- `xgboost`
- `e1071`
- `ggplot2`
- `openxlsx`
- `readr`
- `stringr`

For full computational reproducibility, package versions, data retrieval dates and the final validated modelling configuration should be recorded alongside the analytical scripts.

---

# 19. References

Breiman, L. (2001). Random Forests. *Machine Learning*, 45, 5–32. https://doi.org/10.1023/A:1010933404324

Chen, T., & Guestrin, C. (2016). XGBoost: A Scalable Tree Boosting System. *Proceedings of the 22nd ACM SIGKDD International Conference on Knowledge Discovery and Data Mining*, 785–794. https://doi.org/10.1145/2939672.2939785

Guttman, N. B. (1999). Accepting the Standardized Precipitation Index: A Calculation Algorithm. *Journal of the American Water Resources Association*, 35(2), 311–322.

McKee, T. B., Doesken, N. J., & Kleist, J. (1993). The Relationship of Drought Frequency and Duration to Time Scales. *Proceedings of the 8th Conference on Applied Climatology*, 179–184.

NASA POWER. Prediction of Worldwide Energy Resources. Data Methodology and Documentation. https://power.larc.nasa.gov/docs/methodology/

Schölkopf, B., & Smola, A. J. (2004). A Tutorial on Support Vector Regression. *Statistics and Computing*, 14, 199–222.

World Meteorological Organization (WMO). (2012). *Standardized Precipitation Index User Guide*. WMO-No. 1090. Geneva: World Meteorological Organization.

---

# 20. Author

**Ahmet Solmaz**

Geography | Climatology | Hydroclimatology | Machine Learning

This research is part of an ongoing scientific portfolio focused on climate variability, meteorological drought, hydroclimatic analysis and quantitative environmental research.

---

**Repository:** Machine Learning-Based Meteorological Drought Prediction in Eastern Türkiye (1981–2025)

**Study Region:** Van – Bitlis – Hakkâri, Türkiye

**Research Period:** 1981–2025

**Author:** Ahmet Solmaz
