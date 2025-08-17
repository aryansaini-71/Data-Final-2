-- Wishlist items with no rental history
-- uses NOT exist
SELECT w.customerID, w.movieID, w.added
FROM Wishlist w
WHERE NOT EXISTS (
SELECT 1
FROM Rentals r
WHERE r.customerID = w.customerID
AND r.movieID    = w.movieID
)
ORDER BY w.customerID, w.movieID;