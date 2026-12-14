-- consultar viajes futuros
SELECT
    v.id AS viajeId,
    v.fechaHoraSalida,
    v.fechaHoraLlegada,
    po.direccion AS direccionSalida,
    po.localidad AS localidadSalida,
    pd.direccion AS direccionLlegada,
    pd.localidad AS localidadLlegada,
    v.costePlaza,
    v.plazasDisponibles,
    CONCAT(u.nombre, ' ', u.apellidos) AS conductor,
    c.valoracionMedia
FROM viajes v
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
JOIN vehiculos vh ON v.vehiculoId = vh.id
JOIN conductores c ON vh.conductorId = c.id
JOIN usuarios u ON c.usuarioId = u.id
WHERE v.fechaHoraSalida > SYSDATE()
  AND v.estado NOT IN ('Finalizado', 'Cancelado')
  AND (@origen IS NULL OR po.localidad = @origen)
  AND (@destino IS NULL OR pd.localidad = @destino)
ORDER BY v.fechaHoraSalida ASC;

-- viajes que el conductor puede cancelar
SELECT
    v.id AS viajeId,
    v.fechaHoraSalida,
    v.estado,
    po.localidad AS origen,
    pd.localidad AS destino,
    v.plazasReservadas
FROM viajes v
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
JOIN vehiculos vh ON v.vehiculoId = vh.id
WHERE vh.conductorId = @conductorId
  AND v.estado = 'Programado'
  AND v.fechaHoraSalida > SYSDATE()
ORDER BY v.fechaHoraSalida ASC;

-- comprobar si un viaje permite reservas
SELECT
    v.id AS viajeId,
    v.plazasDisponibles,
    (v.plazasDisponibles > 0
        AND v.estado = 'Programado'
        AND v.fechaHoraSalida > SYSDATE()) AS permiteReserva
FROM viajes v
WHERE v.id = @viajeId;

-- mensajes entre conductor y pasajeros
SELECT
    m.fechaHora,
    CASE WHEN m.pasajeroEmisorId IS NOT NULL
         THEN 'Pasajero' ELSE 'Conductor' END AS emisor,
    up.nombre AS pasajero,
    uc.nombre AS conductor,
    m.contenido
FROM mensajes m
JOIN pasajeros p ON p.id = COALESCE(m.pasajeroEmisorId, m.pasajeroReceptorId)
JOIN usuarios up ON p.usuarioId = up.id
JOIN conductores c ON c.id = COALESCE(m.conductorEmisorId, m.conductorReceptorId)
JOIN usuarios uc ON c.usuarioId = uc.id
WHERE p.id = @pasajeroId
  AND c.id = @conductorId
ORDER BY m.fechaHora ASC;

-- ultimas valoraciones recibidas por el conductor
(SELECT
    val.fechaHora,
    val.estrellas,
    val.contenido,
    up.nombre AS valoradoPor
 FROM valoraciones val
 JOIN pasajeros p ON val.pasajeroEmisorId = p.id
 JOIN usuarios up ON p.usuarioId = up.id
 WHERE val.conductorReceptorId = @conductorId
 ORDER BY val.fechaHora DESC LIMIT 3)
UNION ALL
(SELECT NULL, NULL, 'El usuario aún no tiene valoraciones', NULL
 FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM valoraciones
                   WHERE conductorReceptorId = @conductorId));

-- ultimas valoraciones recibidas por el pasajero
(SELECT
    val.fechaHora,
    val.estrellas,
    val.contenido,
    uc.nombre AS valoradoPor
 FROM valoraciones val
 JOIN conductores c ON val.conductorEmisorId = c.id
 JOIN usuarios uc ON c.usuarioId = uc.id
 WHERE val.pasajeroReceptorId = @pasajeroId
 ORDER BY val.fechaHora DESC
 LIMIT 3)
UNION ALL
(SELECT NULL, NULL, 'El usuario aún no tiene valoraciones', NULL
 FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM valoraciones
                   WHERE pasajeroReceptorId = @pasajeroId));

-- pagos del pasajero
SELECT
    pg.id AS pagoId,
    pg.importe,
    pg.estado AS estadoPago,
    pg.fechaHora AS fechaHoraPago,
    po.localidad AS origen,
    pd.localidad AS destino,
    v.fechaHoraSalida
FROM pagos pg
JOIN reservas r ON pg.reservaId = r.id
JOIN viajes v ON r.viajeId = v.id
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
WHERE r.pasajeroId = @pasajeroId
ORDER BY pg.fechaHora DESC;

-- usuarios registrados y rol
SELECT
    u.id,
    u.nombre,
    u.apellidos,
    u.email,
    u.telefono,
    CASE
        WHEN a.id IS NOT NULL THEN 'Administrador'
        WHEN c.id IS NOT NULL THEN 'Conductor'
        WHEN p.id IS NOT NULL THEN 'Pasajero'
        ELSE 'Sin rol'
    END AS rol
FROM usuarios u
LEFT JOIN administradores a ON a.usuarioId = u.id
LEFT JOIN conductores c ON c.usuarioId = u.id
LEFT JOIN pasajeros p ON p.usuarioId = u.id
ORDER BY u.apellidos, u.nombre;

-- vehiculos disponibles para un viaje
SELECT
    vh.id AS vehiculoId,
    vh.matricula,
    vh.marca,
    vh.modelo,
    vh.plazas
FROM vehiculos vh
JOIN conductores c ON vh.conductorId = c.id
WHERE vh.conductorId = @conductorId
  AND c.carnetVerificado = TRUE
  AND REPLACE(vh.matricula, ' ', '') REGEXP '^[0-9]{4}[BCDFGHJKLMNPRSTVWXYZ]{3}$'
  AND NOT EXISTS (
        SELECT 1
        FROM viajes v
        WHERE v.vehiculoId = vh.id
          AND v.estado <> 'Cancelado'
          AND v.fechaHoraSalida < @llegada
          AND v.fechaHoraLlegada > @salida
      );

-- motivo de cancelacion
SELECT
    v.id AS viajeId,
    v.fechaHoraSalida,
    po.localidad AS origen,
    pd.localidad AS destino,
    r.id AS reservaId,
    r.estado AS estadoReserva,
    CONCAT(uc.nombre, ' ', uc.apellidos) AS conductor,
    m.contenido AS motivoCancelacion
FROM reservas r
JOIN viajes v ON r.viajeId = v.id
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
JOIN vehiculos vh ON v.vehiculoId = vh.id
JOIN conductores c ON vh.conductorId = c.id
JOIN usuarios uc ON c.usuarioId = uc.id
LEFT JOIN mensajes m ON m.conductorEmisorId=c.id
                    AND m.pasajeroReceptorId = r.pasajeroId
WHERE r.pasajeroId = @pasajeroId
  AND v.estado = 'Cancelado'
ORDER BY v.fechaHoraSalida DESC;

-- viajes en un rango de fechas
SELECT
    v.id AS viajeId,
    v.fechaHoraSalida,
    po.localidad AS origen,
    pd.localidad AS destino,
    v.costePlaza,
    v.plazasDisponibles
FROM viajes v
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
WHERE @fechaInicio <= @fechaFin
  AND DATE(v.fechaHoraSalida) BETWEEN @fechaInicio AND @fechaFin
  AND v.fechaHoraSalida > SYSDATE()
  AND v.estado NOT IN ('Finalizado', 'Cancelado')
ORDER BY v.fechaHoraSalida ASC;

-- viajes desde un origen
SELECT
    v.id AS viajeId,
    v.fechaHoraSalida,
    po.direccion AS direccionSalida,
    po.localidad AS origen,
    pd.localidad AS destino,
    v.costePlaza,
    v.plazasDisponibles
FROM viajes v
JOIN puntosfisicos po ON v.origenId = po.id
JOIN puntosfisicos pd ON v.destinoId = pd.id
WHERE po.localidad = @origen
  AND v.fechaHoraSalida > SYSDATE()
  AND v.estado NOT IN ('Finalizado', 'Cancelado')
ORDER BY v.fechaHoraSalida ASC;

SELECT 'No hay viajes que salgan de esa localidad' AS mensaje
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM viajes v
    JOIN puntosfisicos po ON v.origenId = po.id
    WHERE po.localidad = @origen
      AND v.fechaHoraSalida > SYSDATE()
      AND v.estado NOT IN ('Finalizado', 'Cancelado')
);
