-- Task 4: Оновлення лічильників навичок
-- Оновлює поле skill_variants.cnt, встановлюючи кількість унікальних кандидатів для кожної навички

SET SQL_SAFE_UPDATES = 0;

UPDATE skill_variants sv
JOIN (
  SELECT variant_id, COUNT(DISTINCT candidate_id) AS candidate_count
  FROM candidate_skills
  GROUP BY variant_id
) AS cs ON sv.id = cs.variant_id
SET sv.cnt = cs.candidate_count;
