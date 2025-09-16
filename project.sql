-- DATA CLEANING PROJECT

/* 1 REMOVE DUPLICATES
   2 STANDARDIZED DATA
   3 NULL VALUES or BLANK VALUES
   4 REMOVE ANY COLUMN or ROWS
   */
 
 -- 1. CLEANING DATA
-- REMOVING DUPLICATE ROW FROM THE DATA
SELECT * 
FROM layoffs;

CREATE TABLE layoffs_staging
LIKE layoffs;

SELECT * 
FROM layoffs_staging;

INSERT layoffs_staging
SELECT *
FROM layoffs;

SELECT * FROM layoffs_staging;

-- USING A WINDOW FUNCTION TO Add ROW_NUMBER()
-- This query assigns a row number to each row within groups of duplicate values.
-- The PARTITION BY clause defines what makes a row a duplicate (in your case, all those columns together).
-- If two or more rows have the exact same values in those columns, they get row numbers 1, 2, 3...
-- Effect:
-- The "first" row in each group gets row_num = 1.
-- All extra duplicates get row_num = 2, 3, ....
-- So, this query doesn’t delete yet — it just marks duplicates.

SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company,location,industry,total_laid_off,percentage_laid_off, date,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging;

-- Query 2: Find only duplicates
-- Purpose:
-- This Common Table Expression (CTE) runs the same ROW_NUMBER() logic as above.
-- Then, the outer query filters with WHERE row_num > 1.
-- That means you only get the extra duplicate rows (the ones you’d want to delete).
-- Effect:
-- Keeps 1 copy of each unique record.
-- Shows which rows are true duplicates that should be removed.

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company,location,industry,total_laid_off,percentage_laid_off, date,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num>1;

SELECT *
FROM layoffs_staging
WHERE company = 'CASPER';


-- CREATING another table to do delete operations because 
-- the raw dataset is often treated as the “source of truth”.
-- Many projects keep the raw data read-only (sometimes permissions are restricted so you don’t accidentally delete or modify it).
-- Even if permissions allow deleting, it’s bad practice to directly alter raw data, because:
-- You lose the original information forever.
-- If your cleaning logic has a mistake, you cannot go back and re-check.
-- Raw data may be very large or used by multiple people, so altering it can cause conflicts.
-- This is exactly how ETL pipelines work in real companies:
-- Extract raw data (don’t touch it).
-- Transform in a staging/working table.
-- Load into final clean tables for analysis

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

SELECT *
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company,location,industry,total_laid_off,percentage_laid_off, date,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging;

SELECT *
FROM layoffs_staging2
WHERE row_num>1;

DELETE 
FROM layoffs_staging2
WHERE row_num>1;

SELECT *
FROM layoffs_staging2;


-- STANDARDIZING DATA
-- TRIM is for remove unwanted spaces before the data 
-- Why it’s used
-- To clean up data that has extra spaces (common in CSV imports, user inputs, etc.).
-- To avoid mismatches in queries (e.g., 'Apple ' ≠ 'Apple').
-- Often used in data cleaning / staging tables before inserting into the final database.

SELECT company, TRIM(company)   
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

/* TRIM(TRAILING '.' FROM country)
Removes any dot (.) at the end of the country column values.
Example:
'United States.' → 'United States'
'India' → 'India' (unchanged, since no dot).
SELECT DISTINCT
Shows only unique combinations of country and its trimmed version.
This helps you spot inconsistencies in country names.
Example: if your table has both "United States" and "United States.", both will show up, but after trimming, they look the same.
ORDER BY 1
Sorts results by the first column (country).
So the original raw country values appear in alphabetical order. */

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'UNITED STATES%';

/* Date was in text format so we converted into DATE format */

SELECT `date`,
STR_TO_DATE(`date`,'%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`,'%m/%d/%Y')
WHERE `date` LIKE '%/%/%' ;

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT  DATE
FROM layoffs_staging2;

SELECT * 
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL; 

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL 
OR industry = ' ';

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Bally%';

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE 
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2;

ALTER table layoffs_staging2
DROP COLUMN row_num;