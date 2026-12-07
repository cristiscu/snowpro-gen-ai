-- Cortex Search Querying
use test.public;

SELECT * FROM inventory;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory1
    ON description
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory1',
    '{ "query": "product made for mobile users" }'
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
ORDER BY value:"@scores".cosine_similarity DESC
LIMIT 1;
/*
{
  "@scores": {
    "cosine_similarity": 0.40468884,
    "reranker_score": -8.518095,
    "text_match": 0.05765982
  },
  "category": "Laptop",
  "created": "2025-01-15",
  "description": "Compact 14-inch model with X7 processor. Lightweight 1.2kg design perfect for mobile workers.",
  "name": "CloudBook Pro 14 X7",
  "price": "2488"
}
*/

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

