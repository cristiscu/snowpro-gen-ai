-- Cortex Search service on unstructured business documents
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/query-cortex-search-service#examples
USE test.public;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
        "scoring_config": {
            "reranker": "none",
            "functions": {
                "numeric_boosts": [
                    {"column": "price", "weight": 2},
                    {"column": "created", "weight": 1}
                ]},
            "time_decays": [{
                "column": "created",
                "weight": 1,
                "limit_hours": 240,
                "now": "2024-04-23T00:00:00.000-08:00"
            }]
        }
    }'
))['results']));

ALTER CORTEX SEARCH SERVICE search_inventory2
    ADD SCORING PROFILE IF NOT EXISTS custom_boosts
    '{
        "functions": {
            "numeric_boosts": [
                {"column": "price", "weight": 2},
                {"column": "created", "weight": 1}
            ]
        },
    }';

-- named scoring profiles
SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"]
        "scoring_config": {
            "reranker": "none",
            "time_decays": [{
                "column": "created",
                "weight": 1,
                "limit_hours": 240,
                "now": "2024-04-23T00:00:00.000-08:00"
            }]
        },
        "scoring_profile": "custom_boosts"
    }'
))['results']));
