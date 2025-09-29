-- ------------------------------------------------------------
-- Step 1: Preview and inspect the 'listings' table
-- ------------------------------------------------------------

SELECT * FROM listings LIMIT 5;
DESCRIBE listings; 

-- ------------------------------------------------------------
-- Step 2: Modify column types for proper data handling
-- Convert textual or messy columns into appropriate numeric/date/enum types
-- ------------------------------------------------------------

ALTER TABLE listings
MODIFY scrape_id BIGINT; 

ALTER TABLE listings
MODIFY last_scraped DATE; 

ALTER TABLE listings
MODIFY host_id BIGINT; 

ALTER TABLE listings
MODIFY host_since DATE; 

-- ------------------------------------------------------------
-- Step 3: Clean up host response rate column 
-- Remove '%' and convert 'N/A' to NULL, then set type to INT
-- ------------------------------------------------------------


SELECT DISTINCT host_response_rate, COUNT(DISTINCT host_response_rate) AS count FROM listings
GROUP BY 1;

# SET SQL_SAFE_UPDATES = 0;
UPDATE listings
SET host_response_rate = LEFT(host_response_rate, LENGTH(host_response_rate)-1)
WHERE host_response_rate != 'N/A';

UPDATE listings
SET host_response_rate = NULL
WHERE host_response_rate = 'N/A';

ALTER TABLE listings
MODIFY host_response_rate INT;

-- ------------------------------------------------------------
-- Step 4: Same cleanup for host acceptance rate
-- ------------------------------------------------------------

SELECT DISTINCT host_acceptance_rate, COUNT(DISTINCT host_acceptance_rate) AS count FROM listings
GROUP BY 1;

UPDATE listings
SET host_acceptance_rate = LEFT(host_acceptance_rate, LENGTH(host_acceptance_rate)-1)
WHERE host_acceptance_rate != 'N/A';

UPDATE listings
SET host_acceptance_rate = NULL
WHERE host_acceptance_rate = 'N/A';

ALTER TABLE listings
MODIFY host_acceptance_rate INT;

-- ------------------------------------------------------------
-- Step 5: Convert binary/textual flags to ENUM
-- ------------------------------------------------------------

SELECT DISTINCT host_is_superhost FROM listings;

ALTER TABLE listings
MODIFY host_is_superhost ENUM('t', 'f');

ALTER TABLE listings
MODIFY host_listings_count INT;

ALTER TABLE listings
MODIFY host_total_listings_count INT;

ALTER TABLE listings
MODIFY host_has_profile_pic ENUM('t', 'f');

ALTER TABLE listings
MODIFY host_identity_verified ENUM('t', 'f');

-- ------------------------------------------------------------
-- Step 6: Convert numeric location and count columns
-- ------------------------------------------------------------

ALTER TABLE listings
MODIFY longitude DECIMAL(9, 6);

ALTER TABLE listings
MODIFY latitude DECIMAL(9, 6);

# select distinct accommodates from listings;
ALTER TABLE listings
MODIFY accommodates INT;

# select distinct bathrooms from listings;
ALTER TABLE listings
MODIFY bathrooms FLOAT;

# select distinct bedrooms from listings;
ALTER TABLE listings
MODIFY bedrooms INT;

# select distinct beds from listings;
ALTER TABLE listings
MODIFY beds INT;

# select distinct estimated_revenue_l365d from listings;
# select right(price, length(price) - 1) from listings;

-- ------------------------------------------------------------
-- Step 7: Clean up price column and convert related numeric columns
-- ------------------------------------------------------------

UPDATE listings
SET price = RIGHT(price, LENGTH(price) - 1);

ALTER TABLE listings
    # MODIFY price DECIMAL(10,2),
    MODIFY minimum_nights INT,
    MODIFY maximum_nights INT,
    MODIFY minimum_minimum_nights INT,
    MODIFY maximum_minimum_nights INT,
    MODIFY minimum_maximum_nights INT,
    MODIFY maximum_maximum_nights INT,
    MODIFY minimum_nights_avg_ntm DECIMAL(6,2),
    MODIFY maximum_nights_avg_ntm DECIMAL(6,2),
    # MODIFY calendar_updated VARCHAR(50),
    MODIFY has_availability ENUM('t', 'f'),
    MODIFY availability_30 INT,
    MODIFY availability_60 INT,
    MODIFY availability_90 INT,
    MODIFY availability_365 INT,
    MODIFY calendar_last_scraped DATE,
    MODIFY number_of_reviews INT,
    MODIFY number_of_reviews_ltm INT,
    MODIFY number_of_reviews_l30d INT,
    MODIFY availability_eoy INT,
    MODIFY number_of_reviews_ly INT,
    MODIFY estimated_occupancy_l365d BIGINT,
    MODIFY estimated_revenue_l365d BIGINT,
    MODIFY first_review DATE,
    MODIFY last_review DATE,
    MODIFY review_scores_rating DECIMAL(3,2),
    MODIFY review_scores_accuracy DECIMAL(3,2),
    MODIFY review_scores_cleanliness DECIMAL(3,2),
    MODIFY review_scores_checkin DECIMAL(3,2),
    MODIFY review_scores_communication DECIMAL(3,2),
    MODIFY review_scores_location DECIMAL(3,2),
    MODIFY review_scores_value DECIMAL(3,2),
    MODIFY license VARCHAR(50),
    MODIFY instant_bookable ENUM('t', 'f'),
    MODIFY calculated_host_listings_count INT,
    MODIFY calculated_host_listings_count_entire_homes INT,
    MODIFY calculated_host_listings_count_private_rooms INT,
    MODIFY calculated_host_listings_count_shared_rooms INT,
    MODIFY reviews_per_month DECIMAL(5,2);

/* CREATE TABLE listings_raw LIKE listings;
LOAD DATA INFILE 'c:/wamp64/tmp/listings.csv'
INTO TABLE listing_raw
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
set price = concat(left(left(right(price, length(price)-1), length(price)-4) ,2), (right(left(right(price, length(price)-1), length(price)-4), 3))); */

SELECT * FROM listings LIMIT 100; 

SELECT * FROM listings
WHERE description = "";

-- ------------------------------------------------------------
-- Step 8: Replace empty strings with default text
-- ------------------------------------------------------------

UPDATE listings 
SET description = 'No information'
WHERE description = "";

SELECT neighborhood_overview FROM listings
WHERE neighborhood_overview = ""; 

UPDATE listings 
SET neighborhood_overview = 'No information'
WHERE neighborhood_overview = "";

SELECT host_about FROM listings
WHERE host_about != ""; 

UPDATE listings 
SET host_about = 'No information'
WHERE host_about = "";

SELECT COUNT(calendar_updated) FROM listings
WHERE calendar_updated IS NULL; 

SELECT COUNT(price) FROM listings
WHERE price = 0 OR price = '';  

DELETE FROM listings
WHERE price = 0 OR price = '';

SELECT COUNT(*)  FROM listings
WHERE bathrooms = 0 OR bathrooms = '';  

-- ------------------------------------------------------------
-- Step 9: Handle missing or invalid numeric values
-- Replace zeros or NULLs with averages or limits where appropriate
-- ------------------------------------------------------------

-- Bathrooms
SET @avg_bath := (
    SELECT ROUND(AVG(bathrooms))
    FROM listings
    WHERE bathrooms IS NOT NULL AND bathrooms <> 0
); 

UPDATE listings
SET bathrooms = @avg_bath
WHERE bathrooms = 0 OR bathrooms IS NULL;

SELECT bedrooms, COUNT(bedrooms) FROM listings
WHERE bedrooms = 0 OR bedrooms IS NULL
GROUP BY 1;

-- Bedrooms
SET @avg_bedrooms := (
    SELECT ROUND(AVG(bedrooms))
    FROM listings
    WHERE bedrooms IS NOT NULL AND bedrooms <> 0
); 

UPDATE listings
SET bedrooms = @avg_bedrooms
WHERE bedrooms = 0 OR bedrooms IS NULL;

SELECT beds, COUNT(beds) FROM listings
WHERE beds = 0 OR beds IS NULL
GROUP BY 1;

-- Beds
SET @avg_beds := (
    SELECT ROUND(AVG(beds))
    FROM listings
    WHERE beds IS NOT NULL AND beds <> 0
); 

UPDATE listings
SET beds = @avg_beds
WHERE beds = 0 OR beds IS NULL;

-- ------------------------------------------------------------
-- Step 10-12: Cap extreme minimum and maximum night values 
-- & Cap extremely large bedroom or bed counts
-- & Correct minimum/maximum night inconsistencies
-- ------------------------------------------------------------

SELECT minimum_minimum_nights, COUNT(minimum_minimum_nights) FROM listings
GROUP BY 1 ORDER BY 1; # 1

UPDATE listings
SET minimum_minimum_nights = 1
WHERE minimum_minimum_nights = 0;

SELECT maximum_minimum_nights, MAX(cnt) FROM(SELECT maximum_minimum_nights, COUNT(maximum_minimum_nights) AS cnt FROM listings GROUP BY 1) AS t1; # 2

UPDATE listings
SET maximum_minimum_nights = 2
WHERE maximum_minimum_nights = 0;

SELECT reviews_per_month, COUNT(reviews_per_month) FROM listings WHERE reviews_per_month IS NULL; 

SELECT reviewer_name, COUNT(reviewer_name) FROM reviews WHERE reviewer_name = '' GROUP BY 1;

UPDATE reviews
SET reviewer_name = 'Anonymus' WHERE reviewer_name = '';

SELECT name, COUNT(name) FROM listings WHERE name = '' GROUP BY 1;
SELECT comments, COUNT(comments) FROM reviews WHERE comments = '' GROUP BY 1; 

UPDATE reviews
SET comments = 'No comments' WHERE comments = '';

SELECT host_response_time, COUNT(host_response_time) FROM listings GROUP BY 1; 
UPDATE listings
SET host_response_time = "No information"
WHERE host_response_time = 'N/A';

ALTER TABLE listings
MODIFY host_response_time ENUM('within an hour', 'No information', 'within a day', 'a few days or more', 'within a few hours');

SELECT * FROM listings LIMIT 100;

SELECT host_location, COUNT(host_location) FROM listings
# where host_location is null or host_location = '';
GROUP BY 1;

SELECT calculated_host_listings_count_private_rooms, COUNT(calculated_host_listings_count_private_rooms) FROM listings
GROUP BY 1;

SELECT calculated_host_listings_count_shared_rooms, COUNT(calculated_host_listings_count_shared_rooms) FROM listings
# where host_location is null or host_location = '';
GROUP BY 1;

UPDATE listings
SET host_location = 'No information'
WHERE host_location = '';

UPDATE listings
SET host_about = 'No information'
WHERE host_about = '';

UPDATE listings
SET host_neighbourhood = 'No information'
WHERE host_neighbourhood = '';

UPDATE listings
SET neighbourhood = 'No information'
WHERE neighbourhood = '';

UPDATE listings
SET license = 'No information'
WHERE license = '';

SELECT MIN(price), MAX(price) FROM listings;
SELECT price, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

DELETE FROM listings
WHERE price < 10000;

SELECT MIN(minimum_nights), MAX(minimum_nights) FROM listings;
SELECT minimum_nights, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

UPDATE listings
SET minimum_nights = 100
WHERE minimum_nights > 100;

SELECT MIN(maximum_nights), MAX(maximum_nights) FROM listings;
SELECT maximum_nights, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

UPDATE listings
SET maximum_nights = 365
WHERE maximum_nights > 365;

SELECT MIN(maximum_minimum_nights), MAX(maximum_minimum_nights) FROM listings;
SELECT maximum_minimum_nights, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

UPDATE listings
SET maximum_minimum_nights = 365
WHERE maximum_minimum_nights > 365;

SELECT maximum_maximum_nights, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

UPDATE listings
SET maximum_maximum_nights = 1
WHERE maximum_maximum_nights = 0;

UPDATE listings
SET maximum_maximum_nights = 365
WHERE maximum_maximum_nights > 365;

SELECT MIN(bathrooms), MAX(bathrooms) FROM listings;
SELECT bathrooms, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

SELECT MIN(bedrooms), MAX(bedrooms) FROM listings;
SELECT bedrooms, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

SELECT MIN(beds), MAX(beds) FROM listings;
SELECT beds, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

UPDATE listings
SET bedrooms = 10
WHERE bedrooms > 10;

UPDATE listings
SET beds = 15 WHERE beds > 15;

SELECT MIN(number_of_reviews), MAX(number_of_reviews) FROM listings;
SELECT number_of_reviews, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

SELECT MIN(number_of_reviews_ltm), MAX(number_of_reviews_ltm) FROM listings;
SELECT MIN(reviews_per_month), MAX(reviews_per_month) FROM listings;
SELECT reviews_per_month, COUNT(*) FROM listings
GROUP BY 1 ORDER BY 1;

SELECT MIN(estimated_revenue_l365d), MAX(estimated_revenue_l365d) FROM listings;

SELECT * FROM listings WHERE minimum_nights > maximum_nights;
SELECT * FROM listings WHERE minimum_minimum_nights > maximum_minimum_nights;

SELECT * FROM listings WHERE minimum_maximum_nights > maximum_maximum_nights;
UPDATE listings
SET minimum_maximum_nights = maximum_maximum_nights, 
    maximum_maximum_nights = minimum_maximum_nights
WHERE minimum_maximum_nights > maximum_maximum_nights;

SELECT * FROM listings WHERE minimum_minimum_nights > minimum_maximum_nights;
UPDATE listings
SET minimum_minimum_nights = minimum_maximum_nights,
    minimum_maximum_nights = minimum_minimum_nights
WHERE minimum_minimum_nights > minimum_maximum_nights;

-- ------------------------------------------------------------
-- Step 13: Data quality & sanity checks 
-- Surface suspicious rows that need manual review
-- ------------------------------------------------------------

-- Listings that report they accommodate fewer than 1 person — likely invalid
SELECT * FROM listings WHERE accommodates < 1;

-- Listings with less than 1 bed — check for missing/incorrect bed info
SELECT * FROM listings WHERE beds < 1;

-- Listings with less than 1 bedroom — could be studio but worth checking
SELECT * FROM listings WHERE bedrooms < 1;

-- Very small bathroom counts (under 0.5) — probably data entry issue
SELECT * FROM listings WHERE bathrooms < 0.5;

-- Negative prices — impossible, indicates bad parsing or currency issue
SELECT * FROM listings WHERE price < 0;

-- Logical check: reviews in last twelve months greater than total reviews
-- This highlights inconsistent review counters that need fixing
SELECT * FROM listings WHERE number_of_reviews_ltm > number_of_reviews;

-- Negative reviews_per_month — impossible value, surface these rows
SELECT * FROM listings WHERE reviews_per_month < 0;

-- Latitude outside expected bounds for Hungary (approx. 45–49) — geo sanity check
SELECT * FROM listings WHERE latitude NOT BETWEEN 45 AND 49; # hungary

-- Longitude outside expected bounds for Hungary (approx. 16–23) — geo sanity check
SELECT * FROM listings WHERE longitude NOT BETWEEN 16 AND 23; # hungary

-- Date inconsistency: first review after last review
SELECT * FROM listings WHERE first_review > last_review;

-- Host 'joined' date after the scrape date 
SELECT * FROM listings WHERE host_since > last_scraped;

-- Calendar last-scraped timestamp after the overall listing scrape
SELECT * FROM listings WHERE calendar_last_scraped > last_scraped;

-- Quick look at the reviews_per_month column values for distribution / anomalies
SELECT reviews_per_month FROM listings;

-- Price per bed: find extreme min/max values to spot outliers
SELECT MIN(price_per_bed), MAX(price_per_bed) FROM listings;

-- Occupancy estimate: min/max to identify unrealistic estimates
SELECT MIN(occupancy_estimate), MAX(occupancy_estimate) FROM listings;

-- Distribution of occupancy_estimate values (counts per value) — helps spot odd buckets
SELECT occupancy_estimate, COUNT(occupancy_estimate) FROM listings GROUP BY 1 ORDER BY 1;

-- ------------------------------------------------------------
-- Step 14: Recalculate occupancy_estimate to remove unrealistic values
-- ------------------------------------------------------------
-- occupancy_estimate = estimated revenue over the last 365 days divided by price
-- Cap the result at 365 days (maximum possible bookings in a year)
-- Use NULLIF to avoid division by zero if price is 0
-- Round to nearest integer since occupancy is measured in days

UPDATE listings
SET occupancy_estimate = 
    LEAST(
        ROUND(estimated_revenue_l365d / NULLIF(price, 0)), 
        365                                                  
    );

-- Identify exact duplicate listings per host by these key attributes
-- If cnt > 1, there are multiple rows with the same host+property characteristics
SELECT host_id, property_type, room_type, bedrooms, beds, bathrooms, latitude, longitude, COUNT(*) AS cnt
FROM listings
GROUP BY host_id, property_type, room_type, bedrooms, beds, bathrooms, latitude, longitude
HAVING cnt > 1
ORDER BY cnt DESC;

-- ------------------------------------------------------------
-- Step 15: Remove duplicates based on host and property features
-- ------------------------------------------------------------

DELETE l1
FROM listings l1
INNER JOIN listings l2
  ON l1.host_id = l2.host_id
  AND l1.property_type = l2.property_type
  AND l1.room_type = l2.room_type
  AND l1.bedrooms = l2.bedrooms
  AND l1.beds = l2.beds
  AND l1.bathrooms = l2.bathrooms
  AND l1.latitude = l2.latitude
  AND l1.longitude = l2.longitude
  AND l1.id > l2.id;

SELECT id, host_id, name, price, availability_365
FROM listings
WHERE host_id IN (437685398, 42225773, 285079750, 192967661)
ORDER BY host_id, id;

SELECT listing_id, id, date, reviewer_id, reviewer_name, comments, COUNT(*) AS cnt
FROM reviews
GROUP BY listing_id, id, date, reviewer_id, reviewer_name, comments
HAVING cnt > 1;

SELECT * FROM listings LIMIT 100;

SELECT room_type, COUNT(*) FROM listings GROUP BY room_type;
ALTER TABLE listings 
MODIFY COLUMN room_type ENUM('Entire home/apt', 'Private room', 'Shared room', 'Hotel room');

SELECT host_is_superhost, COUNT(*) FROM listings GROUP BY host_is_superhost;
UPDATE listings SET host_is_superhost = 'f' WHERE host_is_superhost IS NULL;

SELECT COUNT(*) FROM reviews r LEFT JOIN listings l ON r.listing_id = l.id WHERE l.id IS NULL;

-- ------------------------------------------------------------
-- Step 16: Fix reviews table for orphaned records
-- ------------------------------------------------------------

DELETE r
FROM reviews r
LEFT JOIN listings l ON r.listing_id = l.id
WHERE l.id IS NULL;

SELECT COUNT(*) FROM calendar c LEFT JOIN listings l ON c.listing_id = l.id WHERE l.id IS NULL;

-- ------------------------------------------------------------
-- Step 17: Fix calendar table for orphaned records
-- ------------------------------------------------------------

DELETE c
FROM calendar c
LEFT JOIN listings l ON c.listing_id = l.id
WHERE l.id IS NULL;

SELECT host_verifications FROM listings GROUP BY 1;

-- ------------------------------------------------------------
-- Step 18: Add host verification flags and populate them
-- ------------------------------------------------------------

ALTER TABLE listings
ADD COLUMN has_email_verification ENUM('t','f') DEFAULT 'f',
ADD COLUMN has_phone_verification ENUM('t','f') DEFAULT 'f',
ADD COLUMN has_work_email_verification ENUM('t','f') DEFAULT 'f';

UPDATE listings
SET has_email_verification = 't'
WHERE host_verifications LIKE '%email%';

UPDATE listings
SET has_phone_verification = 't'
WHERE host_verifications LIKE '%phone%';

UPDATE listings
SET has_work_email_verification = 't'
WHERE host_verifications LIKE '%work_email%';

# select * from listings limit 10000;

-- ------------------------------------------------------------
-- Step 19: Verify host verification flags
-- ------------------------------------------------------------

SELECT has_email_verification, has_phone_verification, has_work_email_verification, COUNT(*)
FROM listings
GROUP BY 1,2,3;

