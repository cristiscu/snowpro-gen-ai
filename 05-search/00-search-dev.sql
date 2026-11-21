-- Cortex Search service for inventory table
use test.public;

CREATE OR REPLACE TABLE inventory (
    id INT,
    code VARCHAR(20),
    name VARCHAR,
    category VARCHAR(10),
    price NUMBER(10,2),
    description TEXT);
INSERT INTO inventory VALUES
    (1, 'CBP-16-X9-PRO', 'CloudBook Pro 16 X9', 'Laptop', 3988.00, 
        'The latest 16-inch professional laptop featuring the X9 processor. Known for high-performance graphics processing and extended battery life. Ideal for video editing and CAD work.'),
    (2, 'CBP-14-X7', 'CloudBook Pro 14 X7', 'Laptop', 2488.00, 
        'Compact 14-inch model with X7 processor. Lightweight 1.2kg design perfect for mobile workers.'),
    (3, 'CBA-15-X5', 'CloudBook Air 15 X5', 'Laptop', 1988.00, 
        'Amazingly thin and light 15-inch large-screen laptop. Handles everything from daily use to creative work.'),
    (4, 'PPD-13-Z4', 'PixelPad Pro 13 Z4', 'Tablet', 2188.00, 
        'Top-tier tablet with Z4 chip. Perfect for illustration and design work when paired with a stylus pen.'),
    (5, 'ODK-24-X9', 'OmniDesk 24 X9', 'Desktop', 1988.00, 
        'Beautiful all-in-one desktop with 4.5K display. Ideal for home and office use. Quiet design for comfortable extended work sessions.'),
    (6, 'TNB-X1-G12', 'TechNova Business X1 Gen12', 'Laptop', 2980.00, 
        'Lightweight business laptop. A proven model that balances durability and portability. Packed with security features.'),
    (7, 'FXP-11-HYBRID', 'FlexPad 11 Hybrid', 'Tablet', 1768.80, 
        'Appareil 2-en-1 par excellence. Suffisamment polyvalent pour être utilisé aussi bien comme tablette que comme ordinateur portable.'),
    (8, 'VNS-15-CREATOR', 'VisionStudio 15 Creator Edition', 'Laptop', 3298.00, 
        'Ordinateur portable haute performance conçu pour les créateurs de contenu. Écran OLED 4K idéal pour la production vidéo. Exécute les logiciels de montage vidéo avec fluidité.');
SELECT * FROM inventory;

SELECT * FROM inventory
WHERE category = 'Laptop' AND price > 1000;

-- ========================================================================

CREATE OR REPLACE CORTEX SEARCH SERVICE search_inventory
    TEXT INDEXES code, name
    VECTOR INDEXES description (model='voyage-multilingual-2')
    ATTRIBUTES category, price
    WAREHOUSE = compute_wh
    TARGET_LAG = '1 hour'
AS SELECT * FROM inventory;
