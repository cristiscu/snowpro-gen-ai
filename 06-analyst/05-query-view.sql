-- Querying Semantic Views
-- see https://docs.snowflake.com/en/user-guide/views-semantic/querying
use test.public;

-- ===========================================================
-- query tables directly / FROM SEMANTIC_VIEW(...) / FROM semantic_view_name

SELECT COUNT(c_custkey)
FROM SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.CUSTOMER;

SELECT *
FROM SEMANTIC_VIEW(sv2
    METRICS customers.customer_count);

SELECT customers.customer_count
FROM sv2;

-- ===========================================================
-- with FROM SEMANTIC_VIEW(name, ...)

SELECT * FROM SEMANTIC_VIEW(sv2
    FACTS orders.count_line_items);
  
SELECT * FROM SEMANTIC_VIEW(sv2
    DIMENSIONS customers.customer_name AS name
    METRICS orders.order_average_value)
ORDER BY name
LIMIT 10;

SELECT * FROM SEMANTIC_VIEW(sv2
    DIMENSIONS customers.*
    FACTS line_items.*);        -- replace with METRICS

SELECT * FROM SEMANTIC_VIEW(sv2
    DIMENSIONS DATE_PART('year', orders.order_date) AS year
    WHERE orders.order_date > '1995-01-01')
ORDER BY year;

-- ===========================================================
-- as typical view

SELECT customer_name
FROM sv2;

SELECT customer_name,                       -- dimension/fact
    AGG(order_average_value) AS agg         -- metric
FROM sv2
WHERE orders.order_date > '1995-01-01'      -- dimension/fact
GROUP BY customer_name                      -- dimension/fact
HAVING AGG(order_average_value) > 142500    -- metric
ORDER BY agg DESC
LIMIT 10;
