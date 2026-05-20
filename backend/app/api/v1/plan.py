# app/api/v1/plan.py - 套餐订阅模块

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import Optional

router = APIRouter(prefix="/plans", tags=["套餐订阅"])


# === 请求模型 ===

class CreateSubscriptionRequest(BaseModel):
    plan_id: int
    billing_cycle: str = Field(default="monthly")  # monthly / yearly


# === API 端点 ===

@router.get("")
async def get_plans():
    """获取套餐列表"""
    return {
        "code": 0,
        "data": [
            {
                "id": 1,
                "code": "free",
                "name": "免费版",
                "price_monthly": 0,
                "price_yearly": 0,
                "monthly_limit": 10,
                "features": [],
                "is_current": True
            },
            {
                "id": 2,
                "code": "basic",
                "name": "基础版",
                "price_monthly": 299,
                "price_yearly": 2999,
                "monthly_limit": 100,
                "features": ["支持全部资质类型", "3个月历史记录"],
                "is_current": False
            },
            {
                "id": 3,
                "code": "premium",
                "name": "高级版",
                "price_monthly": 799,
                "price_yearly": 7999,
                "monthly_limit": -1,
                "features": ["不限次数", "12个月历史记录", "批量导出", "专属客服"],
                "is_current": False
            }
        ]
    }


@router.post("")
async def create_subscription(req: CreateSubscriptionRequest):
    """创建订阅（下单）"""
    import uuid
    sub_no = f"SUB-{uuid.uuid4().hex[:12].upper()}"
    return {
        "code": 0,
        "data": {
            "subscription_no": sub_no,
            "amount": 2999,
            "payment_url": "https://pay.xxx.com/order/" + sub_no,
            "qr_code_url": "https://pay.xxx.com/qr/" + sub_no
        }
    }


@router.get("/quota")
async def get_quota():
    """查询当前配额"""
    return {
        "code": 0,
        "data": {
            "plan_code": "free",
            "plan_name": "免费版",
            "used": 3,
            "limit": 10,
            "remain": 7,
            "reset_at": "2026-06-01T00:00:00Z",
            "rate_limit_per_min": 2,
            "is_unlimited": False
        }
    }
