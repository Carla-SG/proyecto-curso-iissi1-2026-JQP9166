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
