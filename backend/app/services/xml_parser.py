from __future__ import annotations

from datetime import datetime
import xml.etree.ElementTree as ET

from app.models import TemperaturePoint


_VALUE_KEYS = ("value", "temperature", "temp", "temp_c", "temperature_c")
_TIME_KEYS = ("timestamp", "time", "datetime", "date")
_SENSOR_KEYS = ("sensor", "sensor_id", "device")


def _safe_float(value: str | None) -> float | None:
    if value is None:
        return None
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def _parse_iso_datetime(value: str | None) -> datetime | None:
    if not value:
        return None

    candidate = value.strip()
    if candidate.endswith("Z"):
        candidate = candidate[:-1] + "+00:00"

    try:
        return datetime.fromisoformat(candidate)
    except ValueError:
        return None


def _find_first(element: ET.Element, keys: tuple[str, ...]) -> str | None:
    for key in keys:
        attr_value = element.attrib.get(key)
        if attr_value:
            return attr_value

    for child in list(element):
        tag = child.tag.lower()
        if tag in keys and child.text:
            return child.text.strip()

    return None


def parse_temperature_xml(xml_bytes: bytes) -> list[TemperaturePoint]:
    root = ET.fromstring(xml_bytes)

    points: list[TemperaturePoint] = []
    for element in root.iter():
        tag = element.tag.lower()
        if tag not in {"reading", "point", "record", "temperature", "entry"}:
            continue

        raw_time = _find_first(element, _TIME_KEYS)
        raw_temp = _find_first(element, _VALUE_KEYS)
        raw_sensor = _find_first(element, _SENSOR_KEYS)

        timestamp = _parse_iso_datetime(raw_time)
        temperature_c = _safe_float(raw_temp)

        if timestamp is None or temperature_c is None:
            continue

        points.append(
            TemperaturePoint(
                timestamp=timestamp,
                temperature_c=temperature_c,
                sensor=raw_sensor,
            )
        )

    points.sort(key=lambda item: item.timestamp)
    return points
