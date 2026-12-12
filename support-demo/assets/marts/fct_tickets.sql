/* @bruin
name: support_mart.fct_tickets
description: One row per ticket; the source of the support_tickets semantic model.
materialization:
  type: table
depends:
  - support_stg.tickets
columns:
  - name: ticket_id
    type: INTEGER
    primary_key: true
  - name: customer_id
    type: INTEGER
  - name: agent_id
    type: INTEGER
  - name: opened_at
    type: TIMESTAMP
  - name: opened_date
    type: DATE
  - name: priority
    type: STRING
  - name: channel
    type: STRING
  - name: csat
    type: INTEGER
  - name: is_closed
    type: BOOLEAN
  - name: resolution_hours
    type: FLOAT
@bruin */

SELECT
    ticket_id,
    customer_id,
    agent_id,
    opened_at,
    opened_date,
    priority,
    channel,
    csat,
    is_closed,
    resolution_hours
FROM support_stg.tickets
