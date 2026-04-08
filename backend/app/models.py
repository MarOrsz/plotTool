from datetime import datetime

from pydantic import BaseModel, Field


class TemperaturePoint(BaseModel):
    timestamp: datetime
    temperature_c: float = Field(..., description="Temperature in Celsius")
    sensor: str | None = None


class TemperatureSeriesResponse(BaseModel):
    points: list[TemperaturePoint]
    count: int
