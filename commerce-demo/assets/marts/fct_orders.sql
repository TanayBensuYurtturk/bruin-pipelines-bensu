/* @bruin
name: commerce_mart.fct_orders
description: One row per order with revenue, cost and margin; rebuilt per run window.
tags: [mart, fact]
materialization:
  type: table
  strategy: time_interval
  incremental_key: order_date
  time_granularity: date
  partition_by: order_date
  cluster_by: [status, channel]
depends:
  - commerce_stg.orders
  - commerce_stg.order_items
columns:
  - name: order_id
    type: INTEGER
    primary_key: true
    checks:
      - name: unique
  - name: customer_id
    type: INTEGER
  - name: order_date
    type: DATE
  - name: ordered_at
    type: TIMESTAMP
  - name: status
    type: STRING
  - name: channel
    type: STRING
  - name: coupon_code
    type: STRING
  - name: has_coupon
    type: BOOLEAN
  - name: shipping_country
    type: STRING
  - name: item_count
    type: INTEGER
  - name: gross_revenue
    type: FLOAT
  - name: discount_amount
    type: FLOAT
  - name: net_revenue
    type: FLOAT
  - name: cost
    type: FLOAT
  - name: shipping_cost
    type: FLOAT
  - name: is_cancelled
    type: BOOLEAN
@bruin */

SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.ordered_at,
    o.status,
    o.channel,
    o.coupon_code,
    o.has_coupon,
    o.shipping_country,
    SUM(i.quantity) AS item_count,
    SUM(i.gross_revenue) AS gross_revenue,
    SUM(i.discount_amount) AS discount_amount,
    SUM(i.net_revenue) AS net_revenue,
    SUM(i.line_cost) AS cost,
    o.shipping_cost,
    o.is_cancelled
FROM commerce_stg.orders o
JOIN commerce_stg.order_items i USING (order_id)
WHERE o.order_date BETWEEN '{{ start_date }}' AND '{{ end_date }}'
GROUP BY o.order_id, o.customer_id, o.order_date, o.ordered_at, o.status, o.channel,
    o.coupon_code, o.has_coupon, o.shipping_country, o.shipping_cost, o.is_cancelled
