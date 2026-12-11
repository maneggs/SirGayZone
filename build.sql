PRAGMA foreign_keys = ON;

-- ============================================================
-- 1. ОЧИСТКА БАЗЫ ДАННЫХ
-- Таблицы удаляются в обратном порядке зависимостей.
-- ============================================================

DROP VIEW IF EXISTS v_client_sessions;
DROP VIEW IF EXISTS v_computer_status;
DROP VIEW IF EXISTS v_payments;
DROP VIEW IF EXISTS v_session_form;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS game_sessions;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS tariffs;
DROP TABLE IF EXISTS computers;
DROP TABLE IF EXISTS clients;

-- ============================================================
-- 2. ТАБЛИЦА КЛИЕНТОВ
-- ============================================================

CREATE TABLE clients (
    client_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    email TEXT UNIQUE,
    registration_date TEXT NOT NULL DEFAULT (date('now')),
    bonus_points INTEGER NOT NULL DEFAULT 0
        CHECK (bonus_points >= 0)
);

-- ============================================================
-- 3. ТАБЛИЦА КОМПЬЮТЕРОВ
-- ============================================================

CREATE TABLE computers (
    computer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    computer_number INTEGER NOT NULL UNIQUE,
    computer_name TEXT NOT NULL,
    processor TEXT NOT NULL,
    video_card TEXT NOT NULL,
    ram_gb INTEGER NOT NULL CHECK (ram_gb >= 8),
    status TEXT NOT NULL DEFAULT 'Свободен'
        CHECK (status IN ('Свободен', 'Занят', 'Обслуживание'))
);

-- ============================================================
-- 4. ТАБЛИЦА ТАРИФОВ
-- ============================================================

CREATE TABLE tariffs (
    tariff_id INTEGER PRIMARY KEY AUTOINCREMENT,
    tariff_name TEXT NOT NULL UNIQUE,
    price_per_hour REAL NOT NULL CHECK (price_per_hour > 0),
    description TEXT
);

-- ============================================================
-- 5. ТАБЛИЦА БРОНИРОВАНИЙ
-- ============================================================

CREATE TABLE bookings (
    booking_id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    computer_id INTEGER NOT NULL,
    booking_date TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    booking_status TEXT NOT NULL DEFAULT 'Ожидает'
        CHECK (
            booking_status IN (
                'Ожидает',
                'Подтверждено',
                'Отменено',
                'Завершено'
            )
        ),

    FOREIGN KEY (client_id)
        REFERENCES clients(client_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (computer_id)
        REFERENCES computers(computer_id)
        ON DELETE RESTRICT,

    CHECK (end_time > start_time)
);

-- ============================================================
-- 6. ТАБЛИЦА ИГРОВЫХ СЕАНСОВ
-- ============================================================

CREATE TABLE game_sessions (
    session_id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_id INTEGER NOT NULL UNIQUE,
    tariff_id INTEGER NOT NULL,
    session_start TEXT NOT NULL,
    session_end TEXT,
    total_hours REAL NOT NULL CHECK (total_hours > 0),
    total_cost REAL NOT NULL CHECK (total_cost >= 0),

    FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (tariff_id)
        REFERENCES tariffs(tariff_id)
        ON DELETE RESTRICT,

    CHECK (
        session_end IS NULL
        OR session_end >= session_start
    )
);

-- ============================================================
-- 7. ТАБЛИЦА ПЛАТЕЖЕЙ
-- ============================================================

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id INTEGER NOT NULL,
    payment_date TEXT NOT NULL DEFAULT (datetime('now')),
    amount REAL NOT NULL CHECK (amount > 0),
    payment_method TEXT NOT NULL
        CHECK (
            payment_method IN (
                'Наличные',
                'Карта',
                'Онлайн'
            )
        ),
    payment_status TEXT NOT NULL DEFAULT 'Оплачен'
        CHECK (
            payment_status IN (
                'Оплачен',
                'Ожидает',
                'Возврат'
            )
        ),

    FOREIGN KEY (session_id)
        REFERENCES game_sessions(session_id)
        ON DELETE RESTRICT
);

-- ============================================================
-- 8. ЗАПОЛНЕНИЕ ТАБЛИЦЫ КЛИЕНТОВ
-- ============================================================

INSERT INTO clients
(first_name, last_name, phone, email, registration_date, bonus_points)
VALUES
('Александр', 'Иванов', '+79001110001', 'ivanov@mail.ru', '2026-09-01', 120),
('Дмитрий', 'Смирнов', '+79001110002', 'smirnov@mail.ru', '2026-09-03', 80),
('Максим', 'Кузнецов', '+79001110003', 'kuznetsov@mail.ru', '2026-09-05', 150),
('Артём', 'Попов', '+79001110004', 'popov@mail.ru', '2026-09-07', 40),
('Илья', 'Васильев', '+79001110005', 'vasiliev@mail.ru', '2026-09-10', 200),
('Кирилл', 'Петров', '+79001110006', 'petrov@mail.ru', '2026-09-12', 65),
('Егор', 'Соколов', '+79001110007', 'sokolov@mail.ru', '2026-09-15', 95),
('Никита', 'Михайлов', '+79001110008', 'mihailov@mail.ru', '2026-09-18', 30),
('Даниил', 'Новиков', '+79001110009', 'novikov@mail.ru', '2026-09-20', 175),
('Роман', 'Фёдоров', '+79001110010', 'fedorov@mail.ru', '2026-09-22', 110),
('Тимур', 'Морозов', '+79001110011', 'morozov@mail.ru', '2026-09-25', 50),
('Матвей', 'Волков', '+79001110012', 'volkov@mail.ru', '2026-10-01', 90),
('Денис', 'Алексеев', '+79001110013', 'alekseev@mail.ru', '2026-10-03', 135),
('Владислав', 'Лебедев', '+79001110014', 'lebedev@mail.ru', '2026-10-05', 70),
('Павел', 'Семёнов', '+79001110015', 'semenov@mail.ru', '2026-10-08', 25);

-- ============================================================
-- 9. ЗАПОЛНЕНИЕ ТАБЛИЦЫ КОМПЬЮТЕРОВ
-- ============================================================

INSERT INTO computers
(computer_number, computer_name, processor, video_card, ram_gb, status)
VALUES
(1, 'Cyber Beast', 'Intel Core i5-12400F', 'RTX 3060', 16, 'Свободен'),
(2, 'Red Dragon', 'Intel Core i7-12700F', 'RTX 4060', 32, 'Занят'),
(3, 'Shadow PC', 'AMD Ryzen 5 5600', 'RTX 3060 Ti', 16, 'Свободен'),
(4, 'Phantom', 'AMD Ryzen 7 5700X', 'RTX 4070', 32, 'Занят'),
(5, 'Titan', 'Intel Core i7-13700F', 'RTX 4070 Ti', 32, 'Свободен'),
(6, 'Storm', 'AMD Ryzen 5 7600', 'RX 7800 XT', 32, 'Свободен'),
(7, 'Predator', 'Intel Core i5-13400F', 'RTX 4060 Ti', 16, 'Обслуживание'),
(8, 'Nightmare', 'AMD Ryzen 7 5800X', 'RTX 3080', 32, 'Свободен');

-- ============================================================
-- 10. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ТАРИФОВ
-- ============================================================

INSERT INTO tariffs
(tariff_name, price_per_hour, description)
VALUES
('Стандарт', 150, 'Обычный игровой компьютер'),
('Комфорт', 200, 'Компьютер повышенной производительности'),
('VIP', 300, 'Мощный компьютер премиум-класса'),
('Ночной', 120, 'Ночной тариф со скидкой');

-- ============================================================
-- 11. ЗАПОЛНЕНИЕ ТАБЛИЦЫ БРОНИРОВАНИЙ
-- ============================================================

INSERT INTO bookings
(client_id, computer_id, booking_date, start_time, end_time, booking_status)
VALUES
(1, 1, '2026-11-01', '10:00', '12:00', 'Завершено'),
(2, 2, '2026-11-02', '12:00', '15:00', 'Завершено'),
(3, 3, '2026-11-03', '14:00', '16:00', 'Завершено'),
(4, 4, '2026-11-04', '16:00', '19:00', 'Завершено'),
(5, 5, '2026-11-05', '18:00', '20:00', 'Завершено'),
(6, 6, '2026-11-06', '10:00', '13:00', 'Завершено'),
(7, 8, '2026-11-07', '12:00', '14:00', 'Завершено'),
(8, 1, '2026-11-08', '15:00', '17:00', 'Завершено'),
(9, 2, '2026-11-09', '17:00', '20:00', 'Завершено'),
(10, 3, '2026-11-10', '11:00', '13:00', 'Завершено'),
(11, 4, '2026-11-11', '13:00', '15:00', 'Завершено'),
(12, 5, '2026-11-12', '16:00', '19:00', 'Завершено'),
(13, 6, '2026-11-13', '18:00', '21:00', 'Завершено'),
(14, 8, '2026-11-14', '10:00', '12:00', 'Завершено'),
(15, 1, '2026-11-15', '14:00', '16:00', 'Завершено'),
(1, 2, '2026-11-20', '18:00', '20:00', 'Подтверждено');

-- ============================================================
-- 12. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ИГРОВЫХ СЕАНСОВ
-- ============================================================

INSERT INTO game_sessions
(booking_id, tariff_id, session_start, session_end, total_hours, total_cost)
VALUES
(1, 1, '2026-11-01 10:00', '2026-11-01 12:00', 2, 300),
(2, 2, '2026-11-02 12:00', '2026-11-02 15:00', 3, 600),
(3, 1, '2026-11-03 14:00', '2026-11-03 16:00', 2, 300),
(4, 3, '2026-11-04 16:00', '2026-11-04 19:00', 3, 900),
(5, 2, '2026-11-05 18:00', '2026-11-05 20:00', 2, 400),
(6, 1, '2026-11-06 10:00', '2026-11-06 13:00', 3, 450),
(7, 3, '2026-11-07 12:00', '2026-11-07 14:00', 2, 600),
(8, 1, '2026-11-08 15:00', '2026-11-08 17:00', 2, 300),
(9, 2, '2026-11-09 17:00', '2026-11-09 20:00', 3, 600),
(10, 1, '2026-11-10 11:00', '2026-11-10 13:00', 2, 300),
(11, 2, '2026-11-11 13:00', '2026-11-11 15:00', 2, 400),
(12, 3, '2026-11-12 16:00', '2026-11-12 19:00', 3, 900),
(13, 2, '2026-11-13 18:00', '2026-11-13 21:00', 3, 600),
(14, 1, '2026-11-14 10:00', '2026-11-14 12:00', 2, 300),
(15, 1, '2026-11-15 14:00', '2026-11-15 16:00', 2, 300),
(16, 2, '2026-11-20 18:00', NULL, 2, 400);

-- NULL в session_end означает, что игровой сеанс ещё не завершён.

-- ============================================================
-- 13. ЗАПОЛНЕНИЕ ТАБЛИЦЫ ПЛАТЕЖЕЙ
-- ============================================================

INSERT INTO payments
(session_id, payment_date, amount, payment_method, payment_status)
VALUES
(1, '2026-11-01 12:05', 300, 'Карта', 'Оплачен'),
(2, '2026-11-02 15:05', 600, 'Наличные', 'Оплачен'),
(3, '2026-11-03 16:05', 300, 'Онлайн', 'Оплачен'),
(4, '2026-11-04 19:05', 900, 'Карта', 'Оплачен'),
(5, '2026-11-05 20:05', 400, 'Наличные', 'Оплачен'),
(6, '2026-11-06 13:05', 450, 'Карта', 'Оплачен'),
(7, '2026-11-07 14:05', 600, 'Онлайн', 'Оплачен'),
(8, '2026-11-08 17:05', 300, 'Карта', 'Оплачен'),
(9, '2026-11-09 20:05', 600, 'Наличные', 'Оплачен'),
(10, '2026-11-10 13:05', 300, 'Карта', 'Оплачен'),
(11, '2026-11-11 15:05', 400, 'Онлайн', 'Оплачен'),
(12, '2026-11-12 19:05', 900, 'Карта', 'Оплачен'),
(13, '2026-11-13 21:05', 600, 'Наличные', 'Оплачен'),
(14, '2026-11-14 12:05', 300, 'Карта', 'Оплачен'),
(15, '2026-11-15 16:05', 300, 'Онлайн', 'Оплачен');

-- ============================================================
-- 14. СОЗДАНИЕ ИНДЕКСОВ
-- ============================================================

CREATE INDEX idx_bookings_client
ON bookings(client_id);

CREATE INDEX idx_bookings_computer
ON bookings(computer_id);

CREATE INDEX idx_sessions_tariff
ON game_sessions(tariff_id);

CREATE INDEX idx_payments_session
ON payments(session_id);

CREATE INDEX idx_bookings_date
ON bookings(booking_date);

-- ============================================================
-- 15. ПРОВЕРКА КОЛИЧЕСТВА ЗАПИСЕЙ
-- ============================================================

SELECT 'clients' AS table_name, COUNT(*) AS total FROM clients
UNION ALL
SELECT 'computers', COUNT(*) FROM computers
UNION ALL
SELECT 'tariffs', COUNT(*) FROM tariffs
UNION ALL
SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL
SELECT 'game_sessions', COUNT(*) FROM game_sessions
UNION ALL
SELECT 'payments', COUNT(*) FROM payments;
