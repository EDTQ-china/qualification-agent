# app/api/v1/router.py - API v1 总路由

from fastapi import APIRouter
from app.api.v1 import auth, profile, qualification, plan, admin

router = APIRouter()

# 挂载各模块路由
router.include_router(auth.router, tags=["认证模块"])
router.include_router(profile.router, tags=["企业档案"])
router.include_router(qualification.router, tags=["资质申报"])
router.include_router(plan.router, tags=["套餐订阅"])
router.include_router(admin.router, tags=["后台管理"])
