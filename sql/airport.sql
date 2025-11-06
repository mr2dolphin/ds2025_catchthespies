-- Запрос ищет паспорта, которые летали из города A -> B и потом еще
-- раз из A -> B без обратного перелета из B -> A

SELECT DISTINCT
    f1.passport,
    f1.departure_airport AS from_airport,
    f1.arrival_airport AS to_airport,
    f1.date AS first_flight_date,
    f2.date AS second_flight_date
FROM flight_data f1
JOIN flight_data f2
    ON f1.passport = f2.passport
    AND f1.departure_airport = f2.departure_airport
    AND f1.arrival_airport = f2.arrival_airport
    AND f1.date < f2.date  -- f1 — первый полёт, f2 — более поздний
WHERE f1.passport IS NOT NULL
  AND NOT EXISTS (
      -- Проверяем, что НЕ было обратного рейса между f1 и f2
      SELECT 1
      FROM flight_data f_back
      WHERE f_back.passport = f1.passport
        AND f_back.departure_airport = f1.arrival_airport   -- из B
        AND f_back.arrival_airport = f1.departure_airport   -- в A
        AND f_back.date > f1.date
        AND f_back.date < f2.date
  )
ORDER BY f1.passport, f1.date;
