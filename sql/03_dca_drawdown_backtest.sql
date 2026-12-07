-- ============================================================================
-- CONSULTA 3: Backtesting DCA Estándar vs. DCA Táctico en Drawdown (> 30%)
-- Autor: David Alejandro Bustamante | Repo: korasonar/btc-cycles-macro-analysis
-- ============================================================================

WITH compras_semanales AS (
  SELECT
    fecha,
    close AS precio_btc,
    drawdown_pct,
    -- Estrategia 1: $100 USD fijos todos los lunes
    100.0 AS inversion_std_usd,
    SAFE_DIVIDE(100.0, close) AS btc_comprado_std,
    -- Estrategia 2: $50 USD en zona normal, $150 USD cuando drawdown <= -30%
    CASE WHEN drawdown_pct <= -0.30 THEN 150.0 ELSE 50.0 END AS inversion_dd_usd,
    SAFE_DIVIDE(
      CASE WHEN drawdown_pct <= -0.30 THEN 150.0 ELSE 50.0 END,
      close
    ) AS btc_comprado_dd
  FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily`
  WHERE EXTRACT(DAYOFWEEK FROM fecha) = 2 -- Compras ejecutadas cada lunes
),
precio_cierre_final AS (
  SELECT close AS precio_final
  FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily`
  ORDER BY fecha DESC
  LIMIT 1
),
resumen AS (
  SELECT
    '1. DCA Estándar ($100/semana fijo)' AS estrategia,
    COUNT(*) AS semanas_operadas,
    SUM(inversion_std_usd) AS capital_invertido_usd,
    SUM(btc_comprado_std) AS btc_acumulado,
    SAFE_DIVIDE(SUM(inversion_std_usd), SUM(btc_comprado_std)) AS precio_promedio_compra_usd
  FROM compras_semanales
  UNION ALL
  SELECT
    '2. DCA Táctico ($50 normal / $150 en Drawdown <= -30%)' AS estrategia,
    COUNT(*) AS semanas_operadas,
    SUM(inversion_dd_usd) AS capital_invertido_usd,
    SUM(btc_comprado_dd) AS btc_acumulado,
    SAFE_DIVIDE(SUM(inversion_dd_usd), SUM(btc_comprado_dd)) AS precio_promedio_compra_usd
  FROM compras_semanales
)

SELECT
  r.estrategia,
  r.semanas_operadas,
  ROUND(r.capital_invertido_usd, 2) AS capital_invertido_usd,
  ROUND(r.btc_acumulado, 4) AS btc_acumulado,
  ROUND(r.precio_promedio_compra_usd, 2) AS precio_promedio_compra_usd,
  ROUND(r.btc_acumulado * p.precio_final, 2) AS valor_portafolio_final_usd,
  ROUND(
    SAFE_DIVIDE((r.btc_acumulado * p.precio_final) - r.capital_invertido_usd, r.capital_invertido_usd) * 100,
    2
  ) AS roi_total_pct
FROM resumen r
CROSS JOIN precio_cierre_final p
ORDER BY r.estrategia ASC;