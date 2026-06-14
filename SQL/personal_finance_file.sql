CREATE DATABASE IF NOT EXISTS fintrack;
USE fintrack;

CREATE TABLE IF NOT EXISTS transactions (
  transaction_id VARCHAR(50),
  user_id VARCHAR(50),
  transaction_date DATE,
  month VARCHAR(20),
  year INT,
  transaction_type VARCHAR(50),
  category VARCHAR(50),
  amount_ngn DECIMAL(15, 2),
  description VARCHAR(250),
  payment_method VARCHAR(50),
  bank VARCHAR(50),
  savings_goal_met VARCHAR(50),
  budget_category VARCHAR(50),
  notes VARCHAR(250)
  );
  
  -- The datasets was copied to "C:\ProgramData\MySQL\MySQL Server 8.0\Data\fintrack"

LOAD DATA INFILE "personal_finance.csv" 
INTO TABLE transactions
FIELDS terminated by ","
IGNORE 1 LINES;

SELECT count(*)
FROM transactions;

-- Total income vs total expense per user (net position) 
SELECT 
    user_id,
    SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END) AS total_expense,
    SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END) -
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END) AS net_position
FROM transactions
GROUP BY user_id
ORDER BY net_position DESC;

-- Average monthly spending by category
SELECT 
    category,
    ROUND(AVG(monthly_spending), 2) AS avg_monthly_spending
FROM (
    SELECT 
        category,
        YEAR(transaction_date) AS year,
        MONTH(transaction_date) AS month_num,
        SUM(amount_ngn) AS monthly_spending
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY category, YEAR(transaction_date), MONTH(transaction_date)
) AS monthly_agg
GROUP BY category
ORDER BY avg_monthly_spending DESC;


-- Users with a savings rate above 20%
SELECT 
    user_id,
    SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END) AS total_income,
    SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END) AS total_expense,
    ROUND(
        (SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END) -
         SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END)) /
        NULLIF(SUM(CASE WHEN transaction_type = 'Income' THEN amount_ngn ELSE 0 END), 0) * 100
    , 2) AS savings_rate_pct
FROM transactions
GROUP BY user_id
HAVING savings_rate_pct > 20
ORDER BY savings_rate_pct DESC;


-- Top spending category per month using window function
SELECT 
    year,
    month_num,
    category,
    monthly_spending,
    category_rank
FROM (
    SELECT 
        YEAR(transaction_date) AS year,
        MONTH(transaction_date) AS month_num,
        category,
        SUM(amount_ngn) AS monthly_spending,
        RANK() OVER (
            PARTITION BY YEAR(transaction_date), MONTH(transaction_date) 
            ORDER BY SUM(amount_ngn) DESC
        ) AS category_rank
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY YEAR(transaction_date), MONTH(transaction_date), category
) AS ranked
WHERE category_rank = 1
ORDER BY year, month_num;

-- Bank popularity: transaction count and volume by bank
SELECT 
    bank,
    COUNT(transaction_id)            AS transaction_count,
    ROUND(SUM(amount_ngn), 2)        AS total_volume_ngn,
    ROUND(AVG(amount_ngn), 2)        AS avg_transaction_amount,
    ROUND(SUM(amount_ngn) / 
          SUM(SUM(amount_ngn)) OVER() * 100, 2) AS volume_share_pct
FROM transactions
GROUP BY bank
ORDER BY transaction_count DESC;

-- Monthly net savings trend (all users combined)
SELECT 
    YEAR(transaction_date)  AS year,
    MONTH(transaction_date) AS month_num,
    ROUND(SUM(CASE WHEN transaction_type = 'Income'  THEN amount_ngn ELSE 0 END), 2) AS total_income,
    ROUND(SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END), 2) AS total_expense,
    ROUND(
        SUM(CASE WHEN transaction_type = 'Income'  THEN amount_ngn ELSE 0 END) -
        SUM(CASE WHEN transaction_type = 'Expense' THEN amount_ngn ELSE 0 END)
    , 2) AS net_savings
FROM transactions
GROUP BY YEAR(transaction_date), MONTH(transaction_date)
ORDER BY year, month_num;

-- Users who have never saved
SELECT 
    user_id,
    COUNT(transaction_id) AS total_transactions,
    ROUND(SUM(amount_ngn), 2) AS total_spent
FROM transactions
WHERE transaction_type = 'Expense'
AND user_id NOT IN (
    SELECT DISTINCT user_id
    FROM transactions
    WHERE category = 'Savings'
)
GROUP BY user_id
ORDER BY total_spent DESC;

-- Cumulative spending per user ordered by date
SELECT 
    user_id,
    transaction_date,
    category,
    amount_ngn,
    ROUND(SUM(amount_ngn) OVER (
        PARTITION BY user_id 
        ORDER BY transaction_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS cumulative_spending
FROM transactions
WHERE transaction_type = 'Expense'
ORDER BY user_id, transaction_date;

-- Month with highest average expense per user
SELECT 
    month_name,
    month_num,
    ROUND(AVG(monthly_expense), 2) AS avg_expense_per_user
FROM (
    SELECT 
        user_id,
        MONTH(transaction_date)  AS month_num,
        MONTHNAME(transaction_date) AS month_name,
        SUM(amount_ngn) AS monthly_expense
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY user_id, MONTH(transaction_date), MONTHNAME(transaction_date)
) AS monthly_agg
GROUP BY month_num, month_name
ORDER BY avg_expense_per_user DESC;

-- CTE: Identify users in the top 10% of spenders
WITH user_spending AS (
    SELECT 
        user_id,
        ROUND(SUM(amount_ngn), 2) AS total_spending
    FROM transactions
    WHERE transaction_type = 'Expense'
    GROUP BY user_id
),
spending_percentile AS (
    SELECT 
        user_id,
        total_spending,
        NTILE(10) OVER (ORDER BY total_spending DESC) AS spending_decile
    FROM user_spending
)
SELECT 
    user_id,
    total_spending,
    spending_decile
FROM spending_percentile
WHERE spending_decile = 1
ORDER BY total_spending DESC;

