# Railway 部署指南（Phase 1 免费验证方案）

Railway 是一个可以直接连接 GitHub 仓库、自动部署、自动生成域名的云平台，非常适合 Phase 1 验证。

---

## 一、Railway 部署步骤

### 第1步：注册 Railway 账号

1. 打开 👉 https://railway.app
2. 用 **GitHub 账号登录**（点击 "Login with GitHub"）
3. 授权访问即可

### 第2步：从 GitHub 创建项目

1. 在 Railway 面板点击 **"New Project"**
2. 选择 **"Deploy from GitHub repo"**
3. 选择 `EDTQ-china/qualification-agent` 仓库
4. Railway 会自动识别 `docker-compose.yml`，询问是否使用 Nixpacks 构建
5. 选择 **使用 Docker Compose**

### 第3步：添加环境变量

在 Railway 项目面板 → **Variables** tab，添加以下变量：

```
DEEPSEEK_API_KEY=sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
DATABASE_URL=mysql+aiomysql://root:password@localhost:3306/qualification_agent
REDIS_URL=redis://localhost:6379/0
JWT_SECRET_KEY=your-jwt-secret-key
COS_SECRET_ID=your-cos-secret-id
COS_SECRET_KEY=your-cos-secret-key
COS_BUCKET_NAME=qualification-agent-files
COS_REGION=ap-guangzhou
WX_APPID=your-wx-appid
WX_SECRET=your-wx-secret
```

> ⚠️ **关键**：Railway 的 DATABASE_URL 和 REDIS_URL 需要改成 Railway 自带的插件：
> - 点击 **"+ Add Plugin"** → 选择 **"MySQL"** → Railway 自动生成 `DATABASE_URL`
> - 点击 **"+ Add Plugin"** → 选择 **"Redis"** → Railway 自动生成 `REDIS_URL`

### 第4步：部署

Railway 会自动从 GitHub 构建并部署，大约 3-5 分钟。

部署完成后，Railway 会提供一个免费域名，如：
```
https://qualification-agent.up.railway.app
```

---

## 二、部署后验证

部署完成后访问：
- API 文档：https://qualification-agent.up.railway.app/docs
- 健康检查：https://qualification-agent.up.railway.app/health

---

## 三、后续更新

代码推送到 GitHub 后，Railway 会**自动重新部署**，无需手动操作。

---

## 四、预计费用（Phase 1 免费）

Railway 每月提供 $5 免费额度：
- 1个小项目（1个容器）：约 $1.5/月
- 完全在免费额度内
