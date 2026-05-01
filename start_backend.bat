@echo off
cd backend
echo 正在安装依赖...
pip install -r requirements.txt
echo.
echo 正在启动后端服务...
echo 服务地址: http://localhost:8000
echo API文档: http://localhost:8000/docs
echo.
python main.py
