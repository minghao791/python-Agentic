-- =====================================================
-- 文件名称：dim.sql
-- 所属层级：sql_dim（维度层/字典层）
-- 功能描述：修复乱码后的3张维度原始表（dim_product/dim_public/dim_branch）
-- 上游依赖：sql_source/origin_table.sql
-- 下游产出：sql_dim/public_view.sql 提供基础数据
-- 维护人：沈明浩
-- 最后更新：2026-08-03
-- =====================================================
-- dim维度表
CREATE TABLE dim_product (
    prdt_id         character varying(12),
    prdt_name       character varying(100),
    sor_prdt_id     character varying(12),
    market_id       character varying(50),
    prdt_type_id    character varying(12),
    prdt_type_name  character varying(40),
    up_prdt_type_id character varying(12),
    up_prdt_type_name character varying(40)
);
COMMENT ON TABLE dim_product IS '产品维度表';
COMMENT ON COLUMN dim_product.prdt_id IS '产品ID';
COMMENT ON COLUMN dim_product.prdt_name IS '产品名称';
COMMENT ON COLUMN dim_product.sor_prdt_id IS '源产品ID';
COMMENT ON COLUMN dim_product.market_id IS '市场ID';
COMMENT ON COLUMN dim_product.prdt_type_id IS '产品二级分类ID';
COMMENT ON COLUMN dim_product.prdt_type_name IS '产品二级分类名称';
COMMENT ON COLUMN dim_product.up_prdt_type_id IS '产品一级分类ID';
COMMENT ON COLUMN dim_product.up_prdt_type_name IS '产品一级分类名称';

-- dim维度表
CREATE TABLE dim_public (
    code         character varying(12) NOT NULL,
    code_type_id character varying(6)  NOT NULL,
    describe     character varying(50) NOT NULL
);
COMMENT ON TABLE dim_public IS '公共码值维表';
COMMENT ON COLUMN dim_public.code IS '码值编码';
COMMENT ON COLUMN dim_public.code_type_id IS '码值类型';
COMMENT ON COLUMN dim_public.describe IS '码值名称';

-- dim维度表
CREATE TABLE dim_branch(
    data_dt    character varying(8)  NOT NULL,
    org_id     character varying(50) NOT NULL,
    org_name   character varying(100) NOT NULL,
    up_org_id  character varying(50) NOT NULL,
    up_org_name character varying(100) NOT NULL
);
COMMENT ON TABLE dim_branch IS '营业部维度表';
COMMENT ON COLUMN dim_branch.data_dt IS '数据日期';
COMMENT ON COLUMN dim_branch.org_id IS '营业部ID';
COMMENT ON COLUMN dim_branch.org_name IS '营业部名称';
COMMENT ON COLUMN dim_branch.up_org_id IS '上级机构ID';
COMMENT ON COLUMN dim_branch.up_org_name IS '上级机构名称';