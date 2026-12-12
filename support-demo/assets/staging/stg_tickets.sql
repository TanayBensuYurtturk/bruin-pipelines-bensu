/* @bruin
name: support_stg.tickets
description: Tickets with open/closed state and resolution time.
materialization:
  type: view
depends:
  - support_raw.tickets
columns:
  - name: ticket_id
    type: INTEGER
    primary_key: true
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
    DATE(opened_at) AS opened_date,
    closed_at,
    LOWER(priority) AS priority,
    channel,
    csat,
    closed_at IS NOT NULL AS is_closed,
    TIMESTAMP_DIFF(closed_at, opened_at, MINUTE) / 60.0 AS resolution_hours
FROM support_raw.tickets
