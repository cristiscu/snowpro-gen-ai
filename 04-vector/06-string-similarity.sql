-- STRING Similarity
use test.public;

-- semantic (vector) similarity --> AI_SIMILARITY
SELECT AI_SIMILARITY(
    'This is a wonderful day indeed!',
    'It is sunny and it does not rain.') AS sim;

-- fuzzy lexical matches --> Jaro-Winkler similarity
SELECT JAROWINKLER_SIMILARITY(
    'This is a wonderful day indeed!',
    'It is sunny and it does not rain.') AS sim;

SELECT JAROWINKLER_SIMILARITY(
    'This is a wonderful day indeed!',
    'That is a wonderful day indeed!') AS sim;

-- number of character changes --> Levenshtein distance
SELECT EDITDISTANCE(
    'This is a wonderful day indeed!',
    'It is sunny and it does not rain.',
    1000) AS dist;

SELECT EDITDISTANCE(
    'This is a wonderful day indeed!',
    'That is a wonderful day indeed!') AS dist;

-- phonetic string representation
SELECT
    SOUNDEX('This is a wonderful day indeed!') AS sound1,
    SOUNDEX('That is a wonderful day indeed!') AS sound2;

SELECT JAROWINKLER_SIMILARITY(
    SOUNDEX('This is a wonderful day indeed!'),
    SOUNDEX('That is a wonderful day indeed!')) AS sim;
