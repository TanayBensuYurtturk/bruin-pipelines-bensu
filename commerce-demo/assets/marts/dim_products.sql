/* @bruin
name: commerce_mart.dim_products
description: Product catalog with margin bands.
tags: [mart, dimension]
materialization:
  type: table
depends:
  - commerce_raw.products
columns:
  - name: product_id
    type: INTEGER
    primary_key: true
    checks:
      - name: unique
  - name: margin_pct
    type: FLOAT
    checks:
      - name: min
        value: 0
      - name: max
        value: 1
  - name: price_band
    type: STRING
    checks:
      - name: accepted_values
        value: [budget, mid, premium]
@bruin */

SELECT
    product_id,
    sku,
    product_name,
    category,
    brand,
    unit_price,
    unit_cost,
    SAFE_DIVIDE(unit_price - unit_cost, unit_price) AS margin_pct,
    CASE WHEN unit_price < 40 THEN 'budget' WHEN unit_price < 120 THEN 'mid' ELSE 'premium' END AS price_band,
    launched_at,
    is_active
FROM commerce_raw.products
