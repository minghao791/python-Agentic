-- =====================================================
-- 文件名称：origin_table.sql
-- 所属层级：sql_source（原始源码层）
-- 功能描述：官方原始建表SQL，含乱码，未做任何修复
-- 上游依赖：无
-- 下游产出：sql_dim/dim.sql, sql_dwd/dwd.sql, sql_dws_ads/dws_ads.sql
-- 维护人：待填
-- 最后更新：2026-08-03
-- =====================================================
CREATE TABLE dim_product (
    prdt_id character varying(12) ,
    prdt_name character varying(100) ,
    sor_prdt_id character varying(12) ,
    market_id character varying(50) ,
    prdt_type_id character varying(12) ,
    prdt_type_name character varying(40) ,
    up_prdt_type_id character varying(12) ,
    up_prdt_type_name character varying(40) 
)
 ;
COMMENT ON TABLE dim_product IS '��Ʒ����ά��';
COMMENT ON COLUMN dim_product.prdt_id IS '��ƷID';
COMMENT ON COLUMN dim_product.prdt_name IS '��Ʒ����';
COMMENT ON COLUMN dim_product.sor_prdt_id IS '��Ʒ����';
COMMENT ON COLUMN dim_product.prdt_type_id IS '��Ʒ��������ID';
COMMENT ON COLUMN dim_product.prdt_type_name IS '��Ʒ������������';
COMMENT ON COLUMN dim_product.up_prdt_type_id IS '��Ʒһ������ID';
COMMENT ON COLUMN dim_product.up_prdt_type_name IS '��Ʒһ����������';

CREATE TABLE ads_cust_info_d (
    data_dt character varying(8) ,
    pty_id character varying(32) ,
    sor_pty_id character varying(32) ,
    cust_lvl_cd character varying(12) ,
    cust_status character varying(12) ,
    cust_type character varying(1) ,
    prov_name character varying(50) ,
    city_name character varying(50) ,
    birth_dt character varying(8) ,
    cust_age numeric(20,0) ,
    name character varying(40) ,
    gender_cd character varying(12) ,
    edu_cd character varying(32) ,
    prof_cd character varying(100),
    org_id  character varying(100)
) ;
COMMENT ON TABLE ads_cust_info_d IS '�ͻ���Ϣ��';
COMMENT ON COLUMN ads_cust_info_d.data_dt IS '����';
COMMENT ON COLUMN ads_cust_info_d.pty_id IS '�ͻ���';
COMMENT ON COLUMN ads_cust_info_d.sor_pty_id IS '���Ϳͻ���';
COMMENT ON COLUMN ads_cust_info_d.cust_lvl_cd IS '�ͻ��ȼ�';
COMMENT ON COLUMN ads_cust_info_d.cust_status IS '�˻�״̬';
COMMENT ON COLUMN ads_cust_info_d.cust_type IS '�ͻ�����';
COMMENT ON COLUMN ads_cust_info_d.prov_name IS 'ʡ��';
COMMENT ON COLUMN ads_cust_info_d.city_name IS '����';
COMMENT ON COLUMN ads_cust_info_d.birth_dt IS '��������';
COMMENT ON COLUMN ads_cust_info_d.cust_age IS '����';
COMMENT ON COLUMN ads_cust_info_d.name IS '����';
COMMENT ON COLUMN ads_cust_info_d.gender_cd IS '�Ա����';
COMMENT ON COLUMN ads_cust_info_d.edu_cd IS 'ѧ������';
COMMENT ON COLUMN ads_cust_info_d.prof_cd IS 'ְҵ���ͱ���';
COMMENT ON COLUMN ads_cust_info_d.org_id IS '����Ӫҵ��ID';

CREATE TABLE dws_cust_fin_d (
    data_dt character varying(8) NOT NULL ,
    pty_id character varying(32) NOT NULL ,
    sys_source  character varying(20) NOT NULL ,
    cash_in numeric(20,4) ,
    cash_out numeric(20,4) ,
    tran_in numeric(20,4) ,
    tran_out numeric(20,4) ,
    assign_in numeric(20,4) ,
    assign_out numeric(20,4) 
);
COMMENT ON TABLE dws_cust_fin_d IS '�ͻ��ʽ���������ʵ';
COMMENT ON COLUMN dws_cust_fin_d.data_dt IS '����';
COMMENT ON COLUMN dws_cust_fin_d.pty_id IS '�ͻ���';
COMMENT ON COLUMN dws_cust_fin_d.sys_source IS 'ϵͳ��Դ����ͨ(nm)������(fc)';
COMMENT ON COLUMN dws_cust_fin_d.cash_in IS '�ֽ�ת��';
COMMENT ON COLUMN dws_cust_fin_d.cash_out IS '�ֽ�ת��';
COMMENT ON COLUMN dws_cust_fin_d.tran_in IS '֤ȯת�롢�й�ת�롢ת��ת��';
COMMENT ON COLUMN dws_cust_fin_d.tran_out IS '֤ȯת�����й�ת����ת��ת��';
COMMENT ON COLUMN dws_cust_fin_d.assign_in IS 'ָ��ת��';
COMMENT ON COLUMN dws_cust_fin_d.assign_out IS '��ָ��ת��';

CREATE TABLE dwd_cust_hold_d (
    data_dt character varying(8) NOT NULL ,
    pty_id character varying(32) NOT NULL ,
    prdt_id character varying(12) NOT NULL ,
    sys_source character varying(20) NOT NULL ,
    ccy character varying(12) NOT NULL ,
    hold_cnt numeric(20,4),
    mkt_val numeric(20,4)
);
COMMENT ON TABLE dwd_cust_hold_d IS '�ͻ����в�Ʒ����ʵ';
COMMENT ON COLUMN dwd_cust_hold_d.data_dt IS '����';
COMMENT ON COLUMN dwd_cust_hold_d.pty_id IS '�ͻ���';
COMMENT ON COLUMN dwd_cust_hold_d.prdt_id IS '��ƷID';
COMMENT ON COLUMN dwd_cust_hold_d.sys_source IS 'ϵͳ��Դ����ͨ(nm)������(fc)';
COMMENT ON COLUMN dwd_cust_hold_d.ccy IS '����,0 ����ң�1 ��Ԫ��2 �۱�';
COMMENT ON COLUMN dwd_cust_hold_d.hold_cnt IS '���зݶ�';
COMMENT ON COLUMN dwd_cust_hold_d.mkt_val IS '������ֵ';

CREATE TABLE dwd_cust_tran_d (
    data_dt character varying(8) NOT NULL ,
    pty_id character varying(32) NOT NULL ,
    prdt_id character varying(12) NOT NULL ,
    sys_source character varying(20) NOT NULL ,
    ccy character varying(12) NOT NULL ,
    buy_cnt integer ,
    buy_mnt numeric(20,4) ,
    buy_rake numeric(20,4) ,
    buy_amt numeric(20,4) ,
    buy_fare numeric(20,4) ,
    sell_cnt integer ,
    sell_mnt numeric(20,4) ,
    sell_rake numeric(20,4) ,
    sell_amt numeric(20,4) ,
    sell_fare numeric(20,4) 
);
COMMENT ON TABLE dwd_cust_tran_d IS '�ͻ���������������ʵ';
COMMENT ON COLUMN dwd_cust_tran_d.data_dt IS '����';
COMMENT ON COLUMN dwd_cust_tran_d.pty_id IS '�ͻ���';
COMMENT ON COLUMN dwd_cust_tran_d.prdt_id IS '��ƷID';
COMMENT ON COLUMN dwd_cust_tran_d.sys_source IS 'ϵͳ��Դ����ͨ(nm)������(fc)';
COMMENT ON COLUMN dwd_cust_tran_d.ccy IS '����,0 ����ң�1 ��Ԫ��2 �۱�';
COMMENT ON COLUMN dwd_cust_tran_d.buy_cnt IS '�������';
COMMENT ON COLUMN dwd_cust_tran_d.buy_mnt IS '��������';
COMMENT ON COLUMN dwd_cust_tran_d.buy_rake IS '����Ӷ��';
COMMENT ON COLUMN dwd_cust_tran_d.buy_amt IS '������';
COMMENT ON COLUMN dwd_cust_tran_d.buy_fare IS '�������';
COMMENT ON COLUMN dwd_cust_tran_d.sell_cnt IS '��������';
COMMENT ON COLUMN dwd_cust_tran_d.sell_mnt IS '��������';
COMMENT ON COLUMN dwd_cust_tran_d.sell_rake IS '����Ӷ��';
COMMENT ON COLUMN dwd_cust_tran_d.sell_amt IS '�������';
COMMENT ON COLUMN dwd_cust_tran_d.sell_fare IS '��������';

CREATE TABLE dws_cust_aset_d (
    data_dt character varying(8) NOT NULL ,
    pty_id character varying(32) NOT NULL ,
    nm_tot_aset numeric(20,4) ,
    nm_bal numeric(20,4) ,
    fc_pur_aset numeric(20,4) ,
    fc_bal numeric(20,4)
);
COMMENT ON TABLE dws_cust_aset_d IS '�ͻ��ʲ��ջ���';
COMMENT ON COLUMN dws_cust_aset_d.data_dt IS '����';
COMMENT ON COLUMN dws_cust_aset_d.pty_id IS '�ͻ���';
COMMENT ON COLUMN dws_cust_aset_d.nm_tot_aset IS '��ͨ�˻����ʲ�';
COMMENT ON COLUMN dws_cust_aset_d.nm_bal IS '��ͨ�˻��ֽ��ʲ�';
COMMENT ON COLUMN dws_cust_aset_d.fc_pur_aset IS '�����˻����ʲ�';
COMMENT ON COLUMN dws_cust_aset_d.fc_bal IS '�����˻��ֽ��ʲ�';

CREATE TABLE dim_public (
    code character varying(12) NOT NULL,
    code_type_id character varying(6) NOT NULL,
    describe character varying(50) NOT NULL
);
COMMENT ON TABLE dim_public IS '��׼�������ֵ��';
COMMENT ON COLUMN dim_public.code IS '��׼�ֵ���';
COMMENT ON COLUMN dim_public.code_type_id IS '��׼�ֵ�������';
COMMENT ON COLUMN dim_public.describe IS '��׼�ֵ�����';

create table dim_branch(
    data_dt character varying(8) NOT NULL,
    org_id character varying(50) NOT NULL,
    org_name character varying(100) NOT NULL,
    up_org_id character varying(50) NOT NULL,
    up_org_name character varying(100) NOT NULL
);
COMMENT ON TABLE dim_branch IS 'Ӫҵ����';
COMMENT ON column dim_branch.org_id IS 'Ӫҵ��ID';
COMMENT ON column dim_branch.org_name IS 'Ӫҵ������';
COMMENT ON column dim_branch.org_id IS '�ϼ�Ӫҵ��/�ֹ�˾ID';
COMMENT ON column dim_branch.org_name IS '�ϼ�Ӫҵ��/�ֹ�˾����';
SELECT datname, encoding, pg_encoding_to_char(encoding) FROM pg_database;