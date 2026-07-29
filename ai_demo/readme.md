```markdown
# AI Demo 运行说明
## 环境准备
1. 预先安装 Ollama 软件
2. 拉取开源代码大模型（仅首次执行）
```cmd
ollama pull qwen2.5-coder:7b
```
3. 打开CMD终端，切换至项目目录
```cmd
cd Desktop\fin_competition\ai_demo
```
4. 安装Python依赖包（仅首次执行）
```cmd
# LangChain 主线Demo依赖
pip install langchain langchain-ollama
# LlamaIndex 对比Demo依赖
pip install llama-index llama-index-llms-ollama
```

## 启动运行
> ⚠️ 运行代码前，请确认Ollama保持后台启动
```cmd
# LangChain NL2SQL 主实验程序
python langchain_nl2sql.py

# LlamaIndex NL2SQL 对比实验程序
python llamaindex_nl2sql.py
```

## 辅助常用命令
```cmd
# 查看本地已下载模型
ollama list
# 模型交互式测试
ollama run qwen2.5-coder:7b
# 查看当前目录
cd
# 查看目录内文件
dir
```
```

你直接完整复制，覆盖你 `readme.md` 文件内容即可。