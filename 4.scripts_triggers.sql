-- =============================================================================
--  1. EDAD MINIMA DEL USUARIO >= 16 AÑOS (RN-04)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS usuario_edad_insert //
CREATE TRIGGER usuario_edad_insert BEFORE INSERT ON usuarios
FOR EACH ROW
BEGIN
    IF TIMESTAMPDIFF(YEAR, NEW.fechaNacimiento, CURDATE()) < 16 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-04: El usuario debe tener al menos 16 años.';
    END IF;
END //

DROP TRIGGER IF EXISTS usuario_edad_update //
CREATE TRIGGER usuario_edad_update BEFORE UPDATE ON usuarios
FOR EACH ROW
BEGIN
    IF TIMESTAMPDIFF(YEAR, NEW.fechaNacimiento, CURDATE()) < 16 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-04: El usuario debe tener al menos 16 años.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  2. CONDUCTOR MAYOR DE EDAD (RN-03)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS conductor_mayor_edad //
CREATE TRIGGER conductor_mayor_edad BEFORE INSERT ON conductores
FOR EACH ROW
BEGIN
    DECLARE fechaNac DATE;
    SELECT fechaNacimiento INTO fechaNac
    FROM usuarios WHERE id = NEW.usuarioId;

    IF TIMESTAMPDIFF(YEAR, fechaNac, CURDATE()) < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-03: El conductor debe ser mayor de edad.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  3. VALIDAR VIAJES: ORIGEN/DESTINO, FECHAS, CARNET Y SOLAPAMIENTO
--     (RN-01, RN-03, RI-03)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS viaje_fechas_insert //
DROP TRIGGER IF EXISTS viaje_conductor_verificado //
DROP TRIGGER IF EXISTS viajes_validar_insert //

CREATE TRIGGER viajes_validar_insert BEFORE INSERT ON viajes
FOR EACH ROW
BEGIN
    DECLARE v_verificado BOOLEAN;
    DECLARE v_solapamientos INT DEFAULT 0;

    -- RI-03: Origen y destino distintos
    IF NEW.origenId = NEW.destinoId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RI-03: El punto de origen y destino no pueden ser iguales.';
    END IF;

    -- RN-01: Coherencia temporal
    IF NEW.estado = 'Programado' AND NEW.fechaHoraSalida <= NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-01: La fecha de salida debe ser futura.';
    END IF;

    IF NEW.fechaHoraLlegada <= NEW.fechaHoraSalida THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-01: La fecha de llegada debe ser posterior a la de salida.';
    END IF;

    -- RN-03: Conductor con carnet verificado
    SELECT c.carnetVerificado INTO v_verificado
    FROM vehiculos ve
    JOIN conductores c ON ve.conductorId = c.id
    WHERE ve.id = NEW.vehiculoId;

    IF v_verificado IS NULL OR v_verificado = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-03: El conductor no tiene el carnet verificado.';
    END IF;

    -- Evitar solapamiento horario del mismo vehículo en viajes activos
    SELECT COUNT(*) INTO v_solapamientos
    FROM viajes v
    WHERE v.vehiculoId = NEW.vehiculoId
      AND v.estado <> 'Cancelado'
      AND v.fechaHoraSalida < NEW.fechaHoraLlegada
      AND v.fechaHoraLlegada > NEW.fechaHoraSalida;

    IF v_solapamientos > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-01: El vehículo ya tiene otro viaje programado en esa franja horaria.';
    END IF;
END //

DROP TRIGGER IF EXISTS viajes_validar_update //
CREATE TRIGGER viajes_validar_update BEFORE UPDATE ON viajes
FOR EACH ROW
BEGIN
    IF NEW.origenId = NEW.destinoId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RI-03: El punto de origen y destino no pueden ser iguales.';
    END IF;

    IF NEW.fechaHoraLlegada <= NEW.fechaHoraSalida THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-01: La fecha de llegada debe ser posterior a la de salida.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  4. VALORACION SOLO TRAS UN VIAJE FINALIZADO JUNTOS (RI-05, RN-06)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS valoracion_validar //
CREATE TRIGGER valoracion_validar BEFORE INSERT ON valoraciones
FOR EACH ROW
BEGIN
    DECLARE viajesTerminados INT DEFAULT 0;

    IF NEW.estrellas < 1 OR NEW.estrellas > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Las estrellas deben ser de 1 a 5.';
    END IF;

    SELECT COUNT(*) INTO viajesTerminados
    FROM viajes v
    JOIN vehiculos ve ON v.vehiculoId = ve.id
    JOIN reservas r ON r.viajeId = v.id
    WHERE ve.conductorId = COALESCE(NEW.conductorEmisorId, NEW.conductorReceptorId)
      AND r.pasajeroId = COALESCE(NEW.pasajeroEmisorId, NEW.pasajeroReceptorId)
      AND r.estado = 'Aceptada'
      AND v.estado = 'Finalizado';

    IF viajesTerminados = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-06: No puedes valorar. No habéis completado ningún viaje juntos.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  5. ACTUALIZAR AUTOMÁTICAMENTE valoracionMedia DEL CONDUCTOR (RF-05)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS valoracion_actualizar_media_insert //
CREATE TRIGGER valoracion_actualizar_media_insert AFTER INSERT ON valoraciones
FOR EACH ROW
BEGIN
    IF NEW.conductorReceptorId IS NOT NULL THEN
        UPDATE conductores
        SET valoracionMedia = (
            SELECT IFNULL(AVG(estrellas), 0.00)
            FROM valoraciones
            WHERE conductorReceptorId = NEW.conductorReceptorId
        )
        WHERE id = NEW.conductorReceptorId;
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  6. NO PUEDE HABER PUNTOS FÍSICOS DUPLICADOS (RI-03)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS puntofisico_no_duplicado //
CREATE TRIGGER puntofisico_no_duplicado BEFORE INSERT ON puntosfisicos
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM puntosfisicos
        WHERE direccion    = NEW.direccion
          AND localidad    = NEW.localidad
          AND provincia    = NEW.provincia
          AND pais         = NEW.pais
          AND codigoPostal = NEW.codigoPostal
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RI-03: Ya existe un punto físico con esos mismos datos.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  7. RESERVAS: SIN DUPLICADOS Y SIN SOBREPASAR LAS PLAZAS (RF-03)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS reserva_validar //
CREATE TRIGGER reserva_validar BEFORE INSERT ON reservas
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM reservas
        WHERE pasajeroId = NEW.pasajeroId
          AND viajeId    = NEW.viajeId
          AND estado    <> 'Cancelada'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RF-03: El pasajero ya tiene una reserva activa en este viaje.';
    END IF;

    IF f_plazas_disponibles(NEW.viajeId) <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RF-03: No hay plazas disponibles en este viaje.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  8. EL IMPORTE DEL PAGO ES EL COSTE DE LA PLAZA (RI-07)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS pago_importe_correcto //
CREATE TRIGGER pago_importe_correcto BEFORE INSERT ON pagos
FOR EACH ROW
BEGIN
    DECLARE v_coste DECIMAL(5,2);

    SELECT v.costePlaza INTO v_coste
    FROM reservas r
    JOIN viajes v ON r.viajeId = v.id
    WHERE r.id = NEW.reservaId;

    IF NEW.importe <> v_coste THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RI-07: El importe del pago no coincide con el coste de la plaza.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  9. VALORACIONES SOLO ENTRE PASAJERO Y CONDUCTOR (RN-06)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS valoracion_roles //
CREATE TRIGGER valoracion_roles BEFORE INSERT ON valoraciones
FOR EACH ROW
BEGIN
    -- Solo se permite: Pasajero -> Conductor   o   Conductor -> Pasajero
    IF NOT (
        (NEW.pasajeroEmisorId IS NOT NULL AND NEW.conductorReceptorId IS NOT NULL
         AND NEW.conductorEmisorId IS NULL AND NEW.pasajeroReceptorId IS NULL)
     OR (NEW.conductorEmisorId IS NOT NULL AND NEW.pasajeroReceptorId IS NOT NULL
         AND NEW.pasajeroEmisorId IS NULL AND NEW.conductorReceptorId IS NULL)
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN-06: La valoración debe ser de un pasajero a un conductor o de un conductor a un pasajero.';
    END IF;
END //

DELIMITER ;

-- =============================================================================
--  10. LOS MENSAJES NO SE PUEDEN ELIMINAR (RI-06)
-- =============================================================================
DELIMITER //

DROP TRIGGER IF EXISTS mensaje_no_borrar //
CREATE TRIGGER mensaje_no_borrar BEFORE DELETE ON mensajes
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'RI-06: Los mensajes no pueden ser eliminados.';
END //

DELIMITER ;
