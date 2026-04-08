from pathlib import Path
import xml.etree.ElementTree as ET

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware

from app.models import TemperatureSeriesResponse
from app.services.xml_parser import parse_temperature_xml


app = FastAPI(title="PlotTool API", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/temperatures/sample", response_model=TemperatureSeriesResponse)
def get_sample_temperatures() -> TemperatureSeriesResponse:
    sample_path = Path(__file__).resolve().parents[1] / "sample_data" / "temperature_sample.xml"
    if not sample_path.exists():
        raise HTTPException(status_code=404, detail="Sample XML file not found")

    xml_bytes = sample_path.read_bytes()
    points = parse_temperature_xml(xml_bytes)
    return TemperatureSeriesResponse(points=points, count=len(points))


@app.post("/api/temperatures/parse", response_model=TemperatureSeriesResponse)
async def parse_temperatures_xml(file: UploadFile = File(...)) -> TemperatureSeriesResponse:
    if not file.filename.lower().endswith(".xml"):
        raise HTTPException(status_code=400, detail="Only .xml files are allowed")

    payload = await file.read()
    try:
        points = parse_temperature_xml(payload)
    except ET.ParseError as exc:
        raise HTTPException(status_code=400, detail=f"Invalid XML: {exc}") from exc

    if not points:
        raise HTTPException(
            status_code=422,
            detail="No valid temperature readings found in XML",
        )

    return TemperatureSeriesResponse(points=points, count=len(points))
