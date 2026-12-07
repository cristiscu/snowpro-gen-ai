-- Retrieve Cortex Search
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/cortex-search-retrieve
use test.public;

SELECT *
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{ "query": "product made for mobile users",
    "limit": 10 }'
))['results']));

SELECT *
FROM TABLE(CORTEX_SEARCH_RETRIEVE(
    service_name => 'search_inventory1',
    query => 'product made for mobile users',
    limit => 10
));

-- searches on inventory
CREATE OR REPLACE TEMPORARY TABLE inventory_searches
AS SELECT 'product made for mobile users' AS q
UNION ALL SELECT 'refurbished components for PCs';
SELECT * FROM inventory_searches;

SELECT inv.q, s.*
FROM inventory_searches AS inv,
    LATERAL CORTEX_SEARCH_RETRIEVE(
        service_name => 'search_inventory1',
        query => inv.q,
        limit => 5
    ) AS s;

