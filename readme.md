Project Name: Airbnb Budapest Analysis

Project Description: Analysis of Airbnb listings in Budapest, focusing on pricing, occupancy, amenities, and host performance.

Project Goals / Business Questions: 
1. Identify top revenue-generating neighbourhoods.
2. Analyze the impact of amenities on price, occupancy, and revenue.
3. Compare superhost vs regular host performance.
4. Provide insights for strategic decision-making and dashboard visualization.

Data Sources: 
- Raw CSV files from Airbnb dataset (dta/raw/).
- Staging tables after cleaning and transformation (data/staging/).

Project Structure
data/
  raw/ – original raw CSV files
  staging/ – cleaned and processed data
sql/
  00_create_schema.sql – database schema creation
  01_import_raw.sql – raw data import
  02_profile.sql – data profiling
  03_cleaning_pipeline.sql – data cleaning steps
  04_transformations.sql – data transformations
  05_business_queries.sql – business logic queries
  06_views_and_reports.sql – views and queries for Tableau dashboards
visuals/
  Tableau dashboards/ – Tableau workbook files
  Sample query output/ – CSV or screenshots
docs/
  data_dictionary.md – description of all tables and columns
  ER_diagram – entity-relationship diagram
presentation.pdf – final presentation
demo.script.md – script for project demo

Reproduction / Execution Steps:
- Execute SQL files in order: 00_create_schema → 01_import_raw → 02_profile → 03_cleaning_pipeline → 04_transformations → 05_business_queries → 06_views_and_reports
- Connect Tableau dashboards to the staging or view tables.
- Apply filters and parameters as needed to explore insights.

Key Findings / Results
- Most common amenities and their impact on price and occupancy.
- Top revenue neighbourhoods and high-performing hosts.
- Superhost listings tend to have higher occupancy and reviews.