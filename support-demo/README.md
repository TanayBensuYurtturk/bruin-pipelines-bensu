# support_demo: lineage test pipeline

Small helpdesk data (60 tickets, 7 agents, 8 customers) built to test lineage end to end.

## Assets

```
support_raw.tickets ──> support_stg.tickets ──> support_mart.fct_tickets ──> semantic support_tickets
support_raw.agents ───> support_mart.dim_agents ──> semantic support_agents
support_raw.customers ─> support_mart.dim_customers ──> semantic support_customers
```

## Semantic models and joins

| Model | Join name | Points to | Case |
|---|---|---|---|
| support_tickets | `agent` | support_agents | join name differs from model |
| support_tickets | `support_customers` | support_customers | join named after its model |

## Fields and the columns they read

| Model | Field | Kind | Reads |
|---|---|---|---|
| support_tickets | opened_date, priority, channel, is_closed | dimension | same column |
| support_tickets | speed | dimension | resolution_hours |
| support_tickets | tickets | metric | nothing (count(*)) |
| support_tickets | closed_tickets | metric | is_closed |
| support_tickets | avg_resolution_hours | metric | resolution_hours |
| support_tickets | csat_score | derived metric | happy_tickets, rated_tickets (csat) |
| support_tickets | close_rate | derived metric | closed_tickets, tickets |
| support_tickets | billing_tickets | metric | agent.team (joined) |
| support_tickets | urgent | segment | priority |
| support_tickets | enterprise | segment | support_customers.plan (joined) |
| support_agents | agent_name, team, hired_on | dimension | same column |
| support_agents | tenure_band | dimension | hired_on |
| support_agents | agents, billing_agents | metric | nothing / team |
| support_customers | customer_name, plan, country | dimension | same column |
| support_customers | customers | metric | nothing |

## Dashboard `Support Overview` (dashboards/support-overview.yml)

Default model `tickets` (alias of support_tickets). Each widget's number is its case.

| Widget | Model | Should draw lines from |
|---|---|---|
| 1 Plain metric | support_tickets | tickets |
| 2 Derived metric | support_tickets | csat_score |
| 3 Filter dimension | support_tickets | closed_tickets, priority |
| 4 Filter expression | support_tickets | avg_resolution_hours, channel |
| 5 Segment and expression dim | support_tickets | speed, tickets, urgent |
| 6 Named query one hop | support_tickets + agents | support_agents.team, tickets, avg_resolution_hours |
| 7 Joined dimension in a table | support_tickets + agents | support_agents.agent_name, tickets, close_rate |
| 8 Other model | support_agents | tenure_band, agents |
| 9 Filter on joined field | support_tickets + agents | tickets, support_agents.team |
| 10 Tabs | customers + tickets | plan, customers (tab 1); tickets, enterprise (tab 2) |
| 11 SQL with columns | — | tables fct_tickets, dim_agents; columns priority, team, agent_id |
| 12 SQL with Jinja | — | table dim_customers (plan, country) |
| 13 Text | — | nothing |
