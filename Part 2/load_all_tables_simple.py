# load_all_tables_simple.py (fixed)
import os
import csv
import psycopg2
from psycopg2.extras import execute_values

# --- EDIT THESE ---
DB = {
    "host": "localhost",
    "port": 5432,
    "dbname": "postgres",
    "user": "postgres",
    "password": "admin",
}
BASE_DIR = r"D:\DATABASE DESIGN AND PROGRAMMING\Project 2\sample_movie_platform\sample_movie_platform"
# ---------------

def copy_csv(cur, table, path, columns=None):
    if not os.path.exists(path):
        raise FileNotFoundError(f"Missing CSV: {path}")
    cols_clause = f"({', '.join(columns)})" if columns else ""
    sql = f"COPY {table} {cols_clause} FROM STDIN WITH (FORMAT CSV, HEADER TRUE)"
    with open(path, "r", encoding="utf-8") as f:
        cur.copy_expert(sql, f)

def insert_customers_without_default(cur, customers_csv):
    """Insert customers using execute_values, skipping defaultCardID to avoid COPY column-count mismatch."""
    rows = []
    with open(customers_csv, newline="", encoding="utf-8") as f:
        r = csv.DictReader(f)
        for row in r:
            rows.append((
                int(row["customerID"]),
                row["firstName"],
                row["lastName"],
                row["email"],
                row["address"],
                row["postalCode"],
                row["phoneNumber"],
            ))
    execute_values(
        cur,
        """
        INSERT INTO Customers
            (customerID, firstName, lastName, email, address, postalCode, phoneNumber)
        VALUES %s
        """,
        rows
    )

def update_customer_default_card(cur, customers_csv):
    pairs = []
    with open(customers_csv, newline="", encoding="utf-8") as f:
        r = csv.DictReader(f)
        for row in r:
            dc = row.get("defaultCardID", "").strip()
            if dc:
                pairs.append((int(row["customerID"]), int(dc)))
    if pairs:
        execute_values(
            cur,
            """
            WITH src(customerID, defaultCardID) AS (VALUES %s)
            UPDATE Customers c
            SET defaultCardID = s.defaultCardID
            FROM src s
            WHERE c.customerID = s.customerID
            """,
            pairs,
            template="(%s,%s)"
        )

def main():
    conn = psycopg2.connect(**DB)
    conn.autocommit = False
    try:
        with conn.cursor() as cur:
            # Reference tables
            copy_csv(cur, "Ratings", os.path.join(BASE_DIR, "Ratings.csv"))
            copy_csv(cur, "Advisory", os.path.join(BASE_DIR, "Advisory.csv"))
            copy_csv(cur, "Categories", os.path.join(BASE_DIR, "Categories.csv"))
            copy_csv(cur, "Directors", os.path.join(BASE_DIR, "Directors.csv"))
            copy_csv(cur, "Actors", os.path.join(BASE_DIR, "Actors.csv"))

            # Customers (insert without defaultCardID)
            customers_csv = os.path.join(BASE_DIR, "Customers.csv")
            insert_customers_without_default(cur, customers_csv)

            # Credit cards
            copy_csv(cur, "CreditCardDetails", os.path.join(BASE_DIR, "CreditCardDetails.csv"))

            # Set defaultCardID now that cards exist
            update_customer_default_card(cur, customers_csv)

            # Movies + bridges
            copy_csv(cur, "Movies", os.path.join(BASE_DIR, "Movies.csv"))
            copy_csv(cur, "MovieCategory", os.path.join(BASE_DIR, "MovieCategory.csv"))
            copy_csv(cur, "MovieDirector", os.path.join(BASE_DIR, "MovieDirector.csv"))
            copy_csv(cur, "MovieCast", os.path.join(BASE_DIR, "MovieCast.csv"))
            copy_csv(cur, "MovieAdvisory", os.path.join(BASE_DIR, "MovieAdvisory.csv"))

            # Operational tables
            copy_csv(cur, "Rentals", os.path.join(BASE_DIR, "Rentals.csv"))
            copy_csv(cur, "Wishlist", os.path.join(BASE_DIR, "Wishlist.csv"))

        conn.commit()
        print("✅ Data loaded successfully.")
    except Exception as e:
        conn.rollback()
        print("❌ Load failed; transaction rolled back.")
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    main()
