-- ------------------------------------------------------------
-- Step 1: Create common table expressions (CTEs) to count rows
-- in each main table: listings, calendar, reviews, and neighbourhoods
-- ------------------------------------------------------------

WITH cte_l AS (
    SELECT COUNT(*) AS listing_total_rows FROM listings
),
cte_c AS (
    SELECT COUNT(*) AS calendar_total_rows FROM calendar
),
cte_r AS (
    SELECT COUNT(*) AS reviews_total_rows FROM reviews
),
cte_n AS (
    SELECT COUNT(*) AS neighbourhoods_total_rows FROM neighbourhoods
)

-- Combine all counts into a single row for easy comparison
SELECT l.*, c.*, r.*, n.*
FROM cte_l l, cte_c c, cte_r r, cte_n n;

-- ------------------------------------------------------------
-- Step 2: Examine table structures
-- DESCRIBE shows column names, types, nullability, and keys
-- ------------------------------------------------------------
DESCRIBE listings;
DESCRIBE reviews;
DESCRIBE calendar;
DESCRIBE neighbourhoods;

-- ------------------------------------------------------------
-- Step 3: Inspect column metadata using INFORMATION_SCHEMA
-- This helps to verify column properties for listings
-- ------------------------------------------------------------
SELECT * 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'listings';

-- ------------------------------------------------------------
-- Step 4: Check for missing or empty values in key columns
-- Using SUM(CASE WHEN ...) to count nulls or empty strings
-- ------------------------------------------------------------
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN id IS NULL OR name = '' THEN 1 ELSE 0 END) AS missing_id,
    SUM(CASE WHEN listing_url IS NULL OR listing_url = '' THEN 1 ELSE 0 END) AS missing_listing_url,
    SUM(CASE WHEN scrape_id IS NULL OR scrape_id = '' THEN 1 ELSE 0 END) AS missing_scrape_id,
    SUM(CASE WHEN host_id IS NULL OR host_id = '' THEN 1 ELSE 0 END) AS missing_host_id,
    SUM(CASE WHEN name IS NULL OR name = '' THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN description IS NULL OR description = '' THEN 1 ELSE 0 END) AS missing_description,
    SUM(CASE WHEN neighborhood_overview IS NULL OR neighborhood_overview = '' THEN 1 ELSE 0 END) AS missing_neighborhood_overview,
    SUM(CASE WHEN host_name IS NULL OR host_name = '' THEN 1 ELSE 0 END) AS missing_host_name,
    SUM(CASE WHEN host_about IS NULL OR host_about = '' THEN 1 ELSE 0 END) AS missing_host_about,
    SUM(CASE WHEN host_since IS NULL OR host_since = '' THEN 1 ELSE 0 END) AS missing_host_since,
    SUM(CASE WHEN first_review IS NULL OR first_review = '' THEN 1 ELSE 0 END) AS missing_first_review,
    SUM(CASE WHEN last_review IS NULL OR last_review = '' THEN 1 ELSE 0 END) AS missing_last_review,
    SUM(CASE WHEN calendar_last_scraped IS NULL OR host_since = '' THEN 1 ELSE 0 END) AS missing_calendar_last_scraped,
    SUM(CASE WHEN calendar_updated IS NULL OR calendar_updated = '' THEN 1 ELSE 0 END) AS missing_calendar_updated,
    SUM(CASE WHEN accommodates IS NULL OR accommodates = '' THEN 1 ELSE 0 END) AS missing_accommodates,
    SUM(CASE WHEN bathrooms IS NULL OR bathrooms = '' THEN 1 ELSE 0 END) AS missing_bathrooms,
    SUM(CASE WHEN bedrooms IS NULL OR bedrooms = '' THEN 1 ELSE 0 END) AS missing_bedrooms,
    SUM(CASE WHEN beds IS NULL OR beds = '' THEN 1 ELSE 0 END) AS missing_beds,
    SUM(CASE WHEN price IS NULL OR price = '' THEN 1 ELSE 0 END) AS missing_price,
    SUM(CASE WHEN minimum_nights IS NULL OR minimum_nights = '' THEN 1 ELSE 0 END) AS missing_minimum_nights,
    SUM(CASE WHEN maximum_nights IS NULL OR maximum_nights = '' THEN 1 ELSE 0 END) AS missing_maximum_nights,
    SUM(CASE WHEN minimum_minimum_nights IS NULL OR minimum_minimum_nights = '' THEN 1 ELSE 0 END) AS minimum_minimum_nights,
    SUM(CASE WHEN maximum_maximum_nights IS NULL OR maximum_maximum_nights = '' THEN 1 ELSE 0 END) AS missing_maximum_maximum_nights,
    SUM(CASE WHEN number_of_reviews IS NULL OR number_of_reviews = '' THEN 1 ELSE 0 END) AS missing_number_of_reviews,
    SUM(CASE WHEN number_of_reviews_ltm IS NULL OR number_of_reviews_ltm = '' THEN 1 ELSE 0 END) AS missing_number_of_reviews_ltm,
    SUM(CASE WHEN reviews_per_month IS NULL OR reviews_per_month = '' THEN 1 ELSE 0 END) AS missing_reviews_per_month,
    SUM(CASE WHEN estimated_occupancy_l365d IS NULL OR estimated_occupancy_l365d = '' THEN 1 ELSE 0 END) AS missing_estimated_occupancy_l365d,
    SUM(CASE WHEN estimated_revenue_l365d IS NULL OR estimated_revenue_l365d = '' THEN 1 ELSE 0 END) AS missing_estimated_revenue_l365d
FROM listings;

-- Check missing values for the calendar table
SELECT 
    COUNT(*) AS total_rows,
    SUM(CASE WHEN listing_id IS NULL OR listing_id = '' THEN 1 ELSE 0 END) AS missing_listing_id,
    SUM(CASE WHEN date IS NULL THEN 1 ELSE 0 END) AS missing_date,
    SUM(CASE WHEN available IS NULL OR available = '' THEN 1 ELSE 0 END) AS missing_available,
    SUM(CASE WHEN minimum_nights IS NULL OR minimum_nights = '' THEN 1 ELSE 0 END) AS missing_minimum_nights,
    SUM(CASE WHEN maximum_nights IS NULL OR maximum_nights = '' THEN 1 ELSE 0 END) AS missing_maximum_nights
FROM calendar;

-- Check missing values for the reviews table
SELECT 
    SUM(CASE WHEN date IS NULL THEN 1 ELSE 0 END) AS missing_date,
    SUM(CASE WHEN reviewer_id IS NULL THEN 1 ELSE 0 END) AS missing_reviewer_id,
    SUM(CASE WHEN reviewer_name = '' THEN 1 ELSE 0 END) AS missing_reviewer_name,
    SUM(CASE WHEN comments = '' THEN 1 ELSE 0 END) AS missing_comments
FROM reviews;

-- ------------------------------------------------------------
-- Step 5: Check for duplicate values
-- These queries identify columns where the same value appears more than once
-- ------------------------------------------------------------

SELECT name, COUNT(name) FROM listings
GROUP BY name
HAVING COUNT(name) > 1;

SELECT scrape_id, COUNT(scrape_id) FROM listings
GROUP BY scrape_id
HAVING COUNT(scrape_id) > 1;

SELECT description, COUNT(description) FROM listings
GROUP BY description
HAVING COUNT(description) > 1;

SELECT source, COUNT(source) FROM listings
GROUP BY source
HAVING COUNT(source) > 1;

SELECT picture_url, COUNT(picture_url) FROM listings
GROUP BY picture_url
HAVING COUNT(picture_url) > 1;

SELECT neighborhood_overview, COUNT(neighborhood_overview) FROM listings
GROUP BY neighborhood_overview
HAVING COUNT(neighborhood_overview) > 1;

SELECT host_id, COUNT(host_id) FROM listings
GROUP BY host_id
HAVING COUNT(host_id) > 1;

SELECT host_name, COUNT(host_name) FROM listings
GROUP BY host_name
HAVING COUNT(host_name) > 1;

SELECT latitude, COUNT(latitude) FROM listings
GROUP BY latitude
HAVING COUNT(latitude) > 1;

SELECT longitude, COUNT(longitude) FROM listings
GROUP BY longitude
HAVING COUNT(longitude) > 1;

SELECT reviewer_id, COUNT(reviewer_id) FROM reviews
GROUP BY reviewer_id
HAVING COUNT(reviewer_id) > 1;

SELECT reviewer_name, COUNT(reviewer_name) FROM reviews
GROUP BY reviewer_name
HAVING COUNT(reviewer_name) > 1;

SELECT comments, COUNT(comments) FROM reviews
GROUP BY comments
HAVING COUNT(comments) > 1;
