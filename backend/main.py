from nl2sql_agent import generate_sql
from fastapi import FastAPI
from pydantic import BaseModel
from db_conn import get_db_connection
from psycopg2.extras import RealDictCursor
import uvicorn

# 创建 FastAPI 应用实例
app = FastAPI(title="智能问数后端服务")

# ========== 请求体格式：前端发来的 JSON ==========
class QueryRequest(BaseModel):
    question: str   # 用户输入的自然语言问题

# ========== 核心接口 POST /nl2sql ==========
@app.post("/nl2sql")
def nl2sql_api(req: QueryRequest):
    try:
        user_question = req.question
        # 调用Agent生成SQL
        generated_sql = generate_sql(user_question)
        # 清理模型附带的markdown标识
        generated_sql = generated_sql.replace("```sql", "").replace("```", "").strip()
        print("AI生成SQL:\n", generated_sql)

        # 执行查询
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(generated_sql)
        query_result = cur.fetchall()
        cur.close()
        conn.close()

        return {
            "question": user_question,
            "sql": generated_sql,
            "data": [dict(row) for row in query_result]
        }
    except Exception as e:
        return {"error": f"执行异常：{str(e)}"}


# ========== 启动入口 ==========
if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=False)