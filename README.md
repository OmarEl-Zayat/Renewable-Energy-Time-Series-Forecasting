# 🌱 Renewable Energy Time Series Forecasting

Time series analysis and forecasting of total U.S. renewable energy consumption (1973-2023), done twice on the same series: a multiplicative seasonal decomposition with a linear trend for the monthly path, and a Box-Jenkins ARIMA model on the annual series for a five-year projection.

## Overview

The series is monthly U.S. renewable energy consumption in trillion British thermal units, covering hydroelectric, geothermal, solar, wind and biomass across all sectors. Two questions drive the work: how much of the movement is trend and how much is season, and what does the next five years look like. The monthly series answers the first, the annual series the second.

## Dataset

- **Source:** U.S. Energy Information Administration, accessed through Kaggle ("Renewable Energy Consumption in the U.S.", Alistair King)
- **612 monthly observations**, January 1973 to December 2023
- **51 annual observations** after aggregation, used for the Box-Jenkins analysis so that seasonality is removed rather than modelled
- Variables include the fuel breakdown (hydroelectric, geothermal, solar, wind, wood, waste, biofuels) and the sector split; the analysis works on `Total Renewable Energy`

## Tools & Technologies

R: dplyr, tseries, forecast

## Methodology

1. Monthly and annual series prepared from the raw fuel/sector rows
2. Multiplicative decomposition (the seasonal amplitude grows with the level, so an additive model is not appropriate)
3. Linear regression on the trend component for the one-year monthly forecast
4. Stationarity testing with the Augmented Dickey-Fuller test at each differencing step
5. ACF and PACF inspection on the stationary series to bound the model order
6. `auto.arima` with the differencing order fixed at d = 2, model chosen on AIC
7. Residual diagnostics: residual plot, residual ACF, histogram, Ljung-Box test

## Results

- The series is non-stationary as given (ADF p = 0.6573). One difference is not enough (p = 0.293); the second difference is stationary (p = 0.01)
- The seasonal index peaks in January at 1.0433 and bottoms in September at 0.937, consistent with winter heating demand
- Trend regression: R-squared 0.7837, p < 2.2e-16
- Selected model: **ARIMA(3, 2, 0)**, ar1 = -0.7695, ar2 = -0.5998, ar3 = -0.2418, AIC 441.02 (AICc 441.91, BIC 448.67)
- Residuals pass the Ljung-Box test (p = 0.2593), so they behave as white noise
- One-year monthly forecast: 515.88 trillion BTU in the peak month (January), 461.56 in the lowest month
- Five-year annual forecast: 532.26 (2025) rising to 536.94 trillion BTU (2029)

## Project Structure

```
renewable-energy-time-series/
├── README.md
└── Time Series project/
    ├── Time Series Project.docx
    ├── Time Series Project_Final.R
    └── dataset.csv
```

## Notes

The script reads the dataset through `file.choose()`, so it prompts for `dataset.csv` when run interactively. The folder and file names are the ones from the original submission.
