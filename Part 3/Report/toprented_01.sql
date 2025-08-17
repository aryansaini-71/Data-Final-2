--Top 10 rented movies (last 90 days)
--IT uses join, group , sorting
SELECT m.title, COUNT(*) AS rentals
FROM Rentals r
JOIN Movies  m 
ON m.movieID = r.movieID
WHERE r.rentedDate >= CURRENT_DATE - INTERVAL '90 days'
GROUP BY m.title
ORDER BY rentals DESC
LIMIT 10;
