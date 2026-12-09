/* @bruin
name: commerce_stg.orders
description: Cleaned order headers; one row per order.
tags: [staging]
materialization:
  type: view
depends:
  - commerce_raw.orders
columns:
  - name: order_id
    type: INTEGER
    primary_key: true
    checks:
      - name: unique
  - name: status
    type: STRING
  - name: is_cancelled
    type: BOOLEAN
@bruin */

SELECT
    order_id,
    customer_id,
    order_date,
    ordered_at,
    LOWER(status) AS status,
    channel,
    NULLIF(coupon_code, '') AS coupon_code,
    NULLIF(coupon_code, '') IS NOT NULL AS has_coupon,
    shipping_country,
    shipping_cost,
    LOWER(status) IN ('cancelled', 'refunded') AS is_cancelled,
    updated_at
FROM commerce_raw.orders
