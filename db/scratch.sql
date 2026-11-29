-- 직접 치는 연습장. 세션 끝나면 남길 쿼리만 db/NN_섹션.sql로 옮기고 여긴 비운다.
-- 실행: 커서를 쿼리 위에 두고 Cmd+Enter (Database Client 확장), 또는 쿼리 위의 ▶ Run.
USE apt;

-- [섹션 1 직접 치기] 단지가 가장 많은 동 3개
SELECT dong, COUNT(*) AS n
FROM apt_complex
GROUP BY dong
ORDER BY n DESC
LIMIT 3;
