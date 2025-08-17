-- Import raw data
SELECT *
FROM layoffs;

-- a. Remove duplicates
-- b. Standardize the data
-- c. Handle null / blank values
-- d. Remove unnecessary columns

-- Create a staging table to avoid touching the original raw dataset
CREATE TABLE layoffs_staging LIKE layoffs;

INSERT layoffs_staging
SELECT *
FROM layoffs;

SELECT *
FROM layoffs_staging;

-- Find duplicate rows using ROW_NUMBER()
WITH duplicate_cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
           ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Create a table to store data with duplicate flags
CREATE TABLE `layoffs_staging_duplicate` (
  `company` TEXT,
  `location` TEXT,
  `industry` TEXT,
  `total_laid_off` INT DEFAULT NULL,
  `percentage_laid_off` TEXT,
  `date` TEXT,
  `stage` TEXT,
  `country` TEXT,
  `funds_raised_millions` INT DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Insert data into staging_duplicate table with duplicate row numbers
INSERT layoffs_staging_duplicate
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
       ) AS row_num
FROM layoffs_staging;

SELECT *
FROM layoffs_staging_duplicate;

-- Delete duplicate rows
DELETE 
FROM layoffs_staging_duplicate 
WHERE row_num > 1;

-- Standardizing data (fix spaces, inconsistent text, etc.)
-- Trim spaces in company names
SELECT company, TRIM(company)
FROM layoffs_staging_duplicate;

UPDATE layoffs_staging_duplicate 
SET company = TRIM(company);

-- Standardize industry names
UPDATE layoffs_staging_duplicate
SET industry = 'crypto'
WHERE industry LIKE 'crypto%';

-- Standardize country names (remove trailing periods, fix capitalization)
UPDATE layoffs_staging_duplicate
SET country = 'united states'
WHERE country LIKE 'united states%';

-- Format date column to proper DATE type
UPDATE layoffs_staging_duplicate
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging_duplicate
MODIFY COLUMN `date` DATE;

-- Handle null / blank values
-- Find rows where both total_laid_off and percentage_laid_off are null
SELECT *
FROM layoffs_staging_duplicate
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- Fill missing industry values from other rows of the same company
UPDATE layoffs_staging_duplicate t1
JOIN layoffs_staging_duplicate t2
  ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR t1.industry = '')
  AND t2.industry IS NOT NULL
  AND t2.industry != '';

-- Remove rows with no layoff data
DELETE 
FROM layoffs_staging_duplicate
WHERE total_laid_off IS NULL 
  AND percentage_laid_off IS NULL;

-- Remove helper column used for duplicate detection
ALTER TABLE layoffs_staging_duplicate
DROP COLUMN row_num;

 