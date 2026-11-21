-- Batch Cortex Search
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/batch-cortex-search
use test.public;

-- golden product catalog with canonical product names
CREATE OR REPLACE TABLE golden_catalog (product_name TEXT);
INSERT INTO golden_catalog VALUES
    ('Wireless Bluetooth Headphones'),
    ('Wireless Noise-Canceling Earbuds'),
    ('USB-C Charging Cable 6ft'),
    ('Portable Power Bank 10000mAh');

-- embeddings (chunks) for golden_catalog
CREATE OR REPLACE TABLE product_embeddings
AS SELECT c.value::TEXT AS product_name,
	AI_EMBED('e5-base-v2', chunk) as embedding
from golden_catalog, LATERAL FLATTEN(
    input => SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(
        product_name, 'none', 30, 10)) c;
SELECT * FROM product_embeddings;

-- searches on golden_catalog
CREATE OR REPLACE TABLE submitted_products
AS SELECT 'bluetooth headphones wireless' AS product
UNION ALL SELECT 'usb c cable';

CREATE OR REPLACE CORTEX SEARCH SERVICE search_golden
    ON product_name
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 day'
AS SELECT product_name FROM golden_catalog;

-- for each user-submitted product, query the service for the two closest golden results
SELECT q.product, s.*
FROM submitted_products AS q,
    LATERAL CORTEX_SEARCH_BATCH(
        service_name => 'search_golden',
        query => q.product,
        limit => 2,
        options => OBJECT_CONSTRUCT(
            'scoring_config',
            OBJECT_CONSTRUCT('disable_vector_embedding_query_prefix', true))
    ) AS s;

-- with multi_index_query, to submit precomputed embeddings as the query input instead of raw text
SELECT q.product_name, s.*
FROM (SELECT product_name, embedding::ARRAY AS emb_arr
        FROM product_embeddings
        LIMIT 100000) q,
    LATERAL CORTEX_SEARCH_BATCH(
        service_name => 'search_golden',
        multi_index_query => OBJECT_CONSTRUCT(
            'EMBEDDING',
            ARRAY_CONSTRUCT(OBJECT_CONSTRUCT('vector', q.emb_arr))),
        limit => 5
    ) s;
