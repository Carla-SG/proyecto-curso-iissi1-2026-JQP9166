SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE mensajes;
TRUNCATE TABLE valoraciones;
TRUNCATE TABLE pagos;
TRUNCATE TABLE reservas;
TRUNCATE TABLE viajes;
TRUNCATE TABLE vehiculos;
TRUNCATE TABLE puntosfisicos;
TRUNCATE TABLE conductores;
TRUNCATE TABLE pasajeros;
TRUNCATE TABLE administradores;
TRUNCATE TABLE usuarios;

SET FOREIGN_KEY_CHECKS = 1;
-- =============================================================================
--  PARTE 1: POBLADO 
-- =============================================================================
-- 1.1 USUARIOS
INSERT INTO usuarios (nombre, apellidos, email, telefono, contrasena, fechaNacimiento, fotoDNI) VALUES
('Ana',     'Admin Ruiz',     'ana@charlacar.com',     '600000001', 'admin12345', '1980-04-12', 'dni_ana.jpg'),     
('Marta',   'López García',   'marta@mail.com',        '600000002', 'marta12345', '2005-03-10', 'dni_marta.jpg'),  
('Manolo',  'Pérez Díaz',     'manolo@mail.com',       '600000003', 'manolo1234', '2003-06-15', 'dni_manolo.jpg'), 
('Soledad', 'Martín Romero',  'soledad@mail.com',      '600000004', 'soledad123', '1990-09-01', 'dni_soledad.jpg'),
('Lucía',   'Gómez Sanz',     'lucia@mail.com',        '600000005', 'lucia12345', '2009-01-20', 'dni_lucia.jpg'),  
('Pepe',    'Sin Carnet',     'pepe@mail.com',         '600000006', 'pepe123456', '1985-02-02', 'dni_pepe.jpg'),   
('Rocío',   'Nueva Vega',     'rocio@mail.com',        '600000007', 'rocio12345', '1995-07-07', 'dni_rocio.jpg');  

-- 1.2 ROLES 
INSERT INTO administradores (usuarioId) VALUES (1);   

INSERT INTO pasajeros (usuarioId) VALUES
(2),   
(3),   
(5);   

INSERT INTO conductores (usuarioId, carnetVerificado, fotoCarnet) VALUES
(4, TRUE,  'carnet_soledad.jpg'),   
(6, FALSE, 'carnet_pepe.jpg'),      
(7, FALSE, 'carnet_rocio.jpg');     

-- 1.3 VEHÍCULOS
INSERT INTO vehiculos (conductorId, matricula, marca, modelo, plazas, consumoMedio) VALUES
(1, '1234BCD', 'BMW',  'Serie 1', 4, 5.80),  
(1, '5678FGH', 'Seat', 'Ibiza',   4, 5.20),  
(2, '9012JKL', 'Ford', 'Focus',   4, 6.00);  

-- 1.4 PUNTOS FÍSICOS
INSERT INTO puntosfisicos (direccion, localidad, provincia, pais, codigoPostal) VALUES
('Avenida Reina Mercedes, 5', 'Sevilla',      'Sevilla', 'España', '41012'), 
('Calle Amargura, 21',        'San Fernando', 'Cádiz',   'España', '11100'),  
('Calle Tajo, 7',             'Sevilla',      'Sevilla', 'España', '41012'),   
('Calle de Sevilla, 1',       'Madrid',       'Madrid',  'España', '28014');   

-- 1.5 VIAJES 
-- Viaje 1: Sevilla -> San Fernando con el BMW. YA FINALIZADO (fecha pasada).
INSERT INTO viajes (vehiculoId, origenId, destinoId, plazasDisponibles, fechaHoraSalida, estado,
                    distancia, fechaHoraLlegada, costePlaza, plazasReservadas) VALUES
(1, 1, 2, 0, '2026-10-25 13:00:00', 'Finalizado', 101.50, '2026-10-25 14:30:00', 8.50, 3);

-- Viaje 2: Sevilla -> Madrid con el Seat Ibiza. PROGRAMADO.
INSERT INTO viajes (vehiculoId, origenId, destinoId, plazasDisponibles, fechaHoraSalida, estado,
                    distancia, fechaHoraLlegada, costePlaza, plazasReservadas) VALUES
(2, 3, 4, 2, TIMESTAMP(CURDATE() + INTERVAL 7 DAY, '13:00:00'), 'Programado',
 394.00, TIMESTAMP(CURDATE() + INTERVAL 7 DAY, '18:45:00'), 20.75, 1);

-- 1.6 RESERVAS
INSERT INTO reservas (pasajeroId, viajeId, fechaHora, estado) VALUES
(1, 1, '2026-09-26 19:05:00', 'Aceptada'),    
(2, 1, '2026-09-27 10:00:00', 'Aceptada'),    
(3, 1, '2026-09-28 18:30:00', 'Aceptada'),    
(2, 2, NOW(), 'Solicitada');  
-- 1.7 PAGOS
INSERT INTO pagos (reservaId, importe, estado, fechaHora) VALUES
(1, 8.50,  'Exitoso',   '2026-09-26 20:17:00'),
(2, 8.50,  'Exitoso',   '2026-09-27 10:05:00'),
(3, 8.50,  'Exitoso',   '2026-09-28 18:35:00'),
(4, 20.75, 'Pendiente', NOW());

-- 1.8 MENSAJES 
INSERT INTO mensajes (pasajeroEmisorId, pasajeroReceptorId, conductorEmisorId, conductorReceptorId, contenido, fechaHora) VALUES
(1,NULL, NULL, 1,'¿Hay espacio disponible para llevar una maleta?', '2026-10-22 12:52:00'),
(NULL, 1,1, NULL, 'Sí, hay espacio libre', '2026-10-22 17:30:00'),
(2,NULL, NULL, 1,'¿Se puede retrasar la salida una hora?',NOW() - INTERVAL 1 HOUR),
(NULL, 2,1,NULL, 'Vale, sin problema.', NOW());

-- 1.9 VALORACIONES
INSERT INTO valoraciones (pasajeroEmisorId, pasajeroReceptorId, conductorEmisorId, conductorReceptorId, estrellas, contenido, fechaHora) VALUES
(1,    NULL, NULL, 1,    2, 'Sólo habla de política',          '2026-10-31 14:35:00'),   -- Marta -> Soledad
(NULL, 1,    1,    NULL, 3, 'Chica maja pero muy callada',     '2026-11-01 11:46:00');   -- Soledad -> Marta

-- Comprobación  del poblado
SELECT 'usuarios' AS tabla, COUNT(*) AS filas FROM usuarios   -- 7
UNION ALL SELECT 'administradores',       COUNT(*) FROM administradores   -- 1
UNION ALL SELECT 'conductores',       COUNT(*) FROM conductores  -- 3
UNION ALL SELECT 'pasajeros',       COUNT(*) FROM pasajeros    -- 3
UNION ALL SELECT 'viajes',       COUNT(*) FROM viajes         -- 2
UNION ALL SELECT 'reservas',     COUNT(*) FROM reservas       -- 4
UNION ALL SELECT 'pagos',        COUNT(*) FROM pagos          -- 4
UNION ALL SELECT 'mensajes',     COUNT(*) FROM mensajes       -- 4
UNION ALL SELECT 'valoraciones', COUNT(*) FROM valoraciones  -- 2
UNION ALL SELECT 'vehiculos', COUNT(*) FROM vehiculos;       -- 3

-- =============================================================================
--  PARTE 2: FUNCIONES Y PROCEDIMIENTOS
-- =============================================================================

-- 2.1 FUNCIONES -------------------------------------------------------------
SELECT f_plazas_disponibles(1) AS plazas_viaje1;   -- 0  (BMW 4 plazas - conductor - 3 reservas)
SELECT f_plazas_disponibles(2) AS plazas_viaje2;   -- 2  (Ibiza 4 plazas - conductor - 1 reserva)
SELECT f_tasa_fiabilidad(1)    AS fiabilidad_soledad;   -- 100 (no ha cancelado nada aún)
SELECT f_precio_recomendado(101.50, 5.80, 0.00) AS precio_recomendado;   -- 10.15
SELECT f_importe(2)            AS importe_viaje2;  -- 20.75

-- 2.2 P1: CREAR VIAJE (crea el viaje 3: BMW, Sevilla -> San Fernando, dentro de 10 días)
CALL p_crear_viaje(1, 1, 2, NOW() + INTERVAL 10 DAY, NOW() + INTERVAL 10 DAY + INTERVAL 90 MINUTE, 8.50, 101.50);
SELECT id, estado, plazasDisponibles, plazasReservadas FROM viajes WHERE id = 3;   -- Programado, 3, 0

-- 2.3 P3: REALIZAR RESERVA (Marta reserva en el viaje 3 -> reserva 5)
CALL p_realizar_reserva(3, 1);
SELECT id, pasajeroId, viajeId, estado FROM reservas WHERE id = 5;                 -- Solicitada
SELECT plazasDisponibles, plazasReservadas FROM viajes WHERE id = 3;               -- 2, 1

SELECT importe, estado FROM pagos WHERE reservaId = 5;                             -- 8.50, Pendiente (lo crea la reserva)

-- 2.4 P10: PAGAR RESERVA y P4: CANCELAR RESERVA con reembolso del 100% (faltan más de 24 h)
CALL p_pagar_reserva(5, 1);
SELECT importe, estado FROM pagos WHERE reservaId = 5;                             -- 8.50, Exitoso
CALL p_cancelar_reserva(5, 1);
SELECT estado FROM reservas WHERE id = 5;                                          -- Cancelada
SELECT importe, estado FROM pagos WHERE reservaId = 5;                             -- 8.50, Reembolsado

-- 2.5 P8: ENVIAR MENSAJE (Lucía reserva el viaje 3 y Soledad le avisa de la cancelación)
CALL p_realizar_reserva(3, 3);                                                     -- reserva 6
CALL p_enviar_mensaje(3, 1, NULL, NULL, 3, 'Cancelo el viaje porque tengo el coche en el taller');
SELECT contenido FROM mensajes ORDER BY id DESC LIMIT 1;

-- 2.6 P5: CANCELAR VIAJE (Soledad cancela el viaje 3)
CALL p_cancelar_viaje(3, 1);
SELECT estado FROM viajes WHERE id = 3;                                            -- Cancelado
SELECT estado FROM reservas WHERE viajeId = 3;                                     -- Cancelada, Cancelada
SELECT f_tasa_fiabilidad(1) AS fiabilidad_soledad;                                 -- 90 (ha cancelado 1)

-- 2.7 P6: BUSCAR VIAJES
CALL p_buscar_viajes('Sevilla', 'Madrid', NULL);                                   -- sale el viaje 2
CALL p_buscar_viajes('Sevilla', 'Madrid', DATE(NOW() + INTERVAL 7 DAY));           -- sale el viaje 2

-- 2.8 P7: HISTORIAL DE VIAJES
CALL p_historial_viajes(4);   -- Soledad (conductora): viajes 1, 2 y 3
CALL p_historial_viajes(3);   -- Manolo (pasajero): viajes 1 y 2

-- 2.9 P9: CREAR VALORACIÓN (Manolo valora a Soledad por el viaje 1 finalizado)
CALL p_crear_valoracion(1, NULL, 1, 2, NULL, 4, 'Muy puntual');
SELECT valoracionMedia FROM conductores WHERE id = 1;                              -- 3.00 ((2+4)/2)

-- 2.10 P11: ACEPTAR RESERVA y P10: PAGAR (Soledad acepta la reserva de Manolo y él paga)
CALL p_aceptar_reserva(4, 1);
CALL p_pagar_reserva(4, 2);
SELECT r.estado AS reserva, p.estado AS pago FROM reservas r JOIN pagos p ON p.reservaId = r.id WHERE r.id = 4;   -- Aceptada, Exitoso

-- 2.11 P2: VALIDAR CONDUCTOR (Rocío)
CALL p_validar_conductor(3);
SELECT carnetVerificado FROM conductores WHERE id = 3;                             -- 1

-- 2.12 VARIABLES PARA LAS CONSULTAS DEL SCRIPT 3
-- Ejecuta este SET y después las consultas del script 3 (CO1 ... C11).
SET @conductorId = 1,                                -- Soledad
    @pasajeroId  = 3,                                -- Lucía (tiene el viaje 3 cancelado -> CO9)
    @viajeId     = 2,
    @origen      = 'Sevilla',
    @destino     = NULL,
    @salida      = NOW() + INTERVAL 20 DAY,          -- CO8: vehículos libres entre estas fechas
    @llegada     = NOW() + INTERVAL 20 DAY + INTERVAL 3 HOUR,
    @fechaInicio = CURDATE(),
    @fechaFin    = CURDATE() + INTERVAL 30 DAY;
-- Resultados esperados más importantes:
--   CO1 -> viaje 2              CO5 conductor -> 2 valoraciones (Marta 2, Manolo 4)
--   CO6 -> 1 pago de Lucía      CO8 -> BMW e Ibiza (libres en esas fechas)
--   CO9 -> viaje 3 con el mensaje "Cancelo el viaje porque tengo el coche en el taller"



-- =============================================================================
--  PARTE 3: PROCEDIMIENTOS QUE DEBEN DAR ERROR
--  >>> Ejecutar UNA A UNA. Todas deben fallar con el error indicado <<<
-- =============================================================================

-- 3.1 RN-03: Pepe (conductor no verificado) intenta crear un viaje con su Ford
-- ERROR ESPERADO: Error (RN-03): El conductor no tiene el carnet verificado.
CALL p_crear_viaje(3, 1, 2, NOW() + INTERVAL 5 DAY, NOW() + INTERVAL 5 DAY + INTERVAL 2 HOUR, 10.00, 100.00);

-- 3.2 RI-03: origen y destino iguales
-- ERROR ESPERADO: Error (RI-03): El punto de origen y destino no pueden ser iguales.
CALL p_crear_viaje(1, 1, 1, NOW() + INTERVAL 5 DAY, NOW() + INTERVAL 5 DAY + INTERVAL 2 HOUR, 10.00, 100.00);

-- 3.3 RN-01: fecha de salida en el pasado
-- ERROR ESPERADO: Error (RN-01): La fecha de salida debe ser futura.
CALL p_crear_viaje(1, 1, 2, NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 1 DAY, 10.00, 100.00);

-- 3.4 RN-01: llegada antes que la salida
-- ERROR ESPERADO: Error (RN-01): La fecha de llegada debe ser posterior a la de salida.
CALL p_crear_viaje(1, 1, 2, NOW() + INTERVAL 5 DAY, NOW() + INTERVAL 4 DAY, 10.00, 100.00);

-- 3.5 Vehículo que no existe
-- ERROR ESPERADO: Error: El vehículo especificado no existe.
CALL p_crear_viaje(99, 1, 2, NOW() + INTERVAL 5 DAY, NOW() + INTERVAL 5 DAY + INTERVAL 2 HOUR, 10.00, 100.00);

-- 3.6 Reservar en un viaje que ya ha finalizado
-- ERROR ESPERADO: Error: El viaje no existe o no está disponible para reservar.
CALL p_realizar_reserva(1, 2);

-- 3.7 RF-03: reservar en un viaje sin plazas
-- (las 2 primeras líneas SÍ funcionan: llenan el viaje 2, que tiene 3 plazas
--  para pasajeros; la tercera debe FALLAR)
CALL p_realizar_reserva(2, 1);
CALL p_realizar_reserva(2, 3);
-- ERROR ESPERADO: Error (RF-03): No hay plazas disponibles en este viaje.
CALL p_realizar_reserva(2, 1);

-- 3.8 Cancelar una reserva que ya estaba cancelada
-- ERROR ESPERADO: Error: La reserva ya estaba cancelada.
CALL p_cancelar_reserva(5, 1);

-- 3.9 Cancelar una reserva de otro pasajero
-- ERROR ESPERADO: Error: La reserva no existe o no pertenece a este pasajero.
CALL p_cancelar_reserva(4, 1);

-- 3.10 RF-02: cancelar un viaje ya finalizado
-- ERROR ESPERADO: Error (RF-02): Solo se pueden cancelar viajes en estado Programado.
CALL p_cancelar_viaje(1, 1);

-- 3.11 Cancelar un viaje del que no eres conductor (Pepe intenta cancelar el viaje 2)
-- ERROR ESPERADO: Error: No puedes cancelar este viaje porque no eres el conductor asignado.
CALL p_cancelar_viaje(2, 2);

-- 3.12 RI-06: enviar mensaje en un viaje finalizado
-- ERROR ESPERADO: Error (RI-06): No se pueden enviar mensajes en un viaje ya finalizado.
CALL p_enviar_mensaje(1, NULL, 1, 1, NULL, 'Hola');

-- 3.13 RI-05: valorar un viaje que no ha finalizado
-- ERROR ESPERADO: Error (RI-05): Solo se pueden publicar valoraciones cuando el viaje ha finalizado.
CALL p_crear_valoracion(2, NULL, 1, 2, NULL, 5, 'Aún no he viajado');

-- 3.14 Estrellas fuera de rango
-- ERROR ESPERADO: Error: La puntuación debe estar entre 1 y 5 estrellas.
CALL p_crear_valoracion(1, NULL, 1, 1, NULL, 7, 'Demasiadas estrellas');

-- 3.15 RN-06: valorar a alguien con quien no has viajado (Pepe valora a Marta)
-- ERROR ESPERADO: Error (RN-06): Solo puedes valorar a usuarios con los que hayas compartido este viaje.
CALL p_crear_valoracion(1, 2, NULL, NULL, 1, 3, 'No viajé con ella');

-- 3.16 Validar un conductor que no existe
-- ERROR ESPERADO: Error: El conductor no existe.
CALL p_validar_conductor(99);



-- =============================================================================
--  PARTE 4: TRIGGERS (INSERT directos que DEBEN dar error)
--  >>> Ejecutar UNA A UNA. Todas deben fallar con el error indicado <<<
-- =============================================================================

-- 4.1 TRIGGER usuario_edad_insert (RN-04): usuario de 15 años
-- ERROR ESPERADO: RN-04: El usuario debe tener al menos 16 años.
INSERT INTO usuarios (nombre, apellidos, email, telefono, contrasena, fechaNacimiento, fotoDNI)
VALUES ('Niño', 'Pequeño', 'nino@mail.com', '600000099', 'nino123456', CURDATE() - INTERVAL 15 YEAR, 'dni_nino.jpg');

-- 4.2 TRIGGER conductor_mayor_edad (RN-03): Lucía (17 años) intenta ser conductora
-- ERROR ESPERADO: RN-03: El conductor debe ser mayor de edad.
INSERT INTO conductores (usuarioId, carnetVerificado, fotoCarnet) VALUES (5, FALSE, 'carnet_lucia.jpg');

-- 4.3 TRIGGER viajes_validar_insert (RN-01): viaje Programado con salida en el pasado
-- ERROR ESPERADO: RN-01: La fecha de salida debe ser futura.
INSERT INTO viajes (vehiculoId, origenId, destinoId, plazasDisponibles, fechaHoraSalida, estado,
                    distancia, fechaHoraLlegada, costePlaza, plazasReservadas)
VALUES (1, 1, 2, 3, '2020-01-01 10:00:00', 'Programado', 100.00, '2020-01-01 12:00:00', 10.00, 0);

-- 4.4 TRIGGER viajes_validar_insert (RN-01): llegada antes que la salida
-- ERROR ESPERADO: RN-01: La fecha de llegada debe ser posterior a la de salida.
INSERT INTO viajes (vehiculoId, origenId, destinoId, plazasDisponibles, fechaHoraSalida, estado,
                    distancia, fechaHoraLlegada, costePlaza, plazasReservadas)
VALUES (1, 1, 2, 3, NOW() + INTERVAL 5 DAY, 'Programado', 100.00, NOW() + INTERVAL 4 DAY, 10.00, 0);

-- 4.5 TRIGGER viajes_validar_insert (RN-03): viaje con el coche de Pepe (no verificado)
-- ERROR ESPERADO: RN-03: El conductor no tiene el carnet verificado.
INSERT INTO viajes (vehiculoId, origenId, destinoId, plazasDisponibles, fechaHoraSalida, estado,
                    distancia, fechaHoraLlegada, costePlaza, plazasReservadas)
VALUES (3, 1, 2, 4, NOW() + INTERVAL 5 DAY, 'Programado', 100.00, NOW() + INTERVAL 5 DAY + INTERVAL 2 HOUR, 10.00, 0);

-- 4.6 TRIGGER valoracion_validar: estrellas fuera de rango (0)
-- ERROR ESPERADO: Error: Las estrellas deben ser de 1 a 5.
INSERT INTO valoraciones (pasajeroEmisorId, conductorReceptorId, estrellas, contenido, fechaHora)
VALUES (1, 1, 0, 'Cero estrellas', NOW());

-- 4.7 TRIGGER valoracion_validar (RN-06): Pepe valora a Marta sin haber viajado juntos
-- ERROR ESPERADO: RN-06: No puedes valorar. No habéis completado ningún viaje juntos.
INSERT INTO valoraciones (conductorEmisorId, pasajeroReceptorId, estrellas, contenido, fechaHora)
VALUES (2, 1, 3, 'No viajé con ella', NOW());

-- 5.1 TRIGGER puntofisico_no_duplicado (RI-03)
-- ERROR ESPERADO: RI-03: Ya existe un punto físico con esos mismos datos.
INSERT INTO puntosfisicos (direccion, localidad, provincia, pais, codigoPostal)
VALUES ('Avenida Reina Mercedes, 5', 'Sevilla', 'Sevilla', 'España', '41012');

-- 5.2 TRIGGER reserva_validar (RF-03): Manolo reserva dos veces el mismo viaje
-- ERROR ESPERADO: RF-03: El pasajero ya tiene una reserva activa en este viaje.
INSERT INTO reservas (pasajeroId, viajeId, fechaHora, estado) VALUES (2, 2, NOW(), 'Solicitada');

-- 5.3 TRIGGER pago_importe_correcto (RI-07): importe distinto al coste de la plaza (8.50)
-- ERROR ESPERADO: RI-07: El importe del pago no coincide con el coste de la plaza.
INSERT INTO pagos (reservaId, importe, estado, fechaHora) VALUES (1, 1.00, 'Exitoso', NOW());

-- 5.4 TRIGGER valoracion_roles (RN-06): Soledad valora a la vez a un conductor y a un pasajero
-- ERROR ESPERADO: RN-06: La valoración debe ser de un pasajero a un conductor o de un conductor a un pasajero.
INSERT INTO valoraciones (conductorEmisorId, conductorReceptorId, pasajeroReceptorId, estrellas, fechaHora)
VALUES (1, 1, 1, 5, NOW());

-- 5.5 TRIGGER valoracion_roles (RN-06): Marta valora a la vez a Soledad y a otro pasajero
-- ERROR ESPERADO: RN-06: La valoración debe ser de un pasajero a un conductor o de un conductor a un pasajero.
INSERT INTO valoraciones (pasajeroEmisorId, conductorReceptorId, pasajeroReceptorId, estrellas, fechaHora)
VALUES (1, 1, 2, 4, NOW());

-- 5.6 TRIGGER mensaje_no_borrar (RI-06)
-- ERROR ESPERADO: RI-06: Los mensajes no pueden ser eliminados.
DELETE FROM mensajes WHERE id = 1;