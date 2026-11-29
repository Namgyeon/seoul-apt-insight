-- 직접 치는 연습장. 세션 끝나면 남길 쿼리만 db/NN_섹션.sql로 옮기고 여긴 비운다.
-- 실행: 쿼리 위에 뜨는 ▶ Run, 또는 커서를 쿼리 위에 두고 Cmd+Enter.
USE apt;

-- [섹션 1 직접 치기] 단지가 가장 많은 동 3개
SELECT dong, COUNT(*) AS n
FROM apt_complex
GROUP BY dong
ORDER BY n DESC
LIMIT 3;


-- ============================================================
-- 섹션 2. 조인1 - 내부 조인
-- ============================================================

-- [예시 1] trade에는 complex_id(숫자)만 있다. 단지명은 apt_complex에 있다.
-- JOIN ... ON 으로 "t.complex_id 와 같은 c.id 를 가진 행"을 옆에 붙인다.
SELECT c.name, t.deal_date, t.price
FROM trade t
JOIN apt_complex c ON c.id = t.complex_id
ORDER BY t.price DESC
LIMIT 5;

-- [예시 2] 3개 테이블. JOIN을 한 번 더 쓰면 된다. 구 이름은 district에 있다.
SELECT d.name AS gu, c.name, c.dong, t.deal_date, t.price
FROM trade t
JOIN apt_complex c ON c.id = t.complex_id
JOIN district d   ON d.id = c.district_id
ORDER BY t.deal_date
LIMIT 3;


-- [뼈대 문제] 거래 건수가 가장 많은 단지 5개 (단지명, 건수)
-- 힌트: 예시 1의 JOIN 그대로 + GROUP BY 단지 + COUNT(*) + ORDER BY + LIMIT 5
-- 여기에 쳐:



-- [혼자 풀기] 2025년 10월에 거래된 전용면적 84㎡대(84 이상 85 미만) 거래를
-- 단지별로 묶어서, 거래가 3건 이상인 단지만, 평균 거래가 높은 순으로 3개.
-- 컬럼: 단지명, 건수, 평균가(ROUND로 반올림)
-- 여기에 쳐:



-- [깨뜨리기] 실행하기 전에 먼저 예측해서 말해줘.
-- (a) ON 조건을 c.id = t.id 로 잘못 쓰면 행이 몇 개 나올까? 결과 단지명은 맞을까?
-- (b) ON 자체를 빼면(JOIN apt_complex c 만) 행이 몇 개 나올까?
