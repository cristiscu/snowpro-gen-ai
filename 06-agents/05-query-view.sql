-- query Semantic Views
-- see https://docs.snowflake.com/en/user-guide/views-semantic/querying
use test.public;

SELECT * 
FROM SEMANTIC_VIEW(sv2
    DIMENSIONS customer.customer_market_segment
    METRICS orders.order_average_value)
ORDER BY customer_market_segment;

SELECT customer_market_segment, AGG(order_average_value)
FROM sv2
GROUP BY customer_market_segment
ORDER BY customer_market_segment;