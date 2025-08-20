-- Task 1: Ліди без подальших дій
-- Витягує кандидатів, які мають статус "Lead" у березні 2025 року,
-- але не мають жодного пізнішого статусу або відправленого резюме по тій самій вакансії.
-- Враховуються лише ті кандидати та вакансії, до яких HR Alice (id = 1) має доступ.
-- Результат містить інформацію про кандидата, вакансію та дату статусу, відсортовану за датою ↑.

SELECT 
  es.user_uid AS candidate_id,
  c.full_name,
  c.linkedin_url,
  es.vacancy_id,
  v.title AS vacancy_title,
  es.creation_date,
  es.comment_text,
  c.is_friend,
  c.is_pro
FROM early_statuses es
JOIN candidates c ON c.id = es.user_uid
JOIN vacancies v ON v.id = es.vacancy_id
-- Доступність кандидата для HR Alice (id = 1)
JOIN access ac_cand ON ac_cand.entity_type = 'candidate' AND ac_cand.entity_id = c.id AND ac_cand.hr_id = 1 AND ac_cand.right_code = 'Read'
-- Доступність вакансії для HR Alice
JOIN access ac_vac ON ac_vac.entity_type = 'vacancy' AND ac_vac.entity_id = v.id AND ac_vac.hr_id = 1 AND ac_vac.right_code = 'Read'
WHERE es.type_id = 1
  AND es.creation_date BETWEEN '2025-03-01' AND '2025-03-20'
  -- Немає пізнішого статусу по тому ж кандидату і вакансії
  AND NOT EXISTS (
    SELECT 1
    FROM early_statuses es2
    WHERE es2.user_uid = es.user_uid
      AND es2.vacancy_id = es.vacancy_id
      AND es2.creation_date > es.creation_date
  )
  -- Немає резюме з відправкою по тій самій парі кандидат–вакансія
  AND NOT EXISTS (
    SELECT 1
    FROM resumes r
    WHERE r.candidate_id = es.user_uid
      AND r.vacancy_id = es.vacancy_id
      AND r.sent_at IS NOT NULL
  )
ORDER BY es.creation_date ASC;
