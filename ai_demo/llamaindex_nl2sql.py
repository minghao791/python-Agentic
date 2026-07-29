from llama_index.llms.ollama import Ollama
from llama_index.core import PromptTemplate

llm = Ollama(
    model="qwen2.5-coder:7b",
    temperature=0.0,
    request_timeout=180
)

table_schema = """
【PostgreSQL金融数据表结构】
dim_product(prdt_id,prdt_name,prdt_type_name,up_prdt_type_name)
ads_cust_info_d(data_dt,pty_id,gender_cd,edu_cd,cust_age,org_id)
dim_public(code,code_type_id,describe)
dim_branch(org_id,org_name,up_org_id,up_org_name)

【强制约束】
1. 禁止硬编码中文文本，编码字段需要关联维度表翻译；
2. 优先使用项目预构建公共视图；
3. 输出标准PostgreSQL SQL；
4. 仅输出纯净SQL，不要markdown代码块、不要任何额外说明文字。
"""

prompt_template = PromptTemplate(
    template=f"""{table_schema}
业务需求：{{query}}
"""
)

def nl2sql(query: str):
    prompt = prompt_template.format(query=query)
    resp = llm.complete(prompt)
    return resp.text

if __name__ == "__main__":
    output_sql = nl2sql("统计每个营业部下客户数量")
    print("=====自动生成SQL=====\n")
    print(output_sql)