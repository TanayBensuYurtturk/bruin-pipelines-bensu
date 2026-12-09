"""@bruin
name: commerce_raw.fx_rates
description: Daily USD to EUR and TRY rates, generated in Python (stand-in for an FX API).
image: python:3.11
connection: gcp-default
tags: [raw, python]

materialization:
  type: table
  strategy: merge

columns:
  - name: rate_date
    type: DATE
    primary_key: true
  - name: usd_to_eur
    type: FLOAT
    checks:
      - name: positive
  - name: usd_to_try
    type: FLOAT
    checks:
      - name: positive
@bruin"""

import math

import pandas as pd


def materialize(**kwargs):
    days = pd.date_range("2026-01-01", "2026-12-31", freq="D")
    return pd.DataFrame({
        "rate_date": days.date,
        "usd_to_eur": [round(0.92 + 0.02 * math.sin(i / 20), 4) for i in range(len(days))],
        "usd_to_try": [round(34 + i * 0.02, 4) for i in range(len(days))],
    })
