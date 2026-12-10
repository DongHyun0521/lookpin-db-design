-- =====================================================================
-- 설계가 실제 업무 질문에 답할 수 있는지 확인하는 예시 쿼리
-- =====================================================================

-- Q1. 회원 현황: 가입 경로, 레벨, 누적 구매액, 적립금, 등록한 배송지·결제수단 수
SELECT m.identification,
       t.membership_type                              AS 가입경로,
       l.level_name                                   AS 레벨,
       l.cumulative_purchase_amount                   AS 누적구매액,
       l.reserves_held                                AS 보유적립금,
       (SELECT count(*) FROM member_address a WHERE a.member_number = m.member_number)              AS 배송지수,
       (SELECT count(*) FROM member_payment_registration p WHERE p.member_number = m.member_number) AS 결제수단수
FROM member_information m
JOIN member_type  t ON t.membership_type_number = m.membership_type_number
LEFT JOIN member_level l ON l.level_number = m.level_number
ORDER BY m.member_number;

-- Q2. 주문 → 결제 → 매출 흐름: 주문별 결제수단과 결제·매출 상태
SELECT o.order_id,
       m.identification,
       i.item_name,
       o.order_quantity,
       o.total_order_amount,
       pm.payment_method      AS 결제수단,
       ps.payment_description AS 결제상태,
       rs.revenue_description AS 매출상태
FROM orders o
JOIN member_information m           ON m.member_number = o.member_number
JOIN item i                         ON i.item_id = o.item_id
JOIN payment_info p                 ON p.order_id = o.order_id
JOIN member_payment_registration r  ON r.payment_number = p.member_payment_number
JOIN payment_method pm              ON pm.payment_method_number = r.payment_method_number
JOIN payment_status_code ps         ON ps.payment_status_code_id = p.payment_status_code_id
LEFT JOIN revenue rv                ON rv.order_id = o.order_id
LEFT JOIN revenue_status_code rs    ON rs.revenue_status_code_id = rv.revenue_status_code
ORDER BY o.order_id;

-- Q3. 상품별 재고 이력: 입고·출고·반품을 한 테이블(inventory_transaction)에서 집계
SELECT i.item_name,
       sum(t.quantity) FILTER (WHERE t.arrival_id IS NOT NULL)        AS 입고,
       -sum(t.quantity) FILTER (WHERE t.order_id IS NOT NULL)         AS 출고,
       sum(t.quantity) FILTER (WHERE t.return_request_id IS NOT NULL) AS 반품입고,
       sum(t.quantity)                                                AS 순변동
FROM item i
LEFT JOIN inventory_transaction t ON t.item_id = i.item_id
GROUP BY i.item_id, i.item_name
ORDER BY i.item_id;

-- Q4. 결제수단별 매출 비중 (환불된 결제 제외, 분석 테이블 없이 원천 데이터로 계산)
SELECT pm.payment_method,
       count(*)                                                    AS 결제건수,
       sum(p.payment_amount)                                       AS 결제금액,
       round(sum(p.payment_amount) * 100.0 / sum(sum(p.payment_amount)) OVER (), 1) AS 비중_퍼센트
FROM payment_info p
JOIN member_payment_registration r ON r.payment_number = p.member_payment_number
JOIN payment_method pm             ON pm.payment_method_number = r.payment_method_number
WHERE p.payment_status_code_id <> 4
GROUP BY pm.payment_method
ORDER BY 결제금액 DESC;

-- Q5. 상품별 리뷰 요약: 평균 평점과 "사이즈가 크다/작다" 응답 수
SELECT i.item_name,
       count(rv.review_id)                                 AS 리뷰수,
       round(avg(rv.review_rated), 2)                      AS 평균평점,
       count(*) FILTER (WHERE sr.size_content = '작음')    AS 작다,
       count(*) FILTER (WHERE sr.size_content = '큼')      AS 크다
FROM item i
LEFT JOIN review rv             ON rv.item_id = i.item_id
LEFT JOIN review_size_rating sr ON sr.size_rated = rv.size_rated
GROUP BY i.item_id, i.item_name
ORDER BY i.item_id;

-- Q6. 결산: 계산 컬럼(final_profit)으로 기간별 최종 이익과 이익률
SELECT settlement_period_start, settlement_period_end,
       total_revenue, total_purchase_order_amount, other_expenses,
       final_profit,
       round(final_profit * 100.0 / total_revenue, 1) AS 이익률_퍼센트
FROM settlement_report
ORDER BY settlement_period_start;
