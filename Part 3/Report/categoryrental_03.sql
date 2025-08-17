-- Name : Aryan
-- Rentals by category
-- joinm more than two tables
SELECT c.categoryName, COUNT(*) AS rentals
FROM Rentals r
JOIN Movies m       
ON m.movieID = r.movieID
JOIN MovieCategory mc 
ON mc.movieID = m.movieID
JOIN Categories c   
ON c.categoryID = mc.categoryID
GROUP BY c.categoryName
ORDER BY rentals DESC;
