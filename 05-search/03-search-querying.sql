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

SELECT value
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{ "query": "product made for mobile users" }'
))['results']));

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
    }'
))['results']))
WHERE value:"@scores".text_match > 0
LIMIT 10;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
    }'
))['results']))
WHERE value:category::STRING = 'Laptop'
    AND value:price::FLOAT > 2000
    AND year(value:created::DATE) >= 2025
    -- AND value:"@scores".text_match > 0
LIMIT 10;

-- ==================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory2
    ON description
    ATTRIBUTES category, price, year
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT code, name, category, price, 
    created, year(created) AS year, description
    FROM inventory;

SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
    }'
) AS json;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
    }'
))['results']))
WHERE value:category::STRING = 'Laptop'
    AND value:price::FLOAT > 2000
    AND year(value:created::DATE) >= 2025
    -- AND value:"@scores".text_match > 0
LIMIT 10;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description"],
        "filter": {
            "@and": [
                { "@eq": { "category": "Laptop" } },
                { "@and": [ 
                    { "@gte": { "price": 2000 } },
                    { "@not": { "@eq": { "price": 2000 } } }
                ] },
                { "@gte": { "year": 2025 } }
            ]
        },
        "limit": 10
    }'
))['results']))
WHERE value:"@scores".text_match > 0;
--    AND value:category::STRING = 'Laptop'
--    AND value:price::FLOAT > 2000
--    AND year(value:created::DATE) >= 2025
-- LIMIT 10;

