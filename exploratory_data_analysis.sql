-- View the full dataset
SELECT *
FROM world_layoffs.layoffs_staging_duplicate;

-- Check the maximum layoffs and maximum percentage laid off
SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM world_layoffs.layoffs_staging_duplicate;

-- Find all companies with 100% layoffs, sorted by number laid off
SELECT *
FROM world_layoffs.layoffs_staging_duplicate
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- Total layoffs by company
SELECT company, SUM(total_laid_off)
FROM world_layoffs.layoffs_staging_duplicate
GROUP BY company
ORDER BY 2 DESC;

-- Earliest and latest layoff dates
SELECT MIN(`date`), MAX(`date`)
FROM world_layoffs.layoffs_staging_duplicate;

-- Total layoffs by country
SELECT country, SUM(total_laid_off)
FROM world_layoffs.layoffs_staging_duplicate
GROUP BY country
ORDER BY 2 DESC;

-- Total layoffs by year
SELECT YEAR(`date`), SUM(total_laid_off)
FROM world_layoffs.layoffs_staging_duplicate
GROUP BY YEAR(`date`)
ORDER BY 2 DESC;

-- Total layoffs by funding stage
SELECT stage, SUM(total_laid_off)
FROM world_layoffs.layoffs_staging_duplicate
GROUP BY stage
ORDER BY 1 DESC;

-- Ranking companies by total layoffs in 2022
WITH Company_Year AS (
    SELECT 
        company, 
        YEAR(`date`) AS years, 
        SUM(total_laid_off) AS total_laid_off
    FROM world_layoffs.layoffs_staging_duplicate
    GROUP BY company, YEAR(`date`)
)
SELECT *,
       DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_Year
WHERE years = 2022
ORDER BY total_laid_off DESC;

-- Ranking companies by total layoffs in 2023
WITH Company_Year AS (
    SELECT 
        company, 
        YEAR(`date`) AS years, 
        SUM(total_laid_off) AS total_laid_off
    FROM world_layoffs.layoffs_staging_duplicate
    GROUP BY company, YEAR(`date`)
)
SELECT *,
       DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_Year
WHERE years = 2023
ORDER BY total_laid_off DESC;

