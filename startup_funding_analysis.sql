USE startup_project;

SELECT city, COUNT(*) AS deals
FROM funding_raw
GROUP BY city
ORDER BY deals DESC;
USE startup_project;

CREATE OR REPLACE VIEW funding_city AS
SELECT *,
  CASE TRIM(SUBSTRING_INDEX(city, 'xa0', -1))
    WHEN 'Bangalore' THEN 'Bengaluru'
    WHEN 'Gurgaon' THEN 'Gurugram'
    WHEN 'Delhi' THEN 'New Delhi'
    ELSE TRIM(SUBSTRING_INDEX(city, 'xa0', -1))
  END AS clean_city
FROM funding_raw;

SELECT clean_city, COUNT(*) AS deals
FROM funding_city
GROUP BY clean_city
ORDER BY deals DESC;

CREATE OR REPLACE VIEW funding_clean AS
SELECT *,
  CASE WHEN funding_date LIKE '%/015' THEN 2015
       ELSE CAST(RIGHT(funding_date, 4) AS UNSIGNED)
  END AS funding_year
FROM funding_city;

WITH yearly AS (
  SELECT funding_year, COUNT(*) AS deals
  FROM funding_clean
  GROUP BY funding_year
)
SELECT funding_year, deals,
  deals - LAG(deals) OVER (ORDER BY funding_year) AS change_from_last_year
FROM yearly
ORDER BY funding_year;

CREATE OR REPLACE VIEW funding_final AS
WITH a AS (
  SELECT *,
    REPLACE(REPLACE(TRIM(SUBSTRING_INDEX(amount_usd, 'xa0', -1)), ',', ''), '+', '') AS amt
  FROM funding_clean
)
SELECT *,
  CASE
    WHEN startup_name = 'Rapido Bike Taxi' AND funding_date = '27/08/2019' THEN 54900000
    WHEN amt REGEXP '^[0-9]+([.][0-9]+)?$' THEN CAST(amt AS DECIMAL(15,2))
  END AS amount_clean
FROM a;

SELECT COUNT(*) AS all_deals,
       COUNT(amount_clean) AS deals_with_amount
FROM funding_final;

WITH totals AS (
  SELECT funding_year, startup_name, SUM(amount_clean) AS total_usd
  FROM funding_final
  WHERE amount_clean IS NOT NULL
  GROUP BY funding_year, startup_name
),
ranked AS (
  SELECT *,
    DENSE_RANK() OVER (PARTITION BY funding_year ORDER BY total_usd DESC) AS rnk
  FROM totals
)
SELECT funding_year, rnk, startup_name,
       ROUND(total_usd / 1000000, 1) AS total_million_usd
FROM ranked
WHERE rnk <= 3
ORDER BY funding_year, rnk;

CREATE OR REPLACE VIEW funding_named AS
SELECT *,
  CASE
    WHEN startup_name IN ('Ola', 'Ola Cabs', 'Olacabs') THEN 'Ola'
    WHEN startup_name IN ('Flipkart', 'Flipkart.com') THEN 'Flipkart'
    WHEN startup_name IN ('OYO Rooms', 'Oyo', 'Oyo Rooms', 'OyoRooms', 'Oyorooms') THEN 'OYO'
    ELSE startup_name
  END AS clean_name
FROM funding_final;
WITH totals AS (
  SELECT funding_year, clean_name, SUM(amount_clean) AS total_usd
  FROM funding_named
  WHERE amount_clean IS NOT NULL
  GROUP BY funding_year, clean_name
),
ranked AS (
  SELECT *,
    DENSE_RANK() OVER (PARTITION BY funding_year ORDER BY total_usd DESC) AS rnk
  FROM totals
)
SELECT funding_year, rnk, clean_name,
       ROUND(total_usd / 1000000, 1) AS total_million_usd
FROM ranked
WHERE rnk <= 3
ORDER BY funding_year, rnk;

SELECT clean_city,
       COUNT(*) AS deals,
       ROUND(SUM(amount_clean) / 1000000, 1) AS total_million_usd,
       ROUND(100 * SUM(amount_clean) / SUM(SUM(amount_clean)) OVER (), 1) AS share_pct
FROM funding_named
WHERE clean_city IS NOT NULL
GROUP BY clean_city
ORDER BY SUM(amount_clean) DESC
LIMIT 5;

WITH totals AS (
  SELECT clean_name, SUM(amount_clean) AS total_usd
  FROM funding_named
  WHERE amount_clean IS NOT NULL
  GROUP BY clean_name
),
ranked AS (
  SELECT clean_name, total_usd,
    ROW_NUMBER() OVER (ORDER BY total_usd DESC) AS rn,
    SUM(total_usd) OVER (ORDER BY total_usd DESC, clean_name) AS running_total,
    SUM(total_usd) OVER () AS grand_total
  FROM totals
)
SELECT rn, clean_name,
       ROUND(total_usd / 1000000, 1) AS total_million_usd,
       ROUND(100 * running_total / grand_total, 1) AS cumulative_pct
FROM ranked
WHERE rn <= 10
ORDER BY rn;