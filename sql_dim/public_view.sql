-- 视图1：v_dim_product_full 完整产品维度视图
-- 作用：整合产品一级、二级分类，统一产品维度输出，下游交易/持仓直接关联拿分类名称
CREATE OR REPLACE VIEW v_dim_product_full AS
SELECT
    prdt_id,
    prdt_name,
    sor_prdt_id,
    market_id,
    prdt_type_id,
    prdt_type_name AS second_type_name,
    up_prdt_type_id,
    up_prdt_type_name AS first_type_name
FROM dim_product;
COMMENT ON VIEW v_dim_product_full IS '产品完整维度视图，整合一二级产品分类';
COMMENT ON COLUMN v_dim_product_full.prdt_id IS '产品ID';
COMMENT ON COLUMN v_dim_product_full.prdt_name IS '产品名称';
COMMENT ON COLUMN v_dim_product_full.sor_prdt_id IS '源产品ID';
COMMENT ON COLUMN v_dim_product_full.market_id IS '市场ID';
COMMENT ON COLUMN v_dim_product_full.prdt_type_id IS '产品二级分类ID';
COMMENT ON COLUMN v_dim_product_full.second_type_name IS '产品二级分类名称';
COMMENT ON COLUMN v_dim_product_full.up_prdt_type_id IS '产品一级分类ID';
COMMENT ON COLUMN v_dim_product_full.first_type_name IS '产品一级分类名称';

-- 视图2：v_dim_public_code 公共码值翻译视图
-- 作用：统一性别、学历、客户等级、币种等编码转中文，下游禁止硬编码文字
CREATE OR REPLACE VIEW v_dim_public_code AS
SELECT
    code,
    code_type_id,
    describe AS code_name
FROM dim_public;
COMMENT ON VIEW v_dim_public_code IS '公共码值翻译视图，所有编码统一映射中文名称';
COMMENT ON COLUMN v_dim_public_code.code IS '码值编码';
COMMENT ON COLUMN v_dim_public_code.code_type_id IS '码值类型';
COMMENT ON COLUMN v_dim_public_code.code_name IS '码值中文名称';

-- 视图3：v_dim_branch_org 营业部上下级机构视图
-- 作用：同时带出当前营业部、上级分公司名称，用于营业部分组统计
CREATE OR REPLACE VIEW v_dim_org_branch AS
SELECT
    data_dt,
    org_id,
    org_name AS branch_name,
    up_org_id,
    up_org_name AS parent_org_name
FROM dim_branch;
COMMENT ON VIEW v_dim_org_branch IS '营业部上下级机构视图，携带营业部与上级机构名称';
COMMENT ON COLUMN v_dim_org_branch.data_dt IS '数据日期';
COMMENT ON COLUMN v_dim_org_branch.org_id IS '营业部ID';
COMMENT ON COLUMN v_dim_org_branch.branch_name IS '营业部名称';
COMMENT ON COLUMN v_dim_org_branch.up_org_id IS '上级机构ID';
COMMENT ON COLUMN v_dim_org_branch.parent_org_name IS '上级机构名称';