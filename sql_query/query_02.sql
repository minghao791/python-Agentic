SELECT 
    CASE 
        WHEN cust_age < 30 THEN '小于30'
        WHEN cust_age >= 30 AND cust_age < 50 THEN '大于等于30且小于50'
        WHEN cust_age >= 50 AND cust_age < 60 THEN '大于等于50且小于60'
        ELSE '大于60'
    END AS age_group,
    SUM(COALESCE(nm_tot_aset, 0)) AS total_asset
FROM 
    ads_cust_info_d c
JOIN 
    dim_public p_gender ON c.gender_cd = p_gender.code AND p_gender.code_type_id = '500'
JOIN 
    dim_public p_edu ON c.edu_cd = p_edu.code AND p_edu.code_type_id = '600'
LEFT JOIN 
    dws_cust_aset_d a ON c.pty_id = a.pty_id AND a.data_dt = '2026-05-31'
WHERE 
    c.data_dt = '2026-05-31'
GROUP BY 
    age_group;