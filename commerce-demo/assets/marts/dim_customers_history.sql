/* @bruin
name: commerce_mart.dim_customers_history
description: Slowly changing history of customer attributes (SCD2 by updated_at).
tags: [mart, history]
materialization:
  type: table
  strategy: scd2_by_time
  incremental_key: updated_at
depends:
  - commerce_raw.customers
columns:
  - name: customer_id
    type: INTEGER
    primary_key: true
  - name: country
    type: STRING
  - name: acquisition_channel
    type: STRING
  - name: updated_at
    type: TIMESTAMP
@bruin */

SELECT customer_id, country, acquisition_channel, updated_at
FROM commerce_raw.customers
