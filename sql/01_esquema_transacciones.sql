-- ============================================================================
-- TPI 4: ADMINISTRACIÓN Y TRANSACCIONES EN BASES DE DATOS (TEMA 7)
-- Caso práctico sencillo: Reserva de Últimas Plazas y Fianzas - Campus Loyola
-- Autor: Alfonso Nicolás Martínez Márquez
-- ============================================================================

CREATE TABLE cuentas_estudiantes (
    id_estudiante SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    saldo_eur NUMERIC(8,2) NOT NULL CHECK (saldo_eur >= 0)
);

CREATE TABLE habitaciones (
    id_habitacion SERIAL PRIMARY KEY,
    residencia VARCHAR(100) NOT NULL,
    fianza_eur NUMERIC(8,2) NOT NULL CHECK (fianza_eur > 0),
    plazas_libres INT NOT NULL CHECK (plazas_libres >= 0)
);

CREATE TABLE reservas_confirmadas (
    id_reserva SERIAL PRIMARY KEY,
    id_estudiante INT NOT NULL REFERENCES cuentas_estudiantes(id_estudiante),
    id_habitacion INT NOT NULL REFERENCES habitaciones(id_habitacion),
    importe_fianza NUMERIC(8,2) NOT NULL,
    fecha_reserva TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Datos iniciales sencillos (solo nombres ficticios)
INSERT INTO cuentas_estudiantes (nombre, saldo_eur) VALUES
('Alfonso Martinez', 800.00),
('Lucia Fernandez',  600.00),
('Carlos Mendoza',   150.00), -- Saldo insuficiente para fianza de 300 EUR
('Carmen Morales',   500.00);

INSERT INTO habitaciones (residencia, fianza_eur, plazas_libres) VALUES
('Residencia Campus Loyola - Hab. 101', 300.00, 1), -- ¡Última plaza libre!
('Apartamentos Bulevar - Hab. 204',     250.00, 2),
('Piso Metro Montequinto - Hab. 302',   200.00, 1);
