-- RAG Architecture with Cortex Search
-- https://www.snowflake.com/en/developers/guides/ask-questions-to-your-own-documents-with-snowflake-cortex-search/
use test.public;

WITH search AS (
    SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
        'search_inventory2',
        '{
            "query": "product made for mobile users",
            "columns": ["name", "description", "category", "price", "created"]
        }'
    ) AS json),
prompt AS (
    SELECT $$
        You are an expert chat assistance that extracs information from the CONTEXT provided
        between <context> and </context> tags.
        When ansering the question contained between <question> and </question> tags
        be concise and do not hallucinate. 
        If you don't have the information just say so.
        Only anwer the question if you can extract it from the CONTEXT provideed.

        Do not mention the CONTEXT used in your answer.

        <context>$$ || json || $$</context>
        <question>  
        product made for mobile users
        </question>
        Answer: 
        $$ AS p
    FROM search)
SELECT AI_COMPLETE('claude-opus-5', p)::STRING as response
FROM prompt;
/*
**CloudBook Pro 14 X7** – a compact 14-inch laptop with an X7 processor and a lightweight 1.2 kg design, described as perfect for mobile workers. Priced at 2,488.

A secondary option is the **TechNova Business X1 Gen12** (2,980), a lightweight business laptop balancing durability and portability with added security features.
*/

