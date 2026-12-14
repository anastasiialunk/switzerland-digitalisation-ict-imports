# ======================================================================
# Digitalisation and ICT Goods Imports in Switzerland (2000-2020)
# Introduction to R for Data Science & Computational Social Science
# Anastasiia Lonkova | University of Lucerne
# ======================================================================
# Research question:
# How is internet use associated with the share of ICT goods in total
# Swiss goods imports between 2000 and 2020?
#
# ICT = information and communication technology. Internet use is a
# proxy for digitalisation, not a complete measure of it. ICT imports
# are measured as a percentage of all goods imports, not in CHF.
# This is an exploratory analysis of one country's annual observations.
#
# Reproducibility: the two published data series are embedded below.
# No external files, API requests or machine-specific paths are needed.

# 1. Packages ----------------------------------------------------------
# If needed, run the next line once in the RStudio Console:
# install.packages(c("dplyr", "ggplot2"))
library(dplyr)
library(ggplot2)

# 2. Import data -------------------------------------------------------
# Internet users (% of population): World Bank WDI, IT.NET.USER.ZS (ITU).
# Published through FRED, series ITNETUSERP2CHE, table accessed 2026-12-14.
# https://fred.stlouisfed.org/data/ITNETUSERP2CHE
# https://data.worldbank.org/indicator/IT.NET.USER.ZS?locations=CH
# ICT goods imports (% of total goods imports): UNCTAD, WDI series
# TM.VAL.ICTG.ZS.UN, historical table via IndexMundi, accessed 2026-12-14.
# https://www.indexmundi.com/facts/switzerland/ict-goods-imports
# https://data.worldbank.org/indicator/TM.VAL.ICTG.ZS.UN?locations=CH
# The trade series is a historical snapshot rounded to two decimals;
# updated WDI releases may revise these values. We use 2000-2020, the
# complete overlapping period in the selected published trade table.

internet_data <- read.csv(text = "year,internet_users
2000,47.1
2001,55.1
2002,61.4
2003,65.1
2004,67.8
2005,70.1
2006,75.7
2007,77.2
2008,79.2
2009,81.3
2010,83.9
2011,85.1930281804854
2012,85.2
2013,86.34
2014,83.6172512621702
2015,87.4790555978675
2016,89.1346877351392
2017,89.6861476710225
2018,91.80000305
2019,93.1460869535177
2020,94.34999847")

imports_data <- read.csv(text = "year,ict_imports
2000,9.85
2001,8.59
2002,7.62
2003,7.33
2004,7.33
2005,7.41
2006,6.44
2007,5.91
2008,5.65
2009,5.72
2010,5.88
2011,5.59
2012,3.65
2013,3.50
2014,4.08
2015,4.14
2016,3.66
2017,3.91
2018,3.91
2019,3.85
2020,3.78")

# 3. Data inspection and cleaning --------------------------------------
str(internet_data)
str(imports_data)
stopifnot(!anyDuplicated(internet_data$year),
          !anyDuplicated(imports_data$year))

# Join the two datasets using year, rather than assuming matching rows.
# A full join keeps unmatched years visible for the missing-value check.
swiss_data <- full_join(internet_data, imports_data, by = "year") %>%
  filter(year >= 2000, year <= 2020) %>%
  arrange(year)

cat("\nMissing values by column:\n")
print(colSums(is.na(swiss_data)))

# Keep complete observations only; no missing values are imputed.
analysis_data <- swiss_data %>%
  filter(!is.na(internet_users), !is.na(ict_imports))

# Both variables are percentages and must be in the range 0 to 100.
stopifnot(nrow(analysis_data) >= 3,
          all(analysis_data$internet_users >= 0 &
              analysis_data$internet_users <= 100),
          all(analysis_data$ict_imports >= 0 &
              analysis_data$ict_imports <= 100),
          sd(analysis_data$internet_users) > 0,
          sd(analysis_data$ict_imports) > 0)

cat("\nComplete observations:", nrow(analysis_data), "\n")
cat("Period:", min(analysis_data$year), "-", max(analysis_data$year), "\n")
print(analysis_data)

# 4. Descriptive statistics --------------------------------------------
summary(analysis_data[, c("internet_users", "ict_imports")])

descriptive_stats <- data.frame(
  variable = c("Internet users (%)", "ICT import share (%)"),
  mean = c(mean(analysis_data$internet_users), mean(analysis_data$ict_imports)),
  median = c(median(analysis_data$internet_users), median(analysis_data$ict_imports)),
  sd = c(sd(analysis_data$internet_users), sd(analysis_data$ict_imports)),
  minimum = c(min(analysis_data$internet_users), min(analysis_data$ict_imports)),
  maximum = c(max(analysis_data$internet_users), max(analysis_data$ict_imports))
)
print(descriptive_stats, digits = 4, row.names = FALSE)

# Compare the first and last observed years (percentage-point changes).
first_year <- analysis_data[1, ]
last_year <- analysis_data[nrow(analysis_data), ]
cat(sprintf("\nInternet use: %.2f%% to %.2f%% (%+.2f percentage points).\n",
            first_year$internet_users, last_year$internet_users,
            last_year$internet_users - first_year$internet_users))
cat(sprintf("ICT import share: %.2f%% to %.2f%% (%+.2f percentage points).\n",
            first_year$ict_imports, last_year$ict_imports,
            last_year$ict_imports - first_year$ict_imports))

# 5. Visualisation -----------------------------------------------------
# Figure 1: Internet use over time.
p1 <- ggplot(analysis_data, aes(x = year, y = internet_users)) +
  geom_line(colour = "steelblue", linewidth = 0.8) +
  geom_point(colour = "steelblue", size = 2) +
  scale_x_continuous(breaks = seq(2000, 2020, 5)) +
  labs(title = "Internet use in Switzerland, 2000-2020",
       x = "Year", y = "Internet users (% of population)",
       caption = "Source: World Bank / ITU, via FRED") +
  theme_minimal()
print(p1)

# Figure 2: ICT import share over time.
p2 <- ggplot(analysis_data, aes(x = year, y = ict_imports)) +
  geom_line(colour = "darkorange3", linewidth = 0.8) +
  geom_point(colour = "darkorange3", size = 2) +
  scale_x_continuous(breaks = seq(2000, 2020, 5)) +
  labs(title = "ICT goods imports in Switzerland, 2000-2020",
       x = "Year", y = "ICT goods (% of total goods imports)",
       caption = "Source: UNCTAD, historical data via IndexMundi") +
  theme_minimal()
print(p2)

# Figure 3: Scatter plot and fitted linear relationship.
p3 <- ggplot(analysis_data, aes(x = internet_users, y = ict_imports)) +
  geom_point(colour = "steelblue", size = 2.5) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
              colour = "darkorange3", linewidth = 0.8) +
  labs(title = "Internet use and ICT import share",
       x = "Internet users (% of population)",
       y = "ICT goods (% of total goods imports)",
       caption = "Each point is one year; line is a descriptive linear fit.") +
  theme_minimal()
print(p3)

# 6. Correlation and simple linear regression ---------------------------
# Pearson correlation measures the direction and strength of a linear
# association. It ranges from -1 to +1 and does not establish causality.
level_correlation <- cor(analysis_data$internet_users,
                         analysis_data$ict_imports, method = "pearson")
cat("\nPearson correlation (levels):", round(level_correlation, 3), "\n")

# ICT import share is the dependent variable, internet use the predictor.
model <- lm(ict_imports ~ internet_users, data = analysis_data)
print(summary(model))

slope <- unname(coef(model)["internet_users"])
r_squared <- summary(model)$r.squared

# 7. Additional check: annual changes -----------------------------------
# Both variables change over time. Correlation in levels can be driven
# by long-term trends. First differences provide a simple additional
# check. We retain consecutive years only (not differences across gaps).
changes <- analysis_data %>%
  mutate(year_gap = year - lag(year),
         change_internet = internet_users - lag(internet_users),
         change_imports = ict_imports - lag(ict_imports)) %>%
  filter(year_gap == 1)

# Figure 4: Year-to-year changes measured in percentage points.
p4 <- ggplot(changes, aes(x = change_internet, y = change_imports)) +
  geom_hline(yintercept = 0, colour = "grey70") +
  geom_vline(xintercept = 0, colour = "grey70") +
  geom_point(colour = "steelblue", size = 2.5) +
  labs(title = "Annual changes in internet use and ICT import share",
       x = "Change in internet use (percentage points)",
       y = "Change in ICT import share (percentage points)",
       caption = "Each point compares two consecutive years.") +
  theme_minimal()
print(p4)

stopifnot(nrow(changes) >= 3, sd(changes$change_internet) > 0,
          sd(changes$change_imports) > 0)
change_correlation <- cor(changes$change_internet, changes$change_imports)
cat("Consecutive-year differences:", nrow(changes), "\n")
cat("Pearson correlation (annual changes):", round(change_correlation, 3), "\n")

# 8. Interpretation and conclusion -------------------------------------
cat("\n================ MAIN FINDINGS ================\n")
cat(sprintf("Number of annual observations: %d.\n", nrow(analysis_data)))
cat(sprintf("Correlation in levels: %.3f.\n", level_correlation))
cat(sprintf("Correlation in annual changes: %.3f.\n", change_correlation))
cat(sprintf(paste0("A one-percentage-point increase in internet use is ",
                   "associated with a %+.3f percentage-point change in ",
                   "ICT import share in the fitted model.\n"), slope))
cat(sprintf("The model R-squared is %.3f (%.1f%%).\n", r_squared, 100*r_squared))

# Interpretation of the fixed dataset:
# Internet use increased from 47.10% in 2000 to 94.35% in 2020.
# Over the same period the ICT import share fell from 9.85% to 3.78%.
# The Pearson correlation in levels is approximately -0.954, indicating
# a strong negative association. The regression slope is about -0.137
# percentage points and R-squared is about 0.909. Thus the descriptive
# model accounts for about 91% of observed variation in the import share.
# The correlation of annual changes is weaker (approximately -0.446).
# The long-term trends may therefore explain part of the association.
# The findings do not support a simple positive relationship between
# internet adoption and ICT goods' share of total Swiss goods imports.
#
# Limitations:
# (1) Internet use alone does not capture every aspect of digitalisation.
# (2) The import indicator is a relative share, not an absolute value.
#     A declining share does not necessarily mean fewer ICT goods imported.
# (3) Other factors, such as exchange rates, prices and the composition
#     of total imports, are not included in this simple model.
# (4) The sample is small and annual observations may be autocorrelated.
#     Conventional OLS p-values are not used to claim causal effects.
#     First differences do not eliminate all potential confounding.
# (5) The trade series is a historical, rounded snapshot ending in 2020;
#     revised data or a longer time period may change the results.
#
# Conclusion: Internet adoption and the ICT import share moved in
# opposite directions over the observed period. The weaker association
# in annual changes illustrates why long-term trends must be considered
# when interpreting correlations in time-series data.

cat("Conclusion: The observed relationship is negative, not causal.\n")
cat("The association is weaker for annual changes than for levels.\n")
cat("A falling import share does not imply a falling absolute import value.\n")

# 9. Optional export ---------------------------------------------------
# Set export_results to TRUE if you want CSV tables and PNG plots.
# Files will be written to a new results folder in your working directory.
export_results <- FALSE
if (export_results) {
  dir.create("results", showWarnings = FALSE)
  write.csv(analysis_data, "results/analysis_data.csv", row.names = FALSE)
  write.csv(descriptive_stats, "results/descriptive_statistics.csv", row.names = FALSE)
  ggsave("results/01_internet_use.png", p1, width = 8, height = 5, dpi = 300)
  ggsave("results/02_ict_import_share.png", p2, width = 8, height = 5, dpi = 300)
  ggsave("results/03_relationship.png", p3, width = 8, height = 5, dpi = 300)
  ggsave("results/04_annual_changes.png", p4, width = 8, height = 5, dpi = 300)
}
cat("\nAnalysis completed successfully.\n")