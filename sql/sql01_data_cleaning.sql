CREATE TABLE clean_policies
SELECT 
    insured_id,
    year,
    policy_type,
    bonus_score,
    driver_age,
    age_driving_licence::int AS licence_issue_age,
    -- Рассчитываем реальный водительский стаж в годах
    (driver_age - age_driving_licence::int) AS driving_experience,
    vehicle_brand,
    power_to_weight_ratio,
    municipality_type,
    circulation_area,
    total_claims,
    liability_claims,
    total_exposure,
    liability_exposure,
    total_incurred,
    liability_incurred,
    -- Распределение под возростные когорты
    CASE 
        WHEN driver_age < 25 THEN '1. До 25 лет'
        WHEN driver_age BETWEEN 25 AND 34 THEN '2. 25–34 года'
        WHEN driver_age BETWEEN 35 AND 49 THEN '3. 35–49 лет'
        ELSE '4. 50+ лет'
    END AS age_group,
    -- Нарезаем когорты по стажу
    CASE 
        WHEN (driver_age - age_driving_licence::int) < 3 THEN '1. Менее 3 лет'
        WHEN (driver_age - age_driving_licence::int) BETWEEN 3 AND 9 THEN '2. 3–9 лет'
        ELSE '3. 10+ лет'
    END AS exp_group
FROM motor_insurance_dataset
WHERE 
    -- 1. Оставляем только числовые значения возраста получения прав
    age_driving_licence ~ '^[0-9]+$'
    -- 2. Отсекаем нули и невозможный возраст получения прав
    AND age_driving_licence::int >= 18
    -- 3. Логическая проверка: стаж не может быть отрицательным (возраст >= возраста получения прав)
    AND driver_age >= age_driving_licence::int
    -- 4. Отсекаем нулевую и пустую экспозицию по ответственности
    AND liability_exposure > 0