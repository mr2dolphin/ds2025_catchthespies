-- Запрос ищет тех, кто меняет эконом на бизнес класс

SELECT
    passport,
    COUNT(*) AS total_flights,
    ARRAY_AGG(DISTINCT seatclass) AS classes_used
FROM flight_data
WHERE passport IS NOT NULL
  AND passport != '' AND seatclass IS NOT NULL
  AND seatclass IN ('A', 'J', 'P', 'Y')
GROUP BY passport
HAVING
    -- Есть хотя бы один эконом (Y)
    BOOL_OR(seatclass = 'Y')
    -- И хотя бы один "выше эконома" (A, J или P)
    AND BOOL_OR(seatclass IN ('A', 'J', 'P'))
ORDER BY total_flights DESC;
