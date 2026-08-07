-- =====================================================
-- 文件名称：dwd.sql
-- 所属层级：sql_dwd（明细层）
-- 功能描述：2张DWD明细表（持仓明细、交易明细）
--   表清单：dwd_cust_hold_d, dwd_cust_tran_d
-- 上游依赖：sql_source/origin_table.sql
-- 下游产出：sql_dws_ads/customer_wide_table.sql
-- 维护人：待填
-- 最后更新：2026-08-03
-- =====================================================

-- dwd明细层
CREATE TABLE dwd_cust_hold_d (
    data_dt    character varying(8)  NOT NULL,
    pty_id     character varying(32) NOT NULL,
    prdt_id    character varying(12) NOT NULL,
    sys_source character varying(20) NOT NULL,
    ccy        character varying(12) NOT NULL,
    hold_cnt   numeric(20,4),
    mkt_val    numeric(20,4)
);
COMMENT ON TABLE dwd_cust_hold_d IS '客户持仓日明细表';
COMMENT ON COLUMN dwd_cust_hold_d.data_dt IS '数据日期';
COMMENT ON COLUMN dwd_cust_hold_d.pty_id IS '客户ID';
COMMENT ON COLUMN dwd_cust_hold_d.prdt_id IS '产品ID';
COMMENT ON COLUMN dwd_cust_hold_d.sys_source IS '系统来源(nm普通账户/fc融资账户)';
COMMENT ON COLUMN dwd_cust_hold_d.ccy IS '币种,0人民币,1美元,2港币';
COMMENT ON COLUMN dwd_cust_hold_d.hold_cnt IS '持仓数量';
COMMENT ON COLUMN dwd_cust_hold_d.mkt_val IS '持仓市值';

-- dwd明细层
CREATE TABLE dwd_cust_tran_d (
    data_dt    character varying(8)  NOT NULL,
    pty_id     character varying(32) NOT NULL,
    prdt_id    character varying(12) NOT NULL,
    sys_source character varying(20) NOT NULL,
    ccy        character varying(12) NOT NULL,
    buy_cnt    integer,
    buy_mnt    numeric(20,4),
    buy_rake   numeric(20,4),
    buy_amt    numeric(20,4),
    buy_fare   numeric(20,4),
    sell_cnt   integer,
    sell_mnt   numeric(20,4),
    sell_rake  numeric(20,4),
    sell_amt   numeric(20,4),
    sell_fare  numeric(20,4)
);
COMMENT ON TABLE dwd_cust_tran_d IS '客户交易日明细表';
COMMENT ON COLUMN dwd_cust_tran_d.data_dt IS '数据日期';
COMMENT ON COLUMN dwd_cust_tran_d.pty_id IS '客户ID';
COMMENT ON COLUMN dwd_cust_tran_d.prdt_id IS '产品ID';
COMMENT ON COLUMN dwd_cust_tran_d.sys_source IS '系统来源(nm普通账户/fc融资账户)';
COMMENT ON COLUMN dwd_cust_tran_d.ccy IS '币种,0人民币,1美元,2港币';
COMMENT ON COLUMN dwd_cust_tran_d.buy_cnt IS '买入数量';
COMMENT ON COLUMN dwd_cust_tran_d.buy_mnt IS '买入金额';
COMMENT ON COLUMN dwd_cust_tran_d.buy_rake IS '买入佣金';
COMMENT ON COLUMN dwd_cust_tran_d.buy_amt IS '买入总额';
COMMENT ON COLUMN dwd_cust_tran_d.buy_fare IS '买入税费';
COMMENT ON COLUMN dwd_cust_tran_d.sell_cnt IS '卖出数量';
COMMENT ON COLUMN dwd_cust_tran_d.sell_mnt IS '卖出金额';
COMMENT ON COLUMN dwd_cust_tran_d.sell_rake IS '卖出佣金';
COMMENT ON COLUMN dwd_cust_tran_d.sell_amt IS '卖出总额';
COMMENT ON COLUMN dwd_cust_tran_d.sell_fare IS '卖出税费';