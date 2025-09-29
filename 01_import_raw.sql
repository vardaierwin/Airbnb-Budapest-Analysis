-- ------------------------------------------------------------
-- Creating the main 'listings' table from listings.csv
-- ------------------------------------------------------------

CREATE TABLE listings (
    id BIGINT PRIMARY KEY, -- Unique ID for each listing
    listing_url TEXT, -- URL of the listing page
    scrape_id TEXT, -- ID of the scrape session (when data was collected)
    last_scraped TEXT, -- Date when this listing was last scraped
    source TEXT, -- Source of the data
    name TEXT, -- Listing title/name
    description TEXT, -- Full description of the listing
    neighborhood_overview TEXT, -- Description of the neighborhood
    picture_url TEXT, -- Link to the main picture
    host_id TEXT, -- Unique ID of the host
    host_url TEXT, -- URL to the host profile
    host_name TEXT, -- Name of the host
    host_since TEXT, -- Date the host joined Airbnb
    host_location TEXT, -- Location of the host
    host_about TEXT, -- Host biography/about section
    host_response_time TEXT, -- How quickly the host responds
    host_response_rate TEXT, -- Host's response rate (percentage)
    host_acceptance_rate TEXT, -- Host's acceptance rate (percentage)
    host_is_superhost TEXT, -- Whether the host is a superhost
    host_thumbnail_url TEXT, -- Small profile picture URL
    host_picture_url TEXT, -- Full profile picture URL
    host_neighbourhood TEXT, -- Host's neighborhood
    host_listings_count TEXT, -- Number of listings this host has
    host_total_listings_count TEXT, -- Total number of listings for the host
    host_verifications TEXT, -- Verification methods completed by the host
    host_has_profile_pic TEXT, -- Whether the host has a profile picture
    host_identity_verified TEXT, -- Whether the host identity is verified
    neighbourhood TEXT, -- Neighborhood of the listing
    neighbourhood_cleansed TEXT, -- Cleaned/standardized neighborhood name
    neighbourhood_group_cleansed TEXT, -- Standardized neighborhood group
    latitude TEXT, -- Latitude of the listing
    longitude TEXT, -- Longitude of the listing
    property_type TEXT, -- Type of property 
    room_type TEXT, -- Room type 
    accommodates TEXT, -- Number of guests it accommodates
    bathrooms TEXT, -- Number of bathrooms
    bathrooms_text TEXT, -- Text description of bathrooms
    bedrooms TEXT, -- Number of bedrooms
    beds TEXT, -- Number of beds
    amenities TEXT, -- List of amenities
    price TEXT, -- Price per night
    minimum_nights TEXT, -- Minimum nights for booking
    maximum_nights TEXT, -- Maximum nights for booking
    minimum_minimum_nights TEXT, -- Minimum of minimum nights across listings
    maximum_minimum_nights TEXT,
    minimum_maximum_nights TEXT,
    maximum_maximum_nights TEXT,
    minimum_nights_avg_ntm TEXT, -- Average minimum nights
    maximum_nights_avg_ntm TEXT, -- Average maximum nights
    calendar_updated TEXT, -- Last calendar update
    has_availability TEXT, -- Availability 
    availability_30 TEXT, -- Availability in next 30 days
    availability_60 TEXT, -- Availability in next 60 days
    availability_90 TEXT,
    availability_365 TEXT,
    calendar_last_scraped TEXT, -- Date calendar was last scraped
    number_of_reviews TEXT, -- Total reviews
    number_of_reviews_ltm TEXT, -- Reviews in last twelve months
    number_of_reviews_l30d TEXT, -- Reviews in last 30 days
    availability_eoy TEXT, -- Availability till end of year
    number_of_reviews_ly TEXT, -- Reviews last year
    estimated_occupancy_l365d TEXT, -- Estimated occupancy last 365 days
    estimated_revenue_l365d TEXT, -- Estimated revenue last 365 days
    first_review TEXT, -- Date of first review
    last_review TEXT, -- Date of last review
    review_scores_rating TEXT, -- Overall review score
    review_scores_accuracy TEXT,
    review_scores_cleanliness TEXT,
    review_scores_checkin TEXT,
    review_scores_communication TEXT,
    review_scores_location TEXT,
    review_scores_value TEXT,
    license TEXT, -- License number if applicable
    instant_bookable TEXT, -- Instant book flag
    calculated_host_listings_count TEXT,
    calculated_host_listings_count_entire_homes TEXT,
    calculated_host_listings_count_private_rooms TEXT,
    calculated_host_listings_count_shared_rooms TEXT,
    reviews_per_month TEXT -- Average reviews per month
);

-- Optional commands to drop table or check MySQL secure file permissions
# DROP TABLE listings;
# SHOW VARIABLES LIKE 'secure_file_priv';

-- Load CSV data into 'listings' table
LOAD DATA INFILE 'c:/wamp64/tmp/listings.csv'
INTO TABLE listings
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

# SELECT COUNT(*) FROM listings;
# SELECT * FROM listings;

-- ------------------------------------------------------------
-- Creating the 'reviews' table from reviews.csv
-- ------------------------------------------------------------

CREATE TABLE reviews (
    listing_id BIGINT, -- Foreign key pointing to 'listings.id'
    id BIGINT PRIMARY KEY, -- Unique review ID
    date DATE, -- Date of review
    reviewer_id BIGINT, -- Unique reviewer ID
    reviewer_name VARCHAR(100), -- Name of the reviewer
    comments TEXT, -- Review text
    FOREIGN KEY (listing_id)
        REFERENCES listings (id) 
);

# DROP TABLE reviews;
# SELECT COUNT(*) FROM reviews;

LOAD DATA INFILE 'c:/wamp64/tmp/reviews.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- ------------------------------------------------------------
-- Creating the 'calendar' table from calendar.csv
-- ------------------------------------------------------------

CREATE TABLE calendar (
    listing_id BIGINT, -- Link to the listing
    date DATE, -- Calendar date
    available ENUM('t', 'f'), -- Whether the listing is available
    price DECIMAL(10 , 2 ), -- Price for that date
    adjusted_price DECIMAL(10 , 2 ), -- Adjusted price (if any)
    minimum_nights INT, -- Minimum nights for this date
    maximum_nights INT, -- Maximum nights for this date
    PRIMARY KEY (listing_id , date), -- Combination of listing and date must be unique
    FOREIGN KEY (listing_id)
        REFERENCES listings (id)
);

# DROP TABLE calendar;

LOAD DATA INFILE 'c:/wamp64/tmp/calendar.csv'
INTO TABLE calendar
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

# SELECT COUNT(*) FROM calendar;

-- ------------------------------------------------------------
-- Creating the 'neighbourhoods' table from neighbourhoods.csv
-- ------------------------------------------------------------

CREATE TABLE neighbourhoods (
    neighbourhood_group TEXT, -- Group name
    neighbourhood TEXT -- Neighborhood name
);

LOAD DATA INFILE 'c:/wamp64/tmp/neighbourhoods.csv'
INTO TABLE neighbourhoods
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

# SELECT COUNT(*) FROM neighbourhoods;
