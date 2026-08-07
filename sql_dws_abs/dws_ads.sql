-- =====================================================
-- 文件名称：dws_ads.sql
-- 所属层级：sql_dws_ads（汇总+应用层）
-- 功能描述：客户基础日表+资金/资产日汇总表
--   表清单：ads_cust_info_d, dws_cust_fin_d, dws_cust_aset_d
-- 上游依赖：sql_source/origin_table.sql
-- 下游产出：sql_dws_ads/customer_wide_table.sql
-- 维护人：待填
-- 最后更新：2026-08-03
-- =====================================================

-- ads应用层
CREATE TABLE ads_cust_info_d (
    data_dt    character varying(8),
    pty_id     character varying(32),
    sor_pty_id character varying(32),
    cust_lvl_cd character varying(12),
    cust_status character varying(12),
    cust_type   character varying(1),
    prov_name   character varying(50),
    city_name   character varying(50),
    birth_dt    character varying(8),
    cust_age    numeric(20,0),
    name        character varying(40),
    gender_cd   character varying(12),
    edu_cd      character varying(32),
    prof_cd     character varying(100),
    org_id      character varying(100)
);
COMMENT ON TABLE ads_cust_info_d IS '客户信息日表';
COMMENT ON COLUMN ads_cust_info_d.data_dt IS '数据日期';
COMMENT ON COLUMN ads_cust_info_d.pty_id IS '客户ID';
COMMENT ON COLUMN ads_cust_info_d.sor_pty_id IS '源客户ID';
COMMENT ON COLUMN ads_cust_info_d.cust_lvl_cd IS '客户等级';
COMMENT ON COLUMN ads_cust_info_d.cust_status IS '账户状态';
COMMENT ON COLUMN ads_cust_info_d.cust_type IS '客户类型';
COMMENT ON COLUMN ads_cust_info_d.prov_name IS '省份';
COMMENT ON COLUMN ads_cust_info_d.city_name IS '城市';
COMMENT ON COLUMN ads_cust_info_d.birth_dt IS '出生日期';
COMMENT ON COLUMN ads_cust_info_d.cust_age IS '年龄';
COMMENT ON COLUMN ads_cust_info_d.name IS '姓名';
COMMENT ON COLUMN ads_cust_info_d.gender_cd IS '性别代码';
COMMENT ON COLUMN ads_cust_info_d.edu_cd IS '学历代码';
COMMENT ON COLUMN ads_cust_info_d.prof_cd IS '职业代码';
COMMENT ON COLUMN ads_cust_info_d.org_id IS '归属营业部ID';

-- dws汇总层
CREATE TABLE dws_cust_fin_d (
    data_dt    character varying(8)  NOT NULL,
    pty_id     character varying(32) NOT NULL,
    sys_source character varying(20) NOT NULL,
    cash_in    numeric(20,4),
    cash_out   numeric(20,4),
    tran_in    numeric(20,4),
    tran_out   numeric(20,4),
    assign_in  numeric(20,4),
    assign_out numeric(20,4)
);
COMMENT ON TABLE dws_cust_fin_d IS '客户资金汇总日表';
COMMENT ON COLUMN dws_cust_fin_d.data_dt IS '数据日期';
COMMENT ON COLUMN dws_cust_fin_d.pty_id IS '客户ID';
COMMENT ON COLUMN dws_cust_fin_d.sys_source IS '系统来源(nm普通账户/fc融资账户)';
COMMENT ON COLUMN dws_cust_fin_d.cash_in IS '现金转入';
COMMENT ON COLUMN dws_cust_fin_d.cash_out IS '现金转出';
COMMENT ON COLUMN dws_cust_fin_d.tran_in IS '票据/银证/转账转入';
COMMENT ON COLUMN dws_cust_fin_d.tran_out IS '票据/银证/转账转出';
COMMENT ON COLUMN dws_cust_fin_d.assign_in IS '划入转入';
COMMENT ON COLUMN dws_cust_fin_d.assign_out IS '划出转出';

-- dws汇总层
CREATE TABLE dws_cust_aset_d (
    data_dt     character varying(8)  NOT NULL,
    pty_id      character varying(32) NOT NULL,
    nm_tot_aset numeric(20,4),
    nm_bal      numeric(20,4),
    fc_pur_aset numeric(20,4),
    fc_bal      numeric(20,4)
);
COMMENT ON TABLE dws_cust_aset_d IS '客户资产日汇总表';
COMMENT ON COLUMN dws_cust_aset_d.data_dt IS '数据日期';
COMMENT ON COLUMN dws_cust_aset_d.pty_id IS '客户ID';
COMMENT ON COLUMN dws_cust_aset_d.nm_tot_aset IS '普通账户总资产';
COMMENT ON COLUMN dws_cust_aset_d.nm_bal IS '普通账户现金资产';
COMMENT ON COLUMN dws_cust_aset_d.fc_pur_aset IS '融资账户总资产';
COMMENT ON COLUMN dws_cust_aset_d.fc_bal IS '融资账户现金资产';