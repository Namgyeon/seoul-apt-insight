"""trades.db(SQLite) → db/02_seed.sql(MySQL INSERT 문) 생성.

실행: python db/make_seed.py
그다음: mysql -u root apt < db/02_seed.sql
표준 라이브러리만 쓴다. 드라이버 없이 SQL 파일로 넘기는 게 제일 단순해서.
"""
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "trades.db"
OUT = ROOT / "db" / "02_seed.sql"

# 서울 25개 구 법정동 코드 (앞 5자리)
DISTRICTS = [
    ("11110", "종로구"), ("11140", "중구"), ("11170", "용산구"), ("11200", "성동구"),
    ("11215", "광진구"), ("11230", "동대문구"), ("11260", "중랑구"), ("11290", "성북구"),
    ("11305", "강북구"), ("11320", "도봉구"), ("11350", "노원구"), ("11380", "은평구"),
    ("11410", "서대문구"), ("11440", "마포구"), ("11470", "양천구"), ("11500", "강서구"),
    ("11530", "구로구"), ("11545", "금천구"), ("11560", "영등포구"), ("11590", "동작구"),
    ("11620", "관악구"), ("11650", "서초구"), ("11680", "강남구"), ("11710", "송파구"),
    ("11740", "강동구"),
]


def q(s: str) -> str:
    """SQL 문자열 리터럴로 감싸기. 작은따옴표는 두 번 써서 이스케이프."""
    return "'" + s.replace("'", "''") + "'"


def main() -> None:
    conn = sqlite3.connect(SRC)
    rows = conn.execute(
        "SELECT lawd_cd, apt_seq, apt_name, dong, build_year, price, area, floor, deal_date "
        "FROM trade ORDER BY deal_date, id"
    ).fetchall()

    district_id = {code: i + 1 for i, (code, _) in enumerate(DISTRICTS)}

    # 단지: apt_seq 기준으로 한 번만. 처음 본 순서대로 id 부여.
    complexes: dict[str, tuple[int, str, str, str, int]] = {}
    for lawd_cd, apt_seq, name, dong, build_year, *_ in rows:
        if apt_seq not in complexes:
            complexes[apt_seq] = (len(complexes) + 1, lawd_cd, name, dong, build_year)

    lines = [
        "-- 자동 생성 파일 (db/make_seed.py). 손으로 고치지 말 것.",
        "USE apt;",
        "SET NAMES utf8mb4;",
        "START TRANSACTION;",
        "",
        "INSERT INTO district (id, lawd_cd, name) VALUES",
        ",\n".join(f"({district_id[c]}, {q(c)}, {q(n)})" for c, n in DISTRICTS) + ";",
        "",
        "INSERT INTO apt_complex (id, apt_seq, district_id, name, dong, build_year) VALUES",
        ",\n".join(
            f"({cid}, {q(seq)}, {district_id[lawd]}, {q(name)}, {q(dong)}, {by})"
            for seq, (cid, lawd, name, dong, by) in complexes.items()
        ) + ";",
        "",
    ]

    # 거래는 1000건씩 끊어서 INSERT (한 문장이 너무 길어지지 않게)
    batch: list[str] = []
    for lawd_cd, apt_seq, name, dong, build_year, price, area, floor, deal_date in rows:
        cid = complexes[apt_seq][0]
        batch.append(f"({cid}, {q(deal_date)}, {price}, {area}, {floor})")
        if len(batch) == 1000:
            lines.append("INSERT INTO trade (complex_id, deal_date, price, area, floor) VALUES\n" + ",\n".join(batch) + ";")
            batch = []
    if batch:
        lines.append("INSERT INTO trade (complex_id, deal_date, price, area, floor) VALUES\n" + ",\n".join(batch) + ";")

    lines += ["", "COMMIT;", ""]
    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"district {len(DISTRICTS)}, apt_complex {len(complexes)}, trade {len(rows)} → {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
