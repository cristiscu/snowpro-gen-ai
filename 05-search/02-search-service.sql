-- Cortex Search services for an inventory table
use test.public;

SELECT * FROM inventory;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory1
    ON description
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{ "query": "product made for mobile users", }'
) AS json;

DESC CORTEX SEARCH SERVICE search_inventory1;

SELECT * FROM TABLE(CORTEX_SEARCH_DATA_SCAN(SERVICE_NAME => 'search_inventory1'));

SELECT SNOWFLAKE.CORTEX.COUNT_TOKENS(
    'snowflake-arctic-embed-l-v2.0',
    'product made for mobile users'
) as tokens;

ALTER CORTEX SEARCH SERVICE search_inventory1 REFRESH;
ALTER CORTEX SEARCH SERVICE search_inventory1 SUSPEND INDEXING;
ALTER CORTEX SEARCH SERVICE search_inventory1 RESUME SERVING;
ALTER CORTEX SEARCH SERVICE search_inventory1 SUSPEND;
ALTER CORTEX SEARCH SERVICE search_inventory1 SUSPEND;

DROP CORTEX SEARCH SERVICE search_inventory1;
