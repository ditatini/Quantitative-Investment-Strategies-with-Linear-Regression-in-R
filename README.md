# Big Data in Investments - Portfolio Strategy Analysis

## 📋 Project Overview

This project implements quantitative investment strategies using machine learning techniques (linear regression) to generate trading signals for ETFs. The analysis compares active ML-driven strategies against passive benchmark (buy & hold) approaches.

**Course:** Big Data in Investments  
**Language:** R  
**Data Source:** Yahoo Finance  

---

## 📊 Project Structure


### File Descriptions

| File | Description |
|------|-------------|
| `ETF_vs_BENCHMARK.R` | Compares a single ETF strategy against the ACWX benchmark using classification-based ML signals |
| `BDI_Obligatorio.R` | Implements a multi-ETF portfolio (4 ETFs) with capital allocation weights, comparing against the benchmark |

---

## 🎯 Investment Universe

### ETFs Used

| Symbol | Name | Region/Asset Class |
|--------|------|-------------------|
| **VGK** | Vanguard FTSE Europe ETF | Europe |
| **EWY** | iShares MSCI South Korea ETF | South Korea |
| **VWO** | Vanguard FTSE Emerging Markets ETF | Emerging Markets |
| **EWC** | iShares MSCI Canada ETF | Canada |
| **ACWX** | iShares MSCI ACWI ex USA | Global ex-US (Benchmark) |

---

## ⚙️ Methodology

### Data Processing
- **Period:** August 20, 2011 - February 20, 2026
- **Train/Test Split:** 86% train, 14% test
- **Technical Indicators:** Created using `ml_base()` function with lag = 2 periods

### Machine Learning Model
- **Algorithm:** Linear Regression
- **Target Types:**
  - Classification (ETF_vs_BENCHMARK.R)
  - Regression (BDI_Obligatorio.R for most ETFs)
- **Signal Generation:** Predictions compared against cutoff thresholds

### Backtesting Parameters

| Parameter | ETF_vs_BENCHMARK.R | BDI_Obligatorio.R |
|-----------|-------------------|-------------------|
| Initial Equity | $1,000,000 | $1,000,000 |
| Risk-Free Rate | 2.5% | 2.5% |
| Transaction Fee | 1.0% | 0.1% |
| Advisory Fee | 1.0% | 1.0% |

### Portfolio Weights (BDI_Obligatorio.R)
| ETF | Weight |
|-----|--------|
| VGK | 31% |
| EWY | 7% |
| VWO | 54% |
| EWC | 8% |

---

## 🚀 How to Run

### Prerequisites

Install required R packages:
```r
install.packages("quantmod")
# Note: BDIort is a custom package - ensure it's available in your environment

