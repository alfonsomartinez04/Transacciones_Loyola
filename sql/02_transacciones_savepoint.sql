-- ============================================================================
-- 02_TRANSACCIONES_SAVEPOINT.SQL (Apartado 7.5: Transacciones en SQL)
-- Demostración de BEGIN, SAVEPOINT, ROLLBACK TO SAVEPOINT, ROLLBACK y COMMIT
-- ============================================================================
\pset border 2

\echo '=== ESTADO INICIAL DE CUENTAS Y HABITACIONES ==='
SELECT * FROM cuentas_estudiantes ORDER BY id_estudiante;
SELECT * FROM habitaciones ORDER BY id_habitacion;

\echo ''
\echo '=== PRUEBA 1: ATOMICIDAD Y ROLLBACK ANTE SALDO INSUFICIENTE ==='
\echo '-> Carlos Mendoza (saldo 150 EUR) intenta reservar Hab. 101 (fianza 300 EUR):'
BEGIN;
    -- Paso 1: Descontamos la plaza libre (aun sin confirmar)
    UPDATE habitaciones SET plazas_libres = plazas_libres - 1 WHERE id_habitacion = 1;
    -- Creamos un punto de guardado antes del cobro
    SAVEPOINT antes_del_cobro;
    -- Paso 2: Intentamos cobrar 300 EUR a Carlos (tiene 150 EUR -> viola CHECK saldo_eur >= 0)
    UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur - 300.00 WHERE id_estudiante = 3;
    -- Al fallar el cobro, deshacemos toda la transaccion para no perder la plaza
ROLLBACK;

\echo '-> Verificamos que la plaza de Hab. 101 sigue intacta (plazas_libres = 1):'
SELECT id_habitacion, residencia, plazas_libres FROM habitaciones WHERE id_habitacion = 1;

\echo ''
\echo '=== PRUEBA 2: SAVEPOINT Y ROLLBACK PARCIAL + COMMIT EXITOSO ==='
\echo '-> Alfonso Martinez (saldo 800 EUR) reserva Hab. 204 (fianza 250 EUR):'
BEGIN;
    UPDATE habitaciones SET plazas_libres = plazas_libres - 1 WHERE id_habitacion = 2;
    UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur - 250.00 WHERE id_estudiante = 1;
    INSERT INTO reservas_confirmadas (id_estudiante, id_habitacion, importe_fianza) VALUES (1, 2, 250.00);

    SAVEPOINT reserva_base_ok;
    -- Simulamos un cargo extra erroneo de 100 EUR que decidimos anular sin cancelar la reserva
    UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur - 100.00 WHERE id_estudiante = 1;
    ROLLBACK TO SAVEPOINT reserva_base_ok;
COMMIT;

\echo '-> Resultado tras COMMIT (Alfonso tiene 550 EUR, Hab. 204 pasa a 1 plaza libre):'
SELECT id_estudiante, nombre, saldo_eur FROM cuentas_estudiantes WHERE id_estudiante = 1;
SELECT id_habitacion, residencia, plazas_libres FROM habitaciones WHERE id_habitacion = 2;
SELECT * FROM reservas_confirmadas;
