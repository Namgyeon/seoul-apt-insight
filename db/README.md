# db/ — DB 공부 트랙 (MySQL)

커리큘럼과 진도는 루트의 `DB_SYLLABUS.md`. 여기는 세션마다 친 SQL과 실습 데이터.

## 서버
맥에 **Oracle 공식 MySQL 8.0.44**가 이미 설치돼 있고(`/usr/local/mysql`, 부팅 시 자동 시작, 포트 3306) 이걸 쓴다.
brew의 mysql은 클라이언트(`mysql` 명령)만 쓰고 서버는 띄우지 않는다. 두 서버가 같은 포트를 못 쓰기 때문.

## 처음 한 번
1. 공부용 계정 만들기 (root 비밀번호 필요, Workbench나 터미널에서 직접):
   ```sql
   CREATE USER 'study'@'localhost' IDENTIFIED BY '<비밀번호>';
   GRANT ALL PRIVILEGES ON *.* TO 'study'@'localhost';
   ```
2. 비밀번호를 매번 안 치게 `~/.my.cnf`에 저장 (내 계정만 읽을 수 있게 600):
   ```
   [client]
   user=study
   password=<비밀번호>
   ```
3. 스키마 + 데이터:
   ```bash
   mysql < db/01_schema.sql          # apt DB + 테이블 3개 (기존 apt DB는 지우고 다시 만듦)
   python db/make_seed.py            # trades.db → db/02_seed.sql
   mysql apt < db/02_seed.sql        # 데이터 넣기
   mysql apt -e "SELECT COUNT(*) FROM trade"
   ```

## 파일
- `01_schema.sql` — district / apt_complex / trade. FK·인덱스는 일부러 없음(섹션 8, 10에서 추가).
- `make_seed.py` — SQLite `trades.db`를 읽어 INSERT 문 생성. 표준 라이브러리만.
- `02_seed.sql` — 생성된 데이터. 서울 25개 구, 마포구 단지 235개, 거래 4,323건(2024-11~2025-10).
- `NN_*.sql` — 섹션별로 친 쿼리 (세션 끝날 때 추가).
