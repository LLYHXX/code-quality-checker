import os
import shutil
import zipfile
import tempfile
from typing import List, Dict, Optional
from fastapi import FastAPI, File, UploadFile, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel
import httpx

app = FastAPI(title="代码质量智能检测系统")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

UPLOAD_DIR = tempfile.mkdtemp()

SUPPORTED_LANGUAGES = [
    "Python", "Java", "Go", "JavaScript", "TypeScript",
    "C", "C++", "C#", "PHP", "Rust"
]

LANGUAGE_EXTENSIONS = {
    "Python": [".py"],
    "Java": [".java"],
    "Go": [".go"],
    "JavaScript": [".js"],
    "TypeScript": [".ts", ".tsx"],
    "C": [".c", ".h"],
    "C++": [".cpp", ".cc", ".cxx", ".hpp", ".h"],
    "C#": [".cs"],
    "PHP": [".php"],
    "Rust": [".rs"]
}

class AuditRequest(BaseModel):
    language: str
    api_key: str

class AuditResponse(BaseModel):
    score: float
    grade: str
    dimensions: List[Dict]
    issues: List[Dict]
    suggestions: List[Dict]
    overall_suggestion: str

def get_audit_prompt(language: str, code: str) -> str:
    prompt = f"""# 角色设定
你是全球顶级的代码质量审计专家、{language}全栈开发工程师，拥有20年以上生产级代码审计与优化经验，精通{language}的语法规范、官方最佳实践、安全漏洞规则、性能优化方案、架构设计原则。

# 核心任务
对以下用户提交的{language}代码，进行全维度、无死角的质量审计，严格遵循我指定的评分规则、输出格式、内容要求执行，不得有任何遗漏。

# 审计与评分规则
1. 满分固定为100分，按以下6个维度固定权重计算综合得分，扣分精确到小数点后1位
   - 语法与功能正确性（25分）：无语法错误、无逻辑bug、无边界条件缺失、无核心功能异常，出现问题按严重程度扣分，出现导致程序无法运行的问题直接扣完本维度全部分数
   - 安全合规性（25分）：无高危安全漏洞、无敏感信息硬编码、无权限控制缺陷、无注入风险、无内存安全问题，出现高危漏洞直接扣完本维度全部分数
   - 健壮性与容错能力（15分）：有完善的入参校验、异常捕获与处理、容错机制，无程序崩溃风险，缺失按严重程度扣分
   - 性能与执行效率（10分）：无低效算法、无冗余循环、无资源泄漏、无慢查询等性能瓶颈，按影响范围扣分
   - 可维护性与编码规范（15分）：符合{language}官方编码规范，命名清晰见名知意，注释完整准确，代码复用度高，圈复杂度合理，不符合项按数量与影响程度扣分
   - 架构与可扩展性（10分）：模块化设计合理，低耦合高内聚，符合开闭原则，可扩展性强，架构缺陷按影响程度扣分
2. 代码等级定性，必须严格对应最终得分：
   - 0-59分：高危坑代码，不可用，存在严重缺陷，必须重构或大规模修改
   - 60-85分：待优化合格代码，基础功能可用，存在较多可优化点，需针对性修改
   - 86-100分：高质量优秀代码，符合生产级标准，仅需少量细节微调

# 待审计代码内容
```
{code}
```

# 强制输出格式与内容要求
你必须严格按照以下JSON格式输出，不得包含其他内容：
{{
  "score": X.X,
  "grade": "等级结论",
  "dimensions": [
    {{
      "name": "维度名称",
      "max_score": 满分,
      "actual_score": 实际得分,
      "deduction_reason": "扣分原因"
    }}
  ],
  "issues": [
    {{
      "level": "高危/中危/低危/优化建议",
      "location": "代码行/模块",
      "description": "问题描述",
      "impact": "问题影响"
    }}
  ],
  "suggestions": [
    {{
      "issue_index": 0,
      "solution": "改善方法",
      "code_example": "修改后的代码示例",
      "best_practice": "最佳实践说明",
      "benefit": "修改后的收益"
    }}
  ],
  "overall_suggestion": "整体优化建议"
}}

注意：请确保输出是有效的JSON格式，所有双引号都正确转义。"""
    return prompt

async def call_qianwen_api(api_key: str, prompt: str) -> str:
    url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    }
    data = {
        "model": "qwen-plus",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.7
    }
    
    async with httpx.AsyncClient(timeout=120.0) as client:
        response = await client.post(url, headers=headers, json=data)
        response.raise_for_status()
        result = response.json()
        return result["choices"][0]["message"]["content"]

def extract_source_files(directory: str, language: str) -> Dict[str, str]:
    code_files = {}
    extensions = LANGUAGE_EXTENSIONS.get(language, [])
    
    for root, dirs, files in os.walk(directory):
        for file in files:
            if any(file.endswith(ext) for ext in extensions):
                file_path = os.path.join(root, file)
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                        relative_path = os.path.relpath(file_path, directory)
                        code_files[relative_path] = content
                except Exception as e:
                    print(f"Error reading {file_path}: {e}")
    
    return code_files

def combine_code_files(code_files: Dict[str, str]) -> str:
    combined = []
    for path, content in code_files.items():
        combined.append(f"{'='*50}")
        combined.append(f"文件: {path}")
        combined.append(f"{'='*50}")
        combined.append(content)
        combined.append("\n")
    return "\n".join(combined)

def extract_json_from_response(response: str) -> dict:
    try:
        start = response.find('{')
        end = response.rfind('}')
        if start != -1 and end != -1:
            json_str = response[start:end+1]
            import json
            return json.loads(json_str)
    except Exception as e:
        print(f"Error parsing JSON: {e}")
    return None

@app.post("/api/audit", response_model=AuditResponse)
async def audit_code(
    file: UploadFile = File(...),
    language: str = Form(...),
    api_key: str = Form(...)
):
    if language not in SUPPORTED_LANGUAGES:
        raise HTTPException(status_code=400, detail=f"不支持的语言，支持的语言有: {', '.join(SUPPORTED_LANGUAGES)}")
    
    if not api_key:
        raise HTTPException(status_code=400, detail="请提供通义千问API密钥")
    
    temp_dir = tempfile.mkdtemp(dir=UPLOAD_DIR)
    try:
        file_path = os.path.join(temp_dir, file.filename)
        with open(file_path, 'wb') as f:
            shutil.copyfileobj(file.file, f)
        
        extracted_dir = temp_dir
        if file.filename.endswith('.zip'):
            with zipfile.ZipFile(file_path, 'r') as zip_ref:
                zip_ref.extractall(temp_dir)
            os.remove(file_path)
        
        code_files = extract_source_files(extracted_dir, language)
        if not code_files:
            raise HTTPException(status_code=400, detail=f"未找到{language}源码文件")
        
        combined_code = combine_code_files(code_files)
        
        prompt = get_audit_prompt(language, combined_code)
        ai_response = await call_qianwen_api(api_key, prompt)
        
        audit_result = extract_json_from_response(ai_response)
        if not audit_result:
            raise HTTPException(status_code=500, detail="AI响应解析失败，请重试")
        
        return JSONResponse(content=audit_result)
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"处理出错: {str(e)}")
    finally:
        try:
            shutil.rmtree(temp_dir)
        except:
            pass

@app.get("/api/languages")
async def get_supported_languages():
    return {"languages": SUPPORTED_LANGUAGES}

@app.get("/")
async def root():
    return {"message": "代码质量智能检测系统 API 服务已启动"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
