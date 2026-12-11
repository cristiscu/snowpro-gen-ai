-- Custom Instructions and Verified Queries
-- https://docs.snowflake.com/en/user-guide/views-semantic/sql#label-semantic-views-custom-instructions
use test.public;

CREATE OR REPLACE SEMANTIC VIEW sv5
  TABLES (customers AS SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER)
  DIMENSIONS (customers.customer_name AS customers.c_name)
  COMMENT = 'Main table for customer data'
  
  AI_SQL_GENERATION 'Ensure that all numeric columns are rounded to 2 decimal points.'
  AI_QUESTION_CATEGORIZATION 'Reject all questions asking about users.'

  AI_VERIFIED_QUERIES (
    total_discounted_price AS (
        QUESTION 'What is the average order value for each year?'
        ONBOARDING_QUESTION TRUE
        VERIFIED_AT 1772645863
        VERIFIED_BY '(STEWARD = data_stewards)'
        SQL 'SELECT
               o.order_year,
               MIN(o.order_date) AS start_date,
               MAX(o.order_date) AS end_date,
               AVG(o.o_totalprice) AS avg_order_value
             FROM orders AS o
             GROUP BY o.order_year
             ORDER BY o.order_year DESC NULLS LAST'
  ));
  