/* =============================================
   Project: Layoffs Data Cleaning and EDA (Exploratory Data Analysis)
   Workflow: raw data → staging → staging2 → cleaned → EDA (Exploratory Data Analysis)
   Schema: world_layoffs
============================================= */


-- DATA CLEANING

-- Create a dedicated schema for the project
CREATE SCHEMA world_layoffs;

-- Create first staging table
CREATE TABLE layoffs_staging
SELECT * FROM layoffs;

-- Add row numbers to identify duplicates
SELECT *, ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

-- Create second staging table for clean data including row_num
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Populate second staging table and assign row numbers
INSERT INTO layoffs_staging2
SELECT *, ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

-- Remove duplicate rows from second staging table
DELETE FROM layoffs_staging2
WHERE row_num > 1;

-- Remove extra spaces from the company column
UPDATE layoffs_staging2
SET company = TRIM(company);

-- Check unique values in all columns to review data consistency and spot potential errors
SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

-- Standardize industry names starting with 'Crypto' to 'Crypto' for consistency
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Standardize country names starting with 'United States' to 'United States' for consistency
UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States%';

-- Convert date column to proper DATE format for consistency and analysis
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Change the date column data type to DATE for proper date handling and analysis
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Replace empty strings in the industry column with NULL to handle missing data properly
UPDATE layoffs_staging2
SET  industry = NULL
WHERE industry = '';

-- Populate missing industry values using existing data from rows with the same company and location
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL AND t2.industry IS NOT NULL;

-- Remove rows where both total_laid_off and percentage_laid_off are missing
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL AND percentage_laid_off IS NULL;

-- Drop the row_num column as it is no longer needed
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- Preview the cleaned layoffs_staging2 table
SELECT * FROM layoffs_staging2;



-- EDA (Exploratory Data Analysis)

-- Compute total layoffs by company (replace company with industry, country, or other columns for different analysis)
SELECT company, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

-- Calculate total layoffs per year to analyze yearly layoff trends
SELECT YEAR(`date`) AS `Year`, SUM(total_laid_off) total_laid_off
FROM layoffs_staging2
GROUP BY `Year`
ORDER BY 1 DESC;

-- Calculate total layoffs by month to analyze monthly layoff trends
SELECT SUBSTRING(`date`, 1, 7) AS `Month`, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `Month`
ORDER BY 1;

-- Calculate monthly layoffs and compute rolling total to analyze cumulative layoff trend over time
WITH Rolling_Total AS
(
SELECT SUBSTRING(`date`, 1, 7) AS `Month`, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `Month`
ORDER BY 1
)
SELECT `Month`, total_laid_off, SUM(total_laid_off) OVER(ORDER BY `Month`) AS rolling_total
FROM Rolling_Total;

-- Rank top 5 companies with the highest layoffs per year using DENSE_RANK
WITH Company_Year AS
(
SELECT company, YEAR(`date`) AS `year`, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP  BY company, `year`
), Company_Year_Rank AS
(
SELECT *, DENSE_RANK() OVER (PARTITION BY `year` ORDER BY total_laid_off DESC) AS ranking
FROM Company_Year
WHERE `year` IS NOT NULL
)
SELECT * 
FROM Company_Year_Rank
WHERE Ranking <= 5;