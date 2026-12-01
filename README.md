# TPI 4: Administración y Transacciones en Bases de Datos (Campus Loyola)

**Asignatura:** Ampliación de Bases de Datos (Grado en Ingeniería del Software - 3.º)  
**Universidad:** Universidad Loyola Andalucía  
**Profesor:** Dr. Anier Soria Lorente  
**Estudiante:** Alfonso Nicolás Martínez Márquez  

---

## Estructura del Proyecto

* `compose.yaml`: Contenedor PostgreSQL 16 (`loyola-postgres-tpi4` en el puerto `5435`).
* `sql/01_esquema_transacciones.sql`: Esquema sencillo de 3 tablas (`cuentas_estudiantes`, `habitaciones`, `reservas_confirmadas`) con restricciones `CHECK` de integridad.
* `sql/02_transacciones_savepoint.sql`: Pruebas de **Apartado 7.5** (`BEGIN`, `SAVEPOINT`, `ROLLBACK TO SAVEPOINT`, `ROLLBACK` por saldo insuficiente y `COMMIT`).
* `ejecutar_concurrencia_deadlock.ps1`: Pruebas reales con 2 sesiones en paralelo para **Apartado 7.3** (bloqueo `SELECT ... FOR UPDATE`, nivel de aislamiento `REPEATABLE READ` y detección/recuperación automática de *deadlock*).
* `sql/03_recuperacion_wal_checkpoint.sql`: Pruebas de **Apartado 7.4** (avance del log WAL con `pg_current_wal_lsn()` y consolidación mediante `CHECKPOINT`).

## Cómo ejecutar las pruebas

```powershell
docker compose up -d
docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db -f /scripts_sql/02_transacciones_savepoint.sql
.\ejecutar_concurrencia_deadlock.ps1
docker exec -i loyola-postgres-tpi4 psql -U loyola_admin -d loyola_tpi4_db -f /scripts_sql/03_recuperacion_wal_checkpoint.sql
```
