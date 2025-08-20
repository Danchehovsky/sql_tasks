-- Task 2: Місячна статистика по вакансіях
-- Формує зведення за березень 2025 року (інтервал [2025-03-01, 2025-04-01)),
-- включаючи кількість унікальних кандидатів з певними типами подій,
-- кількість відправлених резюме, контрактів, відмов, дзвінків та інтерв’ю.
-- Виводить: vacancy_id, vacancy_title, month, total_candidates, resumes_sent, contracts, rejections, calls, interviews.
-- Сортування за vacancy_id.

SELECT 
  v.id AS vacancy_id,
  v.title AS vacancy_title,
  '2025-03' AS month,

  -- Унікальні кандидати з подіями певних типів
  COUNT(DISTINCT CASE 
    WHEN es.type_id IN (1, 3, 4, 10, 11, 12, 14, 19) THEN es.user_uid
    ELSE NULL
  END) AS total_candidates,

  -- Відправлені резюме
  COUNT(CASE 
    WHEN r.sent_at IS NOT NULL THEN r.id
    ELSE NULL
  END) AS resumes_sent,

  -- Контракти
  COUNT(CASE 
    WHEN es.type_id = 10 THEN 1
    ELSE NULL
  END) AS contracts,

  -- Відмови
  COUNT(CASE 
    WHEN es.type_id = 11 THEN 1
    ELSE NULL
  END) AS rejections,

  -- Дзвінки
  COUNT(CASE 
    WHEN es.type_id = 2 THEN 1
    ELSE NULL
  END) AS calls,

  -- Інтерв’ю
  COUNT(CASE 
    WHEN es.type_id IN (12, 14) THEN 1
    ELSE NULL
  END) AS interviews

FROM vacancies v
LEFT JOIN early_statuses es ON es.vacancy_id = v.id 
  AND es.creation_date >= '2025-03-01' AND es.creation_date < '2025-04-01'
LEFT JOIN resumes r ON r.vacancy_id = v.id 
  AND r.sent_at >= '2025-03-01' AND r.sent_at < '2025-04-01'

GROUP BY v.id, v.title
ORDER BY v.id;
