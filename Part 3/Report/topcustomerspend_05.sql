-- Top customers by total spend
-- uses joins and mainly used single row functions
SELECT cu.firstName || ' ' || cu.lastName AS customer_name,
SUM(r.pricePaid - r.discount) AS total_spend
FROM Rentals r
JOIN Customers cu ON cu.customerID = r.customerID
GROUP BY customer_name
ORDER BY total_spend DESC
LIMIT 10;