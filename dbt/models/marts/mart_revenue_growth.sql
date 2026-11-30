-- Total monthly revenue across all products and categories.
with monthly as (
    select
        ym,
        sum(revenue) as revenue
    from {{ ref('mart_monthly_revenue') }}
    group by ym
),

previous as (
    select
        ym,
        revenue,
        lag(revenue) over (order by ym) as previous_revenue
    from monthly
)

select
    ym,
    revenue,
    previous_revenue,
    -- NULL for the first month or a zero previous revenue.
    round(100.0 * (revenue - previous_revenue)
          / nullif(previous_revenue, 0), 2) as revenue_growth_pct
from previous
order by ym
