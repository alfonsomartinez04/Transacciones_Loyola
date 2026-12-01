-- ============================================================================
-- 03_RECUPERACION_WAL_CHECKPOINT.SQL (Apartado 7.4: Recuperación ante fallos)
-- Demostración de Write-Ahead Logging (WAL), LSN y CHECKPOINT en PostgreSQL 16
-- ============================================================================
\pset border 2

\echo '=== 1. POSICION ACTUAL DEL LOG WAL ANTES DE UNA TRANSACCION ==='
SELECT pg_current_wal_lsn() AS wal_lsn_antes;

\echo '=== 2. EJECUTAMOS UNA TRANSACCION CONFIRMADA (COMMIT) ==='
BEGIN;
    UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur + 50.00 WHERE id_estudiante = 4;
COMMIT;

\echo '=== 3. POSICION DEL LOG WAL DESPUES DEL COMMIT (AVANCE EN BYTES) ==='
SELECT pg_current_wal_lsn() AS wal_lsn_despues;

\echo '=== 4. FORZAMOS UN CHECKPOINT PARA CONSOLIDAR PAGINAS SUCIAS EN DISCO ==='
CHECKPOINT;

\echo '=== 5. ESTADISTICAS DE CHECKPOINTS REGISTRADAS POR POSTGRESQL ==='
SELECT checkpoints_timed, checkpoints_req, buffers_checkpoint
FROM pg_stat_bgwriter;
