-- 1. Какие бренды автомобилей представлены в базе и из каких они стран?
SELECT
    name,
    country
FROM brands;


-- 2. Какие модели производились дольше всего (по длительности выпуска)?
SELECT
    name AS model_name,
    year_start,
    year_end,
    (year_end - year_start) AS production_years
FROM models
WHERE year_start IS NOT NULL
  AND year_end IS NOT NULL
ORDER BY production_years DESC
LIMIT 3;


-- 3. Какой бренд имеет наибольшее количество моделей?
SELECT
    b.name AS brand_name,
    COUNT(m.id) AS models_count
FROM brands b
JOIN models m ON m.brand_id = b.id
GROUP BY b.name
ORDER BY models_count DESC
LIMIT 1;


-- 4. Какие типы кузова (body_type) встречаются чаще всего?
SELECT
    body_type,
    COUNT(*) AS body_type_count
FROM models
GROUP BY body_type
ORDER BY body_type_count DESC
LIMIT 1;


-- 5. Какая средняя мощность (horsepower) по каждому типу двигателя?
SELECT
    engine_type,
    AVG(horsepower) AS avg_horsepower
FROM cars
GROUP BY engine_type
ORDER BY avg_horsepower DESC;


-- 6. Какие автомобили имеют наибольшую цену (price_usd) и какому бренду они принадлежат?
SELECT
    b.name AS brand_name,
    m.name AS model_name,
    MAX(c.price_usd) AS max_price_usd
FROM cars c
JOIN models m ON c.model_id = m.id
JOIN brands b ON b.id = m.brand_id
GROUP BY b.name, m.name
ORDER BY max_price_usd DESC
LIMIT 3;


-- 7. В какой стране продали больше всего машин (по количеству штук)?
SELECT
    country,
    SUM(quantity) AS total_quantity
FROM sales
GROUP BY country
ORDER BY total_quantity DESC
LIMIT 1;


-- 8. Общая выручка продаж по каждому бренду и по каждой стране
SELECT
    s.country,
    b.name AS brand_name,
    SUM(s.total_revenue) AS total_revenue
FROM sales s
JOIN cars c   ON c.id = s.car_id
JOIN models m ON m.id = c.model_id
JOIN brands b ON b.id = m.brand_id
GROUP BY s.country, b.name
ORDER BY s.country, total_revenue DESC;


-- 10. Динамика выручки по месяцам: рост / спад относительно предыдущего месяца
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', sale_date) AS month,
        SUM(total_revenue) AS revenue
    FROM sales
    GROUP BY DATE_TRUNC('month', sale_date)
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    CASE
        WHEN LAG(revenue) OVER (ORDER BY month) IS NULL THEN '-'
        WHEN revenue > LAG(revenue) OVER (ORDER BY month) THEN 'Рост'
        WHEN revenue < LAG(revenue) OVER (ORDER BY month) THEN 'Спад'
        ELSE 'Без изменений'
    END AS trend
FROM monthly_revenue
ORDER BY month;


-- 11. Какая модель продавалась в наибольшем количестве экземпляров?
WITH total_sales AS (
    SELECT
        m.name AS model_name,
        SUM(s.quantity) AS total_quantity
    FROM models m
    JOIN cars c  ON c.model_id = m.id
    JOIN sales s ON s.car_id = c.id
    GROUP BY m.name
)
SELECT
    model_name,
    total_quantity
FROM total_sales
WHERE total_quantity = (SELECT MAX(total_quantity) FROM total_sales);


-- 12. Какой бренд принес самую большую суммарную прибыль (выручку)?
SELECT
    b.name AS brand_name,
    SUM(s.total_revenue) AS total_revenue
FROM sales s
JOIN cars c   ON s.car_id = c.id
JOIN models m ON c.model_id = m.id
JOIN brands b ON m.brand_id = b.id
GROUP BY b.name
ORDER BY total_revenue DESC
LIMIT 1;


-- 13. Есть ли зависимость между мощностью (horsepower) и ценой (price_usd)?
SELECT
    CASE
        WHEN horsepower < 150 THEN 'до 150 лс'
        WHEN horsepower < 250 THEN '150–249 лс'
        WHEN horsepower < 300 THEN '250–299 лс'
        WHEN horsepower < 400 THEN '300–399 лс'
        ELSE '400+ лс'
    END AS horsepower_range,
    ROUND(AVG(price_usd), 2) AS avg_price_usd,
    COUNT(*) AS cars_count
FROM cars
GROUP BY horsepower_range
ORDER BY MIN(horsepower);


-- 14. Какие дилеры совершили наибольшее количество продаж (по количеству штук) и в каких странах они находятся?
WITH dealer_totals AS (
    SELECT
        dealer_id,
        SUM(quantity) AS total_quantity
    FROM sales
    GROUP BY dealer_id
),
max_values AS (
    SELECT MAX(total_quantity) AS max_quantity
    FROM dealer_totals
)
SELECT
    d.country,
    d.name AS dealer_name,
    dt.total_quantity
FROM dealer_totals dt
JOIN dealers d   ON d.id = dt.dealer_id
JOIN max_values mv ON mv.max_quantity = dt.total_quantity;


-- 15. В каком городе было зафиксировано больше всего продаж (по количеству сделок)?
SELECT
    d.city,
    d.name AS dealer_name,
    COUNT(*) AS sales_transactions
FROM dealers d
JOIN sales s ON s.dealer_id = d.id
GROUP BY d.city, d.name
ORDER BY sales_transactions DESC
LIMIT 1;


-- 16. Какие модели автомобилей продавались в нескольких странах?
SELECT
    m.name AS model_name,
    b.name AS brand_name,
    COUNT(DISTINCT s.country) AS countries_count
FROM models m
JOIN brands b ON b.id = m.brand_id
JOIN cars c   ON c.model_id = m.id
JOIN sales s  ON s.car_id = c.id
GROUP BY m.id, m.name, b.name
HAVING COUNT(DISTINCT s.country) > 1
ORDER BY countries_count DESC;


-- 17. Какой тип трансмиссии встречается чаще всего среди ПРОДАННЫХ автомобилей?
SELECT
    c.transmission,
    SUM(s.quantity) AS total_quantity_sold
FROM sales s
JOIN cars c ON c.id = s.car_id
GROUP BY c.transmission
ORDER BY total_quantity_sold DESC
LIMIT 1;