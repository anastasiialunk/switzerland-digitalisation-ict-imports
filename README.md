# Digitalisation and ICT Goods Imports in Switzerland

Exploratory data analysis in R, 2000–2020.

**Author:** Anastasiia Lunkova  
**Course:** Introduction to R for Data Science & Computational Social Science, University of Lucerne

## Research question

How is internet use associated with the share of ICT goods in total Swiss goods imports between 2000 and 2020?

## Data

The script includes two historical data series covering 21 years. Internet use is measured as a percentage of the population; ICT goods imports are measured as a percentage of total goods imports, not in CHF.

- [World Bank / ITU: Individuals using the Internet (% of population)](https://data.worldbank.org/indicator/IT.NET.USER.ZS) ([FRED data table](https://fred.stlouisfed.org/data/ITNETUSERP2CHE)).
- [World Bank / UNCTAD: ICT goods imports (% of total goods imports)](https://data.worldbank.org/indicator/TM.VAL.ICTG.ZS.UN) ([historical table via IndexMundi](https://www.indexmundi.com/facts/switzerland/ict-goods-imports)).

The embedded historical trade values are rounded to two decimal places; updated data releases may differ. No external data downloads are required.

## Reproduce the analysis

Open `Switzerland_ICT_Imports_Final.R` in RStudio. Install the required packages once:

```r
install.packages(c("dplyr", "ggplot2"))
```

Run the script using **Source**, or from the repository's root directory:

```r
source("Switzerland_ICT_Imports_Final.R")
```

To save four PNG figures and two CSV tables, set `export_results <- TRUE` in section 9 before running the script. Outputs are written to `results/` in the working directory.

## Methods and findings

The analysis joins the two series by year, checks missing values, calculates descriptive statistics, produces four visualisations, and examines Pearson correlation and a simple linear regression. A comparison of consecutive-year changes provides an additional check for the influence of time trends.

Internet use rose from 47.10% to 94.35%, while the ICT import share fell from 9.85% to 3.78%. The correlation in levels is approximately −0.954 (descriptive regression R² ≈ 0.909). The correlation of annual changes is weaker (approximately −0.446).

These results describe associations, not causal effects. The sample is small, annual observations may be autocorrelated, and a falling import share does not necessarily imply a fall in absolute import value.

## Repository contents

- `Switzerland_ICT_Imports_Final.R` — complete R analysis and embedded data.
- `README.md` — project overview and reproduction instructions.
- `results/analysis_data.csv` — merged annual dataset.
- `results/descriptive_statistics.csv` — descriptive statistics calculated from the embedded dataset.
- `results/*.svg` — four static previews reconstructed from the same data and chart specifications; running the R script with `export_results <- TRUE` produces the original ggplot2 charts as PNG files.

## Results and figures

[Download the analysis dataset](results/analysis_data.csv) · [Descriptive statistics](results/descriptive_statistics.csv)

### 1. Internet use over time

![Internet use in Switzerland](results/01_internet_use.svg)

### 2. ICT goods import share over time

![ICT goods imports in Switzerland](results/02_ict_import_share.svg)

### 3. Relationship between internet use and ICT goods import share

![Scatter plot and fitted linear relationship](results/03_relationship.svg)

### 4. Consecutive-year changes

![Annual changes in internet use and ICT goods import share](results/04_annual_changes.svg)

