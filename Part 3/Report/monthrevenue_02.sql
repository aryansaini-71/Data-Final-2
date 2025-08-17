-- Revenue by month + running total
-- includes groupnig and OLAP
WITH monthly AS (
  SELECT date_trunc('month', r.rentedDate) AS month_start,
         SUM(r.pricePaid - r.discount)     AS revenue
  FROM Rentals r
  GROUP BY 1
)
SELECT month_start,
       revenue,
       SUM(revenue) OVER (ORDER BY month_start) AS running_total
FROM monthly
ORDER BY month_start;