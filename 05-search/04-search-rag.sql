-- Cortex Search architecture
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
SELECT AI_COMPLETE('mistral-large2', p) as response;