
-- CREATING TABLE
```sql
CREATE TABLE tesing_experiment (
campaign_name VARCHAR(50),
email_variant VARCHAR(5),
user_id VARCHAR(20),
send_time TIMESTAMP,
open INT,
click INT,
conversion INT,
revenue FLOAT
)
```

```sql
SELECT * FROM tesing_experiment 
```

-- checking the columns of the table
```sql
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'tesing_experiment';
```

-- lets look at the email variants with measurements
```sql
SELECT 
      email_variant,
      COUNT(*) As total_users,
      SUM(revenue) AS total_revenue,
      SUM(open) AS total_opens,
      SUM(click) AS total_clicks,
      SUM(conversion) AS total_conversions
FROM tesing_experiment
GROUP BY 1
ORDER BY 3 DESC
```

-- What is the scope of our experiment?
-- Variant A and Variant B (email versions). 
-- We want to know: which one really makes people act (open, click, buy)?”

-- MERTCIS TO TRACK
-- Open Rate = total_opens / total_users
-- Click-Through Rate (CTR) = total_clicks / total_users
-- Conversion Rate = total_conversions / total_users
-- Revenue Per User (RPU) = total_revenue / total_users

-- N/B : Our data was already cleaned in Excel before importing it to Postgres

-- Calculating the metrics
-- a) Open Rate
```sql
SELECT
      email_variant,
      COUNT(*) AS total_users,
      SUM(open) AS total_opened,
      ROUND(SUM(open)::DECIMAL / COUNT(*) * 100, 2) AS open_rate_percentage
FROM tesing_experiment
GROUP BY 1
ORDER BY 4 DESC
```

-- b) Click-Through Rate (CTR)
```sql
SELECT
        email_variant,
        COUNT(*) AS total_users,
        SUM(click) AS total_clicks,
        ROUND(SUM(click)::DECIMAL / COUNT(*) * 100, 2) AS click_through_rate_percentage
FROM tesing_experiment
GROUP BY 1
ORDER BY 4 DESC
```


-- c) Conversion Rate
```sql
SELECT
        email_variant,
        COUNT(*) AS total_users,
        SUM(conversion) AS total_conversions,
        ROUND(SUM(conversion)::DECIMAL / COUNT(*) * 100, 2) AS conversion_rate_percentage
FROM tesing_experiment
GROUP BY 1
ORDER BY 4 DESC
```

-- d) Revenue Per User (RPU)
```sql
SELECT
        email_variant,
        COUNT(*) AS total_users,
        ROUND(SUM(revenue)::integer,2) AS total_revenue,
        ROUND(SUM(revenue)::DECIMAL / COUNT(*) , 2) AS revenue_per_user
FROM tesing_experiment
GROUP BY 1
ORDER BY 4 DESC
```

-- Calculating correlation between open, click, conversion and revenue
```sql
SELECT
         CORR(open, revenue) AS corr_open_revenue,
         CORR(click, revenue) AS corr_click_revenue,
         CORR(conversion, revenue) AS corr_conversion_revenue
FROM tesing_experiment;
```

-- The correlation values range from -1 to 1. 
-- A value close to 1 indicates a strong positive correlation, meaning that as one variable increases, the other tends to increase as well. 
-- A value close to -1 indicates a strong negative correlation, meaning that as one variable increases, the other tends to decrease. 
-- A value around 0 indicates little to no correlation between the variables.

-- Lets run a statistical test (chi-square for proportions, t-test for means).
