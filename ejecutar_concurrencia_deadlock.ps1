# ============================================================================
# EJECUTAR_CONCURRENCIA_DEADLOCK.PS1 (Apartado 7.3: Concurrencia, Bloqueos y Deadlock)
# Lanza 2 sesiones reales en paralelo contra loyola-postgres-tpi4
# ============================================================================
$env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"

Write-Output "======================================================================"
Write-Output " PRUEBA A: BLOQUEO EN DOS FASES (SELECT ... FOR UPDATE) - ULTIMA PLAZA"
Write-Output "======================================================================"
# Sesion A bloquea Hab. 101 (ultima plaza), espera 2s, descuenta la plaza y confirma
$jobA = Start-Job -ScriptBlock {
    $env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"
    $sqlA = @"
BEGIN;
SELECT id_habitacion, plazas_libres FROM habitaciones WHERE id_habitacion = 1 FOR UPDATE;
SELECT pg_sleep(2);
UPDATE habitaciones SET plazas_libres = plazas_libres - 1 WHERE id_habitacion = 1 AND plazas_libres > 0;
UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur - 300.00 WHERE id_estudiante = 2;
INSERT INTO reservas_confirmadas (id_estudiante, id_habitacion, importe_fianza) VALUES (2, 1, 300.00);
COMMIT;
"@
    $sqlA | docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db 2>&1
}

Start-Sleep -Milliseconds 500

# Sesion B intenta reservar la misma Hab. 101 mientras Sesion A tiene el bloqueo
$jobB = Start-Job -ScriptBlock {
    $env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"
    $sqlB = @"
BEGIN;
SELECT id_habitacion, plazas_libres FROM habitaciones WHERE id_habitacion = 1 FOR UPDATE;
UPDATE habitaciones SET plazas_libres = plazas_libres - 1 WHERE id_habitacion = 1 AND plazas_libres > 0;
COMMIT;
"@
    $sqlB | docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db 2>&1
}

Wait-Job $jobA, $jobB | Out-Null
Write-Output "--- Salida Sesion A (Lucia reserva la ultima plaza): ---"
Receive-Job $jobA
Write-Output "--- Salida Sesion B (espera bloqueo y ve plazas_libres = 0, UPDATE 0): ---"
Receive-Job $jobB
Remove-Job $jobA, $jobB

Write-Output ""
Write-Output "======================================================================"
Write-Output " PRUEBA B: NIVEL DE AISLAMIENTO REPEATABLE READ (LECTURA CONSISTENTE)"
Write-Output "======================================================================"
$jobIso1 = Start-Job -ScriptBlock {
    $env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"
    $sql = @"
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT 'Lectura 1 (antes de cambio externo)' AS paso, saldo_eur FROM cuentas_estudiantes WHERE id_estudiante = 4;
SELECT pg_sleep(2);
SELECT 'Lectura 2 (mismo valor en snapshot)' AS paso, saldo_eur FROM cuentas_estudiantes WHERE id_estudiante = 4;
COMMIT;
"@
    $sql | docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db 2>&1
}

Start-Sleep -Milliseconds 600
docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db -c "UPDATE cuentas_estudiantes SET saldo_eur = saldo_eur + 100.00 WHERE id_estudiante = 4;" | Out-Null

Wait-Job $jobIso1 | Out-Null
Write-Output "--- Salida Sesion REPEATABLE READ (mantiene foto consistente aunque otra sesion hizo COMMIT): ---"
Receive-Job $jobIso1
Remove-Job $jobIso1

Write-Output ""
Write-Output "======================================================================"
Write-Output " PRUEBA C: DETECCION Y RECUPERACION DE INTERBLOQUEO (DEADLOCK)"
Write-Output "======================================================================"
$jobD1 = Start-Job -ScriptBlock {
    $env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"
    $sql = @"
BEGIN;
UPDATE habitaciones SET fianza_eur = fianza_eur + 10 WHERE id_habitacion = 2;
SELECT pg_sleep(1.5);
UPDATE habitaciones SET fianza_eur = fianza_eur + 10 WHERE id_habitacion = 3;
COMMIT;
"@
    $sql | docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db 2>&1
}

$jobD2 = Start-Job -ScriptBlock {
    $env:PATH += ";C:\Users\alfon\AppData\Local\Programs\DockerDesktop\resources\bin"
    Start-Sleep -Milliseconds 300
    $sql = @"
BEGIN;
UPDATE habitaciones SET fianza_eur = fianza_eur + 5 WHERE id_habitacion = 3;
SELECT pg_sleep(1.5);
UPDATE habitaciones SET fianza_eur = fianza_eur + 5 WHERE id_habitacion = 2;
COMMIT;
"@
    $sql | docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db 2>&1
}

Wait-Job $jobD1, $jobD2 | Out-Null
Write-Output "--- Salida Transaccion 1 (bloquea Hab 2 -> pide Hab 3): ---"
Receive-Job $jobD1
Write-Output "--- Salida Transaccion 2 (bloquea Hab 3 -> pide Hab 2): ---"
Receive-Job $jobD2
Remove-Job $jobD1, $jobD2
