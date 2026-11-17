from datetime import date

from fastapi import FastAPI, Query
from sqlmodel import Session, select

from models import Trade, engine

app = FastAPI(title="seoul-apt-insight")


@app.get("/")
def read_root():
    return {"message": "seoul-apt-insight"}


@app.get("/trades")
def list_trades(
    lawd_cd: str | None = None,  # 구 코드. 예: 11440 (마포구)
    start: date | None = None,  # 이 날짜부터 (포함). 예: 2025-01-01
    end: date | None = None,  # 이 날짜까지 (포함)
    limit: int = Query(default=100, ge=1, le=1000),  # 한 번에 최대 몇 건
    min_price: int | None = None,
) -> list[Trade]:
    """실거래 목록. 필터는 전부 선택이고, 최신 거래부터 돌려준다."""
    stmt = select(Trade)
    if lawd_cd:
        stmt = stmt.where(Trade.lawd_cd == lawd_cd)
    if start:
        stmt = stmt.where(Trade.deal_date >= start)
    if min_price:
        stmt = stmt.where(Trade.price >= min_price)
    if end:
        stmt = stmt.where(Trade.deal_date > end)
    stmt = stmt.order_by(Trade.deal_date.desc(), Trade.id.desc()).limit(limit)

    with Session(engine) as session:
        return session.exec(stmt).all()
