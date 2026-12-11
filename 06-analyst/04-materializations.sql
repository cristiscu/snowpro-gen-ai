-- Semantic View Materializations
-- https://docs.snowflake.com/en/user-guide/views-semantic/materializations
use test.public;

-- Suggest materializations for my semantic view test.public.sv2

-- ==========================================================
-- simple materialization

ALTER SEMANTIC VIEW sv2 SET MAX_STALENESS = '2 hours';

ALTER SEMANTIC VIEW sv2 ADD MATERIALIZATION sv2_mat
    WAREHOUSE = compute_wh
AS
    DIMENSIONS customers.customer_name
    METRICS orders.order_average_value;

SHOW MATERIALIZATIONS IN SEMANTIC VIEW sv2;

SELECT *
FROM TABLE(INFORMATION_SCHEMA.SEMANTIC_VIEW_MATERIALIZATION_REFRESH_HISTORY(
    NAME => 'sv2_mat'));

ALTER SEMANTIC VIEW sv2 SUSPEND MATERIALIZATION sv2_mat;
ALTER SEMANTIC VIEW sv2 RESUME MATERIALIZATION sv2_mat;
ALTER SEMANTIC VIEW sv2 REFRESH MATERIALIZATION sv2_mat;

ALTER SEMANTIC VIEW sv2 DROP MATERIALIZATION sv2_mat;

-- ==========================================================
-- materializations from YAML

CALL SYSTEM$MANAGE_SEMANTIC_VIEW_MATERIALIZATIONS_FROM_YAML('sv2',
    $$
    materializations:
        - name: sv2_mat
        warehouse: compute_wh
        dimensions:
           - table: customers
            name: customer_name
        metrics:
           - table: orders
            name: order_average_value
    $$);

CALL SYSTEM$MANAGE_SEMANTIC_VIEW_MATERIALIZATIONS_FROM_YAML(
    'sv2', 'materializations: []');
    
-- ===========================================================
-- complex materialization

ALTER SEMANTIC VIEW sv2 ADD MATERIALIZATION sv2_mat
    WAREHOUSE = compute_wh
    REFRESH_MODE = FULL
    IMMUTABLE WHERE (customer_name LIKE '%JOHN%')
AS
    DIMENSIONS customers.customer_name, orders.order_year
    METRICS orders.order_average_value
    WHERE (order_year > 2020);

ALTER SEMANTIC VIEW sv2
    ALTER MATERIALIZATION sv2_mat
    SET LOG_EVENT_LEVEL = 'INFO';

SELECT * FROM SEMANTIC_VIEW(sv2
    DIMENSIONS customers.customer_name
    METRICS orders.order_average_value
    WHERE orders.order_year = 1996);

-- see if a query can use existing materialization
SELECT SYSTEM$CHECK_SEMANTIC_VIEW_MATERIALIZATION_REWRITE(
    $$
    SELECT * FROM SEMANTIC_VIEW(sv2
        DIMENSIONS customers.customer_name
        METRICS orders.order_average_value)
    $$,
    'sv2',
    'sv2_mat');

