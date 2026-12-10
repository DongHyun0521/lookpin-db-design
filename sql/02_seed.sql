-- =====================================================================
-- 예시 데이터 (모두 가상의 값)
-- 회원 2명이 주문·결제·반품·리뷰까지 하는 흐름이 서로 맞물리도록 구성
-- =====================================================================

-- 1. 회원 ---------------------------------------------------------------
INSERT INTO member_type (membership_type_number, membership_type) VALUES
    (1, '이메일'), (2, '카카오'), (3, '네이버');

INSERT INTO member_level (level_number, level_name, rating_score, accrual_percentage, cumulative_purchase_amount, reserves_held) VALUES
    (1, 'Lv.8', 68023, 0.20, 590020, 9021),
    (2, 'Lv.3',  1200, 0.05,  85000, 1200);

INSERT INTO member_size (size_number, height, weight, top_size, bottom_size, shoe_size) VALUES
    (1, 183.20, 76.69, '105', '32', '270'),
    (2, 165.00, 55.00, '95',  '28', '245');

INSERT INTO member_refund_account (refund_account, bank_name, refund_account_number, deposit_name) VALUES
    (1, '국민은행', '000000-00-000001', '홍길동'),
    (2, '신한은행', '000-000-000002',   '김예시');

-- 비밀번호는 평문이 아닌 SHA-256 해시로 저장 (예시 값)
INSERT INTO member_information (member_number, size_number, refund_account, level_number, membership_type_number,
                                identification, password, phone_number, agree_required_terms, agree_optional_terms, customs_code) VALUES
    (1, 1, 1, 1, 3, 'sample_user01', '1e3bca8b4769f03905172ac3d909514355ffe8af7d8f1602afd59347659a3d1c', '010-0000-0001', TRUE, TRUE,  'P000000000001'),
    (2, 2, 2, 2, 1, 'sample_user02', 'e60db463df64f927cbd20e4867c883e4f5fe6b32e6c0380f876ae876a0521e5e', '010-0000-0002', TRUE, FALSE, NULL);

INSERT INTO member_address (address_number, member_number, address_name, recipient_name, recipient_phone, postal_code, address, detail_address) VALUES
    (1, 1, '집',   '홍길동', '010-0000-0001', '00001', '서울특별시 예시구 예시로 1', '101동 101호'),
    (2, 1, '회사', '홍길동', '010-0000-0001', '00002', '서울특별시 예시구 예시로 2', '5층'),
    (3, 2, '집',   '김예시', '010-0000-0002', '00003', '경기도 예시시 예시로 3',     NULL);

INSERT INTO payment_method (payment_method_number, payment_method) VALUES
    (1, '카드'), (2, '계좌이체'), (3, '간편결제');
INSERT INTO installment_payment_status (monthly_installment_whether_number, monthly_installment) VALUES
    (1, '예'), (2, '아니오');
INSERT INTO installment_type (installment_type_number, installment_type) VALUES
    (1, '일시불'), (2, '3개월'), (3, '12개월');
INSERT INTO cash_receipt_type (cash_receipt_whether_number, cash_receipt_whether) VALUES
    (1, '예'), (2, '아니오');
INSERT INTO cash_receipt_application_type (cash_receipt_application_type_number, cash_receipt_application_type) VALUES
    (1, '개인'), (2, '사업자');

INSERT INTO member_payment_registration (payment_number, member_number, payment_method_number, card_number,
                                         monthly_installment_whether_number, installment_type_number, account_number,
                                         cash_receipt_whether_number, cash_receipt_application_type_number, cash_receipt_number) VALUES
    (1, 1, 1, '0000-0000-0000-0001', 1, 3, NULL,               2, NULL, NULL),
    (2, 1, 2, NULL,                  2, 1, '000000-00-000001', 1, 1,    '010-0000-0001'),
    (3, 2, 3, NULL,                  2, 1, NULL,               2, NULL, NULL);

INSERT INTO closet_category (category_number, category) VALUES (1, '아우터'), (2, '상의'), (3, '하의');
INSERT INTO closet_color    (color_number, color)       VALUES (1, '검은색'), (2, '흰색'), (3, '네이비');
INSERT INTO closet_detail   (detail_number, detail)     VALUES (1, '후드'), (2, '오버핏'), (3, '와이드');

INSERT INTO member_closet (closet_number, member_number, category_number, color_number, detail_number) VALUES
    (1, 1, 1, 1, 1),
    (2, 1, 3, 3, 3),
    (3, 2, 2, 2, 2);

-- 2. 상품 ---------------------------------------------------------------
INSERT INTO warehouse (warehouse_id, warehouse_name) VALUES
    ('W01', '경기 물류센터'), ('W02', '서울 물류센터');

INSERT INTO item (item_id, item_name, item_price, inventory_quantity, item_register_date, category_name) VALUES
    (1, '오버핏 후드 집업', 49000, 120, '2024-10-01', '아우터'),
    (2, '와이드 데님 팬츠', 39000,  80, '2024-10-01', '하의'),
    (3, '베이직 반팔 티셔츠', 15000, 200, '2024-10-05', '상의');

INSERT INTO item_explanation (item_id, explanation) VALUES
    (1, '도톰한 기모 원단의 오버핏 후드 집업'),
    (2, '여유 있는 핏의 와이드 데님'),
    (3, '데일리로 입기 좋은 코튼 반팔 티셔츠');

INSERT INTO order_state_code (order_state_code_id, order_state) VALUES
    (1, '결제완료'), (2, '배송중'), (3, '배송완료'), (4, '취소');

INSERT INTO orders (order_id, member_number, order_date, total_order_amount, order_state_code, item_id, order_quantity,
                    exit_date, transport_firm, waybill_number, exit_quantity) VALUES
    (1001, 1, '2024-11-12', 98000, 3, 1, 2, '2024-11-13', '예시택배', '100000000001', 2),
    (1002, 1, '2024-11-15', 39000, 3, 2, 1, '2024-11-16', '예시택배', '100000000002', 1),
    (1003, 2, '2024-11-20', 45000, 1, 3, 3, NULL,         NULL,       NULL,           NULL);

INSERT INTO return_state_code (return_state_code_id, return_state) VALUES
    (1, '접수'), (2, '완료'), (3, '거절');

INSERT INTO item_return (return_request_id, order_id, return_request_date, return_reason, return_state_code, return_quantity, total_return_amount) VALUES
    (1, 1002, '2024-11-18', '사이즈가 맞지 않음', 2, 1, 39000);

INSERT INTO arrival (arrival_id, warehouse_id, item_id, arrival_quantity, arrival_date) VALUES
    (1, 'W01', 1,  50, '2024-11-01'),
    (2, 'W02', 3, 100, '2024-10-31');

INSERT INTO inventory_transaction (transaction_id, item_id, quantity, transaction_date, order_id, arrival_id, return_request_id) VALUES
    (1, 3, 100, '2024-10-31', NULL, 2,    NULL),   -- 입고
    (2, 1,  50, '2024-11-01', NULL, 1,    NULL),   -- 입고
    (3, 1,  -2, '2024-11-13', 1001, NULL, NULL),   -- 주문 출고
    (4, 2,  -1, '2024-11-16', 1002, NULL, NULL),   -- 주문 출고
    (5, 2,   1, '2024-11-19', NULL, NULL, 1);      -- 반품 입고

-- 3. 결산 ---------------------------------------------------------------
INSERT INTO payment_status_code (payment_status_code_id, payment_description) VALUES
    (1, '진행중'), (2, '완료'), (3, '실패'), (4, '환불'), (5, '기타');

INSERT INTO payment_info (payment_id, order_id, member_payment_number, payment_amount, payment_date, payment_status_code_id) VALUES
    (1, 1001, 1, 98000, '2024-11-12 10:00:00', 2),
    (2, 1002, 2, 39000, '2024-11-15 14:30:00', 4),
    (3, 1003, 3, 45000, '2024-11-20 09:10:00', 1);

INSERT INTO payment_refund (refund_id, payment_id, refund_amount, refund_date, refund_reason, refund_status_code) VALUES
    (1, 2, 39000, '2024-11-19 11:00:00', '사이즈가 맞지 않음', 4);

INSERT INTO payment_method_revenue_analysis (analysis_id, payment_method_number, total_revenue, number_of_transactions,
                                             analysis_period_start, analysis_period_end, payment_ratio) VALUES
    (1, 1, 98000, 1, '2024-11-01', '2024-11-30', 0.54),
    (2, 2, 39000, 1, '2024-11-01', '2024-11-30', 0.21),
    (3, 3, 45000, 1, '2024-11-01', '2024-11-30', 0.25);

INSERT INTO revenue_status_code (revenue_status_code_id, revenue_description) VALUES
    (1, '완료'), (2, '환불거절'), (3, '환불진행중'), (4, '기타'), (5, '환불완료');

INSERT INTO revenue (revenue_id, order_id, revenue_amount, revenue_date, revenue_status_code) VALUES
    (1, 1001, 98000, '2024-11-12', 1),
    (2, 1002, 39000, '2024-11-15', 5),
    (3, 1003, 45000, '2024-11-20', 1);

INSERT INTO supplier (supplier_id, supplier_name, contact_information, address) VALUES
    (1, '공급업체 A', '02-0000-0001', '서울특별시 예시구'),
    (2, '공급업체 B', '02-0000-0002', '서울특별시 예시구');

INSERT INTO purchase_order_status_code (purchase_order_status_code_id, purchase_order_description) VALUES
    (1, '발주 요청'), (2, '발주 완료'), (3, '발주 취소'), (4, '기타');

INSERT INTO purchase_order (purchase_order_id, supplier_id, purchase_order_amount, purchase_order_date, purchase_order_status_code) VALUES
    (1, 1, 1500000, '2024-10-25', 2),
    (2, 2, 1200000, '2024-10-28', 2);

INSERT INTO purchase_order_detail (purchase_order_detail_id, purchase_order_id, item_id, order_quantity, unit_price) VALUES
    (1, 1, 1,  50, 30000),
    (2, 2, 3, 100, 12000);

INSERT INTO tax_invoice (invoice_id, purchase_order_id, supplier_id, tax_amount, purchase_order_amount, issued_at, tax_invoice_status) VALUES
    (1, 1, 1, 150000, 1650000, '2024-10-25 15:00:00', '발행됨'),
    (2, 2, 2, 120000, 1320000, '2024-10-28 15:00:00', '발행됨');

-- profit_amount, final_profit은 계산 컬럼이라 넣지 않음
INSERT INTO profit_summary (profit_id, total_revenue, total_purchase_order_amount, start_date, end_date) VALUES
    (1, 10000,  5000, '2023-01-01', '2023-01-31'),
    (2, 15000,  8000, '2023-02-01', '2023-02-28'),
    (3, 12000,  6000, '2023-03-01', '2023-03-31');

INSERT INTO settlement_report (report_id, settlement_period_start, settlement_period_end, total_revenue, total_purchase_order_amount, other_expenses) VALUES
    (1, '2023-01-01', '2023-01-31', 10000, 5000, 1000),
    (2, '2023-02-01', '2023-02-28', 15000, 8000, 1500),
    (3, '2023-03-01', '2023-03-31', 12000, 6000, 1200);

-- 4. 커뮤니티 및 기타 ---------------------------------------------------
INSERT INTO review_size_rating     (size_rated, size_content)         VALUES (1, '작음'), (2, '보통'), (3, '큼');
INSERT INTO review_color_rating    (color_rated, color_content)       VALUES (1, '전혀 다름'), (2, '비슷함'), (3, '똑같음');
INSERT INTO review_delivery_rating (delivery_rated, delivery_content) VALUES (1, '느림'), (2, '보통'), (3, '빠름');

INSERT INTO review (review_id, item_id, member_number, review_rated, size_rated, color_rated, delivery_rated, review_content, review_date, like_count) VALUES
    (1, 1, 1, 5, 2, 3, 3, '배송이 빨라서 만족합니다.', '2024-11-14 20:00:00', 15),
    (2, 2, 1, 3, 3, 2, 2, '허리가 조금 큽니다.',       '2024-11-17 21:00:00',  2);

INSERT INTO faq_category (faq_category, category_content) VALUES
    (1, '일반 질문'), (2, '배송'), (3, '반품/환불');

INSERT INTO faq (faq_id, faq_category, faq_content, faq_answer) VALUES
    (1, 3, '반품이 가능한가요?',     '구매 후 30일 이내에 가능합니다.'),
    (2, 2, '배송은 얼마나 걸리나요?', '결제 후 1~3일 안에 출고됩니다.');

INSERT INTO qna (qna_id, item_id, member_number, qna_content, qna_answer, is_secret, written_at, edited_at) VALUES
    (1, 3, 2, '반품은 어떻게 하나요?', '30일 이내 반품 가능합니다.', FALSE, '2024-11-21 10:00:00', NULL),
    (2, 1, 2, '재입고 예정이 있나요?',  NULL,                          TRUE,  '2024-11-22 12:00:00', NULL);

INSERT INTO inquiry (request_id, item_id, member_number, request_content, request_answer, written_at, edited_at) VALUES
    (1, 2, 1, '사이즈 교환을 하고 싶습니다.', '반품 후 재주문을 부탁드립니다.', '2024-11-17 09:00:00', NULL);

INSERT INTO partnership (partnership_id, supplier_id, company_name, part_start_date, part_end_date) VALUES
    (1, 1, '공급업체 A', '2024-10-01 00:00:00', '2025-09-30 23:59:59');

INSERT INTO promotion (promotion_id, partnership_id, promo_content, promo_start_date, promo_end_date, promo_amount) VALUES
    (1, 1, '겨울 아우터 20% 할인', '2024-12-01 00:00:00', '2024-12-31 23:59:59', 20);

INSERT INTO coupon (coupon_id, disc_percent, coupon_start_date, coupon_end_date, is_issued) VALUES
    (1, 10, '2024-12-01 00:00:00', '2024-12-08 23:59:59', TRUE);

INSERT INTO push_alarm (push_alarm_id, is_sent, push_alarm_date) VALUES
    (1, TRUE, '2024-12-01 09:00:00');

-- ID를 직접 넣었으므로 IDENTITY 시퀀스를 현재 최댓값 다음으로 맞춤
DO $$
DECLARE r record;
BEGIN
    FOR r IN
        SELECT table_name, column_name
        FROM information_schema.columns
        WHERE table_schema = 'public' AND is_identity = 'YES'
    LOOP
        EXECUTE format(
            'SELECT setval(pg_get_serial_sequence(%L, %L), COALESCE((SELECT max(%I) FROM %I), 0) + 1, false)',
            r.table_name, r.column_name, r.column_name, r.table_name);
    END LOOP;
END $$;
