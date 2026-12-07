-- Cortex Multi-Index & Vector Search
use test.public;

SELECT * FROM raw_store_more;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_rag
    ON content
    ATTRIBUTES category
    WAREHOUSE = COMPUTE_WH
    TARGET_LAG = '1 minute'
AS SELECT content, category FROM raw_store_more;

SELECT * FROM vector_store_more;
CREATE OR REPLACE CORTEX SEARCH SERVICE search_rag
    ON chunk
    ATTRIBUTES category
    WAREHOUSE = COMPUTE_WH
    TARGET_LAG = '1 minute'
AS SELECT chunk, category FROM vector_store_more;

-- =============================================================

SELECT * FROM inventory;
CREATE OR REPLACE TABLE inventory_embeddings
AS SELECT code,
    c.value::TEXT AS chunk,
    c.index::INTEGER as index,
	AI_EMBED('e5-base-v2', chunk) as embedding
from inventory, LATERAL FLATTEN(
    input => SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(
        description, 'none', 30, 10)) c;
SELECT * FROM inventory_embeddings;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory3
    VECTOR INDEXES embedding
    ATTRIBUTES category, price, year
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT i.code, name, category, price, 
    created, year(created) AS year,
    description, chunk, embedding
    FROM inventory i
    LEFT JOIN inventory_embeddings e ON i.code = e.code;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory4
    TEXT INDEXES code, name
    VECTOR INDEXES description (model='voyage-multilingual-2')
    ATTRIBUTES category, price, created
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT value['name']::text as name,
    value['category']::text as category,
    value['description']::text as description
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_inventory4',
        '{
            "multi_index_query": {
                "description": [{"text": "product made for mobile users"}]
            },
            "columns": ["name", "category", "description"],
            "limit": 5
        }'
    )
)['results']));

SELECT value['name']::text as name,
    value['category']::text as category,
    value['description']::text as description
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_inventory4',
        '{
            "multi_index_query": {
                "name": [{"text": "pro"}],
                "description": [{"text": "laptop"}]
            },
            "columns": ["name", "category", "description"],
            "limit": 2
        }'
    )
)['results']));
