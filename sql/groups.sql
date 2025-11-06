-- Ищет часто летающих друг с другом пассажиров

WITH flight_groups AS (
    SELECT
        flight_number,
        date,
        departure_airport,
        arrival_airport,
        passport
    FROM flight_data
    WHERE passport IS NOT NULL AND passport != ''
),
pairs AS (
    SELECT
        f1.passport AS passport1,
        f2.passport AS passport2,
        f1.flight_number,
        f1.date,
        f1.departure_airport,
        f1.arrival_airport
    FROM flight_groups f1
    JOIN flight_groups f2
        ON f1.flight_number = f2.flight_number
        AND f1.date = f2.date
        AND f1.departure_airport = f2.departure_airport
        AND f1.arrival_airport = f2.arrival_airport
        AND f1.passport < f2.passport  -- избегаем дублей (A,B и B,A)
)
SELECT
    passport1,
    passport2,
    COUNT(*) AS shared_flights
FROM pairs
GROUP BY passport1, passport2
HAVING COUNT(*) >= 2  -- летали вместе как минимум 2 раза
ORDER BY shared_flights DESC;
