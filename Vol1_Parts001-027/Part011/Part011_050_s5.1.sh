cat > /opt/ai-defense-manager/app/core/config.py <<'PY'
from pydantic import Field, HttpUrl
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="AIDM_",
        env_file=None,
        extra="ignore",
    )

    app_name: str = "AI Defense Manager"
    app_version: str = "0.1.0"

    api_host: str = "127.0.0.1"
    api_port: int = Field(default=8000, ge=1024, le=65535)

    ollama_base_url: HttpUrl = "http://192.168.0.180:11434/"

    wazuh_base_url: HttpUrl | None = None
    postgres_host: str | None = None
    postgres_port: int = Field(default=5432, ge=1, le=65535)
    postgres_database: str | None = None

    analysis_timeout_seconds: int = Field(default=60, ge=1, le=600)


settings = Settings()
PY
