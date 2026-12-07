-- Batch Cortex Search
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/batch-cortex-search
use test.public;

-- searches on inventory
CREATE OR REPLACE TEMPORARY TABLE inventory_searches
AS SELECT 'product made for mobile users' AS q
UNION ALL SELECT 'refurbished components for PCs';
SELECT * FROM inventory_searches;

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

SELECT inv.q, s.*
FROM inventory_searches AS inv,
    LATERAL CORTEX_SEARCH_BATCH(
        service_name => 'search_inventory4',
        query => inv.q,
        limit => 5,
        options => OBJECT_CONSTRUCT(
            'scoring_config',
            OBJECT_CONSTRUCT('disable_vector_embedding_query_prefix', true))
    ) AS s;

SELECT description, embedding::ARRAY AS emb
FROM inventory i
LEFT JOIN inventory_embeddings e ON i.code = e.code;
    
-- with multi_index_query, to submit precomputed embeddings as the query input instead of raw text
SELECT q.description, s.*
FROM (SELECT description, embedding::ARRAY AS emb
    FROM inventory i
    LEFT JOIN inventory_embeddings e ON i.code = e.code) q,
    LATERAL CORTEX_SEARCH_BATCH(
        service_name => 'search_inventory4',
        multi_index_query => OBJECT_CONSTRUCT('EMB',
            ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('vector', q.emb))),
        limit => 5
    ) s;
