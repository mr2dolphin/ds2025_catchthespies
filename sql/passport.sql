-- Запрос ищет пассажиров с одним и тем же паспортом, но с разными
-- фамилиями, отчествами или именами. Похожесть имен оценивается
-- с помощью расстояния Левенштейна.

WITH parsed AS (
    SELECT
        id,
        passport,
        full_name,
        -- Фамилия = 1-е слово
        SPLIT_PART(full_name, ' ', 1) AS surname,
        -- Имя = 2-е слово
        SPLIT_PART(full_name, ' ', 2) AS given_name,
        -- Отчество = всё, начиная с 3-го слова (объединённое)
        -- TRIM убирает лишние пробелы на концах строки
        -- STRING_TO_ARRAY преобразует строку в массив и мы берем срез с третьего элемента и до конца
        ARRAY_TO_STRING((STRING_TO_ARRAY(TRIM(full_name), ' '))[3:], ' ') AS patronymic
    FROM flight_data
    WHERE
        passport IS NOT NULL
        AND full_name IS NOT NULL
        AND TRIM(full_name) <> '' -- имя не пустое
		-- CARDINALITY возвращает количество элементов в массиве
        AND CARDINALITY(STRING_TO_ARRAY(TRIM(full_name), ' ')) >= 3
),
-- Создаем пары записей, которые относятся к одному паспорту, но имеют разные id 
pairs AS (
    SELECT
        p1.id AS id1,
        p2.id AS id2,
        p1.passport,
        p1.surname AS s1,
        p2.surname AS s2,
        p1.given_name AS g1,
        p2.given_name AS g2,
        p1.patronymic AS pat1,
        p2.patronymic AS pat2,
        levenshtein(p1.surname, p2.surname) AS surname_dist,
        levenshtein(p1.given_name, p2.given_name) AS given_name_dist,
        UPPER(LEFT(p1.patronymic, 1)) AS pat_initial1, -- берем левый символ строки и приводим его к заглавному
        UPPER(LEFT(p2.patronymic, 1)) AS pat_initial2
    FROM parsed p1
    JOIN parsed p2 -- соединяем parsed саму с собой
        ON p1.passport = p2.passport
        AND p1.id < p2.id  -- избегаем дублей
)
SELECT
    passport,
    surname_dist,
    given_name_dist,
    pat_initial1,
    pat_initial2,
    s1 AS surname1,
    s2 AS surname2,
    g1 AS given_name1,
    g2 AS given_name2,
    pat1 AS patronymic1,
    pat2 AS patronymic2,
    (SELECT full_name FROM flight_data WHERE id = id1) AS full_name1,
    (SELECT full_name FROM flight_data WHERE id = id2) AS full_name2
FROM pairs
WHERE
    surname_dist > 3
    OR given_name_dist > 3
    OR pat_initial1 <> pat_initial2  -- разные инициалы отчества
ORDER BY
    surname_dist DESC,
    given_name_dist DESC;
