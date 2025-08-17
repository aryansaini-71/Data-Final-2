-- Movies not rented in the last 180 days
-- for sub queries
SELECT m.movieID, m.title
FROM Movies m
WHERE NOT EXISTS (
SELECT 1
FROM Rentals r
WHERE r.movieID = m.movieID
AND r.rentedDate >= CURRENT_DATE - INTERVAL '180 days'
)
ORDER BY m.title;