-- ------------------------------------------------------------
-- Average Price by Neighbourhood (Enhanced with Sorting)
-- Calculates average listing price per neighbourhood and orders by district number (I-XXIII)
-- Useful for visualizing price trends across Budapest districts
-- ------------------------------------------------------------
SELECT neighbourhood, avg_price 
FROM (
    SELECT 
        neighbourhood, 
        avg_price, 
        CASE 
            WHEN neighbourhood LIKE 'I.%' THEN 1
            WHEN neighbourhood LIKE 'II.%' THEN 2
            WHEN neighbourhood LIKE 'III.%' THEN 3
            WHEN neighbourhood LIKE 'IV.%' THEN 4
            WHEN neighbourhood LIKE 'V.%' THEN 5
            WHEN neighbourhood LIKE 'VI.%' THEN 6
            WHEN neighbourhood LIKE 'VII.%' THEN 7
            WHEN neighbourhood LIKE 'VIII.%' THEN 8
            WHEN neighbourhood LIKE 'IX.%' THEN 9
            WHEN neighbourhood LIKE 'X.%' THEN 10
            WHEN neighbourhood LIKE 'XI.%' THEN 11
            WHEN neighbourhood LIKE 'XII.%' THEN 12
            WHEN neighbourhood LIKE 'XIII.%' THEN 13
            WHEN neighbourhood LIKE 'XIV.%' THEN 14
            WHEN neighbourhood LIKE 'XV.%' THEN 15
            WHEN neighbourhood LIKE 'XVI.%' THEN 16
            WHEN neighbourhood LIKE 'XVII.%' THEN 17
            WHEN neighbourhood LIKE 'XVIII.%' THEN 18
            WHEN neighbourhood LIKE 'XIX.%' THEN 19
            WHEN neighbourhood LIKE 'XX.%' THEN 20
            WHEN neighbourhood LIKE 'XXI.%' THEN 21
            WHEN neighbourhood LIKE 'XXII.%' THEN 22
            WHEN neighbourhood LIKE 'XXIII.%' THEN 23
            ELSE NULL
        END AS district
    FROM neighbourhood_revenue
) AS t1 
ORDER BY district;

-- ------------------------------------------------------------
-- Top Neighbourhoods by Total Revenue
-- Lists neighbourhoods generating the highest revenue from listings
-- ------------------------------------------------------------
SELECT 
    neighbourhood, total_revenue, cnt_listings
FROM neighbourhood_revenue
ORDER BY total_revenue DESC
LIMIT 10;

-- ------------------------------------------------------------
-- Price Distribution Across Room Types
-- Shows average, min, max prices and total listings per room type
-- ------------------------------------------------------------
SELECT room_type, 
       ROUND(avg_price, 2) AS avg_price, 
       ROUND(MIN(avg_price), 2) AS min_avg_price, 
       ROUND(MAX(avg_price), 2) AS max_avg_price, 
       ROUND(SUM(cnt_listings), 2) AS total_listings 
FROM room_type_stats
GROUP BY room_type
ORDER BY avg_price DESC;

-- ------------------------------------------------------------
-- Superhost Performance Comparison
-- Compares listings from superhosts vs non-superhosts with at least 5 reviews
-- Calculates average price, occupancy, and total reviews
-- ------------------------------------------------------------
SELECT
    l.host_is_superhost,
    COUNT(*) AS num_listings,
    ROUND(AVG(l.price),2) AS avg_price,
    ROUND(AVG(l.occupancy_estimate),2) AS avg_occupancy,
    SUM(l.number_of_reviews_ltm) AS total_reviews
FROM listings l
WHERE l.number_of_reviews_ltm >= 5
  AND l.price > 0
GROUP BY l.host_is_superhost
ORDER BY l.host_is_superhost DESC;

-- ------------------------------------------------------------
-- Top Hosts by Revenue
-- Selects the 100 highest-earning hosts from host_revenue view
-- ------------------------------------------------------------
SELECT *
FROM host_revenue hr
ORDER BY total_revenue DESC
LIMIT 100;

-- ------------------------------------------------------------
-- Occupancy Categories Breakdown
-- Counts listings per occupancy category ('low', 'medium', 'high') by room type
-- ------------------------------------------------------------
SELECT room_type, occupancy_category, COUNT(occupancy_category) AS cnt_occupancy_category
FROM occupancy_category o
JOIN listings l ON o.listing_id = l.id
GROUP BY occupancy_category, room_type
ORDER BY cnt_occupancy_category DESC;

-- ------------------------------------------------------------
-- Price Stats by Category
-- Shows count and percentage of listings in 'budget', 'midrange', 'premium' categories
-- ------------------------------------------------------------
SELECT *, ROUND(cnt / SUM(cnt) OVER() * 100, 2) AS `%` 
FROM price_stats;

-- ------------------------------------------------------------
-- Avg. Price of Most Expensive & Most Affordable Listings per Neighbourhood
-- Compares top 10 vs bottom 10 listings by price per district
-- ------------------------------------------------------------
WITH top10 AS (
    SELECT neighbourhood_cleansed, price,
        CASE 
			WHEN neighbourhood_cleansed LIKE 'I.%' THEN 1
			WHEN neighbourhood_cleansed LIKE 'II.%' THEN 2
            WHEN neighbourhood_cleansed LIKE 'III.%' THEN 3
            WHEN neighbourhood_cleansed LIKE 'IV.%' THEN 4
            WHEN neighbourhood_cleansed LIKE 'V.%' THEN 5
            WHEN neighbourhood_cleansed LIKE 'VI.%' THEN 6
            WHEN neighbourhood_cleansed LIKE 'VII.%' THEN 7
            WHEN neighbourhood_cleansed LIKE 'VIII.%' THEN 8
            WHEN neighbourhood_cleansed LIKE 'IX.%' THEN 9
            WHEN neighbourhood_cleansed LIKE 'X.%' THEN 10
            WHEN neighbourhood_cleansed LIKE 'XI.%' THEN 11
            WHEN neighbourhood_cleansed LIKE 'XII.%' THEN 12
            WHEN neighbourhood_cleansed LIKE 'XIII.%' THEN 13
            WHEN neighbourhood_cleansed LIKE 'XIV.%' THEN 14
            WHEN neighbourhood_cleansed LIKE 'XV.%' THEN 15
            WHEN neighbourhood_cleansed LIKE 'XVI.%' THEN 16
            WHEN neighbourhood_cleansed LIKE 'XVII.%' THEN 17
            WHEN neighbourhood_cleansed LIKE 'XVIII.%' THEN 18
            WHEN neighbourhood_cleansed LIKE 'XIX.%' THEN 19
            WHEN neighbourhood_cleansed LIKE 'XX.%' THEN 20
            WHEN neighbourhood_cleansed LIKE 'XXI.%' THEN 21
            WHEN neighbourhood_cleansed LIKE 'XXII.%' THEN 22
            WHEN neighbourhood_cleansed LIKE 'XXIII.%' THEN 23
		END AS district
    FROM top10_price_by_neighbourhood
),
low10 AS (
    SELECT neighbourhood_cleansed, price,
		CASE 
			WHEN neighbourhood_cleansed LIKE 'I.%' THEN 1
			WHEN neighbourhood_cleansed LIKE 'II.%' THEN 2
            WHEN neighbourhood_cleansed LIKE 'III.%' THEN 3
            WHEN neighbourhood_cleansed LIKE 'IV.%' THEN 4
            WHEN neighbourhood_cleansed LIKE 'V.%' THEN 5
            WHEN neighbourhood_cleansed LIKE 'VI.%' THEN 6
            WHEN neighbourhood_cleansed LIKE 'VII.%' THEN 7
            WHEN neighbourhood_cleansed LIKE 'VIII.%' THEN 8
            WHEN neighbourhood_cleansed LIKE 'IX.%' THEN 9
            WHEN neighbourhood_cleansed LIKE 'X.%' THEN 10
            WHEN neighbourhood_cleansed LIKE 'XI.%' THEN 11
            WHEN neighbourhood_cleansed LIKE 'XII.%' THEN 12
            WHEN neighbourhood_cleansed LIKE 'XIII.%' THEN 13
            WHEN neighbourhood_cleansed LIKE 'XIV.%' THEN 14
            WHEN neighbourhood_cleansed LIKE 'XV.%' THEN 15
            WHEN neighbourhood_cleansed LIKE 'XVI.%' THEN 16
            WHEN neighbourhood_cleansed LIKE 'XVII.%' THEN 17
            WHEN neighbourhood_cleansed LIKE 'XVIII.%' THEN 18
            WHEN neighbourhood_cleansed LIKE 'XIX.%' THEN 19
            WHEN neighbourhood_cleansed LIKE 'XX.%' THEN 20
            WHEN neighbourhood_cleansed LIKE 'XXI.%' THEN 21
            WHEN neighbourhood_cleansed LIKE 'XXII.%' THEN 22
            WHEN neighbourhood_cleansed LIKE 'XXIII.%' THEN 23
		END AS district
    FROM top10_lowest_price_by_neighbourhood
)
SELECT 
    t.neighbourhood_cleansed,
    ROUND(AVG(t.price), 2) AS avg_top10_price,
    ROUND(AVG(l.price), 2) AS avg_low10_price,
    ROUND(AVG(t.price) - AVG(l.price), 2) AS price_difference
FROM top10 t
JOIN low10 l ON t.neighbourhood_cleansed = l.neighbourhood_cleansed
GROUP BY t.district
ORDER BY t.district;

-- ------------------------------------------------------------
-- Host Verification Impact
-- Measures how email/phone verification affects occupancy, price, ratings, and share of listings
-- ------------------------------------------------------------
SELECT
    has_email_verification,
    has_phone_verification,
    COUNT(*) AS num_listings,
    ROUND(AVG(occupancy_estimate),2) AS avg_occupancy,
    ROUND(AVG(price),2) AS avg_price,
    ROUND(MIN(price),2) AS min_price,
    ROUND(MAX(price),2) AS max_price,
    ROUND(SUM(price),2) AS total_price,
    ROUND(AVG(review_scores_rating),2) AS avg_rating,
    ROUND(AVG(number_of_reviews_ltm),2) AS avg_reviews_ltm,
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM listings) * 100, 2) AS pct_of_total
FROM listings
GROUP BY has_email_verification, has_phone_verification
ORDER BY avg_occupancy DESC, avg_price DESC;

-- ------------------------------------------------------------
-- Price Per Bedroom Trends
-- Shows average price per bedroom count and its share of total listings
-- ------------------------------------------------------------
SELECT *, ROUND(SUM(listings_count) / (SELECT COUNT(*) FROM listings) * 100, 2) AS `%`
FROM price_per_bedroom
GROUP BY bedrooms;

-- ------------------------------------------------------------
-- Booking Ratio by Category
-- Calculates average booking ratio per occupancy category
-- ------------------------------------------------------------
SELECT 
    o.occupancy_category,
    ROUND(AVG(b.booking_ratio), 2) AS avg_booking_ratio,
    COUNT(*) AS num_listings
FROM booking_ratio b
JOIN occupancy_category o ON b.listing_id = o.listing_id
GROUP BY o.occupancy_category
ORDER BY avg_booking_ratio DESC;

-- ------------------------------------------------------------
-- Map-Ready Data Extraction
-- Prepares a filtered dataset for mapping listings within certain price, room type, and location bounds
-- ------------------------------------------------------------
SELECT 
    listing_id,
    l.latitude,
    l.longitude,
    l.neighbourhood_cleansed,
    l.price,
    li.room_type,
    li.price_per_bed,   
    occupancy_estimate                       
FROM listings_map l
JOIN listings li ON l.listing_id = li.id
WHERE l.price BETWEEN 10000 AND 50000            
  AND li.room_type IN ('Entire home/apt', 'Private room')  
  AND l.latitude BETWEEN 47.4 AND 47.6           
  AND l.longitude BETWEEN 18.9 AND 19.2
ORDER BY l.price DESC
LIMIT 1000;

-- ------------------------------------------------------------
-- Neighbourhood Listing Density
-- Orders neighbourhoods by total number of listings
-- ------------------------------------------------------------
SELECT * FROM neighbourhood_revenue
ORDER BY cnt_listings DESC;

-- ------------------------------------------------------------
-- Price Per Bed by District
-- Calculates min, max, and average price per bed per neighbourhood
-- ------------------------------------------------------------
SELECT ROUND(AVG(price_per_bed), 2) AS avg_price_per_bed, 
       MIN(price_per_bed) AS min_price_per_bed, 
       MAX(price_per_bed) AS max_price_per_bed, 
       neighbourhood_cleansed
FROM listings
GROUP BY neighbourhood_cleansed;

-- ------------------------------------------------------------
-- Occupancy vs. Price Correlation
-- Shows how average occupancy varies by room type and price category (budget/midrange/premium)
-- ------------------------------------------------------------
SELECT 
    room_type,
    price_category,
    ROUND(AVG(occupancy_estimate),2) AS avg_occupancy,
    COUNT(*) AS num_listings
FROM (
    SELECT 
        l.id AS listing_id,
        l.price,
        CASE 
            WHEN l.price < (SELECT AVG(price) FROM listings) THEN 'budget'
            WHEN l.price BETWEEN (SELECT AVG(price) FROM listings) 
                             AND ((SELECT AVG(price) FROM listings) + (SELECT MAX(price) FROM listings))/2 THEN 'midrange'
            ELSE 'premium'
        END AS price_category,
        l.occupancy_estimate,
        l.room_type
    FROM listings l
) AS t
GROUP BY room_type, price_category
ORDER BY room_type, FIELD(price_category, 'budget','midrange','premium');

-- ------------------------------------------------------------
-- Host Revenue Distribution Heatmap
-- Categorizes hosts into low/medium/high revenue levels for visualization
-- ------------------------------------------------------------
SELECT 
    SUM(hr.total_revenue) AS total_revenue,
    CASE
        WHEN hr.total_revenue < t.avg_rev THEN 'low'
        WHEN hr.total_revenue BETWEEN t.avg_rev AND t.avg_rev + t.max_rev/2 THEN 'medium'
        ELSE 'high'
    END AS level
FROM host_revenue hr
CROSS JOIN (
    SELECT 
        AVG(total_revenue) AS avg_rev,
        MAX(total_revenue) AS max_rev
    FROM host_revenue
) t
GROUP BY level
ORDER BY 1 DESC;

-- ------------------------------------------------------------
-- Neighbourhood Occupancy Dashboard
-- Combines average occupancy, coordinates, and average price per neighbourhood
-- Useful for mapping or dashboard visualizations
-- ------------------------------------------------------------
SELECT 
    neighbourhood,
    ROUND(AVG(avg_occupancy), 2) AS avg_occupancy,
    ROUND(AVG(longitude), 6) AS longitude,
    ROUND(AVG(latitude), 6) AS latitude,
    ROUND(avg_price, 2) AS avg_price
FROM neighbourhood_revenue n
JOIN listings_map l ON l.neighbourhood_cleansed = n.neighbourhood
GROUP BY neighbourhood
ORDER BY avg_occupancy DESC;

-- =================================================================
-- Listing-level summary with review info from 2024 onwards
-- =================================================================
SELECT 
    l.id AS listing_id,                         -- Unique listing ID
    l.name,                                     -- Listing name/title
    l.room_type,                                -- Type of room (Entire home, Private room, etc.)
    l.neighbourhood_cleansed,                   -- Cleaned neighbourhood name
    l.bedrooms,                                 -- Number of bedrooms
    l.bathrooms,                                -- Number of bathrooms
    l.beds,                                     -- Number of beds
    l.longitude,                                -- Listing longitude (geolocation)
    l.latitude,                                 -- Listing latitude (geolocation)
    ROUND(AVG(l.price),2) AS avg_price,        -- Average price of the listing
    ROUND(AVG(l.occupancy_estimate),2) AS avg_occupancy,  -- Average occupancy estimate
    COUNT(r.id) AS num_reviews,                 -- Number of reviews in 2024+
    MIN(r.date) AS first_review_date,           -- Date of the first review in 2024+
    MAX(r.date) AS last_review_date             -- Date of the last review in 2024+
FROM listings l
LEFT JOIN reviews r 
    ON r.listing_id = l.id AND r.date >= '2024-01-01'   -- Only consider reviews from 2024 onwards
GROUP BY 
    l.id, l.name, l.room_type, l.neighbourhood_cleansed, l.bedrooms, l.bathrooms, l.beds
ORDER BY num_reviews DESC;  -- Most reviewed listings appear first

-- =================================================================
-- Host response time analysis
-- =================================================================
SELECT 
    host_response_time,                         -- Host response time category
    COUNT(host_response_time) AS cnt_host_response_time, -- Count of listings in this response category
    ROUND(AVG(price), 2) AS avg_price,          -- Average price in this response time category
    MIN(price) AS min_price,                    -- Minimum price in this response time category
    MAX(price) AS max_price,                    -- Maximum price in this response time category
    ROUND(AVG(occupancy_estimate), 2) AS occupancy_estimate  -- Average occupancy
FROM listings
GROUP BY host_response_time;                   -- Group by host response time

-- =================================================================
-- Comprehensive amenities analysis
-- Compute penetration, pricing, occupancy, revenue, reviews, and price premium
-- =================================================================
WITH base_data AS (
    SELECT 
        l.id,                                  -- Listing ID
        l.amenities,                            -- Comma-separated amenities
        l.price,                                -- Listing price
        l.occupancy_estimate,                   -- Estimated occupancy
        COUNT(r.id) * l.price AS total_revenue, -- Revenue estimate (price * number of reviews)
        COUNT(r.id) AS number_of_reviews,       -- Number of reviews
        CASE                                   -- Categorize listing by price
            WHEN l.price < (SELECT AVG(price) FROM listings) THEN 'budget'
            WHEN l.price BETWEEN (SELECT AVG(price) FROM listings) 
                             AND ((SELECT AVG(price) FROM listings) + (SELECT MAX(price) FROM listings))/2 THEN 'midrange'
            ELSE 'premium'
        END AS price_category
    FROM listings l
    LEFT JOIN reviews r ON l.id = r.listing_id
    GROUP BY l.id, l.amenities, l.price, l.occupancy_estimate
),

-- Define all amenities to check
amenity_list AS (
    SELECT 'Wifi' AS amenity
    UNION ALL SELECT 'TV'
    UNION ALL SELECT 'Air conditioning'
    UNION ALL SELECT 'Kitchen'
    UNION ALL SELECT 'Coffee'
    UNION ALL SELECT 'Refrigerator'
    UNION ALL SELECT 'Oven'
    UNION ALL SELECT 'Smart lock'
    UNION ALL SELECT 'Essentials'
    UNION ALL SELECT 'Private entrance'
    UNION ALL SELECT 'Smoke'
    UNION ALL SELECT 'Hot water'
    UNION ALL SELECT 'Heating'
    UNION ALL SELECT 'Washer'
    UNION ALL SELECT 'Microwave'
    UNION ALL SELECT 'Pets allowed'
    UNION ALL SELECT 'Elevator'
    UNION ALL SELECT 'Parking'
    UNION ALL SELECT 'Long term stays allowed'
),

-- Compute stats per amenity
amenity_stats AS (
    SELECT 
        a.amenity,                               -- Amenity name
        COUNT(b.id) AS listings_with,            -- Number of listings containing this amenity
        ROUND(COUNT(b.id) / (SELECT COUNT(*) FROM base_data) * 100, 2) AS penetration_pct, -- % of listings with this amenity
        ROUND(AVG(b.price), 2) AS avg_price,     -- Average price for listings with the amenity
        ROUND(AVG(b.occupancy_estimate), 2) AS avg_occupancy, -- Average occupancy estimate
        ROUND(AVG(b.total_revenue), 2) AS avg_total_revenue, -- Average total revenue estimate
        ROUND(AVG(b.number_of_reviews), 2) AS avg_reviews,   -- Average number of reviews
        SUM(CASE WHEN b.price_category = 'budget' THEN 1 ELSE 0 END) AS budget_listings, -- Count in budget category
        SUM(CASE WHEN b.price_category = 'midrange' THEN 1 ELSE 0 END) AS midrange_listings, -- Count in midrange
        SUM(CASE WHEN b.price_category = 'premium' THEN 1 ELSE 0 END) AS premium_listings, -- Count in premium
        -- Price premium: how much more expensive listings with this amenity are compared to listings without it
        ROUND(
            AVG(b.price) - 
            (SELECT AVG(price) FROM base_data b2 WHERE b2.amenities NOT LIKE CONCAT('%', a.amenity, '%')), 2) AS price_premium
    FROM amenity_list a
    LEFT JOIN base_data b ON b.amenities LIKE CONCAT('%', a.amenity, '%')
    GROUP BY a.amenity
)

-- Final output: amenity statistics table
SELECT *
FROM amenity_stats
ORDER BY listings_with DESC;  -- Most common amenities appear first

-- ==================================================================
-- Host-Level Summary with Listing Lifetime Categories
-- Aggregates key metrics per host and lifetime category of their listings
-- ==================================================================

-- Step 1: Categorize hosts by the lifetime of their listings
WITH host_lifetime AS (
    SELECT 
        host_id,                             -- ID of the host
        listing_id,                           -- ID of each listing
        CASE 
            WHEN active_years < 2 THEN '< 2 years'       -- Short-term listings
            WHEN active_years BETWEEN 2 AND 5 THEN '2-5 years'
            WHEN active_years BETWEEN 6 AND 10 THEN '6-10 years'
            ELSE '> 10 years'                           -- Long-term listings
        END AS lifetime_category,
        active_days                           -- Total number of active days for this listing
    FROM listing_lifetime
)

-- Step 2: Aggregate host-level metrics
SELECT
    hl.host_id,                              -- Host identifier
    hl.lifetime_category,                    -- Listing lifetime category
    COUNT(hl.listing_id) AS num_listings,   -- Number of listings the host has in this category
    ROUND(AVG(hl.active_days), 0) AS avg_active_days,    -- Average listing age in days
    ROUND(MAX(hl.active_days), 0) AS longest_active_listing, -- Oldest listing in days
    ROUND(MIN(hl.active_days), 0) AS shortest_active_listing, -- Newest listing in days
    ROUND(AVG(l.price), 2) AS avg_price,                  -- Average price of listings
    ROUND(MIN(l.price), 2) AS min_price,                 -- Minimum listing price
    ROUND(MAX(l.price), 2) AS max_price,                 -- Maximum listing price
    ROUND(AVG(l.occupancy_estimate), 2) AS avg_occupancy, -- Average estimated occupancy
    ROUND(AVG(l.availability_365), 2) AS avg_availability, -- Average days available per year
    SUM(l.number_of_reviews_ltm) AS total_reviews         -- Total number of reviews in last 12 months
FROM host_lifetime hl
JOIN listings l 
    ON hl.listing_id = l.id                      -- Join with listings to get price, occupancy, etc.
GROUP BY hl.host_id, hl.lifetime_category       -- Aggregate per host and lifetime category

-- Step 3: Filter out rows with zero values
HAVING AVG(hl.active_days) > 0                 -- Exclude listings with zero active days
   AND MAX(hl.active_days) > 0
   AND MIN(hl.active_days) > 0
   AND AVG(l.occupancy_estimate) > 0          -- Exclude listings with zero occupancy
   -- AND SUM(l.number_of_reviews_ltm) > 0   -- Optional: exclude hosts with zero reviews
ORDER BY hl.host_id, hl.lifetime_category;    -- Sort results by host and category




