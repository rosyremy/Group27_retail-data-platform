# Warehouse ERD (analytics schema)

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : "customer_key"
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : "product_key"
    DIM_DATE ||--o{ FACT_ORDER_ITEMS : "order_date_key"

    DIM_CUSTOMER {
        text customer_key PK
        bigint customer_id
        text first_name
        text last_name
        text email
        text phone
        date signup_date
        boolean is_active
        text city
        text state
        text region
    }

    DIM_PRODUCT {
        text product_key PK
        bigint product_id
        text sku
        text product_name
        bigint category_id
        text category_name
        numeric list_price
        numeric cost_price
        boolean is_active
    }

    DIM_DATE {
        int date_key PK
        date date_day
        int year
        int quarter
        int month
        text month_name
        date month_start
        int day_of_week
        text day_name
        boolean is_weekend
    }

    FACT_ORDER_ITEMS {
        text order_item_key PK
        bigint order_item_id
        bigint order_id
        text customer_key FK
        text product_key FK
        int order_date_key FK
        timestamptz order_date
        text order_status
        bigint quantity
        numeric unit_price
        numeric discount_pct
        numeric gross_amount
        numeric discount_amount
        numeric net_amount
        timestamptz updated_at
    }

    FACT_PAYMENTS {
        text payment_key PK
        bigint payment_id
        bigint order_id
        text payment_method
        text payment_status
        numeric amount
        timestamptz paid_at
        timestamptz created_at
    }
```

## Grain
One row in `fact_order_items` is one line item of one order (one product on one order).
`fact_payments` has a separate grain: one row per payment attempt.

## Design decisions
1. Category is folded into `dim_product` (denormalized star), so analysts don't need a snowflaked category join.
2. Duplicate customer registrations are merged through `canonical_customer_id`, so lifetime value and new-vs-returning counts treat each person once.
3. The incremental fact model filters on the later of `order_items.updated_at` and `orders.updated_at`, because order status changes only update the orders table.