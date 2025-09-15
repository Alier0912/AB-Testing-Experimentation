# AB Testing Experimentation: Email Campaign Analysis

## Project Overview

This project analyzes the effectiveness of two email variants (A and B) in an email marketing campaign using AB testing methodology. 
The goal is to determine which variant drives better user engagement and revenue, guiding future marketing strategies.

----

- CREATING TABLE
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

- checking the columns of the table
```sql
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'tesing_experiment';
```

- lets look at the email variants with measurements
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

*  What is the scope of our experiment?
*  Variant A and Variant B (email versions).
*   We want to know: which one really makes people act (open, click, buy)?”

*MERTCIS TO TRACK*
1.  Open Rate = total_opens / total_users
2.  Click-Through Rate (CTR) = total_clicks / total_users
3.  Conversion Rate = total_conversions / total_users
4.  Revenue Per User (RPU) = total_revenue / total_users

**N/B : Our data was already cleaned in Excel before importing it to Postgres**

*  Calculating the metrics
1.  Open Rate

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

2. Click-Through Rate (CTR)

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


3.  Conversion Rate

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

4.  Revenue Per User (RPU)
   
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

*Calculating correlation between open, click, conversion and revenue*

```sql
SELECT
         CORR(open, revenue) AS corr_open_revenue,
         CORR(click, revenue) AS corr_click_revenue,
         CORR(conversion, revenue) AS corr_conversion_revenue
FROM tesing_experiment;
```

-  The correlation values range from -1 to 1.
-  A value close to 1 indicates a strong positive correlation, meaning that as one variable increases, the other tends to increase as well. 
- A value close to -1 indicates a strong negative correlation, meaning that as one variable increases, the other tends to decrease. 
- A value around 0 indicates little to no correlation between the variables.

- Lets run a statistical test (chi-square for proportions, t-test for means).


## Thought Process

1. **Data Preparation**:  
   - Data was cleaned in Excel to ensure accuracy before importing into PostgreSQL.
   - The dataset includes user interactions (open, click, conversion) and revenue per user.

2. **Metric Selection**:  
   - Key metrics were chosen to measure campaign performance:
     - **Open Rate**: Measures initial engagement.
     - **Click-Through Rate (CTR)**: Indicates interest in the email content.
     - **Conversion Rate**: Tracks successful outcomes (e.g., purchases).
     - **Revenue Per User (RPU)**: Assesses financial impact.

3. **Statistical Analysis**:  
   - Calculated correlations between engagement metrics and revenue.
   - Planned statistical tests (chi-square for proportions, t-test for means) to validate observed differences.

## How to Use

1. **Setup**  
   - Ensure you have PostgreSQL installed.
   - Import the cleaned dataset into your database.

2. **Run Analysis**  
   - Execute the SQL queries in [`ab_testing.session.sql`](ab_testing.session.sql) to:
     - Create the table and inspect data.
     - Calculate metrics for each email variant.
     - Analyze correlations and prepare for statistical testing.

3. **Interpret Results**  
   - Review the output for each metric and correlation.
   - Use statistical test results to confirm significance of observed differences.

## Findings

- **Engagement**:  
  One variant may show higher open and click rates, indicating better subject lines or content relevance.
- **Conversions & Revenue**:  
  The variant with higher conversion rates and RPU is more effective at driving business outcomes.
- **Correlations**:  
  Strong positive correlations between clicks/conversions and revenue suggest that increasing user engagement directly impacts revenue.

## Recommendations

- **Adopt the Winning Variant**:  
  If one variant consistently outperforms the other across key metrics and statistical tests confirm significance, use that variant in future campaigns.
- **Optimize Underperforming Areas**:  
  If open rates are low, consider revising subject lines. If click or conversion rates lag, improve email content and calls-to-action.
- **Continuous Testing**:  
  Regularly run AB tests to adapt to changing user preferences and maximize campaign effectiveness.

## Next Steps

- Implement the recommended variant in upcoming campaigns.
- Explore segmentation (e.g., by user demographics) for more targeted testing.
- Automate data cleaning and analysis for efficiency.

---

For detailed SQL queries and analysis steps, see [`ab_testing.session.sql`](ab_testing.session.sql)
