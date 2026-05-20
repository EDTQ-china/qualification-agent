# 资质智能体 Qualification Agent

> AI驱动的企业资质申报文件自动生成平台

[![GitHub Stars](https://img.shields.io/github/stars/EDTQ-china/qualification-agent)](https://github.com/EDTQ-china/qualification-agent)
[![Python](https://img.shields.io/badge/python-3.11+-blue)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/fastapi-0.115-green)](https://fastapi.tiangolo.com/)

---

## 产品定位

帮助信息系统集成及网络安全类企业，通过 AI 自动生成资质申报所需文件，把 **3-5天** 的整材料工作缩短到 **30分钟**。

## 功能特性

- ✅ 企业档案管理（一次填写，所有资质通用）
- ✅ AI 自动生成申报文件（Word / PDF）
- ✅ 资质管理看板（有效期提醒、续期预警）
- ✅ SaaS 分层套餐（免费 / 基础版 / 高级版）
- ✅ 后台标准管理（支持政策更新、新资质拓展）
- ✅ AI 训练规范（标准层 + 模板层 + 案例层）

## 技术架构

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  微信小程序  │    │  Web管理后台 │    │  Uni-app    │
│  (用户端)    │    │  (运营端)    │    │  (H5)       │
└──────┬──────┘    └──────┬──────┘    └──────┬──────┘
       │                  │                  │
       └────────────────┬─┴──────────────────┘
                        │
                 ┌──────▼──────┐
                 │  FastAPI    │
                 │  Python 3.11│
                 └──────┬──────┘
                        │
       ┌────────────────┼────────────────┐
       │                │                │
┌──────▼──────┐  ┌──────▼──────┐  ┌──────▼──────┐
│   MySQL 8.0 │  │   Redis 7   │  │  DeepSeek   │
│   (数据)    │  │ (缓存/限流) │  │   API       │
└─────────────┘  └─────────────┘  └─────────────┘
                        │
                 ┌──────▼──────┐
                 │  腾讯云COS  │
                 │ (文件存储)  │
                 └─────────────┘
```

## 快速启动

### 前置要求

- Docker & Docker Compose
- Python 3.11+（本地开发）
- Git

### 方式一：一键启动（推荐）

```bash
# 克隆项目
git clone https://github.com/EDTQ-china/qualification-agent.git
cd qualification-agent

# 配置环境变量
cp .env.example backend/.env
# 编辑 backend/.env 填入真实配置

# 启动全部服务（后端 + MySQL + Redis）
docker-compose up -d

# 访问 API 文档
open http://localhost:8000/docs
```

### 方式二：本地开发

```bash
# 克隆项目
git clone https://github.com/EDTQ-china/qualification-agent.git
cd qualification-agent/backend

# 创建虚拟环境
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# 安装依赖
pip install -r requirements.txt

# 配置环境变量
cp ../.env.example .env

# 初始化数据库（需要本地MySQL）
mysql -u root -p < db/init.sql

# 启动开发服务器
uvicorn app.main:app --reload
```

## 项目结构

```
qualification-agent/
├── backend/                  # FastAPI 后端
│   ├── app/
│   │   ├── api/v1/          # API 路由
│   │   │   ├── auth.py       # 认证模块
│   │   │   ├── profile.py    # 企业档案
│   │   │   ├── qualification.py  # 资质申报
│   │   │   ├── plan.py       # 套餐订阅
│   │   │   └── admin.py      # 后台管理
│   │   ├── core/             # 核心配置
│   │   ├── models/           # 数据库模型
│   │   ├── schemas/          # Pydantic 模型
│   │   ├── services/         # 业务逻辑
│   │   └── main.py           # 应用入口
│   ├── db/
│   │   └── init.sql          # 数据库初始化
│   ├── tests/                # 测试用例
│   ├── requirements.txt      # Python 依赖
│   └── Dockerfile
├── frontend/
│   ├── miniapp/              # Uni-app 小程序
│   └── admin/                 # Vue3 管理后台
├── scripts/                   # 部署脚本
├── docs/                      # 产品文档
├── .env.example               # 环境变量示例
├── docker-compose.yml         # Docker 编排
└── README.md
```

## API 文档

启动后访问：
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## 开发路线图

| 阶段 | 内容 | 状态 |
|------|------|------|
| Phase 1 | 产品原型设计 | ✅ 完成 |
| Phase 2 | 数据库 + API 设计 | ✅ 完成 |
| Phase 3 | 后端骨架开发 | 🔄 进行中 |
| Phase 4 | 前端小程序开发 | ⏳ 待开始 |
| Phase 5 | AI 文件生成集成 | ⏳ 待开始 |
| Phase 6 | 部署上线 | ⏳ 待开始 |

## 技术栈

- **后端**: FastAPI + SQLAlchemy + Pydantic
- **数据库**: MySQL 8.0 + Redis 7
- **AI**: DeepSeek API (¥0.001/1K tokens)
- **文件**: python-docx + 腾讯云 COS
- **小程序**: Uni-app (微信 + H5)
- **管理后台**: Vue3 + Element Plus
- **部署**: Docker + Docker Compose

## 商业模式

| 套餐 | 月费 | 次数/月 | 特色功能 |
|------|------|---------|----------|
| 免费版 | ¥0 | 10次 | 2种资质类型 |
| 基础版 | ¥299 | 100次 | 全部资质类型 + 3个月历史 |
| 高级版 | ¥799 | 不限 | 批量导出 + 专属客服 |

## License

MIT License
