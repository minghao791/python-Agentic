WITH q1_data AS (
    SELECT 
        a.pty_id,
        d.prdt_name,
        dwd.ccy,
        dwd.buy_cnt,
        dwd.buy_mnt,
        dwd.sell_cnt,
        dwd.sell_mnt,
        dwd.cash_out,
        dwd.tran_out
    FROM 
        ads_cust_info_d a
    JOIN 
        dim_public g ON a.gender_cd = g.code AND g.code_type_id = '500'
    JOIN 
        dim_product d ON a.pty_id IN (
            SELECT pty_id 
            FROM dwd_cust_hold_d 
            WHERE prdt_name LIKE '%比亚迪%' 
              AND data_dt BETWEEN '2026-01-01' AND '2026-03-31'
        )
    JOIN 
        dwd_cust_hold_d dwd ON a.pty_id = dwd.pty_id 
            AND dwd.data_dt BETWEEN '2026-01-01' AND '2026-03-31'
    WHERE 
        g.describe = '紫金理财钻石卡客户' 
        AND a.gender_cd = '1' 
        AND a.cust_age > 40
),
q1_assets AS (
    SELECT 
        pty_id,
        COALESCE(nm_tot_aset, 0) AS nm_tot_aset
    FROM 
        dws_cust_aset_d
    WHERE 
        data_dt = '2026-01-01'
)
SELECT 
    q1.pty_id,
    q1.prdt_name,
    q1.ccy,
    SUM(q1.buy_cnt) AS buy_cnt,
    SUM(q1.buy_mnt) AS buy_mnt,
    SUM(q1.sell_cnt) AS sell_cnt,
    SUM(q1.sell_mnt) AS sell_mnt,
    SUM(q1.cash_out) AS cash_out,
    SUM(q1.tran_out) AS tran_out,
    (q2.nm_tot_aset - q1_assets.nm_tot_aset + SUM(q1.cash_out) - SUM(q1.tran_out)) AS profit
FROM 
    q1_data q1
LEFT JOIN 
    dwd_cust_hold_d dwd ON q1.pty_id = dwd.pty_id 
        AND dwd.data_dt BETWEEN '2026-04-01' AND '2026-06-30'
LEFT JOIN 
    q1_assets q2 ON q1.pty_id = q2.pty_id
LEFT JOIN 
    q1_assets q1_assets ON q1.pty_id = q1_assets.pty_id
WHERE 
    dwd.data_dt BETWEEN '2026-04-01' AND '2026-06-30'
GROUP BY 
    q1.pty_id, q1.prdt_name, q1.ccy;