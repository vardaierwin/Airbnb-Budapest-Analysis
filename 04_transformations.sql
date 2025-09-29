-- ------------------------------------------------------------
-- Add derived columns for better analysis
-- price_per_bed (normalizes price by number of beds)
-- occupancy_estimate (revenue estimate normalized by price)
-- ------------------------------------------------------------

ALTER TABLE listings ADD COLUMN price_per_bed DECIMAL(10,2);
UPDATE listings
SET price_per_bed = price / beds;
SELECT price_per_bed FROM listings;

ALTER TABLE listings ADD COLUMN occupancy_estimate DECIMAL(10,2);
UPDATE listings
SET occupancy_estimate = estimated_revenue_l365d / price;
SELECT occupancy_estimate FROM listings;

-- ------------------------------------------------------------
-- Snapshot view: captures key info of listings at the time of last scrape
-- Useful for tracking historical changes over time
-- ------------------------------------------------------------
CREATE VIEW listing_snapshots AS
SELECT 
    id AS listing_id, 
    last_scraped AS snapshot_date, 
    price, 
    availability_365 
FROM listings;

-- Quick check of the snapshot view
SELECT * FROM listing_snapshots;

-- ------------------------------------------------------------
-- Monthly average price of listings
-- Groups data by month (YYYY-MM format) and calculates average price
-- ------------------------------------------------------------
CREATE VIEW monthly_avg_price AS 
SELECT 
    DATE_FORMAT(last_scraped, '%Y-%m') AS month, 
    AVG(price) AS avg_price
FROM listings
GROUP BY 1;

-- ------------------------------------------------------------
-- Top hosts: lists hosts with the most listings, along with sum of listing prices
-- ------------------------------------------------------------
CREATE VIEW top_hosts AS
SELECT 
    host_id, 
    host_name, 
    COUNT(*) AS listings_count, 
    SUM(price) AS total_price
FROM listings
GROUP BY host_id, host_name
ORDER BY listings_count DESC;

-- ------------------------------------------------------------
-- Superhost statistics: average rating and total reviews
-- ------------------------------------------------------------
CREATE VIEW superhost_stats AS
SELECT 
    host_is_superhost, 
    AVG(review_scores_rating) AS avg_rating,
    SUM(number_of_reviews_ltm) AS total_reviews
FROM listings
GROUP BY host_is_superhost;

-- ------------------------------------------------------------
-- Room type statistics: average price, occupancy, and count by property & room type
-- ------------------------------------------------------------
CREATE VIEW room_type_stats AS
SELECT 
    property_type, 
    room_type, 
    AVG(price) AS avg_price,
    AVG(occupancy_estimate) AS avg_occupancy, 
    COUNT(*) AS cnt_listings
FROM listings
GROUP BY property_type, room_type;

-- ------------------------------------------------------------
-- Neighbourhood revenue: aggregates total revenue, average price, occupancy & count
-- ------------------------------------------------------------
CREATE VIEW neighbourhood_revenue AS
SELECT 
    neighbourhood, 
    SUM(estimated_revenue_l365d) AS total_revenue,
    AVG(price) AS avg_price, 
    AVG(occupancy_estimate) AS avg_occupancy,
    COUNT(*) AS cnt_listings
FROM listings
GROUP BY neighbourhood;

-- ------------------------------------------------------------
-- Host listing counts: total number of listings per host
-- ------------------------------------------------------------
CREATE VIEW host_listing_counts AS
SELECT host_id, COUNT(*) AS total_listings
FROM listings
GROUP BY host_id;

-- ------------------------------------------------------------
-- Host verification features: email, phone, work email
-- Allows analysis of verification levels per listing
-- ------------------------------------------------------------
CREATE VIEW host_verification_features AS
SELECT 
    id AS listing_id,
    has_email_verification,
    has_phone_verification,
    has_work_email_verification
FROM listings;

-- ------------------------------------------------------------
-- Categorize occupancy estimates into high, medium, low
-- ------------------------------------------------------------
CREATE VIEW occupancy_category AS
SELECT 
    id AS listing_id,
    CASE 
        WHEN occupancy_estimate >= 50 THEN 'high'
        WHEN occupancy_estimate >= 20 THEN 'medium'
        ELSE 'low'
    END AS occupancy_category
FROM listings;

-- ------------------------------------------------------------
-- Basic price statistics
-- ------------------------------------------------------------
SELECT MIN(price), AVG(price), MAX(price), COUNT(*) AS `all` 
FROM listings;

-- ------------------------------------------------------------
-- Price stats view: categorize listings into budget, midrange, premium
-- Uses global avg and max price for thresholds
-- ------------------------------------------------------------
CREATE VIEW price_stats AS
SELECT price_category, COUNT(*) AS cnt
FROM (
    SELECT 
        l.id AS listing_id,
        l.price,
        CASE 
            WHEN l.price < stats.avg_price THEN 'budget'
            WHEN l.price BETWEEN stats.avg_price AND (stats.avg_price + stats.max_price)/2 THEN 'midrange'
            ELSE 'premium'
        END AS price_category
    FROM listings l
    CROSS JOIN (
        SELECT AVG(price) AS avg_price, MAX(price) AS max_price
        FROM listings
    ) AS stats
) AS t
GROUP BY price_category;

-- ------------------------------------------------------------
-- Count listings per cleansed neighbourhood
-- ------------------------------------------------------------
SELECT neighbourhood_cleansed, COUNT(*)
FROM listings
GROUP BY 1
ORDER BY 1;

-- ------------------------------------------------------------
-- Top 10 most expensive listings per neighbourhood
-- Uses ROW_NUMBER window function to rank listings by price
-- ------------------------------------------------------------
CREATE VIEW top10_price_by_neighbourhood AS 
SELECT * 
FROM (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY neighbourhood_cleansed 
               ORDER BY price DESC, id ASC
           ) AS rn
    FROM listings
    WHERE price IS NOT NULL AND neighbourhood_cleansed IS NOT NULL
) AS ranked
WHERE rn <= 10;

-- ------------------------------------------------------------
-- Top 10 most affordable listings per neighbourhood
-- Uses ROW_NUMBER window function to rank listings by price
-- ------------------------------------------------------------
CREATE VIEW top10_lowest_price_by_neighbourhood AS 
SELECT *
FROM (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY neighbourhood_cleansed 
               ORDER BY price, id 
           ) AS rn
    FROM listings
    WHERE price IS NOT NULL AND neighbourhood_cleansed IS NOT NULL
) AS ranked
WHERE rn <= 10;

-- ------------------------------------------------------------
-- Listings map view: simplified columns for visualization on a map
-- ------------------------------------------------------------
CREATE VIEW listings_map AS
SELECT 
    id AS listing_id, 
    latitude, 
    longitude, 
    neighbourhood_cleansed, 
    price, 
    room_type
FROM listings;

-- ------------------------------------------------------------
-- Listing lifetime: calculates how long each listing has been active
-- Measured in days and years (from first review to last scrape)
-- ------------------------------------------------------------

CREATE VIEW listing_lifetime AS
SELECT 
    id AS listing_id,
    host_id,
    DATEDIFF(last_scraped, first_review) AS active_days,
    TIMESTAMPDIFF(YEAR, first_review, last_scraped) AS active_years
FROM listings
WHERE first_review IS NOT NULL;

-- ------------------------------------------------------------
-- Host revenue: total estimated revenue per host, plus count of listings
-- ------------------------------------------------------------

CREATE VIEW host_revenue AS
SELECT 
    host_id,
    host_name,
    SUM(estimated_revenue_l365d) AS total_revenue,
    COUNT(*) AS listings_count
FROM listings
GROUP BY host_id, host_name
ORDER BY total_revenue DESC;

-- ------------------------------------------------------------
-- Price per bedroom: average price grouped by number of bedrooms
-- ------------------------------------------------------------

CREATE VIEW price_per_bedroom AS
SELECT 
    bedrooms,
    AVG(price) AS avg_price,
    COUNT(*) AS listings_count
FROM listings
WHERE bedrooms IS NOT NULL
GROUP BY bedrooms
ORDER BY bedrooms;

-- ------------------------------------------------------------
-- Booking ratio: proportion of days booked over a year
-- Calculated as (365 - availability_365) / 365
-- ------------------------------------------------------------

CREATE VIEW booking_ratio AS
SELECT 
    id AS listing_id,
    (365 - availability_365) / 365.0 AS booking_ratio
FROM listings;

