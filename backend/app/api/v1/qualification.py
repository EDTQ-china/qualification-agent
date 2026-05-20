# app/api/v1/qualification.py - 资质申报模块

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import Optional

router = APIRouter(prefix="/qualifications", tags=["资质申报"])


# === 请求模型 ===

class ApplyRequest(BaseModel):
    qualification_type_id: int
    application_level: str = "三级"
    custom_data: Optional[dict] = None


# === API 端点 ===

@router.get("/types")
async def get_qualification_types():
    """获取资质类型列表"""
    return {
        "code": 0,
        "data": [
            {
                "id": 1,
                "code": "CCRC-ITSS3",
                "name": "信息系统集成及服务资质（三级）",
                "issuing_authority": "中国电子信息行业联合会",
                "industry_tags": ["信息系统集成", "网络安全"],
                "required_fields_count": 12,
                "description": "适用于从事信息系统集成业务的企业..."
            },
            {
                "id": 2,
                "code": "CISP-2024",
                "name": "网络安全服务资质（CISP）",
                "issuing_authority": "中国信息安全测评中心",
                "industry_tags": ["网络安全", "信息安全"],
                "required_fields_count": 10,
                "description": "适用于从事网络安全服务的企业..."
            },
            {
                "id": 3,
                "code": "HIGH-TECH",
                "name": "高新技术企业认定",
                "issuing_authority": "科技部/税务局",
                "industry_tags": ["高新技术", "研发"],
                "required_fields_count": 15,
                "description": "适用于拥有核心技术知识产权的企业..."
            }
        ]
    }


@router.get("/types/{type_id}")
async def get_qualification_detail(type_id: int):
    """获取资质详情"""
    return {
        "code": 0,
        "data": {
            "id": type_id,
            "code": "CCRC-ITSS3",
            "name": "信息系统集成及服务资质（三级）",
            "required_fields": [
                {"field": "注册资本", "required": True, "min_value": 1000000},
                {"field": "技术人员数量", "required": True, "min_value": 15},
                {"field": "年营业收入", "required": True, "min_value": 2000000}
            ],
            "checklist": [
                {"no": "1", "item": "企业基本情况", "status": "pending"},
                {"no": "2", "item": "人员配置表", "status": "pending"},
                {"no": "3", "item": "财务证明材料", "status": "pending"}
            ]
        }
    }


@router.post("/apply")
async def create_application(req: ApplyRequest):
    """发起资质申报（AI生成文件）"""
    import uuid
    app_no = f"APP-{uuid.uuid4().hex[:12].upper()}"
    return {
        "code": 0,
        "data": {
            "application_id": app_no,
            "status": "generating",
            "estimated_time_seconds": 30,
            "queue_position": 1
        }
    }


@router.get("/applications/{application_id}")
async def get_application(application_id: str):
    """查询申报进度"""
    return {
        "code": 0,
        "data": {
            "application_id": application_id,
            "status": "completed",
            "progress_percent": 100,
            "progress_detail": "文件生成完成",
            "generated_files": [
                {
                    "name": "信息系统集成资质申请书.docx",
                    "url": "https://cos.xxx.com/xxx.docx",
                    "size": 102400,
                    "type": "docx"
                }
            ],
            "ai_cost": 0.005,
            "processing_time_seconds": 28,
            "completed_at": "2026-05-20T14:30:00Z"
        }
    }


@router.get("/applications")
async def list_applications(page: int = 1, page_size: int = 20, status: int | None = None):
    """获取申报记录列表"""
    return {
        "code": 0,
        "data": {
            "list": [
                {
                    "application_id": "APP-123456789ABC",
                    "qualification_name": "信息系统集成及服务资质（三级）",
                    "status": 2,
                    "status_text": "已完成",
                    "created_at": "2026-05-20T14:30:00Z",
                    "ai_cost": 0.005
                }
            ],
            "total": 15,
            "page": page,
            "page_size": page_size
        }
    }
