# Hotel Management Database (SQL Server)

A relational database for a hotel: rooms, guests, bookings, payments and extra services,
with reporting queries for revenue, occupancy and outstanding balances.

**Tools:** Microsoft SQL Server, SSMS (T-SQL)

## Database design

```mermaid
erDiagram
    RoomTypes ||--o{ Rooms : "classifies"
    Rooms     ||--o{ Bookings : "is booked in"
    Guests    ||--o{ Bookings : "makes"
    Bookings  ||--o{ Payments : "is paid by"
    Bookings  ||--o{ BookingServices : "includes"
    Services  ||--o{ BookingServices : "is used in"
```

| Table | Purpose |
|---|---|
| RoomTypes | Room categories with capacity and price per night |
| Rooms | Physical rooms (number, floor, status) |
| Guests | Guest details |
| Bookings | A guest staying in a room between two dates |
| Payments | Payments made against a booking (a booking can have several) |
| Services | Extra services (breakfast, spa, ...) |
| BookingServices | Many-to-many link between bookings and services, with quantity |

### Normalization (3NF)
- Room price lives in `RoomTypes`, not repeated on every room or booking.
- Guest details are stored once in `Guests`; bookings reference them by `GuestID`.
- Payments and services are separate tables so one booking can have many of each.
- `BookingServices` resolves the many-to-many relationship with a composite primary key.

### Integrity rules
Primary and foreign keys, `UNIQUE` (room number, guest email), `CHECK` constraints
(check-out after check-in, positive amounts, valid status values), defaults, and indexes on join columns.

## How to run
In SSMS, run the files in this order:
1. `01_schema.sql` creates the `HotelDB` database and tables
2. `02_sample_data.sql` loads fictional sample data
3. `03_queries.sql` runs the reports and creates a view and a stored procedure

## Reports included
Monthly revenue, revenue and average stay by room type, top guests (GROUP BY / HAVING),
cancellation rate (conditional aggregation), room availability for a date range (NOT EXISTS),
outstanding balances (CTEs + LEFT JOIN), room ranking per type (window function `RANK() OVER`),
extra-services revenue, repeat guests, and rooms with no completed bookings (subquery).
Also: `vw_BookingSummary` (view) and `sp_GetAvailableRooms` (stored procedure).
