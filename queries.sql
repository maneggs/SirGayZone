SELECT *
FROM clients;

SELECT computer_number, computer_name, processor,
       video_card, ram_gb, status
FROM computers
ORDER BY computer_number;

SELECT
    c.first_name,
    c.last_name,
    b.booking_date,
    b.start_time,
    b.end_time,
    b.booking_status
FROM clients c
JOIN bookings b ON c.client_id = b.client_id;

SELECT
    c.first_name || ' ' || c.last_name AS client,
    b.booking_date,
    pc.computer_name,
    pc.processor
FROM clients c
JOIN bookings b ON c.client_id = b.client_id
JOIN computers pc ON b.computer_id = pc.computer_id;

SELECT
    gs.session_id,
    t.tariff_name,
    gs.total_hours,
    gs.total_cost
FROM game_sessions gs
JOIN tariffs t ON gs.tariff_id = t.tariff_id;

SELECT
    c.first_name,
    c.last_name,
    COUNT(b.booking_id) AS booking_count
FROM clients c
LEFT JOIN bookings b ON c.client_id = b.client_id
GROUP BY c.client_id;

SELECT
    c.first_name,
    c.last_name,
    COUNT(b.booking_id) AS booking_count
FROM clients c
JOIN bookings b ON c.client_id = b.client_id
GROUP BY c.client_id
HAVING COUNT(b.booking_id) > 1;

SELECT
    payment_method,
    SUM(amount) AS total_income
FROM payments
WHERE payment_status = 'Оплачен'
GROUP BY payment_method;

SELECT *
FROM computers
ORDER BY status ASC, computer_number ASC;

SELECT *
FROM computers
WHERE computer_name LIKE '%Cyber%';

SELECT *
FROM game_sessions
WHERE total_cost > (
    SELECT AVG(total_cost)
    FROM game_sessions
);

WITH client_expenses AS (
    SELECT
        c.client_id,
        c.first_name,
        c.last_name,
        SUM(p.amount) AS total_paid
    FROM clients c
    JOIN bookings b ON c.client_id = b.client_id
    JOIN game_sessions gs ON b.booking_id = gs.booking_id
    JOIN payments p ON gs.session_id = p.session_id
    WHERE p.payment_status = 'Оплачен'
    GROUP BY c.client_id
)
SELECT *
FROM client_expenses
ORDER BY total_paid DESC;

CREATE TABLE IF NOT EXISTS clients_backup AS
SELECT * FROM clients WHERE 0;

DELETE FROM clients_backup;

INSERT INTO clients_backup
SELECT * FROM clients;

SELECT
    (SELECT COUNT(*) FROM clients) AS original_count,
    (SELECT COUNT(*) FROM clients_backup) AS backup_count;

DROP VIEW IF EXISTS v_client_sessions;
CREATE VIEW v_client_sessions AS
SELECT
    c.first_name || ' ' || c.last_name AS client,
    pc.computer_name,
    b.booking_date,
    b.booking_status
FROM clients c
JOIN bookings b ON c.client_id = b.client_id
JOIN computers pc ON b.computer_id = pc.computer_id;

DROP VIEW IF EXISTS v_computer_status;
CREATE VIEW v_computer_status AS
SELECT
    computer_number,
    computer_name,
    processor,
    video_card,
    status
FROM computers;

DROP VIEW IF EXISTS v_payments;
CREATE VIEW v_payments AS
SELECT
    p.payment_id,
    p.payment_date,
    p.amount,
    p.payment_method,
    p.payment_status,
    gs.session_id
FROM payments p
JOIN game_sessions gs ON p.session_id = gs.session_id;

DROP VIEW IF EXISTS v_session_form;

CREATE VIEW v_session_form AS
SELECT
    gs.session_id,
    c.first_name || ' ' || c.last_name AS client,
    pc.computer_name,
    t.tariff_name,
    ROUND(gs.total_hours, 2) AS hours,
    ROUND(gs.total_cost, 2) || ' руб.' AS formatted_cost,
    date(gs.session_start) AS session_date,
    CASE
        WHEN gs.session_end IS NULL THEN 'Сеанс не завершён'
        ELSE 'Сеанс завершён'
    END AS session_status
FROM game_sessions gs
JOIN bookings b ON gs.booking_id = b.booking_id
JOIN clients c ON b.client_id = c.client_id
JOIN computers pc ON b.computer_id = pc.computer_id
JOIN tariffs t ON gs.tariff_id = t.tariff_id;

SELECT * FROM v_client_sessions;
SELECT * FROM v_computer_status;
SELECT * FROM v_payments;
SELECT * FROM v_session_form;

EXPLAIN QUERY PLAN
SELECT *
FROM bookings
WHERE booking_date = '2026-11-01';

CREATE INDEX IF NOT EXISTS idx_bookings_date
ON bookings(booking_date);

EXPLAIN QUERY PLAN
SELECT *
FROM bookings
WHERE booking_date = '2026-11-01';

SELECT *
FROM clients
WHERE bonus_points < 50;

UPDATE clients
SET bonus_points = 50
WHERE bonus_points < 50;

SELECT *
FROM bookings
WHERE booking_status = 'Отменено';

DELETE FROM bookings
WHERE booking_status = 'Отменено';
