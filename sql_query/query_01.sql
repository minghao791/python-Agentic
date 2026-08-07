SELECT COUNT(DISTINCT pty_id)
FROM ads_cust_info_d c
JOIN dim_public g ON c.gender_cd = g.code AND g.code_type_id = '500'
JOIN dim_public e ON c.edu_cd = e.code AND e.code_type_id = '600'
WHERE g.describe = '男' 
  AND e.describe IN ('学士', '硕士', '博士', '中专', '大专')
  AND c.cust_age > 50;