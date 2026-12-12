/* @bruin
name: support_mart.dim_agents
description: One row per agent.
materialization:
  type: table
depends:
  - support_raw.agents
columns:
  - name: agent_id
    type: INTEGER
    primary_key: true
  - name: agent_name
    type: STRING
  - name: team
    type: STRING
  - name: manager_id
    type: INTEGER
  - name: hired_on
    type: DATE
@bruin */

SELECT agent_id, agent_name, team, manager_id, hired_on
FROM support_raw.agents
