-- ============================================================
--                 DISPLAY ALL COLUMNS AND ROWS
-- ============================================================

SELECT *
FROM netflix;

-- ============================================================
--                  NETFLIX SQL BUSINESS PROBLEMS
-- ============================================================

-- ============================================================
-- Question 1:
-- Count the number of Movies vs TV Shows.
-- ============================================================

SELECT
    type,
    COUNT(*) AS total_content
FROM netflix
GROUP BY type;


-- ============================================================
-- Question 2:
-- Find the most common rating for Movies and TV Shows.
-- ============================================================

SELECT
    type,
    MAX(rating) AS rating
FROM netflix
GROUP BY type;


-- ============================================================
-- Question 3:
-- List all Movies released in a specific year (e.g., 2020).
-- ============================================================

SELECT *
FROM netflix
WHERE type = 'Movie'
  AND release_year = 2020;


-- ============================================================
-- Question 4:
-- Find the top 5 countries with the highest number of content
-- on Netflix.
--
-- STRING_TO_ARRAY() converts comma-separated values into an array.
-- UNNEST() converts the array into multiple rows.
-- ============================================================

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(country, ','))) AS country,
    COUNT(show_id) AS total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;


-- ============================================================
-- Question 5:
-- Identify the longest Movie available on Netflix.
-- ============================================================

SELECT *
FROM netflix
WHERE type = 'Movie'
  AND duration = (
        SELECT MAX(duration)
        FROM netflix
    );


-- ============================================================
-- Question 6:
-- Find all content added to Netflix in the last 5 years.
-- ============================================================

SELECT *
FROM netflix
WHERE date_added >= CURRENT_DATE - INTERVAL '5 years';


-- ============================================================
-- Question 7:
-- Find all Movies and TV Shows directed by Rajiv Chilaka.
-- ============================================================

SELECT *
FROM netflix
WHERE director = 'Rajiv Chilaka';


-- ============================================================
-- Question 8:
-- List all TV Shows that have more than 5 seasons.
-- ============================================================

SELECT *
FROM netflix
WHERE type = 'TV Show'
  AND SPLIT_PART(duration, ' ', 1)::NUMERIC > 5;


-- ============================================================
-- Question 9:
-- Count the total number of content items in each genre.
-- ============================================================

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(listed_in, ','))) AS genre,
    COUNT(*) AS total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC;


-- ============================================================
-- Question 10:
-- Find each year and the average number of content releases
-- in India on Netflix.
-- ============================================================

SELECT
    COUNT(*)::NUMERIC /
    (
        SELECT COUNT(*)
        FROM netflix
        WHERE country = 'India'
    )::NUMERIC * 100 AS avg_content_count,

    EXTRACT(YEAR FROM date_added) AS release_year

FROM netflix
WHERE country = 'India'
GROUP BY 2;


-- ============================================================
-- Question 11:
-- List all Movies that belong to the 'Documentaries' genre.
-- ============================================================

SELECT
    n.type,
    n.title,
    TRIM(g.genre) AS genre
FROM netflix AS n
CROSS JOIN LATERAL
    UNNEST(STRING_TO_ARRAY(n.listed_in, ',')) AS g(genre)
WHERE n.type = 'Movie'
  AND TRIM(g.genre) = 'Documentaries';


-- ============================================================
-- Question 12:
-- Find all content that does not have a director.
-- ============================================================

SELECT *
FROM netflix
WHERE director IS NULL;


-- ============================================================
-- Question 13:
-- Find how many Movies actor 'Salman Khan' appeared in during
-- the last 10 years.
-- ============================================================

SELECT *
FROM netflix
WHERE cast_members ILIKE '%Salman Khan%'
  AND release_year >
      EXTRACT(YEAR FROM CURRENT_DATE) - 10;


-- ============================================================
-- Question 14:
-- Find the top 10 actors who have appeared in the highest
-- number of Movies produced in India.
-- ============================================================

SELECT
    TRIM(UNNEST(STRING_TO_ARRAY(cast_members, ','))) AS actor,
    COUNT(*) AS total_movies
FROM netflix
WHERE country ILIKE '%India%'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;


-- ============================================================
-- Question 15:
-- Categorize content based on the keywords 'kill' and
-- 'violence' in the description.
-- ============================================================

WITH content_category AS
(
    SELECT *,
           CASE
               WHEN description ILIKE '%kill%'
                 OR description ILIKE '%violence%'
               THEN 'Bad Content'
               ELSE 'Good Content'
           END AS category
    FROM netflix
)

SELECT
    category,
    COUNT(*) AS total_content
FROM content_category
GROUP BY category;