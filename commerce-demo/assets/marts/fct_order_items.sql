/* @bruin
name: commerce_mart.fct_order_items
description: Order lines enriched with order date, status and product attributes.
tags: [mart, fact]
materialization:
  type: table
  strategy: merge
depends:
  - commerce_stg.order_items
  - commerce_stg.orders
  - commerce_mart.dim_products
columns:
  - name: order_item_id
    type: INTEGER
    primary_key: true
  - name: order_id
    type: INTEGER
    update_on_merge: false
  - name: product_id
    type: INTEGER
  - name: category
    type: STRING
    update_on_merge: true
  - name: brand
    type: STRING
    update_on_merge: true
  - name: order_date
    type: DATE
  - name: status
    type: STRING
    update_on_merge: true
  - name: quantity
    type: INTEGER
  - name: net_revenue
    type: FLOAT
    update_on_merge: true
  - name: line_cost
    type: FLOAT
    update_on_merge: true
@bruin */

SELECT
    i.order_item_id,
    i.order_id,
    i.product_id,
    p.category,
    p.brand,
    p.price_band,
    o.order_date,
    o.status,
    i.quantity,
    i.gross_revenue,
    i.discount_amount,
    i.net_revenue,
    i.line_cost
FROM commerce_stg.order_items i
JOIN commerce_stg.orders o USING (order_id)
JOIN commerce_mart.dim_products p USING (product_id)
