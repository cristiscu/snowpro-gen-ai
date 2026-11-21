-- Cortex Search services for an inventory table
use test.public;

CREATE OR REPLACE TABLE inventory (
    code VARCHAR(20) PRIMARY KEY,
    name VARCHAR,
    category VARCHAR(10),
    price NUMBER(10,2),
    created DATE,
    description TEXT);
INSERT INTO inventory VALUES
    ('CBP-16-X9-PRO', 'CloudBook Pro 16 X9', 'Laptop', 3988.00, '2025-01-12', 
        'The latest 16-inch professional laptop featuring the X9 processor. Known for high-performance graphics processing and extended battery life. Ideal for video editing and CAD work.'),
    ('CBP-14-X7', 'CloudBook Pro 14 X7', 'Laptop', 2488.00,  '2025-01-15',
        'Compact 14-inch model with X7 processor. Lightweight 1.2kg design perfect for mobile workers.'),
    ('CBA-15-X5', 'CloudBook Air 15 X5', 'Laptop', 1988.00,  '2025-01-22',
        'Amazingly thin and light 15-inch large-screen laptop. Handles everything from daily use to creative work.'),
    ('PPD-13-Z4', 'PixelPad Pro 13 Z4', 'Tablet', 2188.00,  '2025-03-18',
        'Top-tier tablet with Z4 chip. Perfect for illustration and design work when paired with a stylus pen.'),
    ('ODK-24-X9', 'OmniDesk 24 X9', 'Desktop', 1988.00,  '2026-02-15',
        'Beautiful all-in-one desktop with 4.5K display. Ideal for home and office use. Quiet design for comfortable extended work sessions.'),
    ('TNB-X1-G12', 'TechNova Business X1 Gen12', 'Laptop', 2980.00,  '2026-04-27',
        'Lightweight business laptop. A proven model that balances durability and portability. Packed with security features.'),
    ('FXP-11-HYBRID', 'FlexPad 11 Hybrid', 'Tablet', 1768.80,  '2026-07-02',
        'Appareil 2-en-1 par excellence. Suffisamment polyvalent pour être utilisé aussi bien comme tablette que comme ordinateur portable.'),
    ('VNS-15-CREATOR', 'VisionStudio 15 Creator Edition', 'Laptop', 3298.00,  '2026-10-06',
        'Ordinateur portable haute performance conçu pour les créateurs de contenu. Écran OLED 4K idéal pour la production vidéo. Exécute les logiciels de montage vidéo avec fluidité.');

SELECT name, description
FROM inventory
WHERE description LIKE '%mobile%' -- product made for mobile users
    AND category = 'Laptop'
    AND price > 2000
    AND year(created) >= 2025;

ALTER TABLE lines ADD SEARCH OPTIMIZATION ON FULL_TEXT(description);
SELECT name, description
FROM inventory
WHERE SEARCH(description, '%mobile%') -- product made for mobile users
    AND category = 'Laptop'
    AND price > 2000
    AND year(created) >= 2025;

SELECT name, description
FROM inventory
WHERE AI_FILTER(PROMPT('product made for mobile users {0}', description))
    AND category = 'Laptop'
    AND price > 2000
    AND year(created) >= 2025;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory
    ON description
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'search_inventory',
  '{
     "query": "product made for mobile users",
     "columns": ["name", "description"]
  }'
) AS json;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "category", "price", "created", "description"]
    }'
))['results']))
WHERE value:category::STRING = 'Laptop'
    AND value:price::FLOAT > 2000
    AND year(value:created::DATE) >= 2025;
    -- AND value:"@scores".text_match > 0;

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory2
    VECTOR INDEXES description (model='voyage-multilingual-2')
    TEXT INDEXES code
    ATTRIBUTES category, price, created
    PRIMARY KEY (id)
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;

SELECT value, value:name::STRING, value:description::STRING
FROM TABLE(FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'search_inventory2',
    '{
        "query": "product made for mobile users",
        "columns": ["name", "category", "price", "created", "description"]
    }'
))['results']))
WHERE value:category::STRING = 'Laptop'
    AND value:price::FLOAT > 2000
    AND year(value:created::DATE) >= 2025;
    -- AND value:"@scores".text_match > 0;
