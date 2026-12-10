# BTC Macro Cycles & Drawdown Backtest (2014–2026)

End-to-end financial data analysis project evaluating Bitcoin's historical drawdown regimes, 365-day pre/post-halving return asymmetry, and long-term Dollar-Cost Averaging (DCA) strategies across **4,391 daily observations** (2014–2026).

🔗 **[Interactive Tableau Public Dashboard](https://public.tableau.com/views/BTCMacroCyclesDrawdownBacktest2014-2026/Dashboard1?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

![BTC Macro Cycles Dashboard](dashboard_preview.png)

---

## Executive Summary & Key Findings

* **Macro Drawdown Regimes (2014–2026):** Tracking daily prices against rolling All-Time Highs (ATH) segments market cycles into three structural regimes: **Normal / Bullish (`>-30%`)**, **Strong Correction (`-30% to -50%`)**, and **Severe Drawdown (`<-50%`)**, highlighting recurring multi-year accumulation floors after major peaks.
* **Halving Return Asymmetry (365-Day Windows):**
  * **Halving 2 (2016):** Pre-Halving `+131.7%` vs. Post-Halving `+283.5%`
  * **Halving 3 (2020):** Pre-Halving `+25.2%` vs. Post-Halving `+562.2%`
  * **Halving 4 (2024):** Pre-Halving `+134.2%` vs. Post-Halving `+31.1%` *(front-loaded institutional ETF liquidity shifted return momentum into the pre-halving window)*
* **DCA Strategy Backtest (Fixed vs. Tactical Drawdown):**
  * **Standard Fixed Weekly DCA (`$100/week`):** Generated **`2,407.1%` total ROI**, outperforming tactical allocation over the 12-year horizon by maintaining continuous capital deployment during sustained bull runs.
  * **Tactical Drawdown DCA (`$50 normal / $150 during drawdowns`):** Generated **`2,086.3%` total ROI**, lowering average entry cost during bear markets while holding uninvested cash during uptrends.

---

## Tech Stack & Repository Files

1. **Data Cleaning & Normalization (ETL):**
   * `btc_daily_clean.csv`: Standardized historical OHLCV dataset (`4,391` daily rows) with normalized decimals, currency formats, and drawdown zones.
2. **Analytical Modeling (Google BigQuery SQL):**
   * `01_drawdown_episodes.sql`: Window functions (`MAX() OVER`) to compute rolling ATHs, percentage drawdowns, and categorical market regimes.
   * `02_halving_asymmetry.sql` / `02_halving_asymmetry.csv`: Event-window aggregation comparing 365-day pre-halving vs. post-halving performance across cycles 2, 3, and 4.
   * `03_dca_drawdown_backtest.sql` / `03_dca_drawdown_backtest.csv`: Rule-based portfolio simulation comparing fixed weekly deployment against drawdown-weighted sizing.
3. **Data Visualization (Tableau Public):**
   * `dashboard_preview.png`: Dual-axis time-series regime mapping (`8,782` rendered marks), grouped cycle asymmetry bar charts, and backtest ROI comparison consolidated into an interactive dashboard.

---

**Author:** David Alejandro Bustamante — Data Analytics & AI Operations Portfolio
