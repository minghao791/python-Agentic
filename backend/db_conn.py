import os
os.environ["PYTHONUTF8"] = "1"
os.environ["PYTHONIOENCODING"] = "utf-8"

import psycopg2
from psycopg2.extras import RealDictCursor

# ========== 数据库配置（只改这一处）==========
DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 5432,
    "database": "fin_competition",
    "user": "postgres",
    "password": "123456",
    "options": "-c client_encoding=UTF8" 
}
# ========================================

def get_db_connection():
    """获取数据库连接"""
    conn = psycopg2.connect(**DB_CONFIG)
    return conn