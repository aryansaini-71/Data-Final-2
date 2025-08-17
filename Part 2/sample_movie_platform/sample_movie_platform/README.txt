Sample data pack for Movie Rental schema
All CSVs are UTF-8 with headers. Total rows across all tables kept under 1000.

Ratings: 6 rows
Advisory: 6 rows
Categories: 12 rows
Directors: 20 rows
Actors: 60 rows
Customers: 40 rows
CreditCardDetails: 69 rows
Movies: 60 rows
MovieCategory: 115 rows
MovieDirector: 60 rows
MovieCast: 191 rows
MovieAdvisory: 68 rows
Rentals: 150 rows
Wishlist: 88 rows

Notes:
- Emails are unique and follow name####@domain format.
- Canadian postal codes pattern X0X0X0; phone numbers 999-999-9999.
- Customers have defaultCardID that exists in CreditCardDetails for that customer.
- Movies reference Ratings; join tables are many-to-many.
- Rentals include simple price tiers and renewable flag.
