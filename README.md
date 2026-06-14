# FinTrack — Personal Finance & Budget Analysis
A comprehensive spending behaviour analysis of 75,000 transactions from 5,000 test users to identify savings patterns, budgetary pressures, and overspending trends to inform FinTrack's in-app product recommendations and alert features.

![Project Status](https://img.shields.io/badge/Status-Complete-brightgreen)
![Tool](https://img.shields.io/badge/Tool-Python-blue)
![Tool](https://img.shields.io/badge/Tool-MySQL-orange)
![Tool](https://img.shields.io/badge/Tool-Excel-brightgreen)
![Tool](https://img.shields.io/badge/Tool-Power%20BI-yellow)

## Project Overview

This project analyzes 75,000 financial transactions from 5,000 test users of FinTrack, a Nigerian fintech startup building a personal finance app. The analysis investigates spending patterns, savings behaviour, bank platform usage, and budgetary pressures across income and expense categories. Total income across the dataset is ₦4.41 billion against ₦3.66 billion in expenses, yielding a net savings position of ₦741.9 million and an overall savings rate of 16.84%. A critical finding is that 99.7% of users overspent their income in more than three months.


## Business Problem

FinTrack's product team needs to understand the spending and savings behaviour of its test user base before launching the app. The findings will directly inform in-app budget recommendations, overspend alert features, and marketing segmentation strategies.

## Objectives

- [x] Aggregate and analyze financial transaction data across users and time periods
- [x] Separate income and expense records and compute net savings per user per month
- [x] Build a multi-user SQL financial database with 11 meaningful business queries
- [x] Create a personal budget model in Excel using the 50/30/20 rule
- [x] Design a consumer-facing finance dashboard in Power BI with a DAX savings rate measure

## Dataset Description

| Feature | Details |
|---|---|
| **Size** | 75,000 rows × 14 columns |
| **Time Period** | 2021 – 2023 |
| **Format** | .csv |
| **Key Columns** | transaction_id, user_id, transaction_date, transaction_type, category, amount_ngn, payment_method, bank, savings_goal_met, budget_category, notes |

> **Note:** This dataset is synthetic and was purpose-built for the IDA/3MTT Data Analysis Bootcamp capstone project.

## Tools Used

- **Python (Jupyter Lab)** — Data loading, income/expense separation, net savings computation per user per month, over-spender flagging, and 10 visualizations using pandas, numpy, matplotlib, and seaborn
- **MySQL** — 11 financial queries including cumulative spending using SUM() OVER(), top 10% spender identification using NTILE() with chained CTEs, and savings rate calculation per user
- **Microsoft Excel** — Pivot tables for monthly income/expense trends and category breakdowns, a dynamic 50/30/20 budget model, SUMIF-based savings rate formula, and a KPI sheet
- **Power BI** — Interactive dashboard with KPI cards, DAX savings rate measure, donut chart, line chart, bar charts, user-level table with conditional formatting, and five slicers


## Key Findings

1. **Income consistently exceeds expenses at the aggregate level** — Monthly income outpaced expenses across the entire 2021–2023 period, with one brief reversal in mid-2023. Overall savings rate is 16.84% with net savings of ₦741.9 million.
2. **Savings is the single largest spending category** — Savings accounts for 8.9% of total transactions, narrowly ahead of Utilities (8.8%). Entertainment, Airtime/Data, and Clothing each contribute 8.4%, indicating a broadly distributed spending profile rather than one dominant category.
3. **Overspending is effectively universal at the individual level** — 4,983 out of 5,000 users (99.7%) exceeded their income in more than three months, reframing overspending as a systemic challenge rather than a minority behaviour.
4. **Three banks dominate transaction activity** — GTBank, UBA, and FirstBank account for the highest transaction volumes, making them priority targets for open banking integration and payment optimisation partnerships.
5. **The 50/30/20 model reveals structural budget deviations** — Mapping actual category spending against the 50/30/20 framework reveals meaningful deviations across needs and wants categories, providing a practical foundation for FinTrack's in-app budget recommendation engine.

![Dashboard](Images/Dashboard.png)

## Recommendations

1. **Deploy universal budget alerts as a default-on feature** — With 99.7% of users overspending in more than three months, budget alerts should be enabled for all users by default rather than positioned as an opt-in tool.
2. **Introduce a mid-year financial health check notification** — The mid-2023 income-expense reversal suggests periodic stress points. A proactive in-app notification during historically high-expense months can help users course-correct before deficits deepen.
3. **Personalise budget recommendations by spending profile** — The near-uniform category distribution means generic advice is insufficient. The app should deliver category-specific nudges tailored to each user's actual spending behaviour.
4. **Prioritise GTBank, UBA, and FirstBank for open banking integration** — These three banks cover the largest transaction share. Early integration maximises feature adoption and data completeness at launch.
5. **Embed the 50/30/20 model as an onboarding tool** — New users should be guided through a simple income input that generates an instant personalised budget breakdown, reducing friction and setting clear financial expectations from the first session.

