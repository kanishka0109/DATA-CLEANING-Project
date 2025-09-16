# DATA-CLEANING-Project
Data Cleaning Project – Layoffs Dataset
This project demonstrates how to clean raw data using SQL. The dataset contains company layoff records with issues like duplicates, inconsistent formatting, null values, and unnecessary columns.
The cleaning steps follow common ETL practices:
Keep the raw dataset untouched as a source of truth.
Work with a staging table to transform the data.
Produce a cleaned dataset ready for analysis.
Steps in Data Cleaning
1. Remove Duplicates
Used ROW_NUMBER() window function with PARTITION BY across key columns.
Identified duplicate rows (row_num > 1).
Deleted duplicates in a staging table (layoffs_staging2) while keeping the first occurrence.
2. Standardize Data
Trim extra spaces from text fields.
Fix inconsistent labels:
Standardized variations of "Crypto" industries.
Removed trailing dots (.) from country names.
3. Handle Null or Blank Values
Identified rows where total_laid_off and percentage_laid_off were both NULL → removed them.
Checked for missing industries or blank strings (industry IS NULL OR industry = ' ').
4. Remove Unnecessary Columns
Dropped the row_num column after cleaning, since it was only used for duplicate detection.
Why These Steps Matter
Duplicates → Prevent skewed analysis (e.g., double counting layoffs).
Standardization → Ensures consistent categories (e.g., “Crypto”, “United States”).
Null handling → Removes noise and meaningless rows.
Column pruning → Keeps dataset lightweight and relevant.
Final Clean Dataset
After cleaning, layoffs_staging2 contains:
Consistent company, industry, and country names.
Proper DATE column.
No duplicates or meaningless null rows.
This dataset is now ready for analysis and visualization.

Date conversion: Converted from text → SQL DATE format using STR_TO_DATE().
