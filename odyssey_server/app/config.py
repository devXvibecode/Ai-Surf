from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "Odyssey Browser API"
    debug: bool = False

    # Database
    database_url: str = "sqlite+aiosqlite:///./odyssey.db"

    # AI Providers
    openai_api_key: str = ""
    anthropic_api_key: str = ""
    nvidia_api_key: str = ""
    nvidia_model: str = "nvidia/nemotron-3-super-120b-a12b"
    active_ai_provider: str = "nvidia"

    # Server
    host: str = "0.0.0.0"
    port: int = 8000
    cors_origins: str = "*"

    model_config = {"env_file": ".env", "env_file_encoding": "utf-8", "extra": "ignore"}


settings = Settings()
