#########################################
# Required Assignment - Big Data in Investments #
# Individual Test: 1 ETF vs Benchmark   #
#########################################

# Set working directory
# ...

#    1. Import required libraries
library(BDIort)      # Custom package for backtesting and performance analysis
library(quantmod)    # Package for downloading financial data from Yahoo Finance

#    2. Extract historical data from Yahoo Finance
initDate = '2011-08-20'   # Start date for data extraction
endDate = '2026-02-20'    # End date for data extraction

# MODIFY: ETF symbol to test
ETF = 'EWY'   # Options: VGK, EWY, EWC, VWO

# Download ETF price data from Yahoo Finance
getSymbols(ETF, src = "yahoo", from = initDate, to = endDate)

# Download benchmark data (ACWX - MSCI ACWI ex USA Index)
getSymbols('ACWX', src = "yahoo", from = initDate, to = endDate)

#    3. Create technical indicators and split data into train and test
# MODIFY: lag and split (split always 0.86 = 86% train, 14% test)
MI_LAG = 2   # Number of lag periods for indicator calculation

# Create ML-ready dataset for the ETF (classification target)
x = ml_base(get(ETF), lag = MI_LAG, target = "classification", split = 0.86)

# Create ML-ready dataset for the benchmark
bmrk = ml_base(ACWX, lag = MI_LAG, target = "classification", split = 0.86)

# Verify date ranges for train and test sets
cat("Train from:", as.character(index(first(x$x.train))), 
    "to:", as.character(index(last(x$x.train))), "\n")
cat("Test from:", as.character(index(first(x$x.test))), 
    "to:", as.character(index(last(x$x.test))), "\n")

#    4. Machine Learning Model
# Linear regression to predict returns based on technical indicators
reg = lm(y ~ ., data = x$IND.train)

# MODIFY: cutoff threshold for signal generation
punto_corte = 0.01

# Generate trading signals: 1 (long) if prediction > cutoff, -1 (short/cash) otherwise
pred.train = ifelse(predict(reg, newdata = x$IND.train) > punto_corte, 1, -1)
pred.test = ifelse(predict(reg, newdata = x$IND.test) > punto_corte, 1, -1)

#    5. Portfolio creation, Backtesting and Results Analysis

# Initial portfolio parameters
initEq = 1000000           # Initial equity ($1,000,000)
interest = 0.025           # Risk-free interest rate (2.5%)
transaction.fee = 0.01     # Transaction fee per trade (1%)
advisory.fee = 0.01        # Advisory/management fee (1%)

#-------------------------------------------
# BACKTESTING ON TRAIN DATA
#-------------------------------------------

# Create strategy object for ETF with generated signals
a1 = new_strategy(Ad(x$x.train), pred.train)

# Create benchmark strategy (simple buy & hold long position)
b1 = new_strategy(Ad(bmrk$x.train), start = 'long')

# Run backtest for the strategy
a2 = backtesting(a1, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Strategy', trace = FALSE)

# Run backtest for the benchmark
b2 = backtesting(b1, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Benchmark', trace = FALSE)

cat("\n--- TRAIN RESULTS ---\n")
performance(a2, b2, rf = interest)        # Show performance metrics
relativeperformance(a2, b2)                # Show relative performance vs benchmark

#-------------------------------------------
# BACKTESTING ON TEST DATA
#-------------------------------------------

# Create strategy object for test period
a3 = new_strategy(Ad(x$x.test), pred.test)

# Create benchmark strategy for test period
b3 = new_strategy(Ad(bmrk$x.test), start = 'long')

# Run backtests on test data
a4 = backtesting(a3, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Strategy', trace = FALSE)
b4 = backtesting(b3, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Benchmark', trace = FALSE)

cat("\n--- TEST RESULTS ---\n")
performance(a4, b4, rf = interest)
relativeperformance(a4, b4)

#-------------------------------------------
# BACKTESTING ON FULL DATA (train + test)
#-------------------------------------------

# Combine train and test data for full period backtest
a5 = new_strategy(Ad(rbind(x$x.train, x$x.test)), c(pred.train, pred.test))
b5 = new_strategy(Ad(rbind(bmrk$x.train, bmrk$x.test)), start = 'long')

a6 = backtesting(a5, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Strategy', trace = FALSE)
b6 = backtesting(b5, initEq, interest, transaction.fee, advisory.fee, 1, 
                 name = 'Benchmark', trace = FALSE)

cat("\n--- TOTAL RESULTS ---\n")
performance(a6, b6, rf = interest)
relativeperformance(a6, b6)

# View number of trades executed in test period
get_trades(a4)

# View final account balance after test period
get_account(a4)
