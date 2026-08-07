SELECT 
    c.pty_id,
    c.name,
    c.gender_cd,
    c.edu_cd,
    c.cust_lvl_cd,
    c.cust_status,
    c.cust_type,
    c.prov_name,
    c.city_name,
    c.birth_dt,
    c.cust_age
FROM 
    ads_cust_info_d c
WHERE 
    EXISTS (
        SELECT 1 
        FROM dwd_cust_tran_d t 
        WHERE t.pty_id = c.pty_id 
          AND t.data_dt BETWEEN '2026-01-01' AND '2026-03-31'
          AND t.prdt_id IN (
              SELECT prdt_id 
              FROM dim_product 
              WHERE prdt_name LIKE '%招商银行%'
          )
    )
    AND EXISTS (
        SELECT 1 
        FROM dwd_cust_hold_d h 
        JOIN dim_product p ON h.prdt_id = p.prdt_id
        WHERE h.pty_id = c.pty_id 
          AND h.data_dt = '2026-03-31'
          AND p.prdt_name LIKE '%中国平安%'
          AND h.ccy = 'CNY'
    );