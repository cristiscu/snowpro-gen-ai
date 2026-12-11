-- Semantic Views with Text Search
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-analyst/cortex-analyst-search-integration
use test.public;

CREATE OR REPLACE CORTEX SEARCH SERVICE sv4_comment
    ON c_comment
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
    REFRESH_MODE = FULL -- CHANGE_TRACKING required for INCREMENTAL
AS
    SELECT c_comment
    FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER;

SELECT DISTINCT c_comment
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER
LIMIT 10;

SELECT DISTINCT c_nationkey
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER
ORDER BY 1;

SELECT DISTINCT c_mktsegment
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER;

CALL SYSTEM$CREATE_SEMANTIC_VIEW_FROM_YAML('test.public',
    $$
    name: sv4
    tables:
      - name: CUSTOMERS
        base_table:
          database: SNOWFLAKE_SAMPLE_DATA
          schema: TPCH_SF1
          table: CUSTOMER
        dimensions:
          - name: CUSTOMER_NAME
            expr: c_name
            data_type: VARCHAR(25)
          - name: NATION_KEY
            expr: c_nationkey
            data_type: NUMBER
            sample_values: [0, 10, 20, 24]
          - name: MARKET_SEGMENT
            expr: c_mktsegment
            data_type: VARCHAR(10)
            is_enum: true
            sample_values: ['BUILDING', 'MACHINERY', 'FURNITURE', 'AUTOMOBILE', 'HOUSEHOLD']
          - name: COMMENT
            expr: c_comment
            data_type: VARCHAR
            cortex_search_service:
              service: sv4_comment
              literal_column: comment
              database: test
              schema: public
    $$);

DROP CORTEX SEARCH SERVICE sv4_comment;
