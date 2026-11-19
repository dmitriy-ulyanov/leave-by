import logging
import time
import uuid
from contextlib import asynccontextmanager

from fastapi import Depends, FastAPI, HTTPException, Request, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from sqlalchemy import select
from sqlalchemy.orm import Session

from .auth import current_user
from .auth import router as auth_router
from .db import Base, engine, get_session
from .logging_config import request_id_var, setup_logging
from .models import Trip, User
from .schemas import TripIn, TripOut
from .security import JWT_SECRET_IS_DEFAULT

logger = setup_logging()


@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(engine)
    logger.info("Server siap (database=%s)", engine.url.render_as_string(hide_password=True))
    if JWT_SECRET_IS_DEFAULT:
        logger.warning(
            "JWT_SECRET memakai nilai bawaan. Isi variabel lingkungan JWT_SECRET sebelum dipasang di internet."
        )
    yield
    logger.info("Server berhenti")


app = FastAPI(title="Leave By API", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])
app.include_router(auth_router)


@app.middleware("http")
async def log_requests(request: Request, call_next):
    request_id = request.headers.get("x-request-id") or uuid.uuid4().hex[:12]
    token = request_id_var.set(request_id)
    started = time.perf_counter()
    try:
        try:
            response = await call_next(request)
        except Exception:
            elapsed = (time.perf_counter() - started) * 1000
            logger.exception("%s %s -> 500 tidak tertangani (%d ms)", request.method, request.url.path, elapsed)
            response = JSONResponse(
                status_code=500,
                content={"detail": "Terjadi kesalahan pada server", "requestId": request_id},
            )
        else:
            elapsed = (time.perf_counter() - started) * 1000
            level = logging.ERROR if response.status_code >= 500 else (
                logging.WARNING if response.status_code >= 400 else logging.INFO
            )
            logger.log(level, "%s %s -> %d (%d ms)", request.method, request.url.path, response.status_code, elapsed)
        response.headers["X-Request-ID"] = request_id
        return response
    finally:
        request_id_var.reset(token)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/api/trips", response_model=list[TripOut])
def list_trips(user: User = Depends(current_user), session: Session = Depends(get_session)):
    query = select(Trip).where(Trip.user_id == user.id).order_by(Trip.created_at.desc(), Trip.id)
    return session.scalars(query).all()


@app.get("/api/trips/{trip_id}", response_model=TripOut)
def get_trip(trip_id: str, user: User = Depends(current_user), session: Session = Depends(get_session)):
    trip = session.get(Trip, (user.id, trip_id))
    if trip is None:
        raise HTTPException(status_code=404, detail="Perjalanan tidak ditemukan")
    return trip


@app.put("/api/trips/{trip_id}", response_model=TripOut)
def upsert_trip(
    trip_id: str,
    payload: TripIn,
    user: User = Depends(current_user),
    session: Session = Depends(get_session),
):
    if payload.id != trip_id:
        raise HTTPException(status_code=400, detail="Id pada path dan body harus sama")
    data = payload.model_dump()
    trip = session.get(Trip, (user.id, trip_id))
    if trip is None:
        trip = Trip(user_id=user.id, **data)
        session.add(trip)
    else:
        for key, value in data.items():
            setattr(trip, key, value)
    session.commit()
    return trip


@app.delete("/api/trips/{trip_id}", status_code=204)
def delete_trip(trip_id: str, user: User = Depends(current_user), session: Session = Depends(get_session)):
    trip = session.get(Trip, (user.id, trip_id))
    if trip is None:
        raise HTTPException(status_code=404, detail="Perjalanan tidak ditemukan")
    session.delete(trip)
    session.commit()
    return Response(status_code=204)
