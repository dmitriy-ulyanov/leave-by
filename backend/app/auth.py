import logging
from typing import Optional

import jwt
from fastapi import APIRouter, Depends, Header, HTTPException
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .db import get_session
from .logging_config import mask_email
from .models import User
from .schemas import AuthOut, LoginIn, RegisterIn, UserOut
from .security import DUMMY_HASH, create_token, decode_token, hash_password, verify_password

router = APIRouter(prefix="/api/auth", tags=["auth"])
logger = logging.getLogger("leave_by.auth")


def current_user(
    authorization: Optional[str] = Header(default=None),
    session: Session = Depends(get_session),
) -> User:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="Belum masuk. Silakan masuk terlebih dahulu.")
    token = authorization[7:].strip()
    try:
        payload = decode_token(token)
    except jwt.PyJWTError as error:
        logger.warning("Token ditolak (%s)", type(error).__name__)
        raise HTTPException(status_code=401, detail="Sesi tidak valid atau sudah berakhir.")
    user = session.get(User, payload["sub"])
    if user is None:
        logger.warning("Token ditolak (pengguna tidak ditemukan)")
        raise HTTPException(status_code=401, detail="Sesi tidak valid atau sudah berakhir.")
    return user


@router.post("/register", response_model=AuthOut, status_code=201)
def register(payload: RegisterIn, session: Session = Depends(get_session)):
    if session.scalar(select(User).where(User.email == payload.email)) is not None:
        logger.warning("Pendaftaran ditolak: email sudah terdaftar (%s)", mask_email(payload.email))
        raise HTTPException(status_code=409, detail="Email sudah terdaftar")
    user = User(email=payload.email, name=payload.name, password_hash=hash_password(payload.password))
    session.add(user)
    try:
        session.commit()
    except IntegrityError:
        session.rollback()
        logger.warning("Pendaftaran ditolak: bentrok saat menyimpan (%s)", mask_email(payload.email))
        raise HTTPException(status_code=409, detail="Email sudah terdaftar")
    logger.info("Akun baru terdaftar (user=%s)", user.id)
    return AuthOut(token=create_token(user.id), user=UserOut.model_validate(user))


@router.post("/login", response_model=AuthOut)
def login(payload: LoginIn, session: Session = Depends(get_session)):
    user = session.scalar(select(User).where(User.email == payload.email.strip().lower()))
    stored_hash = user.password_hash if user is not None else DUMMY_HASH
    password_ok = verify_password(payload.password, stored_hash)
    if user is None or not password_ok:
        logger.warning("Masuk gagal (email=%s)", mask_email(payload.email.strip().lower()))
        raise HTTPException(status_code=401, detail="Email atau kata sandi salah")
    logger.info("Masuk berhasil (user=%s)", user.id)
    return AuthOut(token=create_token(user.id), user=UserOut.model_validate(user))


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(current_user)):
    return user
