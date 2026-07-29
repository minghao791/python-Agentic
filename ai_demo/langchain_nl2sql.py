from langchain_ollama import OllamaLLM
from langchain_core.prompts import PromptTemplate
from langchain_core.runnables import RunnableSequence

# 连接本地Ollama部署的Qwen2.5-Coder
llm = OllamaLLM(
    model="qwen2.5-coder:7b",
    temperature=0.0,
    request_timeout=180
)

# 完整数据表结构（和你前期建模表结构完全对齐）
table_schema = """
【PostgreSQL金融数据表结构】
# dim维度层
dim_product(prdt_id,prdt_name,sor_prdt_id,market_id,prdt_type_id,prdt_type_name,up_prdt_type_id,up_prdt_type_name)
dim_public(code,code_type_id,describe)
dim_branch(data_dt,org_id,org_name,up_org_id,up_org_name)
# dwd明细层
dwd_cust_hold_d(data_dt,pty_id,prdt_id,sys_source,ccy,hold_cnt,mkt_val)
dwd_cust_tran_d(data_dt,pty_id,prdt_id,sys_source,ccy,buy_cnt,buy_mnt,buy_rake,buy_amt,buy_fare,sell_cnt,sell_mnt,sell_rake,sell_amt,sell_fare)
# dws/ads汇总应用层
ads_cust_info_d(data_dt,pty_id,sor_pty_id,cust_lvl_cd,cust_status,cust_type,prov_name,city_name,birth_dt,cust_age,name,gender_cd,edu_cd,prof_cd,org_id)
dws_cust_fin_d(data_dt,pty_id,sys_source,cash_in,cash_out,tran_in,tran_out,assign_in,assign_out)
dws_cust_aset_d(data_dt,pty_id,nm_tot_aset,nm_bal,fc_pur_aset,fc_bal)

【强制开发约束】
1. 禁止硬编码中文文本，所有编码名称必须关联维度码值表翻译；
2. 优先使用预构建公共视图：v_dim_product_full、v_dim_public_code、v_dim_org_branch、v_ads_cust_base、v_dws_cust_asset_fin、v_dwd_cust_tran_hold；
3. 禁止SELECT *，显式书写查询字段；
4. 金额字段统一保留2位小数；
5. SQL关键字大写，增加简短业务注释；
6. 仅输出可直接执行SQL，不要多余闲聊解释文字。
"""

prompt = PromptTemplate(
    input_variables=["query"],
    template=f"""
你是金融数仓PostgreSQL开发工程师。
数据库表结构与编码规范：
{table_schema}

用户业务需求：{{query}}
"""
)

# 新版LangChain 替代 LLMChain 的标准写法
sql_chain: RunnableSequence = prompt | llm

if __name__ == "__main__":
    user_question = "统计50岁以上、本科及以上学历的男性客户总人数"
    result = sql_chain.invoke({"query": user_question})
    print("=====自动生成SQL=====\n")
    print(result)