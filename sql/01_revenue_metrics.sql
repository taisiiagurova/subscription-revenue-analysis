CREATE VIEW public.v_users_month AS
WITH monthly_revenue
AS (SELECT user_id
		,date_trunc('month', payment_date)::date AS payment_month
		,sum(revenue_amount_usd) AS monthly_revenue
	FROM project.games_payments
	GROUP BY user_id, payment_month
	)
,payment_history
AS (SELECT user_id
		,payment_month
		,monthly_revenue
		,max(payment_month) OVER () AS last_observed_month
		,lead(payment_month) OVER (PARTITION BY user_id ORDER BY payment_month) AS next_payment_month
		,lag(payment_month) OVER (PARTITION BY user_id ORDER BY payment_month) AS prev_payment_month
		,lag(monthly_revenue) OVER (PARTITION BY user_id ORDER BY payment_month) AS prev_monthly_revenue
	FROM monthly_revenue	
	)
,revenue_metrics
AS (SELECT user_id
		,payment_month
		,monthly_revenue
		,CASE 
			WHEN prev_payment_month IS NULL 
			THEN 1
			ELSE 0
		END AS new_user_flag
		,CASE 
			WHEN prev_payment_month IS NULL
			THEN monthly_revenue
			ELSE 0
		END AS new_mrr
		,CASE
			WHEN (
				next_payment_month IS NULL 
				AND 
				payment_month < last_observed_month
				)
				OR (
				next_payment_month != (payment_month + INTERVAL '1 month') 
				)
				THEN (payment_month + INTERVAL '1 month')::date 
		END AS churned_month
		,CASE 
			WHEN (
				next_payment_month IS NULL 
				AND 
				payment_month < last_observed_month
				)
				OR (
				next_payment_month != (payment_month + INTERVAL '1 month') 
				)
				THEN monthly_revenue  
				ELSE 0
		END AS churned_revenue
		,CASE
    		WHEN prev_payment_month < (payment_month - INTERVAL '1 month')
    		THEN monthly_revenue
    		ELSE 0
		END AS resurrected_users_revenue
		,CASE 
			WHEN prev_payment_month = (payment_month - INTERVAL '1 month')
			AND monthly_revenue > prev_monthly_revenue 
			THEN (monthly_revenue - prev_monthly_revenue)
			ELSE 0
		END AS expansion_mrr
		,CASE 
			WHEN prev_payment_month = (payment_month - INTERVAL '1 month')
			AND monthly_revenue < prev_monthly_revenue 
			THEN (monthly_revenue - prev_monthly_revenue)
			ELSE 0
		END AS contraction_mrr
		FROM payment_history
		)
SELECT a.user_id
	,payment_month
	,monthly_revenue
	,new_user_flag
	,new_mrr
	,churned_month
	,churned_revenue
	,resurrected_users_revenue
	,expansion_mrr
	,contraction_mrr
	,game_name
	,language
	,has_older_device_model
	,age	
FROM revenue_metrics a
LEFT JOIN project.games_paid_users b ON a.user_id = b.user_id;
