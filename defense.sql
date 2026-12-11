PRAGMA foreign_keys = ON;

-- ============================================================
-- 1. ПРОВЕРКА ОГРАНИЧЕНИЙ
-- ============================================================

-- NOT NULL
-- Ожидается отказ: first_name не может быть NULL.

INSERT INTO clients (first_name, last_name, phone)
VALUES (NULL, 'Тестов', '+79990000001');

-- UNIQUE
-- Ожидается отказ: телефон уже существует.

INSERT INTO clients (first_name, last_name, phone)
VALUES ('Тест', 'Клиент', '+79001110001');

-- CHECK
-- Ожидается отказ: цена не может быть отрицательной.

INSERT INTO tariffs (tariff_name, price_per_hour)
VALUES ('Ошибка', -100);

-- DEFAULT
-- Проверяем автоматическое значение.

INSERT INTO clients (first_name, last_name, phone)
VALUES ('Тест', 'Default', '+79990000002');

SELECT bonus_points
FROM clients
WHERE phone = '+79990000002';

DELETE FROM clients
WHERE phone = '+79990000002';

-- FOREIGN KEY
-- Ожидается отказ: клиента с таким ID нет.

INSERT INTO bookings
(client_id, computer_id, booking_date, start_time, end_time)
VALUES (9999, 1, '2026-12-01', '10:00', '12:00');

-- ============================================================
-- 2. ТРАНЗАКЦИЯ С ДВУМЯ СВЯЗАННЫМИ ДЕЙСТВИЯМИ
-- ============================================================

-- Фиксируем исходное количество записей.

SELECT COUNT(*) AS payments_before
FROM payments;

SELECT COUNT(*) AS sessions_before
FROM game_sessions;

BEGIN TRANSACTION;

-- Первый шаг: создаём новый игровой сеанс.
INSERT INTO game_sessions
(booking_id, tariff_id, session_start, session_end,
 total_hours, total_cost)
VALUES
(16, 1, '2026-11-20 18:00', '2026-11-20 20:00',
 2, 300);

-- Второй шаг: добавляем оплату.
INSERT INTO payments
(session_id, amount, payment_method, payment_status)
VALUES
(last_insert_rowid(), 300, 'Карта', 'Оплачен');

COMMIT;

-- Проверяем результат.
SELECT COUNT(*) AS payments_after
FROM payments;

SELECT COUNT(*) AS sessions_after
FROM game_sessions;

-- ============================================================
-- 3. ТРАНЗАКЦИЯ С ОШИБКОЙ И ROLLBACK
-- ============================================================

SELECT COUNT(*) AS sessions_before_rollback
FROM game_sessions;

BEGIN TRANSACTION;

-- Первый шаг проходит.
INSERT INTO game_sessions
(booking_id, tariff_id, session_start, session_end,
 total_hours, total_cost)
VALUES
(1, 1, '2026-12-01 10:00', '2026-12-01 12:00',
 2, 300);

-- Второй шаг нарушает UNIQUE по booking_id.
-- Эту команду выполнить отдельно, чтобы увидеть ошибку.
-- После ошибки выполнить ROLLBACK.

INSERT INTO game_sessions
(booking_id, tariff_id, session_start, session_end,
 total_hours, total_cost)
VALUES
(1, 1, '2026-12-01 12:00', '2026-12-01 14:00',
 2, 300);

ROLLBACK;

-- После отката количество строк должно совпасть
-- с исходным количеством.

SELECT COUNT(*) AS sessions_after_rollback
FROM game_sessions;

-- ============================================================
-- 4. SAVEPOINT
-- ============================================================

BEGIN TRANSACTION;

SAVEPOINT test_savepoint;

UPDATE clients
SET bonus_points = bonus_points + 10
WHERE client_id = 1;

SELECT * FROM clients WHERE client_id = 1;

ROLLBACK TO test_savepoint;

RELEASE test_savepoint;

COMMIT;

-- ============================================================
-- 5. ПРОВЕРКА УДАЛЕНИЯ ВЛАДЕЛЬЦА
-- ============================================================

-- У клиента есть бронирования.
-- Удаление должно быть запрещено.

DELETE FROM clients
WHERE client_id = 1;

-- ============================================================
-- 6. ПРОВЕРКА ВНЕШНИХ КЛЮЧЕЙ
-- ============================================================

PRAGMA foreign_key_check;

-- ============================================================
-- 7. БЕЗОПАСНОЕ ПРЕДСТАВЛЕНИЕ
-- ============================================================

DROP VIEW IF EXISTS v_public_sessions;

CREATE VIEW v_public_sessions AS
SELECT
    gs.session_id,
    c.first_name || ' ' || c.last_name AS client,
    pc.computer_name,
    gs.total_hours,
    ROUND(gs.total_cost, 2) AS total_cost
FROM game_sessions gs
JOIN bookings b ON gs.booking_id = b.booking_id
JOIN clients c ON b.client_id = c.client_id
JOIN computers pc ON b.computer_id = pc.computer_id;

-- Гость должен читать безопасное представление.
SELECT * FROM v_public_sessions;

-- Телефон не включён в представление.
-- Проверка доступных колонок:
PRAGMA table_info(v_public_sessions);