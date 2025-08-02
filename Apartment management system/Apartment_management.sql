USE Apartment_management;

-- Drop tables if they exist
DROP TABLE IF EXISTS Halls;
DROP TABLE IF EXISTS Maintenance;
DROP TABLE IF EXISTS Flats;
DROP TABLE IF EXISTS Shops;
DROP TABLE IF EXISTS Property;
DROP view IF EXISTS Maintenance_View;
-- Create Flats table
CREATE TABLE Flats (
    FlatID INT PRIMARY KEY
);

-- Create Shops table
CREATE TABLE Shops (
    ShopID INT PRIMARY KEY
);

-- Create Property table
CREATE TABLE Property (
    PropertyID INT PRIMARY KEY,
    PropertyType VARCHAR(20),
    CONSTRAINT CheckPropertyType1 CHECK (PropertyType IN ('Flat', 'Shop'))
);

-- Insert data into Property table from Flats and Shops
INSERT INTO Property (PropertyID, PropertyType)
SELECT FlatID, 'Flat' AS PropertyType
FROM Flats;

INSERT INTO Property (PropertyID, PropertyType)
SELECT ShopID + IFNULL((SELECT MAX(PropertyID) FROM Property), 0), 'Shop' AS PropertyType
FROM Shops;

-- Add PropertyID column to Shops and Flats tables
ALTER TABLE Shops ADD PropertyID INT;
ALTER TABLE Flats ADD PropertyID INT;

-- Add foreign key constraints
ALTER TABLE Shops
ADD CONSTRAINT FK_PropertyID
    FOREIGN KEY (PropertyID)
    REFERENCES Property(PropertyID);

ALTER TABLE Flats
ADD CONSTRAINT FK1_PropertyID_fk
    FOREIGN KEY (PropertyID)
    REFERENCES Property(PropertyID);

-- Create Halls table with EventTime column
CREATE TABLE Halls (
    HallID INT,
    BookingID INT,
    DateOfBooking DATE,
    Duration VARCHAR(10), 
    FlatID INT,
    EventTime TIME, -- Added EventTime column
    PRIMARY KEY (HallID, BookingID),
    FOREIGN KEY (FlatID) REFERENCES Flats(FlatID) ON DELETE CASCADE
);

-- Create Maintenance table
CREATE TABLE Maintenance (
    Receiptno INT PRIMARY KEY,
    PaymentDate DATE,
    PropertyType VARCHAR(10),
    PropertyID INT,
    GeneratorFacility BOOLEAN,
    Amount DECIMAL(10, 2),
    Balance DECIMAL(10, 2),
    FOREIGN KEY (PropertyID) REFERENCES Property(PropertyID) ON DELETE CASCADE,
    CONSTRAINT CheckPropertyType CHECK (PropertyType IN ('Flat', 'Shop'))
);

-- Create triggers for Maintenance table
DELIMITER //

CREATE TRIGGER update_balance_insert_trigger BEFORE INSERT ON Maintenance
FOR EACH ROW
BEGIN
    IF NEW.Amount < 4500 THEN
        IF NEW.GeneratorFacility THEN
            SET NEW.Balance = 5500 - NEW.Amount; -- If generator facility, calculate from 5500
        ELSE
            SET NEW.Balance = 4500 - NEW.Amount; -- If no generator facility, calculate from 4500
        END IF;
    ELSE
        SET NEW.Balance = 0; -- If amount is greater than or equal to 4500, set Balance to 0
    END IF;
END;
//

CREATE TRIGGER update_balance_update_trigger BEFORE UPDATE ON Maintenance
FOR EACH ROW
BEGIN
    IF NEW.Amount <> OLD.Amount OR NEW.GeneratorFacility <> OLD.GeneratorFacility THEN
        IF NEW.Amount < 4500 THEN
            IF NEW.GeneratorFacility THEN
                SET NEW.Balance = 5500 - NEW.Amount; -- If generator facility, calculate from 5500
            ELSE
                SET NEW.Balance = 4500 - NEW.Amount; -- If no generator facility, calculate from 4500
            END IF;
        ELSE
            SET NEW.Balance = 0; -- If amount is greater than or equal to 4500, set Balance to 0
        END IF;
    END IF;
END;
//

DELIMITER ;

-- Create Maintenance_View
CREATE VIEW Maintenance_View AS
SELECT 
    PropertyID,
    PropertyType,
    YEAR(PaymentDate) AS 'Year',
    SUM(CASE WHEN MONTH(PaymentDate) = 1 THEN Amount ELSE 0 END) AS 'Jan',
    SUM(CASE WHEN MONTH(PaymentDate) = 2 THEN Amount ELSE 0 END) AS 'Feb',
    SUM(CASE WHEN MONTH(PaymentDate) = 3 THEN Amount ELSE 0 END) AS 'Mar',
    SUM(CASE WHEN MONTH(PaymentDate) = 4 THEN Amount ELSE 0 END) AS 'Apr',
    SUM(CASE WHEN MONTH(PaymentDate) = 5 THEN Amount ELSE 0 END) AS 'May',
    SUM(CASE WHEN MONTH(PaymentDate) = 6 THEN Amount ELSE 0 END) AS 'Jun',
    SUM(CASE WHEN MONTH(PaymentDate) = 7 THEN Amount ELSE 0 END) AS 'Jul',
    SUM(CASE WHEN MONTH(PaymentDate) = 8 THEN Amount ELSE 0 END) AS 'Aug',
    SUM(CASE WHEN MONTH(PaymentDate) = 9 THEN Amount ELSE 0 END) AS 'Sep',
    SUM(CASE WHEN MONTH(PaymentDate) = 10 THEN Amount ELSE 0 END) AS 'Oct',
    SUM(CASE WHEN MONTH(PaymentDate) = 11 THEN Amount ELSE 0 END) AS 'Nov',
    SUM(CASE WHEN MONTH(PaymentDate) = 12 THEN Amount ELSE 0 END) AS 'Dec',
    SUM(Amount) AS TotalAmount,
    SUM(CASE WHEN (PropertyType IN ('Flat', 'Shop')) THEN Balance ELSE 0 END) AS Balance
FROM Maintenance
GROUP BY PropertyID, PropertyType, YEAR(PaymentDate);

INSERT INTO Flats (FlatID) VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10);


-- Insert sample data into Property table for Flats
INSERT INTO Property (PropertyID, PropertyType) VALUES
(1, 'Flat'), 
(2, 'Flat'), 
(3, 'Flat'), 
(4, 'Flat'), 
(5, 'Flat'), 
(6, 'Flat'), 
(7, 'Flat'), 
(8, 'Flat'), 
(9, 'Flat'), 
(10, 'Flat');

-- Insert sample data into Property table for Shops
INSERT INTO Property (PropertyID, PropertyType) VALUES
(11, 'Shop'), 
(12, 'Shop'), 
(13, 'Shop'), 
(14, 'Shop'), 
(15, 'Shop');

-- Insert sample data into Shops table
INSERT INTO Shops (ShopID) VALUES (1), (2), (3), (4), (5);
SET SQL_SAFE_UPDATES=0;

-- Update Flats table to set PropertyID
UPDATE Flats SET PropertyID = FlatID;

-- Update Shops table to set PropertyID
UPDATE Shops SET PropertyID = ShopID + 10;
SET SQL_SAFE_UPDATES=1;



