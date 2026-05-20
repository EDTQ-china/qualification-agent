# app/api/v1/profile.py - 企业档案模块

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import Optional

router = APIRouter(prefix="/profile", tags=["企业档案"])


# === 请求模型 ===

class BasicInfoRequest(BaseModel):
    basic_info: dict


class TechPersonnelRequest(BaseModel):
    tech_personnel: list[dict]


class ProjectRecordsRequest(BaseModel):
    project_records: list[dict]


class FinancialDataRequest(BaseModel):
    financial_data: list[dict]


# === API 端点 ===

@router.get("")
async def get_profile():
    """获取企业档案"""
    return {
        "code": 0,
        "data": {
            "enterprise_id": 1,
            "basic_info": {
                "registered_capital": 5000000,
                "main_business": "信息系统集成服务",
                "established_date": "2018-06-01"
            },
            "financial_data": [
                {"year": 2024, "revenue": 5000000, "net_profit": 500000}
            ],
            "tech_personnel": [
                {"name": "张三", "certificate": "CISP", "education": "本科"}
            ],
            "project_records": [
                {"name": "XX政务云项目", "amount": 2000000}
            ],
            "certificates": [],
            "completion_rate": 65
        }
    }


@router.post("/basic-info")
async def save_basic_info(req: BasicInfoRequest):
    """保存基本信息"""
    return {"code": 0, "msg": "保存成功"}


@router.post("/tech-personnel")
async def save_tech_personnel(req: TechPersonnelRequest):
    """批量保存技术人员"""
    return {"code": 0, "msg": f"成功保存 {len(req.tech_personnel)} 名技术人员"}


@router.post("/project-records")
async def save_project_records(req: ProjectRecordsRequest):
    """批量保存项目业绩"""
    return {"code": 0, "msg": f"成功保存 {len(req.project_records)} 个项目"}


@router.post("/financial-data")
async def save_financial_data(req: FinancialDataRequest):
    """保存财务数据"""
    return {"code": 0, "msg": f"成功保存 {len(req.financial_data)} 年财务数据"}
