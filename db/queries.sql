-- =====================================================================
-- Сынақ сұраулары. Әр сұраудың үстінде: қай прецедентке керек
-- Іске қосу: sqlite3 diploma.db < db/queries.sql
-- =====================================================================

-- Прецедент: Жекелендірілген тур таңдау (клиент параметрлері бойынша: бюджет, күн саны, ел)
-- (JOIN)
SELECT c.full_name AS client, t.title, co.name AS country, t.price, t.duration_days
FROM client_preferences p
JOIN users     c  ON c.id  = p.client_id
JOIN tours     t  ON t.price <= p.budget
                 AND t.duration_days <= p.days + 3
                 AND (p.country_id IS NULL OR t.country_id = p.country_id)
JOIN countries co ON co.id = t.country_id
WHERE p.client_id = 1 AND t.seats_left > 0
ORDER BY t.price;

-- Прецедент: ИИ-көмекші клиентке жеке құжаттар тізімін құрады
-- (JOIN: виза түріне қажет құжаттар)
SELECT d.name AS document,
       CASE vr.is_mandatory WHEN 1 THEN 'міндетті' ELSE 'қосымша' END AS kind,
       d.description
FROM visa_applications a
JOIN visa_requirements vr ON vr.visa_type_id = a.visa_type_id
JOIN document_types    d  ON d.id = vr.document_type_id
WHERE a.id = 2
ORDER BY vr.is_mandatory DESC, d.name;

-- Прецедент: ИИ жетіспейтін құжаттарды анықтайды (өтінімде әлі жүктелмегені)
SELECT d.name AS missing_document
FROM visa_applications a
JOIN visa_requirements vr ON vr.visa_type_id = a.visa_type_id AND vr.is_mandatory = 1
JOIN document_types    d  ON d.id = vr.document_type_id
WHERE a.id = 2
  AND NOT EXISTS (SELECT 1 FROM application_documents ad
                  WHERE ad.application_id = a.id
                    AND ad.document_type_id = vr.document_type_id);

-- Прецедент: ИИ толтырылған анкетаны қателер мен олқылыққа тексереді
-- (JOIN + клиент аты)
SELECT u.full_name, r.field_name, r.issue, r.severity
FROM form_check_results r
JOIN visa_applications a ON a.id = r.application_id
JOIN users u             ON u.id = a.client_id
WHERE a.id = 2
ORDER BY r.severity, r.field_name;

-- Прецедент: Менеджер тапсырыстарды статус бойынша бақылайды
-- (GROUP BY)
SELECT status, COUNT(*) AS orders_count
FROM orders
GROUP BY status
ORDER BY orders_count DESC;

-- Прецедент: Әкімші есеп алады: елдер бойынша түскен табыс (төленген тапсырыстар)
-- (JOIN + GROUP BY + SUM)
SELECT co.name AS country, COUNT(o.id) AS paid_orders, SUM(t.price) AS revenue
FROM orders o
JOIN tours t      ON t.id = o.tour_id
JOIN countries co ON co.id = t.country_id
WHERE o.status = 'paid'
GROUP BY co.id, co.name
ORDER BY revenue DESC;

-- Прецедент: ИИ-көмекшімен сөйлесу тарихын көру
SELECT m.created_at, m.sender, m.content
FROM ai_messages m
WHERE m.application_id = 1
ORDER BY m.id;
