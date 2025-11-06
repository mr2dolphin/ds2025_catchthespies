-- Запрос ищет номера карт лояльности в правильном формате, которые использовались
-- более чем с одним уникальным паспортом.

SELECT
    card_number,
    COUNT(DISTINCT passport) AS distinct_passports, -- считаем количество уникальных паспортов
    ARRAY_AGG(DISTINCT passport ORDER BY passport) AS passport_list -- запоминаем эти паспорта
FROM flight_data
WHERE
    passport IS NOT NULL
    AND card_number IS NOT NULL
    AND card_number ~ '^[A-Z]{2} [0-9]+$' -- фильтруем только валидные номера карт
GROUP BY card_number
HAVING COUNT(DISTINCT passport) > 1 -- выбираем только те группы, в которых больше одного паспорта
ORDER BY distinct_passports DESC;
