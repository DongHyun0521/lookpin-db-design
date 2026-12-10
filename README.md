# LookPin(룩핀) 온라인 쇼핑몰 데이터베이스 설계

남성 패션 쇼핑 앱 **룩핀**의 서비스를 분석해 회원·상품·결산·커뮤니티 업무를 **50개 테이블**의 관계형 데이터베이스로 설계한 프로젝트입니다.
요구사항 분석부터 업무기술서, 논리·물리 ERD, 용어사전·도메인 정의, 테이블 기술서까지 DB 설계 산출물을 단계별로 만들었고,
이 저장소에는 그 설계를 **실제로 실행되는 PostgreSQL 스키마**로 정리해 두었습니다.

| 항목 | 내용 |
|---|---|
| 과목 | 한성대학교 데이터베이스설계 (2024년 2학기) |
| 형태 | 4인 팀 프로젝트 |
| 내 역할 | **팀장**, **회원 서브시스템 설계**(16개 테이블), 산출물 취합·제출 |
| 다른 팀원 | 상품 / 결산 / 커뮤니티·기타 서브시스템을 각각 1명씩 담당 |
| 사용 기술 | PostgreSQL 17 (원본 설계는 MySQL 문법), SQL DDL·DML, ERD(Mermaid) |

## 설계 과정
1. **트렌드 분석**: 이커머스의 개인화 추천, 빠른 배송·간편 반품 흐름을 조사하고 이를 잘 하는 서비스로 룩핀을 선정
2. **현업 인터뷰**: 개발자·데이터 엔지니어를 대상으로 질문을 정리해 답변을 받고 설계에 반영
   - 성능: 쿼리에 맞는 인덱스, 용도에 맞는 파티션, 필요한 곳의 역정규화
   - 보안: 바인드 변수로 SQL Injection 방지, 테이블·계정별 권한, 개인정보 암호화(SHA-256 등)
   - 분석: 원천 데이터는 일정 기간 보관 후 백업, 연관 데이터는 용도별로 나눠 저장하고 조합해서 사용
3. **업무기능도 → 단위 업무기술서 → 업무흐름도**: 회원·상품·결산·커뮤니티·기타 5개 대기능으로 분해
4. **논리 ERD → 물리 ERD**: 서브시스템별로 설계한 뒤 하나로 통합
5. **용어사전·도메인 정의서·테이블 기술서**: 이력 ID·일자·상태코드·금액 같은 공통 도메인을 정해 타입을 통일

## 서브시스템 구성
| 서브시스템 | 테이블 수 | 주요 테이블 |
|---|---|---|
| 회원 (담당) | 16 | `member_information`, `member_address`, `member_payment_registration`, `member_closet`, `member_level` 외 코드 테이블 |
| 상품 | 9 | `item`, `orders`, `item_return`, `arrival`, `inventory_transaction` |
| 결산 | 13 | `payment_info`, `payment_refund`, `revenue`, `purchase_order`, `tax_invoice`, `settlement_report` |
| 커뮤니티·기타 | 12 | `review`, `qna`, `faq`, `inquiry`, `partnership`, `promotion`, `coupon`, `push_alarm` |

서브시스템별 전체 ERD는 [`docs/ERD.md`](docs/ERD.md)에 있습니다. 아래는 회원 서브시스템과 다른 서브시스템의 연결입니다(일부 코드 테이블 생략).

```mermaid
erDiagram
    member_type                   ||--o{ member_information          : "가입 경로"
    member_size                   ||--o| member_information          : "사이즈(1:1)"
    member_refund_account         ||--o| member_information          : "환불 계좌(1:1)"
    member_level                  ||--o| member_information          : "레벨(1:1)"
    member_information            ||--o{ member_address              : "배송지"
    member_information            ||--o{ member_payment_registration : "결제수단 등록"
    payment_method                ||--o{ member_payment_registration : ""
    installment_type              ||--o{ member_payment_registration : ""
    cash_receipt_application_type ||--o{ member_payment_registration : ""
    member_information            ||--o{ member_closet               : "옷장"
    closet_category               ||--o{ member_closet               : ""
    closet_color                  ||--o{ member_closet               : ""
    closet_detail                 ||--o{ member_closet               : ""
    member_information            ||--o{ orders                      : "주문(상품)"
    member_payment_registration   ||--o{ payment_info                : "결제(결산)"
```

## 회원 서브시스템 설계 포인트 (담당 부분)
- **코드 테이블 분리**: 결제 방법·할부 여부·할부 종류·현금영수증 여부·신청 유형·가입 경로를 각각 코드 테이블로 두어, 값이 바뀌거나 늘어나도 회원 데이터를 고치지 않게 함
- **1:N 관계**: 한 회원이 집·회사 등 여러 배송지, 카드·계좌 등 여러 결제수단, 여러 벌의 옷을 가질 수 있도록 분리
- **1:1 테이블 분리**: 사이즈·환불 계좌·레벨은 회원과 1:1이라 합칠 수도 있었지만, 용도(사이즈 추천 / 환불 / 등급 혜택)가 달라 가독성과 관리 편의를 위해 분리
- **옷장 기반 코디 추천**: 가진 옷을 카테고리·색상·디테일 코드로 등록해 추천에 쓸 수 있게 정규화
- **개인정보**: 비밀번호는 해시값만 저장, 아이디는 가입 후 수정 불가(`UNIQUE`), 개인통관고유부호는 해외직구 때만 쓰는 선택 항목

## 실행 방법
PostgreSQL 15 이상에서 순서대로 실행합니다.
```bash
createdb lookpin
psql -d lookpin -v ON_ERROR_STOP=1 -f sql/01_schema.sql   # 50개 테이블 + 인덱스
psql -d lookpin -v ON_ERROR_STOP=1 -f sql/02_seed.sql     # 가상의 예시 데이터
psql -d lookpin -f sql/03_queries.sql                     # 예시 쿼리 6개
```
Docker를 쓴다면:
```bash
docker run -d --name lookpin -e POSTGRES_PASSWORD=postgres -p 5432:5432 postgres:17
# 이후 위 명령에 -h localhost -U postgres 를 붙여 실행
```

## 예시 쿼리 결과
`sql/03_queries.sql`의 6개 쿼리는 서로 다른 서브시스템의 테이블을 이어서 업무 질문에 답합니다.

**주문 → 결제 → 매출 흐름** (회원·상품·결산 서브시스템 연결)
```
 order_id | identification |     item_name      | 결제수단 | 결제상태 | 매출상태
----------+----------------+--------------------+----------+----------+----------
     1001 | sample_user01  | 오버핏 후드 집업   | 카드     | 완료     | 완료
     1002 | sample_user01  | 와이드 데님 팬츠   | 계좌이체 | 환불     | 환불완료
     1003 | sample_user02  | 베이직 반팔 티셔츠 | 간편결제 | 진행중   | 완료
```

**상품별 재고 이력** (입고·출고·반품을 `inventory_transaction` 한 테이블에서 집계)
```
     item_name      | 입고 | 출고 | 반품입고 | 순변동
--------------------+------+------+----------+--------
 오버핏 후드 집업   |   50 |    2 |          |     48
 와이드 데님 팬츠   |      |    1 |        1 |      0
 베이직 반팔 티셔츠 |  100 |      |          |    100
```

## 원본 보고서에서 고친 것
제출한 보고서의 SQL dump는 팀원 4명이 따로 쓴 SQL을 이어 붙인 것이라 그대로는 실행되지 않았습니다.
이 저장소에서는 테이블 기술서를 기준으로 다음을 바로잡고 PostgreSQL 17에서 실행을 확인했습니다. 자세한 목록은 [`docs/CHANGES.md`](docs/CHANGES.md)를 보세요.
- **문법**: 작은따옴표로 감싼 테이블명, 누락된 쉼표, 문자열로 들어간 `CURRENT_TIMESTAMP`, 다른 테이블을 향한 INSERT 등
- **통합**: 서브시스템끼리 겹친 이름(`Refund` 2개, `Category`·`Color` 2개씩) 정리, 끊겨 있던 참조(주문–회원, 결제–회원 결제수단, 리뷰–상품 등) 연결
- **제약조건**: 아이디 `UNIQUE`, 1:1 관계 `UNIQUE FK`, 재고 이력은 주문·입고·반품 중 하나만 참조하는 `CHECK`, 수익·최종 이익은 계산 컬럼

## 돌아보며 더 개선할 점
- `member_level`에 레벨 기준(등급명·적립률)과 회원별 값(누적 구매액·적립금)이 함께 있음 → 레벨 기준 코드 테이블과 회원별 실적 테이블로 나누는 것이 맞음
- 카드번호를 컬럼으로 저장하는 대신 PG사 결제 토큰만 저장해야 함
- 결제에 쓴 결제수단이 주문한 회원의 것인지는 지금 FK만으로 보장되지 않음 (복합 FK나 트리거 필요)
- 결제수단별 매출 분석·수익 관리 테이블은 원천 데이터에서 계산할 수 있으므로 뷰나 구체화된 뷰(materialized view)로 대체 가능

## 파일 구조
```
sql/01_schema.sql   50개 테이블, 제약조건, 인덱스
sql/02_seed.sql     가상의 예시 데이터
sql/03_queries.sql  예시 쿼리 6개
docs/ERD.md         서브시스템별 ERD (Mermaid)
docs/CHANGES.md     원본 보고서 대비 수정 내역
```
