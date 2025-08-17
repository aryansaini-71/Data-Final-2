-- Rank movies by rentals within each category
-- users rank and Partition by with join 
WITH counts AS (
SELECT c.categoryName, m.title, COUNT(*) AS rentals
FROM Rentals r
JOIN Movies m       
ON m.movieID = r.movieID
JOIN MovieCategory mc 
ON mc.movieID = m.movieID
JOIN Categories c   
ON c.categoryID = mc.categoryID
GROUP BY c.categoryName, m.title
)
SELECT categoryName, title, rentals,
RANK() OVER (PARTITION BY categoryName 
ORDER BY rentals DESC) AS category_rank
FROM counts
ORDER BY categoryName, category_rank, title;