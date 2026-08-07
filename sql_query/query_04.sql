SELECT 
    dim_branch.org_name AS 营业部名称,
    ads_cust_info_d.prov_name AS 客户省份,
    COUNT(DISTINCT ads_cust_info_d.pty_id) AS 客户数量
FROM 
    dim_branch
JOIN 
    ads_cust_info_d ON dim_branch.org_id = ads_cust_info_d.org_id AND ads_cust_info_d.data_dt = '2026-05-31'
GROUP BY 
    dim_branch.org_name, ads_cust_info_d.prov_name;