-- ============================================================================
-- CONSULTA 1: Episodios históricos de Drawdown > 30% (2014 - 2026)
-- Autor: David Alejandro Bustamante | Repo: korasonar/btc-cycles-macro-analysis
-- ============================================================================

WITH episodios_ath AS (
  SELECT
    ath_acumulado AS precio_pico_usd,
    MIN(fecha) AS fecha_pico_ath,
    MAX(fecha) AS fecha_cierre_episodio,
    ARRAY_AGG(
      STRUCT(fecha, close)
      ORDER BY drawdown_pct ASC
      LIMIT 1
    )[OFFSET(0)] AS piso,
    MIN(drawdown_pct) AS max_drawdown_pct,
    COUNT(*) AS duracion_total_dias
  FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily`
  GROUP BY ath_acumulado
  HAVING MIN(drawdown_pct) <= -0.30
)

SELECT
  fecha_pico_ath,
  ROUND(precio_pico_usd, 2) AS precio_pico_usd,
  piso.fecha AS fecha_piso,
  ROUND(piso.close, 2) AS precio_piso_usd,
  ROUND(max_drawdown_pct * 100, 2) AS caida_maxima_pct,
  DATE_DIFF(piso.fecha, fecha_pico_ath, DAY) AS dias_pico_a_piso,
  CASE
    WHEN fecha_cierre_episodio = (SELECT MAX(fecha) FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily`)
      THEN 'En curso (sin nuevo ATH)'
    ELSE 'ATH Recuperado'
  END AS estado,
  CASE
    WHEN fecha_cierre_episodio = (SELECT MAX(fecha) FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily`)
      THEN NULL
    ELSE DATE_DIFF(fecha_cierre_episodio, piso.fecha, DAY) + 1
  END AS dias_piso_a_recuperacion,
  duracion_total_dias
FROM episodios_ath
ORDER BY fecha_pico_ath ASC;