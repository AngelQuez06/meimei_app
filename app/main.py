from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
from contextlib import asynccontextmanager
import logging

from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import FileResponse, JSONResponse
from fastapi.staticfiles import StaticFiles

from app.api import api_router
from app.config import ROOT, Settings
from app.repositories import Neo4jRepository, OracleRepository
from app.repositories.cart import ShoppingCart
from app.security import SessionStore


def create_app(settings: Settings | None = None) -> FastAPI:
    config = settings or Settings.from_env()

    @asynccontextmanager
    async def lifespan(app: FastAPI):
        # Warm up Oracle pool and Neo4j driver in parallel on startup.
        def init_oracle():
            get_pool = getattr(app.state.oracle, "_get_pool", None)
            if get_pool:
                try:
                    get_pool()
                except Exception:
                    pass

        def init_neo4j():
            get_driver = getattr(app.state.neo4j, "_get_driver", None)
            if get_driver:
                try:
                    get_driver()
                except Exception:
                    pass

        with ThreadPoolExecutor(max_workers=2) as executor:
            f_oracle = executor.submit(init_oracle)
            f_neo4j = executor.submit(init_neo4j)
            f_oracle.result()
            f_neo4j.result()

        yield
        # Close Neo4j driver and Oracle pool on application shutdown.
        driver = getattr(app.state.neo4j, "_driver", None)
        if driver:
            driver.close()
        pool = getattr(app.state.oracle, "_pool", None)
        if pool:
            pool.close(force=True)

    app = FastAPI(title="MeiMei App", version="1.0.0", lifespan=lifespan)
    app.state.settings = config
    app.state.sessions = SessionStore(config.session_ttl_minutes)
    app.state.oracle = OracleRepository(config)
    app.state.cart = ShoppingCart(app.state.oracle)
    app.state.neo4j = Neo4jRepository(config)
    app.include_router(api_router)
    app.mount("/static", StaticFiles(directory=ROOT / "app" / "static"), name="static")

    # Uniform JSON responses for validation, HTTP, and unexpected errors.
    @app.exception_handler(RequestValidationError)
    async def validation_error(_request: Request, exc: RequestValidationError):
        return JSONResponse(status_code=422, content={"ok": False, "error": "Datos inválidos.", "details": exc.errors()})

    @app.exception_handler(HTTPException)
    async def http_error(_request: Request, exc: HTTPException):
        return JSONResponse(status_code=exc.status_code, content={"ok": False, "error": exc.detail})

    @app.exception_handler(Exception)
    async def unexpected_error(_request: Request, _exc: Exception):
        logging.getLogger(__name__).error("Fallo en %s", _request.url.path, exc_info=_exc)
        return JSONResponse(status_code=500, content={"ok": False, "error": "Error interno del servidor."})

    @app.get("/", include_in_schema=False)
    def index():
        return FileResponse(ROOT / "app" / "templates" / "index.html")

    return app


app = create_app()
