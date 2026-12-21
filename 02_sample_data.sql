/* ============================================================
   Hotel Management Database - Sample Data
   Run AFTER 01_schema.sql. All data is fictional.
   ============================================================ */
USE HotelDB;
GO

INSERT INTO RoomTypes (TypeName, Capacity, BasePrice) VALUES
(N'Single',          1,  800.00),
(N'Double',          2, 1200.00),
(N'Family Suite',    4, 2000.00),
(N'Sea View Suite',  3, 2500.00);

INSERT INTO Rooms (RoomNumber, RoomTypeID, Floor, Status) VALUES
('101',1,1,'Available'), ('102',1,1,'Available'), ('103',1,1,'Available'),
('201',2,2,'Available'), ('202',2,2,'Available'), ('203',2,2,'Available'), ('204',2,2,'Maintenance'),
('301',3,3,'Available'), ('302',3,3,'Available'),
('401',4,4,'Available');

INSERT INTO Guests (FirstName, LastName, Email, Phone, Country) VALUES
(N'Ahmed', N'Hassan',  'ahmed.hassan@example.com',  '+201000000001', N'Egypt'),
(N'Sara',  N'Mohamed', 'sara.mohamed@example.com',  '+201000000002', N'Egypt'),
(N'John',  N'Smith',   'john.smith@example.com',    '+447000000003', N'United Kingdom'),
(N'Anna',  N'Mueller', 'anna.mueller@example.com',  '+490000000004', N'Germany'),
(N'Olga',  N'Ivanova', 'olga.ivanova@example.com',  '+700000000005', N'Russia'),
(N'Omar',  N'Khaled',  'omar.khaled@example.com',   '+201000000006', N'Egypt'),
(N'Maria', N'Rossi',   'maria.rossi@example.com',   '+390000000007', N'Italy'),
(N'Karim', N'Adel',    'karim.adel@example.com',    '+201000000008', N'Egypt'),
(N'Emma',  N'Johnson', 'emma.johnson@example.com',  '+447000000009', N'United Kingdom'),
(N'Lukas', N'Novak',   'lukas.novak@example.com',   '+420000000010', N'Czech Republic');

INSERT INTO Bookings (GuestID, RoomID, CheckInDate, CheckOutDate, NumGuests, Status) VALUES
(1, 4,  '2026-01-05','2026-01-08',2,'Completed'),   -- 1
(2, 1,  '2026-01-10','2026-01-12',1,'Completed'),   -- 2
(3,10,  '2026-01-15','2026-01-20',2,'Completed'),   -- 3
(4, 8,  '2026-02-03','2026-02-10',4,'Completed'),   -- 4
(5, 5,  '2026-02-14','2026-02-17',2,'Completed'),   -- 5
(6, 2,  '2026-02-20','2026-02-22',1,'Cancelled'),   -- 6
(7, 9,  '2026-03-05','2026-03-12',3,'Completed'),   -- 7
(3,10,  '2026-03-18','2026-03-21',2,'Completed'),   -- 8
(8, 6,  '2026-04-02','2026-04-05',2,'Completed'),   -- 9
(9, 4,  '2026-04-10','2026-04-14',2,'Completed'),   -- 10
(1, 3,  '2026-05-01','2026-05-03',1,'Completed'),   -- 11
(10,8,  '2026-05-15','2026-05-20',4,'Completed'),   -- 12
(2, 7,  '2026-06-07','2026-06-10',2,'Cancelled'),   -- 13
(5,10,  '2026-12-24','2026-12-28',2,'Confirmed'),   -- 14
(4, 5,  '2026-12-20','2026-12-23',2,'Checked-In');  -- 15

INSERT INTO Payments (BookingID, Amount, PaymentMethod, PaymentDate) VALUES
(1,  3600.00,'Cash',        '2026-01-08'),
(2,  1600.00,'Card',        '2026-01-12'),
(3,  6000.00,'Card',        '2026-01-15'),
(3,  6500.00,'Card',        '2026-01-20'),
(4, 14000.00,'BankTransfer','2026-02-10'),
(5,  3600.00,'Card',        '2026-02-17'),
(7,  7000.00,'Card',        '2026-03-05'),
(7,  7000.00,'Card',        '2026-03-12'),
(8,  7500.00,'Cash',        '2026-03-21'),
(9,  3600.00,'Cash',        '2026-04-05'),
(10, 4800.00,'Card',        '2026-04-14'),
(11, 1600.00,'Card',        '2026-05-03'),
(12,10000.00,'BankTransfer','2026-05-20'),
(14, 3000.00,'Card',        '2026-12-01'),   -- deposit only
(15, 1200.00,'Card',        '2026-12-20');   -- partial payment

INSERT INTO Services (ServiceName, Price) VALUES
(N'Breakfast',        150.00),
(N'Airport Transfer', 400.00),
(N'Spa',              600.00),
(N'Diving Trip',      900.00);

INSERT INTO BookingServices (BookingID, ServiceID, Quantity) VALUES
(1,1,3),(3,3,2),(3,4,1),(4,1,14),(4,2,1),(7,1,21),(7,4,2),
(8,3,1),(10,1,8),(12,2,1),(12,4,2),(15,1,3);
GO
