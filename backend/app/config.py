# qualification-agent - 配置文件
# 运行时加载环境变量

from pydantic_settings import BaseSettings, SettingsConfigDict
from functools import lru_cache


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore"
    )

    # === 应用基础 ===
    APP_NAME: str = "资质智能体"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = False
    API_V1_PREFIX: str = "/api/v1"

    # === 数据库 ===
    DB_HOST: str = "localhost"
    DB_PORT: int = 3306
    DB_USER: str = "root"
    DB_PASSWORD: str = ""
    DB_NAME: str = "qualification_agent"

    @property
    def DATABASE_URL(self) -> str:
        return f"mysql+pymysql://{self.DB_USER}:{self.DB_PASSWORD}@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}?charset=utf8mb4"

    # === Redis ===
    REDIS_HOST: str = "localhost"
    REDIS_PORT: int = 6379
    REDIS_DB: int = 0
    REDIS_PASSWORD: str = ""

    @property
    def REDIS_URL(self) -> str:
        if self.REDIS_PASSWORD:
            return f"redis://:{self.REDIS_PASSWORD}@{self.REDIS_HOST}:{self.REDIS_PORT}/{self.REDIS_DB}"
        return f"redis://{self.REDIS_HOST}:{self.REDIS_PORT}/{self.REDIS_DB}"

    # === JWT ===
    SECRET_KEY: str = "change-this-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7天

    # === DeepSeek AI ===
    DEEPSEEK_API_KEY: str = ""
    DEEPSEEK_BASE_URL: str = "https://api.deepseek.com"
    DEEPSEEK_MODEL: str = "deepseek-chat"
    AI_TEMPERATURE: float = 0.3
    AI_MAX_TOKENS: int = 4000

    # === 腾讯云COS ===
    COS_SECRET_ID: str = ""
    COS_SECRET_KEY: str = ""
    COS_BUCKET: str = ""
    COS_REGION: str = "ap-guangzhou"
    COS_BASE_URL: str = ""

    # === 微信小程序 ===
    WX_APPID: str = ""
    WX_SECRET: str = ""

    # === 限流配置 ===
    RATE_LIMIT_FREE_PER_MIN: int = 2
    RATE_LIMIT_BASIC_PER_MIN: int = 10
    RATE_LIMIT_GLOBAL_PER_MIN: int = 100

    # === 套餐默认配额 ===
    QUOTA_FREE_MONTHLY: int = 10
    QUOTA_BASIC_MONTHLY: int = 100


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
