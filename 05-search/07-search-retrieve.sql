-- Retrieve Cortex Search
-- https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-search/cortex-search-retrieve
use test.public;

SELECT *
FROM TABLE(CORTEX_SEARCH_RETRIEVE(
    service_name => '<my service>',
    query => 'how do I file an expense report',
    limit => 10
));

SELECT q.question_text, cs.*
FROM user_questions AS q,
    LATERAL CORTEX_SEARCH_RETRIEVE(
        service_name => '<my service>',
        query => q.question_text,
        limit => 2
    ) AS cs;

SELECT q.question_text, cs.*
FROM user_questions AS q,
    LATERAL CORTEX_SEARCH_RETRIEVE(
        service_name => '<my service>',
        query => q.question_text,
        query_options => q.query_options,
        limit => 2
    ) AS cs;

SELECT cs.article_title, c.tier, COUNT(DISTINCT t.ticket_id) AS tickets
FROM open_tickets AS t
    JOIN customers AS c ON t.customer_id = c.customer_id,
    LATERAL CORTEX_SEARCH_RETRIEVE(
        service_name => '<my service>',
        query => t.issue_description,
        limit => 1
    ) AS cs
GROUP BY cs.article_title, c.tier
ORDER BY tickets DESC;
