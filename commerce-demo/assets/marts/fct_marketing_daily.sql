/* @bruin
name: commerce_mart.fct_marketing_daily
description: Daily spend, clicks and attributed orders per channel.
tags: [mart, marketing]
materialization:
  type: table
  strategy: delete+insert
  incremental_key: spend_date
depends:
  - commerce_raw.marketing_spend
  - commerce_mart.fct_orders
  - commerce_mart.dim_customers
columns:
  - name: spend_date
    type: DATE
  - name: channel
    type: STRING
  - name: spend
    type: FLOAT
  - name: impressions
    type: INTEGER
  - name: clicks
    type: INTEGER
  - name: new_customers
    type: INTEGER
  - name: attributed_revenue
    type: FLOAT
@bruin */

WITH spend AS (
    SELECT spend_date, channel, SUM(spend) AS spend, SUM(impressions) AS impressions, SUM(clicks) AS clicks
    FROM commerce_raw.marketing_spend
    WHERE spend_date BETWEEN '{{ start_date }}' AND '{{ end_date }}'
    GROUP BY 1, 2
),
acquired AS (
    SELECT o.order_date AS spend_date, c.acquisition_channel AS channel,
        COUNT(DISTINCT IF(o.order_date = c.first_order_date, c.customer_id, NULL)) AS new_customers,
        SUM(o.net_revenue) AS attributed_revenue
    FROM commerce_mart.fct_orders o
    JOIN commerce_mart.dim_customers c USING (customer_id)
    WHERE NOT o.is_cancelled AND o.order_date BETWEEN '{{ start_date }}' AND '{{ end_date }}'
    GROUP BY 1, 2
)
SELECT
    s.spend_date, s.channel, s.spend, s.impressions, s.clicks,
    COALESCE(a.new_customers, 0) AS new_customers,
    COALESCE(a.attributed_revenue, 0) AS attributed_revenue
FROM spend s
LEFT JOIN acquired a USING (spend_date, channel)
