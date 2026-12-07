-- Q1: Monthly revenue vs previous month
-- Interpretation: Revenue peaked at 9.44 million in October 2026, before declining by 27.8% in November; December's figure is incomplete.
with monthly as (
    select date_trunc('month', order_date)::date as month,
           sum(net_amount) as revenue
    from group27_analytics.fact_order_items
    where order_status not in ('cancelled', 'refunded')
    group by 1
)
select month, revenue,
       lag(revenue) over (order by month) as prev_revenue,
       round(100.0 * (revenue - lag(revenue) over (order by month))
             / nullif(lag(revenue) over (order by month), 0), 1) as pct_change
from monthly
order by month;

-- Q2: Top 5 products by revenue within each category
-- Interpretation: Smart Watch, Blender and Electric Shaver are the highest-revenue products in Electronics, Home & Kitchen, and Beauty & Personal Care respectively.
with product_rev as (
    select p.category_name, p.product_name, sum(f.net_amount) as revenue
    from group27_analytics.fact_order_items f
    join group27_analytics.dim_product p on p.product_key = f.product_key
    where f.order_status not in ('cancelled', 'refunded')
    group by 1, 2
),
ranked as (
    select *, rank() over (partition by category_name order by revenue desc) as rnk
    from product_rev
)
select * from ranked where rnk <= 5 order by category_name, rnk;

-- Q3: Customer lifetime value and tier
-- Interpretation: Halima Salami has the highest customer lifetime value at 691,425 and is classified in the Gold tier.
with ltv as (
    select c.customer_key, c.first_name, c.last_name, sum(f.net_amount) as lifetime_value
    from group27_analytics.fact_order_items f
    join group27_analytics.dim_customer c on c.customer_key = f.customer_key
    where f.order_status not in ('cancelled', 'refunded')
    group by 1, 2, 3
),
tiered as (
    select *, ntile(3) over (order by lifetime_value desc) as bucket from ltv
)
select customer_key, first_name, last_name, lifetime_value,
       case bucket when 1 then 'Gold' when 2 then 'Silver' else 'Bronze' end as tier
from tiered
order by lifetime_value desc;

-- Q4: Payment success rate by method
-- Interpretation: Pay on Delivery has the highest payment success rate at 79.6%, while Card has the lowest at 75.3%.
select payment_method,
       count(*) as attempts,
       count(*) filter (where payment_status = 'successful') as successful,
       round(100.0 * count(*) filter (where payment_status = 'successful') / count(*), 1) as success_rate_pct
from group27_analytics.fact_payments
group by 1
order by success_rate_pct desc;

-- Q5: New vs returning customers per month
-- Interpretation: Returning customers peaked at 106 in October 2026, while new customer acquisition was highest in February with 56 customers.
with cust_months as (
    select distinct customer_key, date_trunc('month', order_date)::date as month
    from group27_analytics.fact_order_items
),
flagged as (
    select *, min(month) over (partition by customer_key) as first_month
    from cust_months
)
select month,
       count(*) filter (where month = first_month) as new_customers,
       count(*) filter (where month > first_month) as returning_customers
from flagged
group by 1
order by 1;