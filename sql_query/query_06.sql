WITH q1_assets AS (
    SELECT pty_id, nm_tot_aset
    FROM dws_cust_aset_d
    WHERE data_dt = '2026-01-01'
),
q1_transactions AS (
    SELECT pty_id, SUM(buy_cnt) AS total_buy_cnt
    FROM dwd_cust_tran_d
    WHERE data_dt BETWEEN '2026-01-01' AND '2026-03-31'
    GROUP BY pty_id
),
qualified_customers AS (
    SELECT q1.pty_id
    FROM q1_assets q1
    JOIN q1_transactions q2 ON q1.pty_id = q2.pty_id
    WHERE q1.nm_tot_aset > 300000 AND q2.total_buy_cnt > 100000
)
SELECT 
    dp.prdt_type_name,
    COUNT(DISTINCT qc.pty_id) AS customer_count
FROM 
    qualified_customers qc
JOIN 
    dwd_cust_hold_d dh ON qc.pty_id = dh.pty_id
JOIN 
    dim_product dp ON dh.prdt_id = dp.prdt_id
GROUP BY 
    dp.prdt_type_name;