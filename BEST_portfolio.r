#########################################
# Required Assignment - Big Data in Investments #
#########################################

# Set working directory
# ...

#    1. Import required libraries
library(BDIort)      # Custom package for backtesting and performance analysis
library(quantmod)    # Package for downloading financial data from Yahoo Finance

#    2. Extract historical data from Yahoo Finance
initDate = '2011-08-20'   # Start date for data extraction
endDate = '2026-02-20'    # End date for data extraction

# Define symbols: 4 ETFs for portfolio + 1 benchmark
Symbols = c('VGK', 'EWY', 'VWO', 'EWC', 'ACWX')
# VGK: Vanguard FTSE Europe ETF
# EWY: iShares MSCI South Korea ETF
# VWO: Vanguard FTSE Emerging Markets ETF
# EWC: iShares MSCI Canada ETF
# ACWX: iShares MSCI ACWI ex USA (benchmark)

# Download all symbols from Yahoo Finance
getSymbols(Symbols = c(Symbols), 
           src = "yahoo", 
           from = initDate,
           to = endDate)

#    3. Create technical indicators and split data into train and test
# ml_base creates indicators and splits data (86% train, 14% test by default)

# VGK: Using regression target (predicts actual returns, not just direction)
x1 = ml_base(VGK, lag = 2, target = "regression", external = NULL, split = 0.86)

# EWY: Using classification target (predicts up/down direction)
x2 = ml_base(EWY, lag = 2, target = "classification", external = NULL, split = 0.86)

# VWO: Using regression target
x3 = ml_base(VWO, lag = 2, target = "regression", external = NULL, split = 0.86)

# EWC: Using regression target
x4 = ml_base(EWC, lag = 2, target = "regression", external = NULL, split = 0.86)

# Benchmark: ACWX (global ex-US index)
bmrk = ml_base(ACWX, lag = 2, target = "regression", external = NULL, split = 0.86)

# Alternative way to verify train/test date ranges
cat("Train from:", as.character(index(first(x1$x.train))), 
    "to:", as.character(index(last(x1$x.train))), "\n")
cat("Test from:", as.character(index(first(x1$x.test))), 
    "to:", as.character(index(last(x1$x.test))), "\n")

#    4. Machine Learning Models
#    Using linear regression to generate trading signals for each ETF

# Vanguard FTSE Europe ETF (VGK)
reg1 = lm(y ~ ., data = x1$IND.train)   # Linear regression model

punto_corte = -0.0095    # Cutoff threshold (negative because strategy works on mean reversion)
pred.train1 = ifelse(predict(reg1, newdata = x1$IND.train) > punto_corte, 1, -1)
pred.test1 = ifelse(predict(reg1, newdata = x1$IND.test) > punto_corte, 1, -1)

# iShares MSCI South Korea ETF (EWY)
reg2 = lm(y ~ ., data = x2$IND.train)

punto_corte = 0.01       # Positive cutoff for momentum strategy
pred.train2 = ifelse(predict(reg2, newdata = x2$IND.train) > punto_corte, 1, -1)
pred.test2 = ifelse(predict(reg2, newdata = x2$IND.test) > punto_corte, 1, -1)

# Vanguard FTSE Emerging Markets ETF (VWO)
reg3 = lm(y ~ ., data = x3$IND.train)

punto_corte = -0.0072    # Slightly negative cutoff
pred.train3 = ifelse(predict(reg3, newdata = x3$IND.train) > punto_corte, 1, -1)
pred.test3 = ifelse(predict(reg3, newdata = x3$IND.test) > punto_corte, 1, -1)

# iShares MSCI Canada ETF (EWC)
reg4 = lm(y ~ ., data = x4$IND.train)

punto_corte = -0.05      # Larger negative cutoff for Canada ETF
pred.train4 = ifelse(predict(reg4, newdata = x4$IND.train) > punto_corte, 1, -1)
pred.test4 = ifelse(predict(reg4, newdata = x4$IND.test) > punto_corte, 1, -1)

# Uncomment to view the indicator matrix
# View(x1$IND.train)

#    4.1 Save strategies in matrices (for easy portfolio construction)

# Combine all signals into matrices
pred.train = cbind(VGK = pred.train1, EWY = pred.train2, 
                   VWO = pred.train3, EWC = pred.train4)
pred.test = cbind(VGK = pred.test1, EWY = pred.test2, 
                  VWO = pred.test3, EWC = pred.test4)

# Combine all price data (adjusted closes)
precio.train = cbind(VGK = Ad(x1$x.train), EWY = Ad(x2$x.train), 
                     VWO = Ad(x3$x.train), EWC = Ad(x4$x.train))
precio.test = cbind(VGK = Ad(x1$x.test), EWY = Ad(x2$x.test), 
                    VWO = Ad(x3$x.test), EWC = Ad(x4$x.test))

###########################################
#    5. Portfolio creation, Backtesting and Results Analysis
###########################################

# Portfolio parameters
initEq = 1000000           # Initial equity ($1,000,000)
interest = 0.025           # Risk-free interest rate (2.5%)
transaction.fee = 0.001    # Transaction fee per trade (0.1%)
advisory.fee = 0.01        # Advisory/management fee (1%)

# max.position: How to distribute capital among the 4 ETFs
# These weights aim to replicate the benchmark's regional exposure
max.position = c(0.31, 0.07, 0.54, 0.08)  # VGK, EWY, VWO, EWC
# Alternative weight distribution (commented out)
# max.position = c(0.31, 0.21, 0.30, 0.18)

#-------------------------------------------
# BACKTESTING ON TRAIN DATA
#-------------------------------------------

# Active portfolio (our ML strategy with multiple ETFs)
a1 = new_strategy(precio.train, pred.train)
a2 = backtesting(a1, initEq, interest, transaction.fee, advisory.fee, 
                 max.position, name = 'Portfolio', trace = FALSE)

# Passive benchmark (ACWX buy & hold for same period)
b1 = new_strategy(Ad(bmrk$x.train), start = 'long')
b2 = backtesting(b1, initEq, interest, transaction.fee, advisory.fee, 
                 1, name = 'Benchmark', trace = FALSE)

# Display performance metrics
performance(a2, b2, rf = interest) 
relativeperformance(a2, b2)

#-------------------------------------------
# BACKTESTING ON TEST DATA
#-------------------------------------------

# Active portfolio on test data
a3 = new_strategy(precio.test, pred.test)
a4 = backtesting(a3, initEq, interest, transaction.fee, advisory.fee, 
                 max.position, name = 'Portfolio', trace = FALSE)

# Benchmark on test data
b3 = new_strategy(Ad(bmrk$x.test), start = 'long')
b4 = backtesting(b3, initEq, interest, transaction.fee, advisory.fee, 
                 1, name = 'Benchmark', trace = FALSE)

# Display test period metrics
performance(a4, b4, rf = interest) 
relativeperformance(a4, b4)

#-------------------------------------------
# BACKTESTING ON FULL DATA (train + test combined)
#-------------------------------------------

# Combine all periods for full backtest
a5 = new_strategy(rbind(precio.train, precio.test), 
                  rbind(pred.train, pred.test))
a6 = backtesting(a5, initEq, interest, transaction.fee, advisory.fee, 
                 max.position, name = 'Portfolio', trace = FALSE)

b5 = new_strategy(Ad(rbind(bmrk$x.train, bmrk$x.test)), start = 'long')
b6 = backtesting(b5, initEq, interest, transaction.fee, advisory.fee, 
                 1, name = 'Benchmark', trace = FALSE)

# Display full period metrics
performance(a6, b6, rf = interest) 
relativeperformance(a6, b6)

# View number of trades executed in test period
get_trades(a4)

# View final account balance after test period
get_account(a4)

# View max_drawdown
drawdown_train = drawdown(a2 , digits=3, top=5)
drawdown_test = drawdown(a4 , digits=3, top=5)
