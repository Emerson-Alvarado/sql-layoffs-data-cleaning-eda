# SQL Data Cleaning & EDA — World Layoffs Dataset

## Overview
This project demonstrates **end-to-end SQL data cleaning and exploratory data analysis (EDA)** using a real-world layoffs dataset.  
The workflow includes staging tables, duplicate removal, data standardization, null handling, and trend analysis using window functions and CTEs.

## Objectives
- Clean and standardize raw layoff data  
- Handle duplicates and missing values  
- Convert data types for analysis  
- Perform exploratory data analysis (EDA)  
- Identify layoff trends by company, year, and month  

## Dataset Columns
- `company`  
- `location`  
- `industry`  
- `total_laid_off`  
- `percentage_laid_off`  
- `date`  
- `stage`  
- `country`  
- `funds_raised_millions`  

## Tools & Skills Demonstrated
- SQL (MySQL)  
- Data Cleaning  
- Exploratory Data Analysis (EDA)  
- Window Functions (`ROW_NUMBER()`, `DENSE_RANK()`)  
- Common Table Expressions (CTEs)  
- Aggregations (`SUM`, `GROUP BY`)  
- Data Standardization & NULL Handling  

## Data Cleaning Steps
1. Created staging tables  
2. Removed duplicate records using `ROW_NUMBER()`  
3. Trimmed whitespace from text columns  
4. Standardized industry values (e.g., "Crypto")  
5. Standardized country names (e.g., "United States")  
6. Converted text dates to `DATE` format  
7. Populated missing industry values using self-join  
8. Removed rows with missing total layoffs and percentage  
9. Dropped temporary helper columns  

## Exploratory Data Analysis (EDA)
Key analyses performed:
- Total layoffs by company  
- Total layoffs by year  
- Monthly layoff trends  
- Rolling cumulative layoffs  
- Top 5 companies by layoffs per year  

### Example Query — Top Companies by Layoffs
```sql
SELECT company, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY total_laid_off DESC;
