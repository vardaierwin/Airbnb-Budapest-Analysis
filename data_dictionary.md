# Airbnb Budapest Data Dictionary

## 1️⃣ listings

* id – unique listing identifier
* listing_url – URL to listing page
* scrape_id – scrape batch ID
* last_scraped – date of scraping
* source – source platform
* name – listing name/title
* description – listing description
* neighborhood_overview – textual overview of the neighbourhood
* picture_url – main image URL
* host_id – host unique identifier
* host_url – host page URL
* host_name – host name
* host_since – host registration date
* host_location – host location
* host_about – host description
* host_response_time – response time category
* host_response_rate – response rate percentage
* host_acceptance_rate – acceptance rate percentage
* host_is_superhost – superhost indicator
* host_thumbnail_url – host thumbnail image
* host_picture_url – host picture image
* host_neighbourhood – host neighbourhood
* host_listings_count – number of listings by host
* host_total_listings_count – total listings by host
* host_verifications – list of verifications
* host_has_profile_pic – host has profile picture
* host_identity_verified – host identity verified
* neighbourhood – original neighbourhood name
* neighbourhood_cleansed – cleaned neighbourhood name
* neighbourhood_group_cleansed – neighbourhood group
* latitude – listing latitude
* longitude – listing longitude
* property_type – type of property
* room_type – type of room
* accommodates – number of guests
* bathrooms – number of bathrooms
* bathrooms_text – textual description of bathrooms
* bedrooms – number of bedrooms
* beds – number of beds
* amenities – comma-separated amenities list
* price – listing price in HUF
* minimum_nights – minimum nights per booking
* maximum_nights – maximum nights per booking
* minimum_minimum_nights – minimum of minimum nights
* maximum_minimum_nights – maximum of minimum nights
* minimum_maximum_nights – minimum of maximum nights
* maximum_maximum_nights – maximum of maximum nights
* minimum_nights_avg_ntm – average minimum nights
* maximum_nights_avg_ntm – average maximum nights
* calendar_updated – last calendar update
* has_availability – availability indicator
* availability_30 – availability in 30 days
* availability_60 – availability in 60 days
* availability_90 – availability in 90 days
* availability_365 – availability in 365 days
* calendar_last_scraped – last calendar scrape date
* number_of_reviews – total reviews
* number_of_reviews_ltm – reviews last 12 months
* number_of_reviews_l30d – reviews last 30 days
* availability_eoy – availability end of year
* number_of_reviews_ly – reviews last year
* estimated_occupancy_l365d – estimated occupancy last 365 days
* estimated_revenue_l365d – estimated revenue last 365 days
* first_review – first review date
* last_review – last review date
* review_scores_rating – overall rating
* review_scores_accuracy – accuracy rating
* review_scores_cleanliness – cleanliness rating
* review_scores_checkin – check-in rating
* review_scores_communication – communication rating
* review_scores_location – location rating
* review_scores_value – value rating
* license – license info
* instant_bookable – instant bookable indicator
* calculated_host_listings_count – total listings by host
* calculated_host_listings_count_entire_homes – entire homes listings
* calculated_host_listings_count_private_rooms – private rooms listings
* calculated_host_listings_count_shared_rooms – shared rooms listings
* reviews_per_month – reviews per month
* price_per_bed – price per bed
* occupancy_estimate – estimated occupancy
* has_email_verification – host email verified
* has_phone_verification – host phone verified
* has_work_email_verification – host work email verified

## 2️⃣ reviews

* id – unique review identifier
* listing_id – listing associated with the review
* date – review date
* reviewer_id – reviewer identifier
* reviewer_name – reviewer name
* comments – review text

## 3️⃣ calendar

* listing_id – listing identifier
* date – calendar date
* available – availability on the date
* price – listing price for the date
* adjusted_price – adjusted price for the date
* minimum_nights – minimum nights for the date
* maximum_nights – maximum nights for the date

## 4️⃣ neighbourhoods

* neighbourhood_group – neighbourhood group
* neighbourhood – neighbourhood name

