-- DB 공부 트랙용 스키마. SQLite의 trade 한 테이블을 3개로 쪼갠다.
-- 실행: mysql -u root < db/01_schema.sql
-- 아직 외래 키(FK)와 보조 인덱스는 일부러 안 건다. 섹션 8(인덱스), 섹션 10(무결성)에서 직접 추가한다.

DROP DATABASE IF EXISTS apt;
CREATE DATABASE apt CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE apt;

-- 서울 25개 구. lawd_cd = 법정동 코드 앞 5자리 (공공데이터 API 파라미터)
CREATE TABLE district (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    lawd_cd CHAR(5)     NOT NULL UNIQUE,
    name    VARCHAR(20) NOT NULL
);

-- 아파트 단지. apt_seq = 공공데이터의 단지 고유번호
CREATE TABLE apt_complex (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    apt_seq     VARCHAR(20)  NOT NULL UNIQUE,
    district_id INT          NOT NULL,
    name        VARCHAR(100) NOT NULL,
    dong        VARCHAR(30)  NOT NULL,
    build_year  SMALLINT     NOT NULL
);

-- 매매 거래 1건 = 1행
CREATE TABLE trade (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    complex_id INT          NOT NULL,
    deal_date  DATE         NOT NULL,
    price      INT          NOT NULL,   -- 만원
    area       DECIMAL(7,3) NOT NULL,   -- 전용면적 ㎡
    floor      SMALLINT     NOT NULL    -- 지하는 음수
);
