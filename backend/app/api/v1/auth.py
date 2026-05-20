# app/api/v1/auth.py - 认证模块

from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, Field
from datetime import datetime, timedelta
from jose import jwt

from app.config import settings

router = APIRouter(prefix="/auth", responses={401: {"code": 2001, "msg": "未登录"}})


# === 请求/响应模型 ===

class SendCodeRequest(BaseModel):
    phone: str = Field(..., min_length=11, max_length=11)
    type: str = Field(default="login")  # login / register


class LoginRequest(BaseModel):
    phone: str
    code: str = Field(..., min_length=4, max_length=6)
    invite_code: str | None = None


class TokenData(BaseModel):
    enterprise_id: int
    phone: str


# === 模拟验证码存储（实际用Redis）===
_mock_codes = {}


def create_access_token(data: dict) -> str:
    expire = datetime.utcnow() + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode = {**data, "exp": expire}
    return jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


# === API 端点 ===

@router.post("/send-code")
async def send_code(req: SendCodeRequest):
    """发送验证码"""
    # 模拟：生成4位随机码
    import random
    code = str(random.randint(1000, 9999))
    _mock_codes[req.phone] = code
    print(f"[Mock SMS] 验证码 {code} 已发送到 {req.phone}")
    return {"code": 0, "msg": "验证码已发送"}


@router.post("/login")
async def login(req: LoginRequest):
    """验证码登录/注册"""
    # 验证验证码
    stored_code = _mock_codes.get(req.phone)
    if not stored_code or stored_code != req.code:
        raise HTTPException(status_code=400, detail="验证码错误或已过期")

    # 模拟：清除验证码
    _mock_codes.pop(req.phone, None)

    # 模拟：查询或创建企业
    enterprise_id = 1  # 实际查数据库
    is_new_user = True   # 实际判断

    token = create_access_token({"enterprise_id": enterprise_id, "phone": req.phone})

    return {
        "code": 0,
        "data": {
            "token": token,
            "expires_in": settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            "enterprise": {
                "id": enterprise_id,
                "enterprise_name": "广州XX科技有限公司",
                "plan_code": "free",
                "plan_expire_at": None
            },
            "is_new_user": is_new_user
        }
    }


@router.post("/logout")
async def logout():
    """退出登录"""
    return {"code": 0, "msg": "已退出登录"}


@router.get("/me")
async def get_me():
    """获取当前用户信息"""
    return {
        "code": 0,
        "data": {
            "user_id": 1,
            "phone": "138****8000",
            "enterprise": {
                "id": 1,
                "enterprise_name": "广州XX科技有限公司",
                "plan_code": "free"
            },
            "quota": {
                "used": 3,
                "limit": 10,
                "remain": 7,
                "reset_at": "2026-06-01T00:00:00Z"
            }
        }
    }
