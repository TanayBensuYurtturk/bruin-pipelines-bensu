/* @bruin
name: commerce_mart.daily_kpis
description: One row per day combining orders, marketing spend and FX rates (Frankfurter EUR, Python TRY).
tags: [mart, kpi]
materialization:
  type: view
depends:
  - commerce_mart.fct_orders
  - commerce_mart.fct_marketing_daily
  - commerce_raw.fx_rates
  - commerce_raw.fx_rates_daily
@bruin */

WITH orders AS (
    SELECT order_date AS day, COUNT(*) AS orders, SUM(net_revenue) AS net_revenue
    FROM commerce_mart.fct_orders WHERE NOT is_cancelled GROUP BY 1
),
marketing AS (
    SELECT spend_date AS day, SUM(spend) AS spend FROM commerce_mart.fct_marketing_daily GROUP BY 1
),
-- Frankfurter has no weekend rates, so each rate holds until the next published one.
eur AS (
    SELECT date AS valid_from,
        LEAD(date) OVER (ORDER BY date) AS valid_to,
        rate AS usd_to_eur
    FROM commerce_raw.fx_rates_daily
    WHERE base_currency = 'USD' AND currency_code = 'EUR'
)
SELECT
    o.day,
    o.orders,
    o.net_revenue,
    o.net_revenue * eur.usd_to_eur AS net_revenue_eur,
    o.net_revenue * fx.usd_to_try AS net_revenue_try,
    COALESCE(m.spend, 0) AS spend
FROM orders o
LEFT JOIN marketing m USING (day)
LEFT JOIN eur ON o.day >= eur.valid_from AND (eur.valid_to IS NULL OR o.day < eur.valid_to)
LEFT JOIN commerce_raw.fx_rates fx ON fx.rate_date = o.day
