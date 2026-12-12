/* @bruin
name: support_mart.dim_customers
description: One row per customer.
materialization:
  type: table
depends:
  - support_raw.customers
columns:
  - name: customer_id
    type: INTEGER
    primary_key: true
  - name: customer_name
    type: STRING
  - name: plan
    type: STRING
  - name: country
    type: STRING
@bruin */

SELECT customer_id, customer_name, plan, country
FROM support_raw.customers
