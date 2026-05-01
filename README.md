# 代码质量智能检测系统

## 项目简介

一套轻量化、易部署、可视化的Web端代码质量智能检测工具，集成通义千问大模型能力，实现全维度代码审计、100分制量化评分、精准定位缺陷、输出可落地优化方案。

## 功能特性

- **多格式输入支持**: 支持单文件、多文件、压缩包
- **10种主流语言**: Python、Java、Go、JavaScript、TypeScript、C、C++、C#、PHP、Rust
- **6大核心维度**: 语法正确性、安全合规性、健壮性、性能、可维护性、可扩展性
- **可视化评分**: 100分制 + 等级评定
- **可落地优化**: 具体代码示例 + 最佳实践

## 技术栈

- **前端**: Vue3 + Element Plus
- **后端**: Python FastAPI
- **AI能力**: 通义千问大模型

## 快速开始

### 前置条件

- Python 3.8+
- 通义千问API密钥（获取地址：https://dashscope.console.aliyun.com/）

### 本地部署

#### 1. 启动后端服务

```bash
cd backend
pip install -r requirements.txt
python main.py
```

后端服务将在 http://localhost:8000 启动

#### 2. 打开前端页面

直接在浏览器中打开 `frontend/index.html` 文件即可使用

### Docker部署

```bash
docker-compose up -d
```

## 使用说明

1. 输入通义千问API密钥
2. 选择开发语言
3. 上传代码文件/压缩包
4. 点击"开始检测"
5. 查看检测结果和优化建议

## 项目结构

```
code-quality-checker/
├── backend/
│   ├── main.py              # FastAPI后端主程序
│   └── requirements.txt    # Python依赖
├── frontend/
│   └── index.html       # 前端页面
├── docs/                # 文档
├── Dockerfile         # Docker镜像构建
├── docker-compose.yml # Docker Compose配置
└── README.md          # 项目说明
```

## API文档

启动后端服务后，访问 http://localhost:8000/docs 查看Swagger API文档

## 常见问题

**Q: API密钥在哪里获取？**
A: 访问阿里云百炼平台 https://dashscope.console.aliyun.com/

**Q: 支持哪些压缩格式？**
A: 目前支持.zip格式

**Q: 检测速度如何？**
A: 根据代码量不同，通常需要30秒-2分钟

## 许可证

MIT License
