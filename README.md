# Subscription Revenue & Customer Retention Analysis

An analysis of gaming payment activity, monthly revenue drivers, paying user retention, and differences across customer segments.

**Tools:** SQL (PostgreSQL), Tableau  
**Data:** Payment records and user attributes provided as part of a data analytics course, March–December 2022.

[View the interactive dashboard](https://public.tableau.com/app/profile/taisiia.gurova/viz/FINAL_PROJECT_1_5/Dashboard35)

[![Dashboard](images/dashboard.png)](https://public.tableau.com/app/profile/taisiia.gurova/viz/FINAL_PROJECT_1_5/Dashboard35)

## Methodology

I aggregated payments at the user-month level and used window functions to compare activity across calendar months. This allowed me to identify new and reactivated users, detect gaps in payment activity, and calculate expansion, contraction, and churned revenue. I joined user attributes for segment analysis and saved the result as a PostgreSQL view.

For the waterfall charts, I needed monthly change components. Lost revenue was stored against the last payment month, whereas churn belonged to the following month. I aligned these periods with window functions and reshaped the monthly metrics from wide to long format using CROSS JOIN LATERAL and VALUES. I calculated bar positions, sizes, and categories in SQL to simplify visualization in Tableau.

## Key Findings

- **Growth can mask retention problems.** In August, MRR rose 12.2% as paying users increased 13.8%, despite lower ARPPU (-1.4%) and higher churn (+8.5 percentage points).
- **November marked a reversal.** MRR fell 9.8%, and 71 users stopped paying, compared with 60 new or reactivated users. Retention fell in six of the seven March–September cohorts compared with October. Besides natural cohort aging, possible explanations include seasonal disengagement, changes in game content, or payment issues. Returning payers also outnumbered new ones (33 vs. 27).
- **Cohort performance varied.** September retained 79% of users in month 1 versus 59% for October. By month 3, May's cumulative LTV reached $147 compared with August's $116. Acquisition channels and promotional offers may help explain the differences.
- **Revenue per active cohort member.** In May's cohort, cumulative LTV rose from $39 to $72 despite month 1 retention of 65%, implying roughly $51 of revenue per paying cohort member in that month. This may reflect additional purchases, higher-priced plans, or higher-spending users being more likely to remain active.
- **Revenue concentration.** Game 3 generated 99.5% of revenue. High churn in Games 1 and 2 raises questions about their monetization and viability, but user counts and costs are needed to assess viability.
- **Customer segments.** Users aged 18–24 generated 52.8% of revenue. The English-language segment contributed only 4% but had the highest average monthly ARPPU ($89) and the lowest churn (17%), making it worth investigating acquisition opportunities. Newer-device users had higher ARPPU ($46 vs. $38), but similar churn, suggesting no obvious retention disadvantage for older devices.

## Data Notes

Monthly payment revenue is used as a proxy for MRR. New users are identified by their first observed payment, including all users in the first month. Churn is inferred from payment gaps; churn beyond the observed period is unknown. Cohort retention measures paying activity, allowing returning users to be counted again. Cumulative cohort LTV is observed revenue per original cohort member, not a prediction of future value or profitability.
