-- show future-dated expiries
-- filtering
SELECT m.title,
LEFT(m.title, 20) AS title_snippet,r.startTime, r.expiryTime
FROM Rentals r
JOIN Movies m ON m.movieID = r.movieID
WHERE r.expiryTime > NOW()
ORDER BY r.expiryTime ASC;
