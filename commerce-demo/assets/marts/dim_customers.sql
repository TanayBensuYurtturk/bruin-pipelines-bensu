/* @bruin
name: commerce_mart.dim_customers
description: One row per customer with lifetime order stats.
owner: analytics@example.com
tags: [mart, dimension]
materialization:
  type: table
  strategy: create+replace
  cluster_by: [region]
depends:
  - commerce_raw.customers
  - commerce_stg.orders
  - commerce_stg.order_items
columns:
  - name: customer_id
    type: INTEGER
    primary_key: true
    checks:
      - name: unique
      - name: not_null
  - name: full_name
    type: STRING
  - name: country
    type: STRING
  - name: region
    type: STRING
  - name: acquisition_channel
    type: STRING
  - name: is_business
    type: BOOLEAN
  - name: signup_date
    type: DATE
  - name: first_order_date
    type: DATE
  - name: lifetime_orders
    type: INTEGER
    checks:
      - name: non_negative
  - name: lifetime_revenue
    type: FLOAT
custom_checks:
  - name: every customer is unique by email
    query: SELECT count(*) = count(distinct email) FROM commerce_raw.customers
    value: 1
@bruin */

WITH order_stats AS (
    SELECT
        o.customer_id,
        MIN(o.order_date) AS first_order_date,
        COUNT(DISTINCT o.order_id) AS lifetime_orders,
        SUM(i.net_revenue) AS lifetime_revenue
    FROM commerce_stg.orders o
    JOIN commerce_stg.order_items i USING (order_id)
    WHERE NOT o.is_cancelled
    GROUP BY 1
)
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS full_name,
    c.email,
    c.country,
    c.region,
    c.acquisition_channel,
    c.is_business,
    c.signup_date,
    s.first_order_date,
    COALESCE(s.lifetime_orders, 0) AS lifetime_orders,
    COALESCE(s.lifetime_revenue, 0) AS lifetime_revenue
FROM commerce_raw.customers c
LEFT JOIN order_stats s USING (customer_id)
