import time
import uuid
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from prometheus_client import Counter, Histogram
from app.config import settings
from app.database import Base, engine
from app.routers import health, products, orders
from app.utils.logging import logger

# Prometheus Metrics Definitions
HTTP_REQUESTS_TOTAL = Counter(
    "shopnest_http_requests_total",
    "Total HTTP requests handled by endpoint and status code",
    ["method", "endpoint", "status_code"]
)

HTTP_REQUEST_DURATION_SECONDS = Histogram(
    "shopnest_http_request_duration_seconds",
    "HTTP request execution latency distribution in seconds",
    ["method", "endpoint"],
    buckets=(0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0, 2.5, 5.0)
)

# Initialize FastAPI Application
app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.APP_VERSION,
    description="Production-grade REST API backend for the ShopNest e-commerce cloud platform.",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_url="/openapi.json"
)

# CORS Middleware Configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.middleware("http")
async def monitor_requests_middleware(request: Request, call_next):
    """Measures latency, updates Prometheus metrics, and emits structured access logs."""
    request_id = request.headers.get("X-Request-ID", str(uuid.uuid4()))
    client_ip = request.client.host if request.client else "unknown"
    start_time = time.time()

    # Pass request down pipeline
    response = await call_next(request)

    duration = time.time() - start_time
    duration_ms = round(duration * 1000, 2)
    path = request.url.path

    # Record Prometheus metrics (avoid explosion on non-parameterized IDs)
    endpoint_label = path
    if path.startswith("/api/v1/products/") and len(path.split("/")) > 4:
        endpoint_label = "/api/v1/products/{id}"
    elif path.startswith("/api/v1/orders/") and len(path.split("/")) > 4:
        endpoint_label = "/api/v1/orders/{id}"

    HTTP_REQUESTS_TOTAL.labels(
        method=request.method,
        endpoint=endpoint_label,
        status_code=str(response.status_code)
    ).inc()

    HTTP_REQUEST_DURATION_SECONDS.labels(
        method=request.method,
        endpoint=endpoint_label
    ).observe(duration)

    # Attach tracking header to response
    response.headers["X-Request-ID"] = request_id

    # Emit structured log (exclude high-frequency prometheus scrapes from verbose logs)
    if path not in ("/metrics", "/healthz"):
        extra = {
            "request_id": request_id,
            "client_ip": client_ip,
            "duration_ms": duration_ms
        }
        logger.info(
            f"{request.method} {path} status={response.status_code} in {duration_ms}ms",
            extra=extra
        )

    return response


# Include Subsystem Routers
app.include_router(health.router)
app.include_router(products.router, prefix=settings.API_V1_STR)
app.include_router(orders.router, prefix=settings.API_V1_STR)


@app.on_event("startup")
def on_startup():
    logger.info(f"ShopNest API starting up in [{settings.ENVIRONMENT}] environment.")
    # In non-production, ensure tables are created automatically
    if settings.ENVIRONMENT != "production":
        try:
            Base.metadata.create_all(bind=engine)
            logger.info("Database schema validated / synchronized.")
        except Exception as e:
            logger.warning(f"Database auto-creation skipped or failed: {e}")


@app.on_event("shutdown")
def on_shutdown():
    logger.info("ShopNest API graceful shutdown complete.")
