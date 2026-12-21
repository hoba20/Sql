/* ============================================================
   Hotel Management Database - Reporting Queries
   Run AFTER 01_schema.sql and 02_sample_data.sql.
   Room charge = nights x room type base price.
   ============================================================ */
USE HotelDB;
GO

/* 1. Monthly room revenue (completed stays) - JOINs, aggregation */
SELECT  YEAR(b.CheckInDate)  AS [Year],
        MONTH(b.CheckInDate) AS [Month],
        COUNT(*)             AS Bookings,
        SUM(DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) * rt.BasePrice) AS RoomRevenue
FROM Bookings b
JOIN Rooms r      ON r.RoomID = b.RoomID
JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
WHERE b.Status = 'Completed'
GROUP BY YEAR(b.CheckInDate), MONTH(b.CheckInDate)
ORDER BY [Year], [Month];

/* 2. Revenue and average stay by room type */
SELECT  rt.TypeName,
        COUNT(*) AS Bookings,
        AVG(CAST(DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) AS DECIMAL(5,2))) AS AvgNights,
        SUM(DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) * rt.BasePrice)        AS RoomRevenue
FROM Bookings b
JOIN Rooms r      ON r.RoomID = b.RoomID
JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
WHERE b.Status = 'Completed'
GROUP BY rt.TypeName
ORDER BY RoomRevenue DESC;

/* 3. Top guests by total payments - GROUP BY + HAVING */
SELECT  g.GuestID,
        g.FirstName + N' ' + g.LastName AS GuestName,
        g.Country,
        SUM(p.Amount) AS TotalPaid
FROM Guests g
JOIN Bookings b ON b.GuestID = g.GuestID
JOIN Payments p ON p.BookingID = b.BookingID
GROUP BY g.GuestID, g.FirstName, g.LastName, g.Country
HAVING SUM(p.Amount) > 5000
ORDER BY TotalPaid DESC;

/* 4. Overall cancellation rate - conditional aggregation */
SELECT  COUNT(*) AS TotalBookings,
        SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
        CAST(100.0 * SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*)
             AS DECIMAL(5,2)) AS CancellationRatePct
FROM Bookings;

/* 5. Available rooms for a date range - NOT EXISTS (overlap check)
      Two stays overlap when: existing.CheckIn < new.CheckOut AND existing.CheckOut > new.CheckIn */
DECLARE @CheckIn  DATE = '2026-12-24';
DECLARE @CheckOut DATE = '2026-12-27';

SELECT  r.RoomNumber, rt.TypeName, rt.Capacity, rt.BasePrice
FROM Rooms r
JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
WHERE r.Status = 'Available'
  AND NOT EXISTS (
        SELECT 1
        FROM Bookings b
        WHERE b.RoomID = r.RoomID
          AND b.Status IN ('Confirmed','Checked-In')
          AND b.CheckInDate  < @CheckOut
          AND b.CheckOutDate > @CheckIn)
ORDER BY rt.BasePrice, r.RoomNumber;

/* 6. Outstanding room-charge balances - CTEs + LEFT JOIN */
WITH Charges AS (
    SELECT  b.BookingID, b.GuestID,
            DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) * rt.BasePrice AS RoomCharge
    FROM Bookings b
    JOIN Rooms r      ON r.RoomID = b.RoomID
    JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
    WHERE b.Status <> 'Cancelled'
),
Paid AS (
    SELECT BookingID, SUM(Amount) AS TotalPaid
    FROM Payments
    GROUP BY BookingID
)
SELECT  c.BookingID,
        g.FirstName + N' ' + g.LastName AS GuestName,
        c.RoomCharge,
        ISNULL(p.TotalPaid, 0)                AS TotalPaid,
        c.RoomCharge - ISNULL(p.TotalPaid, 0) AS Balance
FROM Charges c
JOIN Guests g      ON g.GuestID = c.GuestID
LEFT JOIN Paid p   ON p.BookingID = c.BookingID
WHERE c.RoomCharge - ISNULL(p.TotalPaid, 0) > 0
ORDER BY Balance DESC;

/* 7. Rank rooms by revenue within each room type - window function */
WITH RoomRevenue AS (
    SELECT  r.RoomNumber, rt.TypeName,
            SUM(DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) * rt.BasePrice) AS Revenue
    FROM Rooms r
    JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
    JOIN Bookings b   ON b.RoomID = r.RoomID AND b.Status = 'Completed'
    GROUP BY r.RoomNumber, rt.TypeName
)
SELECT  TypeName, RoomNumber, Revenue,
        RANK() OVER (PARTITION BY TypeName ORDER BY Revenue DESC) AS RankInType
FROM RoomRevenue
ORDER BY TypeName, RankInType;

/* 8. Extra services revenue */
SELECT  s.ServiceName,
        SUM(bs.Quantity)           AS UnitsSold,
        SUM(bs.Quantity * s.Price) AS ServiceRevenue
FROM Services s
JOIN BookingServices bs ON bs.ServiceID = s.ServiceID
GROUP BY s.ServiceName
ORDER BY ServiceRevenue DESC;

/* 9. Guests by country */
SELECT Country, COUNT(*) AS Guests
FROM Guests
GROUP BY Country
ORDER BY Guests DESC;

/* 10. Repeat guests (more than one non-cancelled booking) */
SELECT  g.GuestID,
        g.FirstName + N' ' + g.LastName AS GuestName,
        COUNT(*) AS Stays
FROM Guests g
JOIN Bookings b ON b.GuestID = g.GuestID
WHERE b.Status <> 'Cancelled'
GROUP BY g.GuestID, g.FirstName, g.LastName
HAVING COUNT(*) > 1;

/* 11. Rooms with no completed bookings - subquery */
SELECT RoomNumber
FROM Rooms
WHERE RoomID NOT IN (SELECT RoomID FROM Bookings WHERE Status = 'Completed');
GO

/* ------------------------------------------------------------
   VIEW: one row per booking with guest, room and charge details
   ------------------------------------------------------------ */
CREATE OR ALTER VIEW vw_BookingSummary AS
SELECT  b.BookingID,
        g.FirstName + N' ' + g.LastName AS GuestName,
        r.RoomNumber,
        rt.TypeName,
        b.CheckInDate,
        b.CheckOutDate,
        DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate)                   AS Nights,
        DATEDIFF(DAY, b.CheckInDate, b.CheckOutDate) * rt.BasePrice    AS RoomCharge,
        b.Status
FROM Bookings b
JOIN Guests g     ON g.GuestID = b.GuestID
JOIN Rooms r      ON r.RoomID = b.RoomID
JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID;
GO

/* ------------------------------------------------------------
   STORED PROCEDURE: available rooms for a date range
   ------------------------------------------------------------ */
CREATE OR ALTER PROCEDURE sp_GetAvailableRooms
    @CheckIn  DATE,
    @CheckOut DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF @CheckOut <= @CheckIn
    BEGIN
        RAISERROR('Check-out date must be after check-in date.', 16, 1);
        RETURN;
    END

    SELECT  r.RoomNumber, rt.TypeName, rt.Capacity, rt.BasePrice
    FROM Rooms r
    JOIN RoomTypes rt ON rt.RoomTypeID = r.RoomTypeID
    WHERE r.Status = 'Available'
      AND NOT EXISTS (
            SELECT 1 FROM Bookings b
            WHERE b.RoomID = r.RoomID
              AND b.Status IN ('Confirmed','Checked-In')
              AND b.CheckInDate  < @CheckOut
              AND b.CheckOutDate > @CheckIn)
    ORDER BY rt.BasePrice, r.RoomNumber;
END;
GO

-- Try them:
SELECT * FROM vw_BookingSummary ORDER BY CheckInDate;
EXEC sp_GetAvailableRooms @CheckIn = '2026-12-24', @CheckOut = '2026-12-27';
GO
