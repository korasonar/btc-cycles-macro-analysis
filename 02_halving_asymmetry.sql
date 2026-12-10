-- ============================================================================
-- CONSULTA 2: Asimetría Pre vs. Post Halving (Ventanas de 365 días)
-- Autor: David Alejandro Bustamante | Repo: korasonar/btc-cycles-macro-analysis
-- ============================================================================

WITH halving_events AS (
  SELECT 'Halving 2 (2016)' AS halving, DATE '2016-07-09' AS fecha_halving UNION ALL
  SELECT 'Halving 3 (2020)' AS halving, DATE '2020-05-11' AS fecha_halving UNION ALL
  SELECT 'Halving 4 (2024)' AS halving, DATE '2024-04-20' AS fecha_halving
),
ventanas AS (
  SELECT
    h.halving,
    h.fecha_halving,
    CASE
      WHEN d.fecha BETWEEN DATE_SUB(h.fecha_halving, INTERVAL 365 DAY) AND DATE_SUB(h.fecha_halving, INTERVAL 1 DAY)
        THEN '1. Pre-Halving (-365d a -1d)'
      WHEN d.fecha BETWEEN h.fecha_halving AND DATE_ADD(h.fecha_halving, INTERVAL 365 DAY)
        THEN '2. Post-Halving (0d a +365d)'
    END AS periodo,
    d.fecha,
    d.close,
    d.daily_return,
    d.volume_usd
  FROM `jovial-syntax-461509-k5.btc_analysis.btc_daily` d
  CROSS JOIN halving_events h
  WHERE d.fecha BETWEEN DATE_SUB(h.fecha_halving, INTERVAL 365 DAY)
                    AND DATE_ADD(h.fecha_halving, INTERVAL 365 DAY)
),
metricas_ventana AS (
  SELECT DISTINCT
    halving,
    periodo,
    COUNT(*) OVER (PARTITION BY halving, periodo) AS dias_observados,
    FIRST_VALUE(close) OVER (PARTITION BY halving, periodo ORDER BY fecha ASC) AS precio_inicio,
    LAST_VALUE(close) OVER (
      PARTITION BY halving, periodo
      ORDER BY fecha ASC
      ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS precio_fin,
    AVG(daily_return) OVER (PARTITION BY halving, periodo) AS retorno_diario_prom,
    STDDEV(daily_return) OVER (PARTITION BY halving, periodo) AS volatilidad_diaria,
    AVG(volume_usd) OVER (PARTITION BY halving, periodo) AS volumen_usd_prom
  FROM ventanas
  WHERE periodo IS NOT NULL
)

SELECT
  halving,
  periodo,
  dias_observados,
  ROUND(precio_inicio, 2) AS precio_inicio_usd,
  ROUND(precio_fin, 2) AS precio_fin_usd,
  ROUND(((precio_fin - precio_inicio) / precio_inicio) * 100, 2) AS retorno_total_pct,
  ROUND(retorno_diario_prom * 100, 3) AS retorno_diario_prom_pct,
  ROUND(volatilidad_diaria * 100, 2) AS volatilidad_diaria_pct,
  ROUND(volumen_usd_prom / 1000000, 2) AS volumen_diario_prom_musd
FROM metricas_ventana
ORDER BY halving ASC, periodo ASC;