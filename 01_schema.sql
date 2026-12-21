/* ============================================================
   Hotel Management Database - Schema (Microsoft SQL Server)
   Run in SSMS. Safe to re-run: drops and recreates all tables.
   ============================================================ */
IF DB_ID('HotelDB') IS NULL
    CREATE DATABASE HotelDB;
GO
USE HotelDB;
GO

-- Drop in reverse dependency order (child tables first)
DROP TABLE IF EXISTS BookingServices;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Services;
DROP TABLE IF EXISTS Guests;
DROP TABLE IF EXISTS Rooms;
DROP TABLE IF EXISTS RoomTypes;
GO

CREATE TABLE RoomTypes (
    RoomTypeID  INT IDENTITY(1,1) PRIMARY KEY,
    TypeName    NVARCHAR(50)  NOT NULL UNIQUE,
    Capacity    TINYINT       NOT NULL CHECK (Capacity > 0),
    BasePrice   DECIMAL(10,2) NOT NULL CHECK (BasePrice >= 0)   -- price per night
);

CREATE TABLE Rooms (
    RoomID      INT IDENTITY(1,1) PRIMARY KEY,
    RoomNumber  VARCHAR(10)   NOT NULL UNIQUE,
    RoomTypeID  INT           NOT NULL,
    Floor       TINYINT       NOT NULL,
    Status      VARCHAR(20)   NOT NULL DEFAULT 'Available'
                CHECK (Status IN ('Available','Maintenance')),
    CONSTRAINT FK_Rooms_RoomTypes FOREIGN KEY (RoomTypeID) REFERENCES RoomTypes(RoomTypeID)
);

CREATE TABLE Guests (
    GuestID     INT IDENTITY(1,1) PRIMARY KEY,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL UNIQUE,
    Phone       VARCHAR(20)   NULL,
    Country     NVARCHAR(50)  NOT NULL
);

CREATE TABLE Bookings (
    BookingID     INT IDENTITY(1,1) PRIMARY KEY,
    GuestID       INT          NOT NULL,
    RoomID        INT          NOT NULL,
    CheckInDate   DATE         NOT NULL,
    CheckOutDate  DATE         NOT NULL,
    NumGuests     TINYINT      NOT NULL CHECK (NumGuests > 0),
    Status        VARCHAR(20)  NOT NULL DEFAULT 'Confirmed'
                  CHECK (Status IN ('Confirmed','Checked-In','Completed','Cancelled')),
    CreatedAt     DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT CK_Bookings_Dates CHECK (CheckOutDate > CheckInDate),
    CONSTRAINT FK_Bookings_Guests FOREIGN KEY (GuestID) REFERENCES Guests(GuestID),
    CONSTRAINT FK_Bookings_Rooms  FOREIGN KEY (RoomID)  REFERENCES Rooms(RoomID)
);

CREATE TABLE Payments (
    PaymentID      INT IDENTITY(1,1) PRIMARY KEY,
    BookingID      INT           NOT NULL,
    Amount         DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentMethod  VARCHAR(20)   NOT NULL
                   CHECK (PaymentMethod IN ('Cash','Card','BankTransfer')),
    PaymentDate    DATE          NOT NULL,
    CONSTRAINT FK_Payments_Bookings FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID)
);

CREATE TABLE Services (
    ServiceID    INT IDENTITY(1,1) PRIMARY KEY,
    ServiceName  NVARCHAR(50)  NOT NULL UNIQUE,
    Price        DECIMAL(10,2) NOT NULL CHECK (Price >= 0)
);

-- Many-to-many between Bookings and Services (composite primary key)
CREATE TABLE BookingServices (
    BookingID  INT NOT NULL,
    ServiceID  INT NOT NULL,
    Quantity   INT NOT NULL CHECK (Quantity > 0),
    CONSTRAINT PK_BookingServices PRIMARY KEY (BookingID, ServiceID),
    CONSTRAINT FK_BS_Bookings FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID),
    CONSTRAINT FK_BS_Services FOREIGN KEY (ServiceID) REFERENCES Services(ServiceID)
);

-- Indexes on foreign keys used heavily in joins
CREATE INDEX IX_Rooms_RoomTypeID    ON Rooms(RoomTypeID);
CREATE INDEX IX_Bookings_GuestID    ON Bookings(GuestID);
CREATE INDEX IX_Bookings_RoomID     ON Bookings(RoomID);
CREATE INDEX IX_Bookings_Dates      ON Bookings(CheckInDate, CheckOutDate);
CREATE INDEX IX_Payments_BookingID  ON Payments(BookingID);
GO
