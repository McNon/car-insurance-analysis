SELECT 
    age_group AS "Возрастная группа",
    exp_group AS "Группа по стажу",
    COUNT(*) AS "Кол-во строк",
    ROUND(SUM(liability_exposure)::numeric, 1) AS "Срок страхования (лет)",
    SUM(liability_claims) AS "Кол-во ДТП",
    -- Главная актуарная метрика: Частота ДТП на 1 год страхования
    ROUND((SUM(liability_claims) / SUM(liability_exposure))::numeric, 4) AS "Частота ДТП",
    -- Доля убыточных полисов (где было хотя бы 1 ДТП)
    ROUND((COUNT(CASE WHEN liability_claims > 0 THEN 1 END)::numeric / COUNT(*) * 100), 2) AS "Доля убыточных (%)"
FROM clean_policies
GROUP BY age_group, exp_group
ORDER BY age_group, exp_group