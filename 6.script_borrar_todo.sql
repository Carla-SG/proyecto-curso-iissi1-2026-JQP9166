DROP TABLE IF EXISTS mensajes;
DROP TABLE IF EXISTS valoraciones;
DROP TABLE IF EXISTS pagos;
DROP TABLE IF EXISTS reservas;
DROP TABLE IF EXISTS viajes;
DROP TABLE IF EXISTS vehiculos;
DROP TABLE IF EXISTS puntosfisicos;
DROP TABLE IF EXISTS conductores;
DROP TABLE IF EXISTS pasajeros;
DROP TABLE IF EXISTS administradores;
DROP TABLE IF EXISTS usuarios;

-- BORRAR TODO:
DROP FUNCTION IF EXISTS f_importe;
DROP FUNCTION IF EXISTS f_plazas_disponibles;
DROP FUNCTION IF EXISTS f_precio_recomendado;
DROP FUNCTION IF EXISTS f_tasa_fiabilidad;

DROP PROCEDURE IF EXISTS p_aceptar_reserva;
DROP PROCEDURE IF EXISTS p_buscar_viajes;
DROP PROCEDURE IF EXISTS p_cancelar_reserva;
DROP PROCEDURE IF EXISTS p_cancelar_viaje;
DROP PROCEDURE IF EXISTS p_crear_viaje;
DROP PROCEDURE IF EXISTS p_crear_valoracion;
DROP PROCEDURE IF EXISTS p_enviar_mensaje;
DROP PROCEDURE IF EXISTS p_historial_viajes;
DROP PROCEDURE IF EXISTS p_pagar_reserva;
DROP PROCEDURE IF EXISTS p_realizar_reserva;
DROP PROCEDURE IF EXISTS p_validar_conductor;
