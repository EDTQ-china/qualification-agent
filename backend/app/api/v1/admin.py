# app/api/v1/admin.py - 后台管理模块

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional

router = APIRouter(prefix="/admin", tags=["后台管理"])


# === API 端点 ===

@router.get("/login")
async def admin_login(username: str, password: str):
    """后台登录"""
    return {
        "code": 0,
        "data": {
            "token": "admin_mock_token",
            "admin_id": 1
        }
    }


@router.get("/dashboard")
async def get_dashboard():
    """数据看板"""
    return {
        "code": 0,
        "data": {
            "total_enterprises": 156,
            "total_applications": 423,
            "today_applications": 12,
            "total_ai_cost": 1.87,
            "monthly_cost": 0.45,
            "quota_usage_by_plan": {
                "free": 89,
                "basic": 52,
                "premium": 15
            },
            "top_qualifications": [
                {"name": "信息系统集成三级", "count": 89},
                {"name": "网络安全资质", "count": 56}
            ]
        }
    }


@router.get("/enterprises")
async def list_enterprises(page: int = 1, page_size: int = 20, status: Optional[int] = None, keyword: Optional[str] = None):
    """企业列表"""
    return {
        "code": 0,
        "data": {
            "list": [
                {
                    "id": 1,
                    "enterprise_name": "广州XX科技有限公司",
                    "unified_credit_code": "9144***",
                    "plan_name": "免费版",
                    "usage_count": 3,
                    "status": 1,
                    "created_at": "2026-05-15"
                }
            ],
            "total": 156,
            "page": page,
            "page_size": page_size
        }
    }


@router.get("/qualification-types")
async def list_qualification_types():
    """资质类型管理"""
    return {
        "code": 0,
        "data": [
            {
                "id": 1,
                "code": "CCRC-ITSS3",
                "name": "信息系统集成及服务资质（三级）",
                "status": 1,
                "current_version": "v2025.1",
                "enterprise_count": 89
            }
        ]
    }


@router.get("/ai-usage")
async def get_ai_usage(page: int = 1, page_size: int = 50):
    """AI使用统计"""
    return {
        "code": 0,
        "data": {
            "list": [
                {"date": "2026-05-20", "calls": 45, "tokens": 125000, "cost": 0.125}
            ],
            "total": 1000,
            "page": page,
            "page_size": page_size
        }
    }


@router.get("/training/dashboard")
async def get_training_dashboard():
    """训练数据中心"""
    return {
        "code": 0,
        "data": {
            "total_clauses": 156,
            "total_templates": 45,
            "total_samples": 312,
            "total_training_pairs": 624,
            "quality_score": {
                "overall": 87.5,
                "format": 92,
                "completeness": 85,
                "expression": 88
            }
        }
    }
