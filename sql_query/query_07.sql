SELECT 
    dim_branch.org_name,
    COUNT(DISTINCT ads_cust_info_d.pty_id) AS customer_count
FROM 
    ads_cust_info_d
JOIN 
    dim_branch ON ads_cust_info_d.sor_pty_id = dim_branch.org_id
WHERE 
    ads_cust_info_d.data_dt BETWEEN '2026-01-10' AND '2026-02-15'
    AND EXISTS (
        SELECT 1 
        FROM dwd_cust_hold_d 
        WHERE dwd_cust_hold_d.pty_id = ads_cust_info_d.pty_id
          AND dwd_cust_hold_d.data_dt BETWEEN '2026-01-10' AND '2026-02-15'
          AND dwd_cust_hold_d.prdt_id IN (
              SELECT prdt_id 
              FROM dim_product 
              WHERE market_id = '科创板'
          )
    )
GROUP BY 
    dim_branch.org_name;