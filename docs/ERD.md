# ERD (서브시스템별)

GitHub에서 Mermaid로 그려집니다. 각 테이블의 컬럼은 [`sql/01_schema.sql`](../sql/01_schema.sql)을 참고하세요.

## 1. 회원 (16개 테이블)
```mermaid
erDiagram
    member_type                   ||--o{ member_information          : "가입 경로"
    member_size                   ||--o| member_information          : "사이즈(1:1)"
    member_refund_account         ||--o| member_information          : "환불 계좌(1:1)"
    member_level                  ||--o| member_information          : "레벨(1:1)"
    member_information            ||--o{ member_address              : "배송지"
    member_information            ||--o{ member_payment_registration : "결제수단 등록"
    payment_method                ||--o{ member_payment_registration : ""
    installment_payment_status    ||--o{ member_payment_registration : ""
    installment_type              ||--o{ member_payment_registration : ""
    cash_receipt_type             ||--o{ member_payment_registration : ""
    cash_receipt_application_type ||--o{ member_payment_registration : ""
    member_information            ||--o{ member_closet               : "옷장"
    closet_category               ||--o{ member_closet               : ""
    closet_color                  ||--o{ member_closet               : ""
    closet_detail                 ||--o{ member_closet               : ""
```

## 2. 상품 (9개 테이블)
```mermaid
erDiagram
    member_information ||--o{ orders                : "주문"
    item               ||--o{ orders                : ""
    order_state_code   ||--o{ orders                : ""
    item               ||--o| item_explanation      : "상세 설명(1:1)"
    orders             ||--o{ item_return           : "반품"
    return_state_code  ||--o{ item_return           : ""
    warehouse          ||--o{ arrival               : "입고"
    item               ||--o{ arrival               : ""
    item               ||--o{ inventory_transaction : "재고 이력"
    orders             |o--o{ inventory_transaction : "출고"
    arrival            |o--o{ inventory_transaction : "입고"
    item_return        |o--o{ inventory_transaction : "반품 입고"
```

## 3. 결산 (13개 테이블)
```mermaid
erDiagram
    orders                      ||--o{ payment_info                    : "결제"
    member_payment_registration ||--o{ payment_info                    : "등록한 결제수단"
    payment_status_code         ||--o{ payment_info                    : ""
    payment_info                ||--o{ payment_refund                  : "환불"
    payment_status_code         ||--o{ payment_refund                  : ""
    payment_method              ||--o{ payment_method_revenue_analysis : "결제수단별 분석"
    orders                      ||--o{ revenue                         : "매출"
    revenue_status_code         ||--o{ revenue                         : ""
    supplier                    ||--o{ purchase_order                  : "발주"
    purchase_order_status_code  ||--o{ purchase_order                  : ""
    purchase_order              ||--|{ purchase_order_detail           : "발주 품목"
    item                        ||--o{ purchase_order_detail           : ""
    purchase_order              ||--o{ tax_invoice                     : "세금계산서"
    supplier                    ||--o{ tax_invoice                     : ""
    profit_summary {
        int profit_amount "매출 - 발주금 (계산 컬럼)"
    }
    settlement_report {
        int final_profit "매출 - 발주금 - 기타비용 (계산 컬럼)"
    }
```

## 4. 커뮤니티 및 기타 (12개 테이블)
```mermaid
erDiagram
    item                   ||--o{ review    : "리뷰"
    member_information     ||--o{ review    : ""
    review_size_rating     ||--o{ review    : ""
    review_color_rating    ||--o{ review    : ""
    review_delivery_rating ||--o{ review    : ""
    faq_category           ||--o{ faq       : ""
    item                   ||--o{ qna       : "상품 Q&A"
    member_information     ||--o{ qna       : ""
    item                   ||--o{ inquiry   : "1:1 문의"
    member_information     ||--o{ inquiry   : ""
    supplier               ||--o{ partnership : "사업 제휴"
    partnership            ||--o{ promotion : "홍보"
    coupon {
        int disc_percent
    }
    push_alarm {
        bool is_sent
    }
```
