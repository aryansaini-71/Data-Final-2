
DROP TABLE IF EXISTS Wishlist CASCADE;
DROP TABLE IF EXISTS Rentals CASCADE;
DROP TABLE IF EXISTS MovieAdvisory CASCADE;
DROP TABLE IF EXISTS MovieCast CASCADE;
DROP TABLE IF EXISTS MovieDirector CASCADE;
DROP TABLE IF EXISTS MovieCategory CASCADE;
DROP TABLE IF EXISTS Movies CASCADE;
DROP TABLE IF EXISTS CreditCardDetails CASCADE;
DROP TABLE IF EXISTS Customers CASCADE;
DROP TABLE IF EXISTS Actors CASCADE;
DROP TABLE IF EXISTS Directors CASCADE;
DROP TABLE IF EXISTS Categories CASCADE;
DROP TABLE IF EXISTS Advisory CASCADE;
DROP TABLE IF EXISTS Ratings CASCADE;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'card_type_enum') THEN
    CREATE TYPE card_type_enum AS ENUM ('AX','MC','VS');
  END IF;
END$$;
CREATE TABLE Ratings (
  ratingID          INTEGER PRIMARY KEY,
  ratingCode        VARCHAR(10) NOT NULL UNIQUE,
  ratingDescription VARCHAR(200) NOT NULL
);

CREATE TABLE Advisory (
  advisoryID       INTEGER PRIMARY KEY,
  shortDescription VARCHAR(100) NOT NULL,
  longDescription  VARCHAR(300) NOT NULL
);

CREATE TABLE Categories (
  categoryID        INTEGER PRIMARY KEY,
  parentCategoryID  INTEGER NULL,
  categoryName      VARCHAR(100) NOT NULL UNIQUE,
  CONSTRAINT fk_category_parent
    FOREIGN KEY (parentCategoryID) REFERENCES Categories(categoryID)
    ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE Directors (
  directorID  INTEGER PRIMARY KEY,
  firstName   VARCHAR(60) NOT NULL,
  lastName    VARCHAR(60) NOT NULL,
  dateOfBirth DATE NOT NULL,
  email       VARCHAR(200) NOT NULL UNIQUE,
  CONSTRAINT chk_director_email_format CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$')
);

CREATE TABLE Actors (
  actorID     INTEGER PRIMARY KEY,
  firstName   VARCHAR(60) NOT NULL,
  lastName    VARCHAR(60) NOT NULL,
  dateOfBirth DATE NOT NULL,
  email       VARCHAR(200) NOT NULL UNIQUE,
  CONSTRAINT chk_actor_email_format CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$')
);

CREATE TABLE Customers (
  customerID    INTEGER PRIMARY KEY,
  defaultCardID INTEGER NULL,
  firstName     VARCHAR(60) NOT NULL,
  lastName      VARCHAR(60) NOT NULL,
  email         VARCHAR(200) NOT NULL,
  address       VARCHAR(150) NOT NULL,
  postalCode    CHAR(6) NOT NULL,
  phoneNumber   VARCHAR(14) NOT NULL,
  CONSTRAINT uq_customer_email UNIQUE (email),
  CONSTRAINT chk_postal_code CHECK (postalCode ~ '^[A-Z][0-9][A-Z][0-9][A-Z][0-9]$'),
  CONSTRAINT chk_phone_format CHECK (
      phoneNumber ~ '^[0-9]{10}$' OR phoneNumber ~ '^[0-9]{3}-[0-9]{3}-[0-9]{4}$'
  )
);

CREATE TABLE CreditCardDetails (
  cardID     INTEGER PRIMARY KEY,
  customerID INTEGER NOT NULL,
  cardNumber CHAR(16) NOT NULL,
  cardType   card_type_enum NOT NULL,
  cvv        CHAR(3) NOT NULL,
  CONSTRAINT fk_card_customer FOREIGN KEY (customerID)
    REFERENCES Customers(customerID) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_cvv CHECK (cvv ~ '^[0-9]{3}$'),
  CONSTRAINT chk_card_number CHECK (cardNumber ~ '^[0-9]{16}$')
);

ALTER TABLE Customers
  ADD CONSTRAINT fk_default_card
  FOREIGN KEY (defaultCardID) REFERENCES CreditCardDetails(cardID)
  ON UPDATE CASCADE ON DELETE SET NULL;

CREATE TABLE Movies (
  movieID        INTEGER PRIMARY KEY,
  releaseYr      INTEGER NOT NULL,
  title          VARCHAR(200) NOT NULL,
  priceSD        NUMERIC(6,2) NOT NULL,
  priceHD        NUMERIC(6,2) NOT NULL,
  movieDuration  INTEGER NOT NULL,
  hasPreview     BOOLEAN NOT NULL DEFAULT FALSE,
  isMostPopular  BOOLEAN NOT NULL DEFAULT FALSE,
  ratingID       INTEGER NOT NULL,
  CONSTRAINT fk_movie_rating FOREIGN KEY (ratingID)
    REFERENCES Ratings(ratingID) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_release_year CHECK (releaseYr BETWEEN 1888 AND EXTRACT(YEAR FROM CURRENT_DATE)::INT + 1),
  CONSTRAINT chk_prices CHECK (priceSD > 0 AND priceHD >= priceSD),
  CONSTRAINT chk_duration CHECK (movieDuration > 0)
);

CREATE TABLE MovieCategory (
  movieID    INTEGER NOT NULL,
  categoryID INTEGER NOT NULL,
  PRIMARY KEY (movieID, categoryID),
  CONSTRAINT fk_mc_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_mc_category FOREIGN KEY (categoryID) REFERENCES Categories(categoryID)
    ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE MovieDirector (
  movieID    INTEGER NOT NULL,
  directorID INTEGER NOT NULL,
  PRIMARY KEY (movieID, directorID),
  CONSTRAINT fk_md_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_md_director FOREIGN KEY (directorID) REFERENCES Directors(directorID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE MovieCast (
  movieID    INTEGER NOT NULL,
  actorID    INTEGER NOT NULL,
  roleName   VARCHAR(100) NOT NULL,
  PRIMARY KEY (movieID, actorID),
  CONSTRAINT fk_mcast_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_mcast_actor FOREIGN KEY (actorID) REFERENCES Actors(actorID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE MovieAdvisory (
  movieID    INTEGER NOT NULL,
  advisoryID INTEGER NOT NULL,
  PRIMARY KEY (movieID, advisoryID),
  CONSTRAINT fk_ma_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ma_adv FOREIGN KEY (advisoryID) REFERENCES Advisory(advisoryID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Rentals (
  rentalID     INTEGER PRIMARY KEY,
  customerID   INTEGER NOT NULL,
  movieID      INTEGER NOT NULL,
  rentedDate   TIMESTAMP NOT NULL,
  startTime    TIMESTAMP NOT NULL,
  expiryTime   TIMESTAMP NOT NULL,
  pricePaid    NUMERIC(7,2) NOT NULL,
  discount     NUMERIC(4,2) NOT NULL DEFAULT 0,
  isRenewable  BOOLEAN NOT NULL DEFAULT TRUE,
  priceCode    SMALLINT NOT NULL,
  CONSTRAINT fk_r_customer FOREIGN KEY (customerID) REFERENCES Customers(customerID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_r_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_price_positive CHECK (pricePaid > 0 AND discount >= 0),
  CONSTRAINT chk_times CHECK (expiryTime > startTime AND startTime >= rentedDate),
  CONSTRAINT chk_pricecode CHECK (priceCode BETWEEN 1 AND 3)
);

CREATE TABLE Wishlist (
  customerID INTEGER NOT NULL,
  movieID    INTEGER NOT NULL,
  added      TIMESTAMP NOT NULL,
  PRIMARY KEY (customerID, movieID),
  CONSTRAINT fk_w_customer FOREIGN KEY (customerID) REFERENCES Customers(customerID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_w_movie FOREIGN KEY (movieID) REFERENCES Movies(movieID)
    ON UPDATE CASCADE ON DELETE CASCADE
);