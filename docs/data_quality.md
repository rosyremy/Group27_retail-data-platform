# Data Quality Report

Source: Supabase PostgreSQL, schema `shop` (read-only).
Loaded into: `group27_staging` via Airbyte. Cleaned in dbt staging models (`stg_*`).

## Summary of findings

| # | Table | Problem found | Evidence | How it was handled |
|---|---|---|---|---|
| 1 | orders | Inconsistent status text | `completed` 822, `Completed` 69, `COMPLETE` 68 | `stg_orders` lowercases and trims status, and maps `complete` to `completed` |
| 2 | customers | Missing emails | 15 customers with null or blank email | Blank set to null in `stg_customers`, customers kept. Customers without email are never merged |
| 3 | customers | Duplicate registrations | 10 emails appear twice. Customers 301-310 duplicate customers 32-42 (same name and email, signup 3 days later) | `canonical_customer_id` (lowest ID per email) added in `stg_customers`. `dim_customer` keeps one row per person and the fact table points orders at the canonical customer |
| 4 | customers | Inconsistent name case | Duplicates have uppercase first names (for example `ADEBAYO`) | `initcap(trim())` on first and last name |
| 5 | customers | Inconsistent email case | For example `FUNKE.OKONKWO34@EXAMPLE.COM` | `lower(trim())` on email, so duplicates can be matched |
| 6 | order_items | Invalid quantity | 5 rows with `quantity <= 0` | Excluded in `stg_order_items` (`where quantity > 0`) |
| 7 | order_items | Possible null discount | Checked for nulls and out-of-range values: none found (0 rows with bad price or bad discount) | `coalesce(discount_pct, 0)` kept as a safeguard |
| 8 | payments | Method and status values | 5 methods, 4 statuses, all consistent | No cleaning needed. Protected with an `accepted_values` test |
| 9 | addresses | Country values | Nigeria throughout | `trim()` only |
| 10 | addresses | State values | 8 clean values (Edo, Enugu, FCT, Kano, Lagos, Ogun, Oyo, Rivers) | Mapped to a region via the `state_region` seed |
| 11 | all tables | Airbyte metadata columns | `_airbyte_raw_id`, `_airbyte_meta`, `_airbyte_generation_id`, `_airbyte_extracted_at` | Dropped the first three. Kept `_airbyte_extracted_at` renamed to `loaded_at` |
| 12 | orders / order_items | Status changes do not update `order_items.updated_at` | Status lives in `orders` only | The incremental fact model filters on `greatest(order_items.updated_at, orders.updated_at)` |

## Decisions worth noting

- **Revenue excludes `cancelled` and `refunded` orders** in all analysis queries.
- **Customers are merged by email, not by name**, because email was the reliable identifier. Customers with no email stay separate.
- **Payments have their own fact table** (`fact_payments`), because the grain is one row per payment attempt, not per order item.

## Things still to check and add

- Row counts source vs warehouse (add the numbers once you've compared them)
- Orders whose `total_amount` differs from the sum of their items
- Products where `cost_price` is greater than `unit_price`
- Orders with no matching customer or address (`relationships` test results)
- Anything `dbt test` flags