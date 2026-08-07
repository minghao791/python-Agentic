import re
from langchain_ollama import OllamaLLM
from langchain_core.prompts import PromptTemplate
from langchain_core.runnables import RunnableSequence

# 连接本地Ollama部署的Qwen2.5‑Coder
llm = OllamaLLM(
    model="qwen2.5-coder:7b",
    temperature=0.0,
    request_timeout=180,
    num_ctx=12288,   # 增大上下文窗口
    num_gpu=-1
)

# 完整视图结构（全部使用已创建的6张公共视图，不再罗列底层原始表！）
table_schema = """
【PostgreSQL金融视图清单（直接查询原始数据表）】
1. ads_cust_info_d（客户信息表）
字段：data_dt,pty_id,sor_pty_id,cust_lvl_cd,cust_status,cust_type,prov_name,city_name,birth_dt,cust_age,name,gender_cd,edu_cd,prof_cd,org_id

2. dim_branch（服务经理信息表）
字段：data_dt,org_id,org_name,up_org_id,up_org_name

3. dim_product（产品信息表）
字段：prdt_id,prdt_name,sor_prdt_id,market_id,prdt_type_id,prdt_type_name,up_prdt_type_id,up_prdt_type_name

4. dim_public（公共维表）
字段：code,code_type_id,describe

5. dwd_cust_hold_d（客户持仓表）
字段：data_dt,pty_id,prdt_id,sys_source,ccy,hold_cnt,mkt_val

6. dwd_cust_tran_d（客户交易表）
字段：data_dt,pty_id,prdt_id,sys_source,ccy,buy_cnt,buy_mnt,buy_rake,buy_amt,buy_fare,sell_cnt,sell_mnt,sell_rake,sell_amt,sell_fare

7. dws_cust_aset_d（客户资产表）
字段：data_dt,pty_id,nm_tot_aset,nm_bal,fc_pur_aset,fc_bal

8.dws_cust_fin_d（客户资金流入流出表）
字段：data_dt,pty_id,sys_source,cash_in,cash_out,tran_in,tran_out,assign_in,assign_out

"""

extra_rules = """
【码值强制业务规则，严格遵守】
1. ads_cust_info_d中gender_cd、edu_cd、cust_lvl_cd均为数字编码，**必须JOIN dim_public做翻译，禁止直接写数字字面条件**。
2. dim_public字段只有code,code_type_id,describe，无description字段。
3. code_type_id固定映射：性别500；学历600；客户等级100；客户状态200；证件类型300；风险偏好400；职业700。
4. 真实describe枚举：
学历：['其他','硕士','学士','高中','未知学历','博士','中专','大专','初中及其以下']，无本科，本科对应【学士】
性别：['男','女','其他','未知','非自然人']
客户等级：['紫金理财银卡客户','紫金理财金卡客户','紫金理财钻石卡客户','紫金理财白金卡客户','紫金理财卡客户','空']
客户状态：['正常','首次接触','其他','冻结','销户','紧密','回访失败','休眠已确认','挂失','持续跟踪','放弃/暂缓']

【业务口语映射】：模型必须使用完整全称，禁止使用简写
"钻石卡" → describe='紫金理财钻石卡客户'
"白金卡" → describe='紫金理财白金卡客户'
"银卡" → describe='紫金理财银卡客户'
"金卡" → describe='紫金理财金卡客户'

【业务计算强制约束】
1. 严禁直接拿期初、期末两天快照行字段做加减，以此充当季度总流水。
2. CASE WHEN区间分组：每一段区间独立WHEN，禁止ELSE兜底，边界严格匹配业务；GROUP BY可以使用GROUP BY 1简化，不要完整复制一遍CASE代码。
3. LEFT JOIN资产表使用COALESCE(字段,0)把NULL转为0，避免聚合NULL。
4. LEFT JOIN：被左连接表的data_dt过滤写在ON子句，禁止写在WHERE子句；主表data_dt写在WHERE子句。
5. 遇到“XX分布”类需求：优先输出业务对应的聚合指标（SUM、AVG等）；如果业务没有要求客户数量，则不必输出COUNT(DISTINCT pty_id)。
6. 取季度期初资产必须使用季度第一天（Q1:'2026‑01‑01'），禁止使用月份最后一天当作期初快照。
7. 区分时点快照与区间统计：
①快照表tran_profit字段仅代表当日时点浮动盈亏，严禁直接作为季度/区间整体盈亏；
②计算季度区间盈亏优先采用CTE分步写法：第一步筛选客户集合，第二步过滤持仓条件，第三步关联期初时点资产、期末时点资产、区间资金流水；使用公式：期末资产‑期初资产 +资金流出‑资金流入计算区间盈亏；
③季度业务不能只取单条data_dt快照；Q1需要期初快照、期末快照、区间流水数据。
8.计算季度盈亏时，**禁止对区间内所有日期nm_tot_aset做SUM求和**；只能取期初单条快照、期末单条快照，再关联区间资金流水；资产快照字段是时点值，不能累加。

【强制SQL生成约束，必须全部遵守，不允许忽略】
1. 严格读取用户业务需求，需求提到的全部统计维度、分组字段，全部输出到SELECT与GROUP BY，禁止擅自删减业务维度。
2. 业务需求出现数值阈值条件（大于/小于/等于），必须在对应聚合位置使用WHERE或HAVING完成过滤，不能只计算指标不做筛选。
3. CASE WHEN做区间分组，禁止直接使用ELSE兜底；每个业务区间必须显式WHEN条件；空值不允许混入业务分组。
4. 返回仅输出可直接执行PostgreSQL完整SQL，不要解释、不要markdown符号。

【表连接强制写法】
A 判断客户是否存在产品/交易，不需要输出明细：必须EXISTS子查询过滤。
B 多次翻译码值，不要重复JOIN同一张v_dim_public_code，优先多个EXISTS子查询，避免笛卡尔膨胀。

"""

prompt = PromptTemplate(
    input_variables=["query"],
    template=f"""你是PostgreSQL数据库工程师，严格遵守硬性约束，禁止违反：
1. 只输出PostgreSQL可直接执行SQL，不要解释、不要markdown符号，禁止输出中文占位文本。
2. 时间规则：业务给出季度/月份，严格使用业务给的时间；无任何时间条件，快照默认日期'2026‑05‑31'
3. dim_public 公共编码表中，code、code_type_id全部为字符类型，写常量必须加单引号。

数据表结构：
{table_schema}

{extra_rules}

业务需求：{{query}}
输出仅SQL：
"""
)

# 新版LangChain 替代 LLMChain 的标准写法
sql_chain: RunnableSequence = prompt | llm


def sql_business_risk_check(sql: str) -> tuple[bool, list]:
    """
    数仓SQL业务风险校验器
    return: (是否通过校验True/False, 告警信息列表)
    """
    warn_msgs = []
    sql_lower = sql.lower()

    # 规则1：检测 total_out_amt / total_in_amt 出现，但是没有SUM聚合（快照字段误用风险）
    cash_field_list = ["total_out_amt", "total_in_amt"]
    has_cash_field = any(field in sql_lower for field in cash_field_list)
    has_sum = "sum(" in sql_lower

    if has_cash_field and not has_sum:
        warn_msgs.append("【业务风险警告】检测到直接使用total_out_amt/total_in_amt，未发现SUM聚合，可能误用单日快照字段充当区间汇总！")

    passed = len(warn_msgs) == 0
    return passed, warn_msgs


# =====================对外暴露接口【给main.py调用】=====================
def generate_sql(question: str) -> str:
    raw_result = sql_chain.invoke({"query": question})
    # 清除markdown标记
    clean_sql = raw_result.replace("```sql", "").replace("```", "").strip()

    # ----------------【新增：兜底替换逻辑，兼容单引号/双引号】----------------
    replace_map = {
        "'钻石卡'": "'紫金理财钻石卡客户'",
        '"钻石卡"': '"紫金理财钻石卡客户"',
        "'白金卡'": "'紫金理财白金卡客户'",
        '"白金卡"': '"紫金理财白金卡客户"',
        "'银卡'": "'紫金理财银卡客户'",
        '"银卡"': '"紫金理财银卡客户"',
        "'金卡'": "'紫金理财金卡客户'",
        '"金卡"': '"紫金理财金卡客户"',
        "'理财卡'": "'紫金理财卡客户'",
        '"理财卡"': '"紫金理财卡客户"'
    }
    for short_str, full_str in replace_map.items():
        clean_sql = clean_sql.replace(short_str, full_str)
    # -----------------------------------------------------------------------

    # ----------------【新增业务规则校验】----------------
    check_pass, warn_list = sql_business_risk_check(clean_sql)
    if not check_pass:
        print("\n========SQL业务校验告警========")
        for w in warn_list:
            print(f"- {w}")
        print("==============================\n")
    # ---------------------------------------------------

    # 调试打印，正式比赛交付注释掉这两行
    # print("\n---模型原始输出---\n", raw_result)
    # print("\n---清洗后SQL---\n", clean_sql)

    return clean_sql


# 保留测试入口（本地调试用；后端导入时不会执行）
if __name__ == "__main__":
    # 7道赛题完整业务需求
    question_list = [
        "学历本科及以上的男性客户，年龄大于50岁的有多少个",
        "不同客户年龄段资产分布情况，如下规则：1、小于30、2、大于等于30，小于50、3、大于等于50，小于60、4、大于60",
        "钻石卡男性客户，年龄大于40岁，持有比亚迪市值超过1000元，他在26年Q1的盈亏情况",
        "分公司各营业部的客户省份分析统计",
        "26年Q1交易过招商银行，且26年Q1末普通账户持有中国平安的客户",
        "26年Q1日均资产大于30万的客户，股票交易量大于10万的，其持有的产品属于哪些产品大类",
        "查询26年1月10日到26年2月15日期间，科创板交易量大于25万的客户营业部分布情况"
    ]

    base_path = r"C:\Users\minghaoshen\Desktop\fin_competition\sql_query"

    for idx, user_question in enumerate(question_list, 1):
        print(f"\n====================【第{idx}题】====================")
        print(f"业务需求：{user_question}")
        result = generate_sql(user_question)
        print("生成SQL：")
        print(result)

        # 自动写入 query_01.sql ~ query_07.sql
        file_path = f"{base_path}\\query_{idx:02d}.sql"
        with open(file_path, "w", encoding="utf-8") as f:
            f.write(result)
        print(f" 文件已保存：{file_path}")