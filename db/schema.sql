-- =====================================================================
-- Жекелендірілген туристік ұсыныстарды іріктеу модулі бар
-- туристік фирманы басқарудың веб-жүйесі
-- ДҚБЖ: SQLite 3      Іске қосу: sqlite3 diploma.db < db/schema.sql
-- =====================================================================
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS form_check_results;
DROP TABLE IF EXISTS ai_messages;
DROP TABLE IF EXISTS application_documents;
DROP TABLE IF EXISTS visa_applications;
DROP TABLE IF EXISTS visa_requirements;
DROP TABLE IF EXISTS document_types;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS client_preferences;
DROP TABLE IF EXISTS tours;
DROP TABLE IF EXISTS visa_types;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

-- 1. Рөлдер: клиент, менеджер, әкімші ...
CREATE TABLE roles (
    id    INTEGER PRIMARY KEY,
    name  VARCHAR(30) NOT NULL UNIQUE
);

-- 2. Пайдаланушылар
CREATE TABLE users (
    id             INTEGER PRIMARY KEY,
    role_id        INTEGER      NOT NULL,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    password_hash  VARCHAR(255) NOT NULL,
    created_at     DATE         NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

-- 3. Елдер
CREATE TABLE countries (
    id             INTEGER PRIMARY KEY,
    name           VARCHAR(60) NOT NULL UNIQUE,
    iso_code       CHAR(2)     NOT NULL UNIQUE,
    visa_required  BOOLEAN     NOT NULL DEFAULT 1
);

-- 4. Виза түрлері (бір елде бірнеше түрі)
CREATE TABLE visa_types (
    id               INTEGER PRIMARY KEY,
    country_id       INTEGER       NOT NULL,
    name             VARCHAR(60)   NOT NULL,
    processing_days  INTEGER       NOT NULL CHECK (processing_days > 0),
    fee              DECIMAL(10,2) NOT NULL CHECK (fee >= 0),
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

-- 5. Турлар
CREATE TABLE tours (
    id             INTEGER PRIMARY KEY,
    country_id     INTEGER       NOT NULL,
    title          VARCHAR(120)  NOT NULL,
    description    TEXT,
    price          DECIMAL(10,2) NOT NULL CHECK (price > 0),
    duration_days  INTEGER       NOT NULL CHECK (duration_days > 0),
    start_date     DATE          NOT NULL,
    seats_left     INTEGER       NOT NULL CHECK (seats_left >= 0),
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

-- 6. Клиенттің параметрлері (жекелендірілген іріктеу үшін)
CREATE TABLE client_preferences (
    id          INTEGER PRIMARY KEY,
    client_id   INTEGER       NOT NULL,
    country_id  INTEGER,
    budget      DECIMAL(10,2) NOT NULL CHECK (budget > 0),
    days        INTEGER       NOT NULL CHECK (days > 0),
    created_at  DATE          NOT NULL,
    FOREIGN KEY (client_id)  REFERENCES users(id),
    FOREIGN KEY (country_id) REFERENCES countries(id)
);

-- 7. Тапсырыстар
CREATE TABLE orders (
    id          INTEGER PRIMARY KEY,
    client_id   INTEGER     NOT NULL,
    tour_id     INTEGER     NOT NULL,
    manager_id  INTEGER,
    status      VARCHAR(20) NOT NULL DEFAULT 'new'
                CHECK (status IN ('new','confirmed','paid','cancelled')),
    created_at  DATE        NOT NULL,
    FOREIGN KEY (client_id)  REFERENCES users(id),
    FOREIGN KEY (tour_id)    REFERENCES tours(id),
    FOREIGN KEY (manager_id) REFERENCES users(id)
);

-- 8. Құжат түрлері (төлқұжат, фото, анықтама ...)
CREATE TABLE document_types (
    id           INTEGER PRIMARY KEY,
    name         VARCHAR(80) NOT NULL UNIQUE,
    description  TEXT
);

-- 9. Виза түріне қажет құжаттар (M:N аралық кесте)
CREATE TABLE visa_requirements (
    visa_type_id      INTEGER NOT NULL,
    document_type_id  INTEGER NOT NULL,
    is_mandatory      BOOLEAN NOT NULL DEFAULT 1,
    PRIMARY KEY (visa_type_id, document_type_id),
    FOREIGN KEY (visa_type_id)     REFERENCES visa_types(id),
    FOREIGN KEY (document_type_id) REFERENCES document_types(id)
);

-- 10. Виза өтінімдері (клиент ел мен виза түрін таңдайды)
CREATE TABLE visa_applications (
    id            INTEGER PRIMARY KEY,
    client_id     INTEGER     NOT NULL,
    visa_type_id  INTEGER     NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'draft'
                  CHECK (status IN ('draft','checked','submitted','approved','rejected')),
    created_at    DATE        NOT NULL,
    FOREIGN KEY (client_id)    REFERENCES users(id),
    FOREIGN KEY (visa_type_id) REFERENCES visa_types(id)
);

-- 11. Өтінімге жүктелген құжаттар
CREATE TABLE application_documents (
    id                INTEGER PRIMARY KEY,
    application_id    INTEGER      NOT NULL,
    document_type_id  INTEGER      NOT NULL,
    file_path         VARCHAR(255) NOT NULL,
    status            VARCHAR(20)  NOT NULL DEFAULT 'uploaded'
                      CHECK (status IN ('uploaded','ok','has_errors')),
    uploaded_at       DATE         NOT NULL,
    FOREIGN KEY (application_id)   REFERENCES visa_applications(id),
    FOREIGN KEY (document_type_id) REFERENCES document_types(id)
);

-- 12. ИИ-көмекші хабарлары (сұрақ-жауап тарихы)
CREATE TABLE ai_messages (
    id              INTEGER PRIMARY KEY,
    application_id  INTEGER     NOT NULL,
    sender          VARCHAR(10) NOT NULL CHECK (sender IN ('client','assistant')),
    content         TEXT        NOT NULL,
    created_at      DATE        NOT NULL,
    FOREIGN KEY (application_id) REFERENCES visa_applications(id)
);

-- 13. ИИ анкетаны тексергендегі табылған олқылықтар мен қателер
CREATE TABLE form_check_results (
    id              INTEGER PRIMARY KEY,
    application_id  INTEGER      NOT NULL,
    field_name      VARCHAR(60)  NOT NULL,
    issue           VARCHAR(255) NOT NULL,
    severity        VARCHAR(10)  NOT NULL CHECK (severity IN ('error','warning')),
    created_at      DATE         NOT NULL,
    FOREIGN KEY (application_id) REFERENCES visa_applications(id)
);

-- =====================================================================
-- ТЕСТ ДЕРЕКТЕР (әр кестеге кемінде 5 жазба)
-- =====================================================================
INSERT INTO roles (id, name) VALUES
 (1,'client'),(2,'manager'),(3,'admin'),(4,'auditor'),(5,'support');

INSERT INTO users (id, role_id, full_name, email, phone, password_hash, created_at) VALUES
 (1,1,'Азаматқызы Аяна','ayana@mail.kz','+77011111111','hash1','2026-09-01'),
 (2,1,'Сейітов Данияр','daniyar@mail.kz','+77022222222','hash2','2026-09-03'),
 (3,1,'Ким Алина','alina@mail.kz','+77033333333','hash3','2026-09-05'),
 (4,1,'Нұрланов Ержан','erzhan@mail.kz','+77044444444','hash4','2026-09-07'),
 (5,1,'Омарова Мадина','madina@mail.kz','+77055555555','hash5','2026-09-10'),
 (6,2,'Бекова Салтанат','saltanat@agency.kz','+77066666666','hash6','2026-08-15'),
 (7,2,'Жақыпов Арман','arman@agency.kz','+77077777777','hash7','2026-08-15'),
 (8,3,'Әкімшілік Админ','admin@agency.kz','+77088888888','hash8','2026-08-01');

INSERT INTO countries (id, name, iso_code, visa_required) VALUES
 (1,'Түркия','TR',0),(2,'Жапония','JP',1),(3,'Италия','IT',1),
 (4,'БАӘ','AE',0),(5,'Германия','DE',1);

INSERT INTO visa_types (id, country_id, name, processing_days, fee) VALUES
 (1,2,'Туристік',10,30.00),
 (2,3,'Шенген туристік (C)',15,90.00),
 (3,5,'Шенген туристік (C)',15,90.00),
 (4,5,'Қонаққа бару',20,90.00),
 (5,2,'Транзиттік',5,20.00);

INSERT INTO tours (id, country_id, title, description, price, duration_days, start_date, seats_left) VALUES
 (1,1,'Анталия: жазғы демалыс','Бәрі қоса, 5* қонақүй',650000,7,'2027-06-10',12),
 (2,2,'Токио мен Киото','Мәдени тур, гид бар',1450000,10,'2027-04-05',6),
 (3,3,'Рим және Флоренция','Экскурсиялық тур',1200000,8,'2027-05-12',9),
 (4,4,'Дубай: демалыс','Жағажай және шопинг',720000,6,'2027-03-20',15),
 (5,5,'Берлин мен Мюнхен','Қала турлары',1100000,7,'2027-09-14',8);

INSERT INTO client_preferences (id, client_id, country_id, budget, days, created_at) VALUES
 (1,1,2,1500000,10,'2026-10-01'),
 (2,2,1,700000,7,'2026-10-02'),
 (3,3,3,1300000,8,'2026-10-03'),
 (4,4,NULL,800000,6,'2026-10-04'),
 (5,5,5,1200000,7,'2026-10-05');

INSERT INTO orders (id, client_id, tour_id, manager_id, status, created_at) VALUES
 (1,1,2,6,'confirmed','2026-10-05'),
 (2,2,1,6,'paid','2026-10-06'),
 (3,3,3,7,'new','2026-10-07'),
 (4,4,4,7,'paid','2026-10-08'),
 (5,5,5,NULL,'new','2026-10-09'),
 (6,2,4,6,'cancelled','2026-10-10');

INSERT INTO document_types (id, name, description) VALUES
 (1,'Төлқұжат','Мерзімі сапар аяқталғаннан кейін кемінде 6 ай жарамды'),
 (2,'Фото 3.5x4.5','Ақ фонда, соңғы 6 айдағы'),
 (3,'Жұмыс орнынан анықтама','Лауазымы мен жалақысы көрсетілген'),
 (4,'Банк көшірмесі','Соңғы 3 айдағы шот қалдығы'),
 (5,'Медициналық сақтандыру','Шенген аймағы үшін кемінде 30 000 EUR');

INSERT INTO visa_requirements (visa_type_id, document_type_id, is_mandatory) VALUES
 (1,1,1),(1,2,1),(1,3,1),(1,4,0),
 (2,1,1),(2,2,1),(2,3,1),(2,4,1),(2,5,1),
 (3,1,1),(3,2,1),(3,5,1),
 (4,1,1),(4,2,1);

INSERT INTO visa_applications (id, client_id, visa_type_id, status, created_at) VALUES
 (1,1,1,'checked','2026-10-06'),
 (2,3,2,'draft','2026-10-08'),
 (3,5,3,'draft','2026-10-10'),
 (4,2,1,'submitted','2026-10-11'),
 (5,4,2,'draft','2026-10-12');

INSERT INTO application_documents (id, application_id, document_type_id, file_path, status, uploaded_at) VALUES
 (1,1,1,'uploads/1/passport.pdf','ok','2026-10-06'),
 (2,1,2,'uploads/1/photo.jpg','ok','2026-10-06'),
 (3,1,3,'uploads/1/work.pdf','ok','2026-10-07'),
 (4,2,1,'uploads/2/passport.pdf','ok','2026-10-08'),
 (5,2,2,'uploads/2/photo.jpg','has_errors','2026-10-08'),
 (6,3,1,'uploads/3/passport.pdf','uploaded','2026-10-10');

INSERT INTO ai_messages (id, application_id, sender, content, created_at) VALUES
 (1,1,'client','Жапонияға туристік виза үшін қандай құжаттар керек?','2026-10-06'),
 (2,1,'assistant','Сізге төлқұжат, фото және жұмыс орнынан анықтама қажет.','2026-10-06'),
 (3,2,'client','Фотоны қалай дайындау керек?','2026-10-08'),
 (4,2,'assistant','Фото 3.5x4.5 см, ақ фонда, соңғы 6 айда түсірілген болуы тиіс.','2026-10-08'),
 (5,3,'client','Сақтандыруды қайдан алуға болады?','2026-10-10');

INSERT INTO form_check_results (id, application_id, field_name, issue, severity, created_at) VALUES
 (1,2,'passport_expiry','Төлқұжат мерзімі сапардан кейін 6 айдан аз','error','2026-10-08'),
 (2,2,'photo','Фонның түсі ақ емес','error','2026-10-08'),
 (3,2,'employer','Жұмыс орны көрсетілмеген','warning','2026-10-09'),
 (4,3,'address','Мекенжай толық емес','warning','2026-10-10'),
 (5,5,'birth_date','Туған күн форматы қате (ДД.АА.ЖЖЖЖ)','error','2026-10-12');
