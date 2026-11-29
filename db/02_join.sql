-- 섹션 2. 조인1 - 내부 조인 (2026-11-29)
-- 학습자가 직접 친 쿼리 + Claude 예시. 모든 예시는 "질문 → 분해 → 쿼리" 순서.
USE apt;

-- [예시 1] 질문: "마포구에서 제일 비싸게 팔린 거래 5건은 어느 단지, 언제, 얼마였나?"
--   1) 보여줄 것: 단지명, 거래일, 가격
--   2) 어디 있나: 거래일·가격은 trade, 단지명은 apt_complex
--   3) 잇는 열쇠: trade.complex_id = apt_complex.id
--   4) 순서·개수: 비싼 순 5건
SELECT c.name, t.deal_date, t.price
FROM trade t
JOIN apt_complex c ON c.id = t.complex_id
ORDER BY t.price DESC
LIMIT 5;

-- [예시 2] 질문: "가장 오래된 거래 3건을 구 이름까지 붙여서"
--   trade → apt_complex → district 두 번 건너간다.
SELECT d.name AS gu, c.name, c.dong, t.deal_date, t.price
FROM trade t
JOIN apt_complex c ON c.id = t.complex_id
JOIN district d   ON d.id = c.district_id
ORDER BY t.deal_date
LIMIT 3;

-- [뼈대 문제] 질문: "어느 단지가 가장 자주 거래됐나? 상위 5개"  (학습자 작성)
-- 처음엔 GROUP BY c.name만 썼다가, 같은 이름의 다른 단지(두영이지안 3곳, 성신 2곳 등)가
-- 한 바구니로 합쳐지는 걸 보고 c.id를 열쇠로 추가.
select c.name, count(*) as `거래건수`
from trade t
join apt_complex c ON t.complex_id = c.id
group by c.id, c.name
order by `거래건수` desc
limit 5;
-- 더클래시 131 / 마포프레스티지자이 117 / 성산시영(대우) 109 / 마포래미안푸르지오4단지 105 / 우성 101

-- [혼자 풀기] 질문: "2025년 10월에 거래된 전용 84㎡대(84 이상 85 미만)만 놓고,
--   거래 3건 이상인 단지 중 평균 거래가 높은 3개"  (학습자 작성)
-- 겪은 것: 날짜를 백틱으로 써서 컬럼 취급됨(값은 작은따옴표) /
--   묶은 뒤 ORDER BY t.price → 1055 에러(묶은 뒤엔 GROUP BY 컬럼이나 집계값만) /
--   WHERE(행 조건)와 HAVING(바구니 조건) 구분 / "85 미만"은 BETWEEN이 아니라 < 85.
select c.name, count(*) as `건수`, ROUND(avg(t.price)) as `평균가`
from trade t
join apt_complex c ON t.complex_id = c.id
where t.deal_date >= '2025-10-01' AND t.deal_date < '2025-11-01'
  AND t.area >= 84 AND t.area < 85
group by c.id, c.name
having count(*) >= 3
order by `평균가` desc
limit 3;
-- 마포프레스티지자이 6건 287417 / 더클래시 3건 261667 / 래미안웰스트림 3건 255667

-- [깨뜨리기] 조인은 "모든 조합을 만든 뒤 ON이 참인 것만 남긴다"로 생각한다.
-- (a) 열쇠를 잘못 잡으면: 거래 번호 = 단지 번호인 1~235만 남고, 붙은 단지명은 엉터리. 에러 없음.
SELECT COUNT(*) AS wrong_key_rows FROM trade t JOIN apt_complex c ON t.id = c.id;        -- 235
-- (b) ON을 빼면: 거르는 단계가 없어 4,323 × 235 = 1,015,905행. MySQL은 에러 안 냄.
SELECT COUNT(*) AS no_on_rows FROM trade t JOIN apt_complex c;                            -- 1015905
