-- Cortex Search services for an inventory table
use test.public;

SELECT * FROM raw_store_more;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_rag
    ON contents
    ATTRIBUTES category
    WAREHOUSE = COMPUTE_WH
    TARGET_LAG = '1 minute'
AS SELECT contents, category FROM raw_store_more;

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
    VECTOR INDEXES description (model='voyage-multilingual-2')
    TEXT INDEXES code, name
    ATTRIBUTES category, price, created
    PRIMARY KEY (code)
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT value['name']::text as name,
    value['address']::text as address,
    value['descr']::text as descr
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_dir',
        '{
          "multi_index_query": {"descr": [{"text": "refurbished components for PCs"}]},
          "columns": ["name", "address", "descr"],
          "limit": 5
        }'
    )
)['results']));

SELECT value['name']::text as name,
    value['address']::text as address,
    value['descr']::text as descr
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_dir',
        '{
            "multi_index_query": {
                "name": [{"text": "sparkle"}],
                "descr": [{"text": "clothing washing"}]
            },
            "scoring_config": {
                "weights": {
                    "texts": 1,
                    "vectors": 4,
                    "reranker": 1
                }
            },
          "columns": ["name", "address", "descr"],
          "limit": 2
        }'
    )
)['results']));

SELECT value['name']::text as name,
    value['address']::text as address,
    value['descr']::text as descr
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_dir',
        '{
            "multi_index_query": {
                "name":     [ {"text": "circuit"} ],
                "address":  [ {"text": "circuit"} ],
                "descr":    [ {"text": "circuit"} ]
            },
            "scoring_config": {
                "functions": {
                    "text_boosts": [
                        {"column":"name", "weight": 2}, 
                        {"column":"address", "weight": 1}
                    ]
                }
            },
            "columns": ["name", "address", "descr"],
            "limit": 3
        }'
    )
)['results']));

CREATE OR REPLACE CORTEX SEARCH SERVICE search_docs_embs
    TEXT INDEXES (docs)
    VECTOR INDEXES (embs)
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 minute'
AS SELECT * FROM docs_embs;

SELECT value['docs']::text as docs
FROM TABLE(FLATTEN(PARSE_JSON(
    SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_docsembs',
        '{
            "multi_index_query": {
                "docs": [{"text": "IT"}],
                "embs": [{"vector": [1, 1, 1]}]
            },
            "columns": ["docs"],
            "limit": 2
        }'
    )
)['results']));
