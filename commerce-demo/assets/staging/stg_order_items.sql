/* @bruin
name: commerce_stg.order_items
description: Order lines with gross and net line revenue.
tags: [staging]
materialization:
  type: view
depends:
  - commerce_raw.order_items
  - commerce_raw.products
columns:
  - name: order_item_id
    type: INTEGER
    primary_key: true
  - name: gross_revenue
    type: FLOAT
    checks:
      - name: non_negative
  - name: net_revenue
    type: FLOAT
  - name: line_cost
    type: FLOAT
@bruin */

SELECT
    i.order_item_id,
    i.order_id,
    i.product_id,
    i.quantity,
    i.unit_price,
    i.discount_amount,
    i.quantity * i.unit_price AS gross_revenue,
    i.quantity * i.unit_price - i.discount_amount AS net_revenue,
    i.quantity * p.unit_cost AS line_cost
FROM commerce_raw.order_items i
JOIN commerce_raw.products p USING (product_id)
