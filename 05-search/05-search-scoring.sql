-- Cortex Search Scoring
USE test.public;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"],
        "scoring_config": {
            "reranker": "none",
            "functions": { "numeric_boosts": [{"column": "price", "weight": 2}] }
        }
    }'
))['results']));

ALTER CORTEX SEARCH SERVICE search_inventory2
    ADD SCORING PROFILE IF NOT EXISTS named_profile
    '{
        "reranker": "none",
        "functions": { "numeric_boosts": [{"column": "price", "weight": 2}] }
    }';

-- named scoring profiles
SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "description", "category", "price", "created"],
        "scoring_profile": "named_profile"
    }'
))['results']));
