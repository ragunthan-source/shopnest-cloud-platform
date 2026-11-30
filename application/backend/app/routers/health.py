from datetime import datetime, timezone
from fastapi import APIRouter, Depends, Response, status
from sqlalchemy.orm import Session
from prometheus_client import CONTENT_TYPE_LATEST, generate_latest
from app.config import settings
from app.database import get_db, check_database_connection
from app.schemas import HealthResponse, ReadinessResponse

router = APIRouter(tags=["Health & Monitoring"])


@router.get("/healthz", response_model=HealthResponse, summary="Kubernetes Liveness Probe")
def liveness_check():
    """Liveness probe: returns 200 if the FastAPI application process is alive."""
    return HealthResponse(
        status="ok",
        version=settings.APP_VERSION,
        environment=settings.ENVIRONMENT,
        timestamp=datetime.now(timezone.utc)
    )


@router.get("/readyz", response_model=ReadinessResponse, summary="Kubernetes Readiness Probe")
def readiness_check(response: Response):
    """Readiness probe: validates database connectivity before accepting ingress traffic."""
    is_db_ready = check_database_connection()
    if not is_db_ready:
        response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
        return ReadinessResponse(
            status="degraded",
            database_connected=False,
            details="Database ping timeout or connection rejected"
        )

    return ReadinessResponse(
        status="ready",
        database_connected=True,
        details="All operational dependencies connected"
    )


@router.get("/metrics", summary="Prometheus Scraping Target")
def prometheus_metrics():
    """Exposes internal application Prometheus metrics for Prometheus server scraping."""
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)
