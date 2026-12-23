#Install these packages firt thing:
#install.packages("tseries")
#install.packages("forecast")

# 1. Load the library 
library(dplyr)
library(tseries)
library(forecast)

# 2. Read the dataset 
print("Please select the 'dataset.csv' file...")
data <- read.csv(file.choose())

# 3. Fix the character issue 
data$Total.Renewable.Energy <- as.numeric(data$Total.Renewable.Energy)

# 4. Prepare the Monthly Data
monthly_data <- data %>%
  group_by(Year, Month) %>%
  summarise(Total_Energy = sum(Total.Renewable.Energy, na.rm = TRUE), .groups = 'drop') %>%
  arrange(Year, Month)

# 5. Prepare the Annual Data for Box-Jenkins Analysis
annual_data <- monthly_data %>%
  group_by(Year) %>%
  summarise(Annual_Avg_Energy = mean(Total_Energy, na.rm = TRUE)) %>%
  arrange(Year)

# 6. Convert Data Frames to Time Series (ts) Objects
ts_monthly <- ts(monthly_data$Total_Energy, start = c(1973, 1), frequency = 12)
ts_annual <- ts(annual_data$Annual_Avg_Energy, start = 1973, frequency = 1)

# 7. Verify the prepared data
print("--- Monthly Data (First 6 months) ---")
head(ts_monthly)

print("--- Annual Data (First 6 years) ---")
head(ts_annual)

# 8. Plot the Annual Time Series 
plot(ts_annual, 
     main = "Annual Total Renewable Energy Consumption (1973-2023)",
     ylab = "Total Renewable Energy",
     xlab = "Year",
     col = "darkblue",
     lwd = 2)

# 9. Perform the Augmented Dickey-Fuller (ADF) Test to check for Stationarity
print("--- ADF Test for Stationarity ---")
adf.test(ts_annual)

# 10. Plot the ACF and PACF side by side to identify p and q for ARIMA
par(mfrow=c(1,2))
acf(ts_annual, main="ACF of Annual Data")
pacf(ts_annual, main="PACF of Annual Data")
par(mfrow=c(1,1)) 

# 11. Take the first difference to make the series stationary (d = 1)
ts_annual_diff <- diff(ts_annual)

# 12. Plot the differenced series
plot(ts_annual_diff, 
     main = "First Differenced Annual Energy Data", 
     ylab = "Difference", 
     xlab = "Year", 
     col = "red", 
     lwd = 2)

# 13. Perform the ADF Test again on the differenced data
print("--- ADF Test for Differenced Data ---")
adf.test(ts_annual_diff)

# 14. Plot the ACF and PACF for the differenced data
par(mfrow=c(1,2))
acf(ts_annual_diff, main="ACF (After Differencing)")
pacf(ts_annual_diff, main="PACF (After Differencing)")
par(mfrow=c(1,1))

# 15. Take the second difference (d = 2)
ts_annual_diff2 <- diff(ts_annual, differences = 2)

# 16. Plot the second differenced series
plot(ts_annual_diff2, 
     main = "Second Differenced Annual Energy Data (d=2)", 
     ylab = "Second Difference", 
     xlab = "Year", 
     col = "darkgreen", 
     lwd = 2)

# 17. Perform the ADF Test again on the second difference
print("--- ADF Test for Second Differenced Data ---")
adf.test(ts_annual_diff2)

# 18. Plot the ACF and PACF for d=2
par(mfrow=c(1,2))
acf(ts_annual_diff2, main="ACF (After Second Difference)")
pacf(ts_annual_diff2, main="PACF (After Second Difference)")
par(mfrow=c(1,1))

# 19. Fit the best ARIMA model automatically
final_model <- auto.arima(ts_annual, d=2, stepwise = FALSE, approximation = FALSE)

# 20. Display the final model summary
print("--- Final ARIMA Model Summary ---")
summary(final_model)

# 21. Perform Diagnosis Tests on the residuals
# (The p-value of the Ljung-Box test should be > 0.05 for a good model)
print("--- Ljung-Box Test (Diagnosis) ---")
checkresiduals(final_model)

# 22. Forecast for the next 5 years
forecast_arima <- forecast(final_model, h = 5)

# 23. Plot the Forecast
plot(forecast_arima, 
     main = "5-Year Forecast of Total Renewable Energy (ARIMA)", 
     xlab = "Year", 
     ylab = "Total Renewable Energy", 
     col = "blue", 
     lwd = 2)

# 24. Print the forecasted values 
print("--- Forecasted Values (Next 5 Years) ---")
print(forecast_arima)

# 25. Plot the Monthly Time Series 
plot(ts_monthly, 
     main = "Monthly Total Renewable Energy Consumption (1973-2023)",
     ylab = "Total Renewable Energy",
     xlab = "Year",
     col = "red",
     lwd = 2)

# 26. Apply the Decomposition Method
decomp_model <- decompose(ts_monthly, type = "multiplicative")

# 27. Plot the Decomposition
plot(decomp_model, col = "darkred")

# 28. Get the Seasonal Indices 
print("--- Seasonal Indices for the 12 Months ---")
print(decomp_model$figure)

# 29. Calculate the de-seasonalized TS
deseasonalized_ts <- ts_monthly / decomp_model$seasonal

# 30. Apply regression on the de-seasonalized TS
t <- 1:length(ts_monthly)
reg_model <- lm(deseasonalized_ts ~ t)
print("--- Regression Model Summary ---")
summary(reg_model)

# 31. Forecast the trend for the next 12 months (1 year ahead)
new_t <- (length(ts_monthly) + 1):(length(ts_monthly) + 12)
trend_forecast_95 <- predict(reg_model, newdata = data.frame(t = new_t), interval = "prediction", level = 0.95)
trend_forecast_80 <- predict(reg_model, newdata = data.frame(t = new_t), interval = "prediction", level = 0.80)

# 32. Extract the seasonal indices for the next 12 months
last_month <- cycle(ts_monthly)[length(ts_monthly)]
next_months <- ((last_month:(last_month + 11)) %% 12) + 1
future_seasonal_indices <- decomp_model$figure[next_months]

# 33. Calculate final forecast with all intervals (Matching ARIMA structure)
final_forecast <- trend_forecast_95[, "fit"] * future_seasonal_indices
final_lower_80 <- trend_forecast_80[, "lwr"] * future_seasonal_indices
final_upper_80 <- trend_forecast_80[, "upr"] * future_seasonal_indices
final_lower_95 <- trend_forecast_95[, "lwr"] * future_seasonal_indices
final_upper_95 <- trend_forecast_95[, "upr"] * future_seasonal_indices

# Combine results into a comprehensive data frame matching ARIMA format
forecast_results <- data.frame(
  Point_Forecast = final_forecast,
  Lo_80 = final_lower_80,
  Hi_80 = final_upper_80,
  Lo_95 = final_lower_95,
  Hi_95 = final_upper_95
)
print("--- Complete 1-Year Forecast (Matching ARIMA Columns) ---")
print(forecast_results)

# 34. Plot the final forecast
# First, create a time series object for the forecast to plot correctly
start_year <- as.numeric(time(ts_monthly)[length(ts_monthly)]) + 1/12
forecast_ts <- ts(final_forecast, start = start_year, frequency = 12)

plot(ts_monthly, 
     xlim = c(2015, 2025), # Zoomed in to see the forecast clearly
     main = "1-Year Forecast using Regression & Seasonal Indices", 
     ylab = "Total Renewable Energy", 
     xlab = "Year", 
     col = "darkred", 
     lwd = 2)
lines(forecast_ts, col = "purple", lwd = 3)