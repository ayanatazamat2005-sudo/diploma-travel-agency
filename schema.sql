
PRAGMA foreign_keys = ON;

-- =========================================
-- 1. USERS: Клиенттер және әкімшілер
-- =========================================

CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'client'
        CHECK (role IN ('client', 'admin')),
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

-- =========================================
-- 2. COUNTRIES: Туристік елдер
-- =========================================

CREATE TABLE countries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    country_code VARCHAR(3) NOT NULL UNIQUE,
    description TEXT
);

-- =========================================
-- 3. VISA_TYPES: Виза түрлері
-- =========================================

CREATE TABLE visa_types (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    country_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    duration_days INTEGER,
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

-- =========================================
-- 4. TOURS: Туристік ұсыныстар
-- =========================================

CREATE TABLE tours (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    country_id INTEGER NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    price REAL NOT NULL CHECK (price >= 0),
    duration_days INTEGER NOT NULL,
    season VARCHAR(50),
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

-- =========================================
-- 5. BOOKINGS: Турларды брондау
-- =========================================

CREATE TABLE bookings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    tour_id INTEGER NOT NULL,
    booking_date TEXT DEFAULT CURRENT_TIMESTAMP,
    travel_date TEXT NOT NULL,
    people_count INTEGER NOT NULL CHECK (people_count > 0),
    status VARCHAR(30) DEFAULT 'pending',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tour_id) REFERENCES tours(id)
);

-- =========================================
-- 6. RECOMMENDATIONS: Жекелендірілген ұсыныстар
-- =========================================

CREATE TABLE recommendations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    tour_id INTEGER NOT NULL,
    reason TEXT,
    recommended_at TEXT DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (tour_id) REFERENCES tours(id)
);

-- =========================================
-- 7. VISA_DOCUMENT_TEMPLATES: Виза құжаттарының үлгілері
-- =========================================

CREATE TABLE visa_document_templates (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    visa_type_id INTEGER NOT NULL,
    document_name VARCHAR(150) NOT NULL,
    description TEXT,
    is_required INTEGER NOT NULL DEFAULT 1
        CHECK (is_required IN (0, 1)),
    FOREIGN KEY (visa_type_id) REFERENCES visa_types(id)
);

-- =========================================
-- 8. VISA_APPLICATIONS: Виза өтінімдері
-- =========================================

CREATE TABLE visa_applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    visa_type_id INTEGER NOT NULL,
    applicant_name VARCHAR(100) NOT NULL,
    application_date TEXT DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) DEFAULT 'in_progress',
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (visa_type_id) REFERENCES visa_types(id)
);

-- =========================================
-- 9. VISA_DOCUMENTS: Клиенттің виза құжаттары
-- =========================================

CREATE TABLE visa_documents (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    application_id INTEGER NOT NULL,
    document_name VARCHAR(150) NOT NULL,
    file_path VARCHAR(255),
    status VARCHAR(30) DEFAULT 'not_uploaded',
    ai_comment TEXT,
    FOREIGN KEY (application_id) REFERENCES visa_applications(id)
);

-- =========================================
-- 10. PAYMENTS: Төлемдер
-- =========================================

CREATE TABLE payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_id INTEGER NOT NULL,
    amount REAL NOT NULL CHECK (amount >= 0),
    payment_date TEXT DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(50),
    status VARCHAR(30) DEFAULT 'pending',
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
);

-- =========================================
-- TEST DATA: USERS
-- =========================================

INSERT INTO users (full_name, email, password_hash, role) VALUES
('Ayanat Saparova', 'ayanat@example.com', 'hash001', 'client'),
('Ali Nur', 'ali@example.com', 'hash002', 'client'),
('Dana Karim', 'dana@example.com', 'hash003', 'client'),
('Miras Bek', 'miras@example.com', 'hash004', 'client'),
('Admin User', 'admin@example.com', 'hash005', 'admin');

-- =========================================
-- TEST DATA: COUNTRIES
-- =========================================

INSERT INTO countries (name, country_code, description) VALUES
('Turkey', 'TUR', 'Туристік демалыс және жағажай'),
('Italy', 'ITA', 'Мәдени және тарихи туризм'),
('South Korea', 'KOR', 'Мәдениет және заманауи туризм'),
('France', 'FRA', 'Қалалық және мәдени туризм'),
('Thailand', 'THA', 'Жағажай және экзотикалық демалыс');

-- =========================================
-- TEST DATA: VISA TYPES
-- =========================================

INSERT INTO visa_types (country_id, name, description, duration_days) VALUES
(1, 'Tourist visa', 'Туристік сапарға арналған', 90),
(2, 'Schengen tourist visa', 'Қысқа мерзімді туристік виза', 90),
(3, 'Tourist visa', 'Туристік сапарға арналған', 90),
(4, 'Schengen tourist visa', 'Қысқа мерзімді туристік виза', 90),
(5, 'Tourist visa', 'Туристік сапарға арналған', 60);

-- =========================================
-- TEST DATA: TOURS
-- =========================================

INSERT INTO tours (country_id, title, description, price, duration_days, season) VALUES
(1, 'Antalya Summer Tour', 'Анталиядағы жағажай демалысы', 350000, 7, 'Summer'),
(2, 'Rome Historical Tour', 'Римнің тарихи орындары', 500000, 6, 'Spring'),
(3, 'Seoul City Tour', 'Сеул қаласына саяхат', 420000, 5, 'Autumn'),
(4, 'Paris Romantic Tour', 'Париждің көрікті жерлері', 600000, 7, 'Spring'),
(5, 'Phuket Beach Tour', 'Пхукет аралындағы демалыс', 450000, 8, 'Winter');

-- =========================================
-- TEST DATA: BOOKINGS
-- =========================================

INSERT INTO bookings (user_id, tour_id, travel_date, people_count, status) VALUES
(1, 1, '2027-06-10', 2, 'confirmed'),
(2, 2, '2027-05-15', 1, 'pending'),
(3, 3, '2027-09-20', 2, 'confirmed'),
(4, 4, '2027-04-12', 1, 'pending'),
(1, 5, '2027-12-05', 3, 'confirmed');

-- =========================================
-- TEST DATA: RECOMMENDATIONS
-- =========================================

INSERT INTO recommendations (user_id, tour_id, reason) VALUES
(1, 1, 'Пайдаланушы жағажай демалысын таңдады'),
(2, 2, 'Тарихи орындарға қызығушылық танытады'),
(3, 3, 'Азия елдеріне қызығушылық танытады'),
(4, 4, 'Мәдени саяхатқа сәйкес келеді'),
(1, 5, 'Қысқы демалысқа арналған ұсыныс');

-- =========================================
-- TEST DATA: VISA DOCUMENT TEMPLATES
-- =========================================

INSERT INTO visa_document_templates
(visa_type_id, document_name, description, is_required) VALUES
(1, 'Passport', 'Жарамды төлқұжат', 1),
(2, 'Visa application form', 'Виза өтінімінің формасы', 1),
(3, 'Photo', 'Визаға арналған фотосурет', 1),
(4, 'Travel insurance', 'Саяхаттық сақтандыру', 1),
(5, 'Hotel reservation', 'Қонақүй брондау құжаты', 1);

-- =========================================
-- TEST DATA: VISA APPLICATIONS
-- =========================================

INSERT INTO visa_applications
(user_id, visa_type_id, applicant_name, status) VALUES
(1, 1, 'Ayanat Saparova', 'in_progress'),
(2, 2, 'Ali Nur', 'in_progress'),
(3, 3, 'Dana Karim', 'submitted'),
(4, 4, 'Miras Bek', 'in_progress'),
(1, 5, 'Ayanat Saparova', 'in_progress');

-- =========================================
-- TEST DATA: VISA DOCUMENTS
-- =========================================

INSERT INTO visa_documents
(application_id, document_name, file_path, status, ai_comment) VALUES
(1, 'Passport', 'documents/passport1.pdf', 'uploaded', 'Төлқұжат жүктелді'),
(2, 'Visa application form', 'documents/form2.pdf', 'uploaded', 'Форма тексерілуі керек'),
(3, 'Photo', 'documents/photo3.jpg', 'uploaded', 'Фотосурет жүктелді'),
(4, 'Travel insurance', NULL, 'not_uploaded', 'Құжатты жүктеу қажет'),
(5, 'Hotel reservation', NULL, 'not_uploaded', 'Қонақүй брондау құжаты қажет');

-- =========================================
-- TEST DATA: PAYMENTS
-- =========================================

INSERT INTO payments
(booking_id, amount, payment_method, status) VALUES
(1, 700000, 'Kaspi', 'paid'),
(2, 500000, 'Card', 'pending'),
(3, 840000, 'Kaspi', 'paid'),
(4, 600000, 'Card', 'pending'),
(5, 1350000, 'Kaspi', 'paid');
