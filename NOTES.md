# 배운 것 노트

## 2026-11-01 — 1주차 완료 (GET / POST / pydantic)
- **pydantic = zod**: 함수 파라미터에 `pc: PcCreate`라고 쓰면 FastAPI가 알아서 검증하고, 실패하면 내 함수 실행 전에 422를 돌려준다. (path param도 body도 같은 원리)
- **점 vs 대괄호**: dict는 `pc["name"]`, 클래스 인스턴스(pydantic 모델)는 `pc.name`. JS는 둘이 같지만 Python은 구분한다. `len(pcs)`는 함수이고 `.length`가 아니다.
- **메모리 변수는 서버 끄면 사라진다**: `pcs` 리스트는 프로세스 RAM에 있어서 재시작하면 코드의 초기값 3개로 돌아감 (`useState` 새로고침과 같음). 그래서 DB가 필요하다.
- 다음 할 일: SQLite로 `pcs`를 디스크에 저장하기

## 2026-11-02 — 2주차 시작 (sqlite3 기본)
- **SQLite = 파일 하나짜리 DB**: `sqlite3.connect("app.db")`로 열고, SQL 문자열을 `cur.execute()`로 던진다. Python이 SQL로 바뀌는 게 아니라, Python이 SQL을 DB에 전달하는 구조. 서버 꺼도 파일은 남는다.
- **흐름은 항상 connect → cursor → execute → (commit) → fetch → close**. INSERT/UPDATE/DELETE는 `commit()` 없으면 저장 안 됨. 서버 안에선 요청마다 함수 **안에서** 열고 꼭 `close()`.
- **fetchone()은 없으면 None** (JS의 null). 그래서 `if row is None: 404`. 원소 1개 튜플은 `(2,)` 쉼표 필수, `(2)`는 그냥 숫자. SELECT 결과 기본은 튜플이라 `row[1]`로 꺼내야 함.
- 다음 할 일: `conn.row_factory = sqlite3.Row` + `[dict(row) for row in rows]`로 `/pcs` 응답을 `{"id":1,"name":"mac"}` 모양으로 바꾸기. 그다음 GET /pcs/{id}, POST 순서로 DB화.

## 2026-11-03 — 로드맵 개정 (코딩 없음)
- **학습법 전환**: 빈칸 채우기 폐기. Claude가 코드 짜고 나는 읽고 질문 답하기. 직접 치는 건 단계당 수정 1개. 근거: 공식 가이드들 공통 "코스 1개 + 깨지는 프로젝트 2~3개 + evals/배포".
- **12주 로드맵 확정** (ROADMAP.md): CRUD → Claude SDK 직접 → tool use/에이전트 루프 → MCP → RAG → 자동화·evals → Docker 배포. 수학·파인튜닝 스킵. 채용공고 필수 = Python·LLM·RAG·API·모니터링.
- **주제 = 내 실제 업무**: 콘솔PC → 원격으로 각 PC 들어가 용량·캡쳐 받아적고 PPT 결재. 구조: 각 PC 수집 스크립트 → FastAPI 서버+DB → LLM 요약/이상탐지 → PPT 자동 생성. 공부할 땐 맥에서 가짜 PC 스크립트로 시뮬레이션.
- 다음 할 일: PC마다 실제로 기록하는 항목(드라이브별 용량? 백업 성공/실패? 캡쳐?) 알려주기 → 그걸로 SQLModel `Pc` 모델 + CRUD 4개 작성.

## 2026-11-09 — 주제 변경 (코딩 없음)
- 백업일지는 "의미 없음"으로 폐기. 기준을 "이직 시장에서 눈에 띄는 것 + 데이터 많고 예측으로 인사이트 내는 것"으로 잡음.
- **새 주제: 서울 아파트 실거래가 인사이트.** 공공 API → DB → pandas 분석 → scikit-learn 예측 → Claude가 자연어 인사이트 + 채팅/MCP/자동 리포트. 공고에서 ML 38%, 데이터 파이프라인 18%까지 커버.
- 로드맵 구조는 동일(수집→분석→예측→LLM→MCP→RAG→자동화→배포), ML 2~5주 추가.
- 다음 할 일: 공공데이터포털 인증키 발급(숙제) → 1주차 데이터 수집 코드.

## 2026-11-11 — API 키 확인 (코딩 없음)
- 키 복사 실수(한글/특수문자 섞임)로 "등록되지 않은 서비스키". 공공데이터 키는 영문·숫자·`+/=` 88자, Decoding 키를 써야 함.
- 쿼리스트링에 넣을 땐 URL 인코딩 필요(`urllib.parse.quote`). 안 하면 400.
- 실거래가 API는 XML 응답. 가격은 `"260,000"` 문자열(만원), 날짜는 년/월/일 분리 → 적재할 때 변환 필요.
- 다음 할 일: fetch_trades.py + Trade 모델 + 마포구 1년치 적재.

## 2026-11-12 — fetch_trades.py 읽기
- **에러 체크가 두 겹인 이유**: `raise_for_status()`는 httpx가 상태 코드(4xx/5xx)만 봄. `resultCode != "000"`은 우리가 직접 본문 XML 태그를 꺼내 비교. 공공 API는 상태 200인데 본문에 실패 코드(예: 22 한도 초과)를 넣어 보내는 경우가 있음.
- **httpx = axios 같은 라이브러리**, `resp`는 요청이 아니라 응답. `numOfRows`는 "페이지당 최대"지 "N건 가져와"가 아님.
- **API 붙일 땐 문서 + 실제 호출 둘 다 본다.** 기술문서(docs/)에서 000은 응답 샘플에만 있고, 에러 표에 `03 No Data`가 있음 → 거래 0건인 달은 에러로 죽는 버그 발견.
- 다음 할 일: (직접 수정) `fetch_month`에서 resultCode `03`이면 `return []`. 그다음 Trade 모델 + DB 적재.

## 2026-11-12 (2차) — SQLModel 모델 + DB 적재
- **SQLModel = zod 스키마가 곧 DB 테이블.** 클래스에 `price: int` 쓰면 컬럼이 됨. `CREATE TABLE`을 대신 만들어줌. 컬럼 뜻은 docs/COLUMNS.md.
- **트랜잭션**: "지우기 + 넣기"를 commit 한 번으로 묶음. commit 없이 끝나면 전부 취소되고 DB는 그대로. 화면에 찍힌 건수는 API에서 받은 개수일 뿐.
- **멱등성(같은 걸 여러 번 돌려도 결과가 같음)**: 그 구·그 달을 먼저 지우고 넣어서 재실행해도 중복 없음. delete 빠지면 건수가 2배.
- 다음 할 일: main.py의 pcs 코드를 걷어내고 `GET /trades`(구·기간 필터) API 만들기.

## 2026-11-17 — GET /trades 조회 API
- **쿼리 파라미터 = 경로에 없는 함수 인자.** `start: date | None = None`이라고 쓰면 `?start=2025-10-01`을 날짜로 바꿔주고, 형식이 틀리면 내 함수 전에 422. `Query(le=1000)`로 범위도 막음.
- **필터 값은 변수로.** `Trade.price >= min_price`처럼 사용자가 보낸 값을 쓴다. 숫자를 박으면 무슨 값을 보내도 똑같이 걸러진다. `Trade.min_price`처럼 DB에 없는 컬럼을 쓰면 `AttributeError`(서버 500).
- **검색 결과 0건은 404가 아니라 200 + `[]`.** 날짜를 거꾸로 넣어도 각 거래 날짜를 start·end와 따로 비교할 뿐이라 에러 없이 0건. 막으려면 `start > end` 검사를 따로 넣어야 함.
- 다음 할 일: router 분리(trades 코드를 별도 파일로) + `start > end`면 422.

## 2026-11-29 — DB 트랙 시작 (섹션 1: MySQL 세팅 + 데이터 이관)
- **MySQL은 서버.** SQLite는 파일을 열지만 MySQL은 떠 있는 프로세스(포트 3306)에 계정으로 접속한다. 클라이언트(터미널 `mysql`, VS Code 확장, Workbench)는 여러 개여도 서버는 하나라 어디서 넣든 같은 데이터가 보인다.
- **트랜잭션 안에서 죽으면 전부 0건.** 시드 파일이 세 번째 1,000건에서 죽으면 COMMIT 전이라 trade뿐 아니라 district·apt_complex까지 롤백. 안 감쌌으면 2,000건만 남는 "반만 들어간 DB"가 되고 그게 더 위험.
- **SELECT 뒤 목록 = 보여줄 컬럼.** 조건이나 정렬에 안 쓰여도 결과에 넣고 싶으면 적는다. `trades.map(t => ({name, deal_date, price}))`의 필드 고르기와 같다.

### 트러블슈팅 (Claude가 만났고, 학습자는 결과만 봤던 것들)
1. **brew 설치가 꼬임.** 증상: `brew install mysql`이 끝났다는데 `mysql` 명령이 없음. 좁히기: `brew list mysql`로 파일 목록을 보니 `Cellar/mysql/26.10.0.1/26.10.0.1/bin/`처럼 한 겹 더 들어가 있음. 원인: 전날 설치가 중간에 끊겨 남은 폴더 위에 재설치가 풀림. 해결: `brew uninstall` 후 다시 `brew install`. 교훈: "설치됐다"는 메시지보다 실제 실행 파일 위치를 확인.
2. **포트 3306 충돌.** 증상: `brew services start mysql`은 성공이라는데 접속하면 `Access denied for user 'root'`. 좁히기: 에러 로그(`/opt/homebrew/var/mysql/*.err`)에 `Bind on TCP/IP port: Address already in use`, `ps aux | grep mysqld`에 `/usr/local/mysql/bin/mysqld` (Oracle 공식 8.0.44, Workbench 설치 때 같이 들어와 부팅 시 자동 실행). 원인: brew 서버가 못 뜨고 10초마다 재시도, 접속은 기존 서버로 가서 root 비밀번호를 요구. 해결: brew 서비스 중단, 기존 8.0.44 사용, `study` 계정 생성. 교훈: "성공했다"는 서비스 메시지와 "실제로 떠 있나"는 다르다. 로그 먼저.
3. **터미널 한글 `????`.** 증상: 단지명이 전부 `?`. 좁히기: `HEX(name)`은 정상 UTF-8 바이트, `SHOW VARIABLES LIKE 'character_set%'`에 client/results가 latin1. 원인: 터미널 클라이언트가 latin1로 접속 신고 → 서버가 결과를 latin1로 변환하며 한글이 `?`로. 저장 데이터는 무사. 해결: `~/.my.cnf`에 `default-character-set=utf8mb4`. 교훈: 한글 깨짐은 저장/전송/파일 중 어느 단계인지 `HEX()`로 가른다.
- 다음 할 일: 섹션 2 조인 — scratch.sql의 뼈대 문제(단지별 거래 건수 top 5)부터.

## 2026-11-29 (3차) — 섹션 2 내부 조인 (`db/02_join.sql`)
학습 방식 개정: 시작 퀴즈 → 개념 → "질문 → 분해 → 쿼리" 예시 → 뼈대 문제 → 혼자 풀기 → 깨뜨리기 → 내 말로 설명 → 커밋.
- **JOIN ON = 행의 값끼리 잇기.** 별칭(t, c)은 부르는 이름일 뿐이고, 실제로 연결되는 건 "거래 행의 complex_id 값 = 단지 행의 id 값". 고유한 건 한쪽(c.id)뿐이라 1:N. 조인은 "모든 조합 만든 뒤 ON이 참인 것만 남김"으로 생각하면 예측이 된다: ON 빼면 4,323×235=1,015,905행, 열쇠 잘못 잡으면 에러 없이 엉터리 235행.
- **WHERE는 행 조건, HAVING은 바구니(그룹) 조건.** "면적 84 이상"은 행만 보면 알아서 WHERE, "거래 3건 이상"은 묶어 세어야 알아서 HAVING. 묶은 뒤엔 GROUP BY 컬럼과 집계값만 쓸 수 있다(ORDER BY t.price → 1055 에러).
- **GROUP BY 열쇠는 그 대상의 고유값(id).** 이름으로 묶으면 같은 이름의 다른 단지(두영이지안 3곳)가 한 바구니로 합쳐진다. "같은 값이 여러 줄"은 DISTINCT, "다른 것이 합쳐짐"은 GROUP BY 열쇠 문제. 값 자체가 기준이면(동별, 월별) 값으로 묶는 게 맞다.
- 자잘한 것: 백틱은 이름, 작은따옴표는 값. 날짜 범위는 `>= 시작 AND < 다음날`(BETWEEN은 양끝 포함, DATETIME에서 월말 누락). 쿼리는 FROM부터 쓰고 SELECT는 마지막.
- 다음 할 일: 섹션 3 외부 조인 — "거래가 0건인 단지도 나오게"가 출발 질문.
