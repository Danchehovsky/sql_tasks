-- Task 5: Нагадування на сьогодні для HR Alice (hr_id = 1)

WITH today_range AS (
  SELECT 
    TIMESTAMP(CURRENT_DATE) AS start_date,
    TIMESTAMP(DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY)) AS end_date
),
accessible_reminders AS (
  SELECT entity_id
  FROM access
  WHERE hr_id = 1
    AND entity_type = 'reminder'
    AND right_code = 'Read'
)

SELECT 
  r.id AS reminder_id,
  r.remdate,
  r.candidate_id,
  COALESCE(c.full_name, 'Невідомо') AS full_name,
  COALESCE(r.note, '') AS note
FROM reminders r
JOIN today_range tr ON r.remdate >= tr.start_date AND r.remdate < tr.end_date
JOIN accessible_reminders ar ON r.id = ar.entity_id
LEFT JOIN candidates c ON r.candidate_id = c.id
ORDER BY r.remdate;
