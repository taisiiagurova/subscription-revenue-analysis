WITH metrics
AS (SELECT payment_month
		,sum(monthly_revenue) AS mrr
		,lag(sum(monthly_revenue)) OVER (ORDER BY payment_month) AS prev_mrr
		,sum(new_mrr) AS new_mrr
		,lag(sum(churned_revenue)) OVER (ORDER BY payment_month) AS churn_mrr
		,sum(resurrected_users_revenue) AS resur_mrr
		,sum(expansion_mrr) AS exp_mrr
		,sum(contraction_mrr) AS contr_mrr
		,count(DISTINCT user_id) AS paid_users
		,lag(count(DISTINCT user_id)) OVER (ORDER BY payment_month) AS prev_paid_u
		,sum(new_user_flag) AS new_u
		,sum(CASE 
				WHEN resurrected_users_revenue > 0
				THEN 1
			END) AS resur_u
		,lag(sum(CASE
				WHEN churned_revenue > 0
				THEN 1
			END)) 
			OVER (ORDER BY payment_month) AS churn_u
	FROM public.v_users_month
	GROUP BY 1
	)
SELECT payment_month
	,values_w.*
FROM metrics 
CROSS JOIN LATERAL (VALUES 
		('MRR',  'Previous MRR',        1,  prev_mrr,      0,                               prev_mrr,     'total'),
		('MRR',  'New MRR',             2,  new_mrr,       prev_mrr,                        new_mrr,      'pos'),
		('MRR',  'Resurrected MRR',     3,  resur_mrr,     prev_mrr + new_mrr,              resur_mrr,    'pos'),
		('MRR',  'Expansion MRR',       4,  exp_mrr,       prev_mrr + new_mrr + resur_mrr,  exp_mrr,      'pos'),
		('MRR',  'Contraction MRR',     5,  contr_mrr,     mrr + churn_mrr,                -contr_mrr,    'neg'),
		('MRR',  'Churned MRR',         6, -churn_mrr,     mrr,                             churn_mrr,    'neg'),
		('MRR',  'Current MRR',         7,  mrr,           0,                               mrr,          'total'),
		('Users','Previous Paid users', 1,  prev_paid_u,   0,                               prev_paid_u,  'total'),
		('Users','New users',           2,  new_u,         prev_paid_u,                     new_u,        'pos'),
		('Users','Resurrected users',   3,  resur_u,       prev_paid_u + new_u,             resur_u,      'pos'),
		('Users','Churned users',       4, -churn_u,       paid_users,                      churn_u,      'neg'),
		('Users','Current Paid users',  5,  paid_users,    0,                               paid_users,   'total')
	)
	AS values_w(
	metric
	,component
	,step
	,value
	,bar_start
	,bar_size
	,kind
	);