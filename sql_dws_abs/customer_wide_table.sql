-- ==============================================
-- 宽表1：v_ads_cust_base 客户基础信息宽表
-- 来源：ads_cust_info_d + v_dim_public_code(多码值关联) + v_dim_org_branch
-- 衍生：年龄段分层、中文码值字段，用于客户画像筛选
-- ==============================================
CREATE OR REPLACE VIEW v_ads_cust_base AS
SELECT
    t.data_dt,
    t.pty_id,
    t.sor_pty_id,
    t.cust_lvl_cd,
    l.code_name AS cust_lvl_name,
    t.cust_status,
    s.code_name AS cust_status_name,
    t.cust_type,
    ty.code_name AS cust_type_name,
    t.prov_name,
    t.city_name,
    t.birth_dt,
    t.cust_age,
    -- 衍生年龄段
    CASE
        WHEN t.cust_age < 30 THEN '20-30岁'
        WHEN t.cust_age >=30 AND t.cust_age <40 THEN '30-40岁'
        WHEN t.cust_age >=40 AND t.cust_age <50 THEN '40-50岁'
        WHEN t.cust_age >=50 THEN '50岁以上'
        ELSE '未知年龄'
    END AS age_segment,
    t.name,
    t.gender_cd,
    g.code_name AS gender_name,
    t.edu_cd,
    e.code_name AS edu_name,
    t.prof_cd,
    p.code_name AS prof_name,
    t.org_id,
    b.branch_name,
    b.parent_org_name
FROM ads_cust_info_d t
-- 关联客户等级码值
LEFT JOIN v_dim_public_code l ON t.cust_lvl_cd = l.code AND l.code_type_id = 'cust_lvl'
-- 关联账户状态码值
LEFT JOIN v_dim_public_code s ON t.cust_status = s.code AND s.code_type_id = 'cust_status'
-- 关联客户类型码值
LEFT JOIN v_dim_public_code ty ON t.cust_type = ty.code AND ty.code_type_id = 'cust_type'
-- 关联性别码值
LEFT JOIN v_dim_public_code g ON t.gender_cd = g.code AND g.code_type_id = 'gender'
-- 关联学历码值
LEFT JOIN v_dim_public_code e ON t.edu_cd = e.code AND e.code_type_id = 'edu'
-- 关联职业码值
LEFT JOIN v_dim_public_code p ON t.prof_cd = p.code AND p.code_type_id = 'prof'
-- 关联营业部机构
LEFT JOIN v_dim_org_branch b 
    ON t.org_id = b.org_id 
    AND t.data_dt = b.data_dt;

COMMENT ON VIEW v_ads_cust_base IS '客户基础信息宽表，已翻译所有码值、生成年龄段分层';
COMMENT ON COLUMN v_ads_cust_base.data_dt IS '数据日期';
COMMENT ON COLUMN v_ads_cust_base.pty_id IS '客户ID';
COMMENT ON COLUMN v_ads_cust_base.sor_pty_id IS '源客户ID';
COMMENT ON COLUMN v_ads_cust_base.cust_lvl_cd IS '客户等级编码';
COMMENT ON COLUMN v_ads_cust_base.cust_lvl_name IS '客户等级中文名称';
COMMENT ON COLUMN v_ads_cust_base.gender_name IS '性别中文';
COMMENT ON COLUMN v_ads_cust_base.edu_name IS '学历中文';
COMMENT ON COLUMN v_ads_cust_base.age_segment IS '年龄段分层';
COMMENT ON COLUMN v_ads_cust_base.branch_name IS '归属营业部名称';
COMMENT ON COLUMN v_ads_cust_base.parent_org_name IS '上级机构名称';

-- ==============================================
-- 宽表2：v_dws_cust_asset_fin 客户资产资金汇总宽表
-- 来源：dws_cust_aset_d + dws_cust_fin_d
-- 衍生：账户总出入金、支持区间日均资产计算口径
-- ==============================================
CREATE OR REPLACE VIEW v_dws_cust_asset_fin AS
SELECT
    COALESCE(a.data_dt, f.data_dt) AS data_dt,
    COALESCE(a.pty_id, f.pty_id) AS pty_id,
    f.sys_source,
    -- 资产指标
    a.nm_tot_aset,
    a.nm_bal,
    a.fc_pur_aset,
    a.fc_bal,
    -- 资金转入汇总
    ROUND(COALESCE(f.cash_in,0) + COALESCE(f.tran_in,0) + COALESCE(f.assign_in,0),2) AS total_in_amt,
    -- 资金转出汇总
    ROUND(COALESCE(f.cash_out,0) + COALESCE(f.tran_out,0) + COALESCE(f.assign_out,0),2) AS total_out_amt,
    f.cash_in,
    f.cash_out,
    f.tran_in,
    f.tran_out,
    f.assign_in,
    f.assign_out
FROM dws_cust_aset_d a
FULL OUTER JOIN dws_cust_fin_d f
    ON a.data_dt = f.data_dt
    AND a.pty_id = f.pty_id;

COMMENT ON VIEW v_dws_cust_asset_fin IS '客户资产+资金联合宽表，汇总当日全部出入金';
COMMENT ON COLUMN v_dws_cust_asset_fin.data_dt IS '数据日期';
COMMENT ON COLUMN v_dws_cust_asset_fin.pty_id IS '客户ID';
COMMENT ON COLUMN v_dws_cust_asset_fin.nm_tot_aset IS '普通账户总资产';
COMMENT ON COLUMN v_dws_cust_asset_fin.fc_pur_aset IS '融资账户总资产';
COMMENT ON COLUMN v_dws_cust_asset_fin.total_in_amt IS '当日全部转入总额';
COMMENT ON COLUMN v_dws_cust_asset_fin.total_out_amt IS '当日全部转出总额';

-- ==============================================
-- 宽表3：v_dwd_cust_tran_hold 客户交易持仓联合宽表
-- 来源：dwd_cust_tran_d + dwd_cust_hold_d + v_dim_product_full + v_dim_public_code(币种)
-- 衍生：买卖总额、单笔盈亏、产品大类、币种中文
-- ==============================================
CREATE OR REPLACE VIEW v_dwd_cust_tran_hold AS
SELECT
    COALESCE(t.data_dt, h.data_dt) AS data_dt,
    COALESCE(t.pty_id, h.pty_id) AS pty_id,
    COALESCE(t.prdt_id, h.prdt_id) AS prdt_id,
    p.prdt_name,
    p.first_type_name,
    p.second_type_name,
    COALESCE(t.sys_source, h.sys_source) AS sys_source,
    COALESCE(t.ccy, h.ccy) AS ccy,
    c.code_name AS ccy_name,
    -- 持仓字段
    h.hold_cnt,
    ROUND(h.mkt_val,2) AS mkt_val,
    -- 买入指标
    t.buy_cnt,
    ROUND(t.buy_mnt,2) AS buy_mnt,
    ROUND(t.buy_amt,2) AS buy_amt,
    ROUND(t.buy_rake + t.buy_fare,2) AS buy_total_fee,
    -- 卖出指标
    t.sell_cnt,
    ROUND(t.sell_mnt,2) AS sell_mnt,
    ROUND(t.sell_amt,2) AS sell_amt,
    ROUND(t.sell_rake + t.sell_fare,2) AS sell_total_fee,
    -- 衍生当日交易净盈亏（卖出总额-买入总额）
    ROUND(COALESCE(t.sell_amt,0) - COALESCE(t.buy_amt,0),2) AS tran_profit
FROM dwd_cust_tran_d t
FULL OUTER JOIN dwd_cust_hold_d h
    ON t.data_dt = h.data_dt
    AND t.pty_id = h.pty_id
    AND t.prdt_id = h.prdt_id
    AND t.sys_source = h.sys_source
    AND t.ccy = h.ccy
LEFT JOIN v_dim_product_full p
    ON COALESCE(t.prdt_id, h.prdt_id) = p.prdt_id
LEFT JOIN v_dim_public_code c
    ON COALESCE(t.ccy, h.ccy) = c.code
    AND c.code_type_id = 'ccy';

COMMENT ON VIEW v_dwd_cust_tran_hold IS '客户交易+持仓联合明细宽表，携带产品分类、币种中文、交易盈亏';
COMMENT ON COLUMN v_dwd_cust_tran_hold.data_dt IS '数据日期';
COMMENT ON COLUMN v_dwd_cust_tran_hold.pty_id IS '客户ID';
COMMENT ON COLUMN v_dwd_cust_tran_hold.prdt_name IS '产品名称';
COMMENT ON COLUMN v_dwd_cust_tran_hold.first_type_name IS '产品一级大类';
COMMENT ON COLUMN v_dwd_cust_tran_hold.ccy_name IS '币种中文';
COMMENT ON COLUMN v_dwd_cust_tran_hold.mkt_val IS '持仓市值';
COMMENT ON COLUMN v_dwd_cust_tran_hold.tran_profit IS '当日交易净盈亏';