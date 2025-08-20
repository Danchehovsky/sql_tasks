-- Task 3: Щоденний KPI по HR (MySQL)
-- Видаляє тимчасову таблицю, якщо вона вже існує
DROP TEMPORARY TABLE IF EXISTS kpi_table;

-- Створює нову тимчасову таблицю
CREATE TEMPORARY TABLE kpi_table (
  day_date DATE,
  hr_id INT,
  leads_created INT,
  statuses_added INT,
  resumes_prepared INT,
  resumes_sent INT,
  calls_made INT,
  contracts_signed INT
);

-- Вставка даних по кожному HR
INSERT INTO kpi_table (
  day_date, hr_id,
  leads_created, statuses_added, resumes_prepared,
  resumes_sent, calls_made, contracts_signed
)
SELECT
  DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY) AS day_date,
  u.id AS hr_id,

  -- leads_created: type_id = 1
  COUNT(CASE 
    WHEN es.type_id = 1 
      AND es.creation_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND es.creation_date < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS leads_created,

  -- statuses_added: всі типи крім 1
  COUNT(CASE 
    WHEN es.type_id != 1 
      AND es.creation_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND es.creation_date < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS statuses_added,

  -- resumes_prepared: type_id = 3
  COUNT(CASE 
    WHEN es.type_id = 3 
      AND es.creation_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND es.creation_date < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS resumes_prepared,

  -- resumes_sent: sent_by = HR and sent_at in range
  COUNT(CASE 
    WHEN r.sent_by = u.id 
      AND r.sent_at >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND r.sent_at < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS resumes_sent,

  -- calls_made: type_id = 2
  COUNT(CASE 
    WHEN es.type_id = 2 
      AND es.creation_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND es.creation_date < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS calls_made,

  -- contracts_signed: type_id = 10
  COUNT(CASE 
    WHEN es.type_id = 10 
      AND es.creation_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
      AND es.creation_date < CURRENT_DATE()
    THEN 1 ELSE NULL 
  END) AS contracts_signed

FROM aspnetusers u
LEFT JOIN early_statuses es ON es.created_by = u.id
LEFT JOIN resumes r ON r.sent_by = u.id

GROUP BY u.id;

-- Перегляд результатів
SELECT * FROM kpi_table ORDER BY hr_id;
