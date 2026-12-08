-- Algohire QA assessment: PostgreSQL verification queries
-- Treat 2026-03-01 00:00 as now, as specified in the assessment.
-- Paste the schema and INSERT statements from assessment pages 4-5 above these queries.

-- Q1. Every room with confirmed booking count and total booked value, including zero-booking rooms.
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) FILTER (WHERE lower(b.status) = 'confirmed') AS confirmed_booking_count,
       COALESCE(SUM(b.totalprice) FILTER (WHERE lower(b.status) = 'confirmed'), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2. Guests with more than one booking.
SELECT g.id, g.firstname, g.lastname, COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Q3. Rooms free for every night from 2026-03-12 through the morning of 2026-03-14.
-- Checkout on 2026-03-14 frees the room that morning. Overlap rule: checkin < end AND checkout > start.
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
  SELECT 1 FROM bookings b
  WHERE b.room_id = r.id
    AND lower(b.status) = 'confirmed'
    AND b.checkin < DATE '2026-03-14'
    AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4. Nights booked per room in March 2026 (clip each booking to March).
SELECT r.id, r.room_number,
       COALESCE(SUM(GREATEST(0,
         LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')
       )), 0) AS march_nights
FROM rooms r
LEFT JOIN bookings b
  ON b.room_id = r.id
 AND lower(b.status) = 'confirmed'
 AND b.checkin < DATE '2026-04-01'
 AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number
ORDER BY r.id;

-- DATA AUDIT queries
-- A1. Invalid or non-positive room prices.
SELECT id, room_number, price_per_night FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;

-- A2. Duplicate room numbers.
SELECT room_number, COUNT(*) AS occurrences, ARRAY_AGG(id ORDER BY id) AS room_ids
FROM rooms GROUP BY room_number HAVING COUNT(*) > 1;

-- A3. Invalid date ranges.
SELECT id, checkin, checkout FROM bookings WHERE checkout <= checkin;

-- A4. Booking references missing rooms.
SELECT b.id, b.room_id FROM bookings b
LEFT JOIN rooms r ON r.id=b.room_id WHERE r.id IS NULL;

-- A5. Booking references missing guests.
SELECT b.id, b.guest_id FROM bookings b
LEFT JOIN guests g ON g.id=b.guest_id WHERE g.id IS NULL;

-- A6. Overlapping confirmed bookings for the same room.
SELECT b1.id AS booking_1, b2.id AS booking_2, b1.room_id
FROM bookings b1
JOIN bookings b2 ON b1.room_id=b2.room_id AND b1.id < b2.id
WHERE lower(b1.status)='confirmed' AND lower(b2.status)='confirmed'
  AND b1.checkin < b2.checkout AND b2.checkin < b1.checkout;

-- A7. Invalid email shape (basic screening only; not full RFC validation).
SELECT id, email FROM guests
WHERE email IS NULL OR email !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$';

-- A8. Duplicate guest emails ignoring case.
SELECT lower(email) AS normalized_email, COUNT(*) AS occurrences,
       ARRAY_AGG(id ORDER BY id) AS guest_ids
FROM guests GROUP BY lower(email) HAVING COUNT(*) > 1;

-- A9. Payments referencing missing bookings.
SELECT p.id, p.booking_id FROM payments p
LEFT JOIN bookings b ON b.id=p.booking_id WHERE b.id IS NULL;

-- A10. Multiple captured charges for same booking.
SELECT booking_id, COUNT(*) AS captured_charge_count, SUM(amount) AS captured_total
FROM payments WHERE kind='charge' AND status='captured'
GROUP BY booking_id HAVING COUNT(*) > 1;

-- A11. Captured payment total differs from booking total price.
SELECT b.id, b.totalprice, COALESCE(SUM(p.amount) FILTER (WHERE p.status='captured'),0) AS captured_total
FROM bookings b LEFT JOIN payments p ON p.booking_id=b.id
GROUP BY b.id,b.totalprice
HAVING COALESCE(SUM(p.amount) FILTER (WHERE p.status='captured'),0) <> b.totalprice;

-- A12. Message references missing guests.
SELECT m.id, m.guest_id FROM messages m
LEFT JOIN guests g ON g.id=m.guest_id WHERE g.id IS NULL;

-- A13. Status values with inconsistent casing / unexpected values.
SELECT DISTINCT status FROM bookings ORDER BY status;

-- Suggested preventive constraints (adapt to product rules; validate existing data before adding).
-- ALTER TABLE rooms ADD CONSTRAINT chk_room_price_positive CHECK (price_per_night > 0);
-- ALTER TABLE bookings ADD CONSTRAINT chk_booking_dates CHECK (checkout > checkin);
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_room FOREIGN KEY (room_id) REFERENCES rooms(id);
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_guest FOREIGN KEY (guest_id) REFERENCES guests(id);
-- CREATE UNIQUE INDEX uq_guest_email_ci ON guests (lower(email));
-- Add an exclusion constraint using daterange + GiST to prevent overlapping confirmed bookings per room.
