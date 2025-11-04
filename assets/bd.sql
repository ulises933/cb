-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 08-09-2025 a las 10:54:20
-- Versión del servidor: 10.6.23-MariaDB-log
-- Versión de PHP: 8.3.23

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `tostada1_LOS_PERICOS`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `Almacen`
--

CREATE TABLE `Almacen` (
  `id` int(11) NOT NULL,
  `Nombre` int(11) NOT NULL,
  `estatus` text DEFAULT NULL,
  `observaciones` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `Almacen`
--

INSERT INTO `Almacen` (`id`, `Nombre`, `estatus`, `observaciones`) VALUES
(1, 1, 'ACTIVO', 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cargas_vehiculos`
--

CREATE TABLE `cargas_vehiculos` (
  `id` int(11) NOT NULL,
  `id_vehiculo` int(11) NOT NULL,
  `id_lote` int(11) NOT NULL,
  `cantidad_cargada` int(11) NOT NULL DEFAULT 0,
  `cantidad_vendida` int(11) NOT NULL DEFAULT 0,
  `cantidad_devuelta` int(11) NOT NULL DEFAULT 0,
  `cantidad_disponible` int(11) NOT NULL DEFAULT 0,
  `fecha_carga` timestamp NOT NULL DEFAULT current_timestamp(),
  `hora_salida` time NOT NULL,
  `hora_regreso` time DEFAULT NULL,
  `estado` enum('CARGADO','EN_RUTA','REGRESADO','CANCELADO') DEFAULT 'CARGADO',
  `observaciones` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cargas_vehiculos`
--

INSERT INTO `cargas_vehiculos` (`id`, `id_vehiculo`, `id_lote`, `cantidad_cargada`, `cantidad_vendida`, `cantidad_devuelta`, `cantidad_disponible`, `fecha_carga`, `hora_salida`, `hora_regreso`, `estado`, `observaciones`) VALUES
(1, 4, 64, 34, 0, 0, 0, '2025-08-12 16:47:37', '00:00:00', NULL, 'CARGADO', 'www'),
(2, 4, 64, 10, 0, 0, 0, '2025-08-12 23:44:39', '00:00:00', NULL, 'CARGADO', 'van a abarrotes'),
(3, 4, 64, 22, 0, 0, 0, '2025-08-25 08:03:19', '00:00:00', NULL, 'CARGADO', '44'),
(4, 5, 64, 33, 0, 0, 0, '2025-08-25 08:03:47', '00:00:00', NULL, 'CARGADO', ''),
(5, 4, 64, 30, 0, 0, 0, '2025-08-29 18:46:17', '00:00:00', NULL, 'CARGADO', '');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categorias`
--

CREATE TABLE `categorias` (
  `id` int(11) NOT NULL,
  `categoria` text NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `categorias`
--

INSERT INTO `categorias` (`id`, `categoria`, `fecha`) VALUES
(7, 'tostadas', '2025-07-26 22:52:23'),
(8, 'postres', '2025-08-12 14:49:25');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clientes`
--

CREATE TABLE `clientes` (
  `id` int(11) NOT NULL,
  `clientid` varchar(50) DEFAULT NULL,
  `nombre` text NOT NULL,
  `documento` int(11) NOT NULL,
  `email` text NOT NULL,
  `telefono` text NOT NULL,
  `tipo_descuento` varchar(50) DEFAULT 'Ninguno',
  `estado` enum('Activo','Inactivo') DEFAULT 'Activo',
  `observaciones` text DEFAULT NULL,
  `direccion` text NOT NULL,
  `colonia` varchar(100) DEFAULT NULL,
  `ciudad` varchar(100) DEFAULT NULL,
  `codigo_postal` varchar(100) DEFAULT NULL,
  `latitud` decimal(10,8) DEFAULT NULL,
  `longitud` decimal(11,8) DEFAULT NULL,
  `coordenadas_gps` varchar(100) DEFAULT NULL,
  `compras` int(11) NOT NULL,
  `ultima_compra` datetime NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `descuento` int(11) DEFAULT 0,
  `tipo` varchar(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `clientes`
--

INSERT INTO `clientes` (`id`, `clientid`, `nombre`, `documento`, `email`, `telefono`, `tipo_descuento`, `estado`, `observaciones`, `direccion`, `colonia`, `ciudad`, `codigo_postal`, `latitud`, `longitud`, `coordenadas_gps`, `compras`, `ultima_compra`, `fecha`, `created_at`, `updated_at`, `descuento`, `tipo`) VALUES
(28, NULL, 'clientedeprueba ', 1000, 'email@gmail.com', '(111) 111-1111', 'Ninguno', 'Activo', NULL, 'Prueva, av prueba 606', NULL, NULL, NULL, NULL, NULL, NULL, 1, '2025-08-04 13:22:23', '2025-08-04 18:22:23', '2025-08-04 18:02:39', '2025-08-04 18:22:23', 0, NULL),
(29, NULL, 'clientedeprueba2', 1001, 'email@gmail.com', '(222) 222-2222', 'Ninguno', 'Activo', NULL, 'Prueva, colonia prueba 606', NULL, NULL, NULL, NULL, NULL, NULL, 0, '0000-00-00 00:00:00', '2025-08-08 00:22:05', '2025-08-08 00:20:03', '2025-08-08 00:22:05', 0, NULL),
(30, NULL, 'clientedeprueba3', 1002, 'email@gmail.com', '(333) 333-3333', 'Ninguno', 'Activo', NULL, 'Prueva, colonia prueba 606', NULL, NULL, NULL, NULL, NULL, NULL, 0, '0000-00-00 00:00:00', '2025-08-08 00:21:54', '2025-08-08 00:21:54', '2025-08-08 00:21:54', 0, NULL),
(31, NULL, 'abarrotes los pericos', 1003, 'jaleman@s21sistem.com', '(813) 728-8917', '5%', 'Activo', NULL, 'san nicolas de los garza, iturbide 300', NULL, NULL, NULL, NULL, NULL, NULL, 0, '0000-00-00 00:00:00', '2025-08-12 23:01:31', '2025-08-12 23:01:31', '2025-08-12 23:01:31', 0, NULL),
(32, NULL, 'abarrotes la esquina', 1004, 'jaleman@s21sistem.com', '(321) 312-9839', 'Ninguno', 'Activo', NULL, 'san nicolas de los garza, calle san flelipe 100', NULL, NULL, NULL, NULL, NULL, NULL, 0, '0000-00-00 00:00:00', '2025-08-25 08:15:24', '2025-08-12 23:01:57', '2025-08-25 08:15:24', 0, NULL),
(33, NULL, 'abarrotes la esperanza', 1005, 'jaleman@s21sistem.com', '(312) 392-8839', '20%', 'Activo', NULL, 'san nicolas de los garza, av iturbide 250', NULL, NULL, NULL, NULL, NULL, NULL, 90, '2025-09-05 10:18:02', '2025-09-05 15:18:02', '2025-08-12 23:03:35', '2025-09-05 15:18:02', 0, NULL),
(34, NULL, 'abarrotes la pasadita', 1006, 'jaleman@s21sistem.com', '(323) 232-3232', 'Ninguno', 'Activo', NULL, 'apodaca, marmol 329', NULL, NULL, NULL, NULL, NULL, NULL, 100, '2025-09-05 10:10:35', '2025-09-05 15:10:35', '2025-08-25 08:15:48', '2025-09-05 15:10:35', 0, NULL),
(35, NULL, 'abarrotes prueba', 1007, 'jaleman@s21sistem.com', '(454) 545-4545', 'Ninguno', 'Activo', NULL, 'apodaca, marmol 340', NULL, NULL, NULL, NULL, NULL, NULL, 60, '2025-09-03 14:55:48', '2025-09-03 19:55:38', '2025-08-25 15:38:37', '2025-09-03 19:55:38', 0, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `corte_cajas`
--

CREATE TABLE `corte_cajas` (
  `id` int(11) NOT NULL,
  `vendedor_id` int(11) NOT NULL,
  `fecha_corte` timestamp NOT NULL DEFAULT current_timestamp(),
  `fecha_inicio_periodo` datetime NOT NULL,
  `fecha_fin_periodo` datetime NOT NULL,
  `total_ventas_efectivo` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total_ventas_tarjeta` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total_ventas_transferencia` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total_ventas_credito` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total_general` decimal(10,2) NOT NULL DEFAULT 0.00,
  `efectivo_entregado` decimal(10,2) NOT NULL DEFAULT 0.00,
  `efectivo_esperado` decimal(10,2) NOT NULL DEFAULT 0.00,
  `diferencia` decimal(10,2) NOT NULL DEFAULT 0.00,
  `estado` enum('PENDIENTE','CONFIRMADO','CANCELADO') NOT NULL DEFAULT 'PENDIENTE',
  `observaciones` text DEFAULT NULL,
  `revisado_por` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `corte_cajas`
--

INSERT INTO `corte_cajas` (`id`, `vendedor_id`, `fecha_corte`, `fecha_inicio_periodo`, `fecha_fin_periodo`, `total_ventas_efectivo`, `total_ventas_tarjeta`, `total_ventas_transferencia`, `total_ventas_credito`, `total_general`, `efectivo_entregado`, `efectivo_esperado`, `diferencia`, `estado`, `observaciones`, `revisado_por`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(1, 62, '2025-08-25 11:53:54', '2025-08-26 00:00:00', '2025-08-26 23:59:59', 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 0.00, 'CONFIRMADO', '', 60, '2025-08-25 11:53:54', '2025-09-05 14:54:58');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `corte_cajas_detalle`
--

CREATE TABLE `corte_cajas_detalle` (
  `id` int(11) NOT NULL,
  `corte_id` int(11) NOT NULL,
  `venta_id` int(11) NOT NULL,
  `codigo_venta` varchar(50) NOT NULL,
  `cliente_id` int(11) NOT NULL,
  `cliente_nombre` varchar(255) NOT NULL,
  `metodo_pago` varchar(50) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `impuesto` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `fecha_venta` datetime NOT NULL,
  `estado_credito` enum('PENDIENTE','PAGADO','VENCIDO') DEFAULT NULL,
  `fecha_vencimiento_credito` date DEFAULT NULL,
  `creado_por` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cuentas_bancarias`
--

CREATE TABLE `cuentas_bancarias` (
  `id` int(11) NOT NULL,
  `nombre_banco` varchar(100) NOT NULL,
  `numero_cuenta` varchar(50) NOT NULL,
  `saldo_inicial` decimal(15,2) NOT NULL DEFAULT 0.00,
  `saldo_actual` decimal(15,2) NOT NULL DEFAULT 0.00,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `estado` enum('ACTIVA','INACTIVA') DEFAULT 'ACTIVA',
  `observaciones` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cuentas_bancarias`
--

INSERT INTO `cuentas_bancarias` (`id`, `nombre_banco`, `numero_cuenta`, `saldo_inicial`, `saldo_actual`, `fecha_creacion`, `estado`, `observaciones`) VALUES
(1, 'BBVA', '012345678901234567', 50000.00, 50000.00, '2025-07-28 16:28:35', 'ACTIVA', NULL),
(2, 'Banamex', '987654321098765432', 25000.00, 25000.00, '2025-07-28 16:28:35', 'ACTIVA', NULL),
(3, 'Banorte', '1111222233334444', 15000.00, 15000.00, '2025-07-28 16:28:35', 'ACTIVA', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `devoluciones`
--

CREATE TABLE `devoluciones` (
  `id` int(11) NOT NULL,
  `id_lote` int(11) NOT NULL,
  `id_vendedor` int(11) NOT NULL,
  `cantidad_devuelta` int(11) NOT NULL,
  `motivo_devolucion` text DEFAULT NULL,
  `fecha_devolucion` timestamp NOT NULL DEFAULT current_timestamp(),
  `estado` enum('PENDIENTE','APROBADA','RECHAZADA') DEFAULT 'PENDIENTE',
  `aprobado_por` int(11) DEFAULT NULL,
  `fecha_aprobacion` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `devoluciones`
--

INSERT INTO `devoluciones` (`id`, `id_lote`, `id_vendedor`, `cantidad_devuelta`, `motivo_devolucion`, `fecha_devolucion`, `estado`, `aprobado_por`, `fecha_aprobacion`) VALUES
(2, 42, 60, 4, 'caducado', '2025-08-04 10:22:13', 'APROBADA', NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historial_rutas`
--

CREATE TABLE `historial_rutas` (
  `id` int(11) NOT NULL,
  `vendedor_id` int(11) NOT NULL,
  `ruta_id` int(11) DEFAULT NULL,
  `tipo_ruta` enum('VENDEDOR','APERTURADOR') DEFAULT 'VENDEDOR',
  `vehiculo_id` int(11) DEFAULT NULL,
  `cliente_id` int(11) DEFAULT NULL,
  `accion` varchar(50) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `venta_id` int(11) DEFAULT NULL,
  `imagen_path` text DEFAULT NULL,
  `latitud` decimal(10,8) DEFAULT NULL,
  `longitud` decimal(11,8) DEFAULT NULL,
  `fecha_evento` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `devolucion_id` int(11) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `auxiliar` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `Inventario`
--

CREATE TABLE `Inventario` (
  `id` int(11) NOT NULL,
  `id_almacen` int(11) NOT NULL,
  `id_lote` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `fecha_ingreso` timestamp NOT NULL DEFAULT current_timestamp(),
  `tipo` text DEFAULT NULL,
  `nombre` text DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `estatus` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `lotes`
--

CREATE TABLE `lotes` (
  `id` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `numero_lote` varchar(50) NOT NULL,
  `fecha_caducidad` date NOT NULL,
  `cantidad_inicial` int(11) NOT NULL,
  `cantidad_disponible` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `estado` enum('ACTIVO','CADUCADO','DEVUELTO') DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `lotes`
--

INSERT INTO `lotes` (`id`, `id_producto`, `numero_lote`, `fecha_caducidad`, `cantidad_inicial`, `cantidad_disponible`, `fecha_creacion`, `estado`) VALUES
(41, 65, '1', '2025-09-30', 30, 0, '2025-09-03 19:20:03', 'ACTIVO'),
(42, 64, '004-23-25', '2025-09-03', 30, 0, '2025-09-03 21:35:51', 'ACTIVO'),
(43, 64, '009-31-25', '2025-09-30', 300, 140, '2025-09-04 16:39:37', 'ACTIVO'),
(44, 65, '23128317', '2025-09-24', 300, 300, '2025-09-04 16:39:55', 'ACTIVO'),
(45, 63, '005-89-00', '2025-09-24', 300, 300, '2025-09-04 16:40:37', 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientos_bancarios`
--

CREATE TABLE `movimientos_bancarios` (
  `id` int(11) NOT NULL,
  `id_cuenta` int(11) NOT NULL,
  `fecha_movimiento` date NOT NULL,
  `tipo` enum('INGRESO','EGRESO') NOT NULL,
  `monto` decimal(15,2) NOT NULL,
  `concepto` varchar(255) NOT NULL,
  `observaciones` text DEFAULT NULL,
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp(),
  `id_usuario` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pagos_creditos`
--

CREATE TABLE `pagos_creditos` (
  `id` int(11) NOT NULL,
  `cliente_id` int(11) NOT NULL,
  `venta_id` int(11) NOT NULL,
  `monto_pendiente` decimal(10,2) NOT NULL,
  `monto_pagado` decimal(10,2) NOT NULL DEFAULT 0.00,
  `fecha_vencimiento` date NOT NULL,
  `estado` enum('PENDIENTE','PAGADO_PARCIAL','PAGADO_TOTAL','VENCIDO') NOT NULL DEFAULT 'PENDIENTE',
  `fecha_pago` datetime DEFAULT NULL,
  `metodo_pago` varchar(50) DEFAULT NULL,
  `observaciones` text DEFAULT NULL,
  `creado_por` int(11) NOT NULL,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `pagos_creditos`
--

INSERT INTO `pagos_creditos` (`id`, `cliente_id`, `venta_id`, `monto_pendiente`, `monto_pagado`, `fecha_vencimiento`, `estado`, `fecha_pago`, `metodo_pago`, `observaciones`, `creado_por`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(1, 35, 52, 22.00, 0.00, '2025-09-06', 'PENDIENTE', NULL, NULL, 'CREDITO_MANUAL - Crédito creado manualmente', 60, '2025-09-05 15:28:06', '2025-09-05 15:28:06');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pedidos`
--

CREATE TABLE `pedidos` (
  `id` int(11) NOT NULL,
  `vendedor_id` int(11) NOT NULL COMMENT 'ID del vendedor que hace el pedido',
  `ruta_cliente_id` int(11) NOT NULL,
  `producto_id` int(11) DEFAULT NULL COMMENT 'ID del producto solicitado',
  `lote_id` int(11) DEFAULT NULL COMMENT 'ID del lote específico solicitado',
  `cantidad` int(11) NOT NULL COMMENT 'Cantidad solicitada',
  `fecha_pedido` date NOT NULL COMMENT 'Fecha en que se hace el pedido',
  `fecha_entrega` date NOT NULL COMMENT 'Fecha de entrega solicitada',
  `descuento` decimal(10,2) DEFAULT 0.00 COMMENT 'Monto del descuento',
  `descuento_porcentaje` decimal(5,2) DEFAULT 0.00 COMMENT 'Porcentaje de descuento',
  `observaciones` text DEFAULT NULL COMMENT 'Observaciones del pedido',
  `estado` enum('PENDIENTE','APROBADO','RECHAZADO','ENTREGADO') NOT NULL DEFAULT 'PENDIENTE' COMMENT 'Estado del pedido',
  `admin_id` int(11) DEFAULT NULL COMMENT 'ID del administrador que aprobó/rechazó',
  `comentarios_admin` text DEFAULT NULL COMMENT 'Comentarios del administrador',
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp() COMMENT 'Fecha de creación del registro',
  `fecha_actualizacion` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp() COMMENT 'Fecha de última actualización'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Tabla para gestionar pedidos de vendedores';

--
-- Volcado de datos para la tabla `pedidos`
--

INSERT INTO `pedidos` (`id`, `vendedor_id`, `ruta_cliente_id`, `producto_id`, `lote_id`, `cantidad`, `fecha_pedido`, `fecha_entrega`, `descuento`, `descuento_porcentaje`, `observaciones`, `estado`, `admin_id`, `comentarios_admin`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(5, 63, 25, NULL, NULL, 30, '2025-08-22', '2025-08-30', 2.00, 2.00, '', 'ENTREGADO', 60, '', '2025-08-22 18:24:52', '2025-08-22 22:41:13'),
(6, 66, 26, 64, 28, 44, '2025-08-22', '2025-08-26', 3.00, 3.00, '', 'ENTREGADO', 60, '', '2025-08-22 18:31:54', '2025-08-22 22:45:43'),
(7, 66, 25, 64, 28, 44, '2025-08-23', '2025-08-24', 0.00, 0.00, '', 'ENTREGADO', 60, '', '2025-08-22 22:42:36', '2025-08-22 22:45:03'),
(8, 66, 32, 64, 43, 33, '2025-09-04', '2025-09-05', 330.00, 23.00, '', 'PENDIENTE', NULL, NULL, '2025-09-04 18:24:33', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `permisos`
--

CREATE TABLE `permisos` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `estado` tinyint(4) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `permisos`
--

INSERT INTO `permisos` (`id`, `nombre`, `codigo`, `descripcion`, `estado`, `created_at`) VALUES
(1, 'Ver usuarios', 'usuarios.view', 'Ver lista de usuarios', 1, '2025-07-28 20:04:41'),
(2, 'Crear usuarios', 'usuarios.create', 'Crear nuevos usuarios', 1, '2025-07-28 20:04:41'),
(3, 'Editar usuarios', 'usuarios.edit', 'Modificar usuarios', 1, '2025-07-28 20:04:41'),
(4, 'Eliminar usuarios', 'usuarios.delete', 'Eliminar usuarios', 1, '2025-07-28 20:04:41'),
(5, 'Ver productos', 'productos.view', 'Ver lista de productos', 1, '2025-07-28 20:04:41'),
(6, 'Crear productos', 'productos.create', 'Crear nuevos productos', 1, '2025-07-28 20:04:41'),
(7, 'Editar productos', 'productos.edit', 'Modificar productos', 1, '2025-07-28 20:04:41'),
(8, 'Eliminar productos', 'productos.delete', 'Eliminar productos', 1, '2025-07-28 20:04:41'),
(9, 'Ver categorías', 'categorias.view', 'Ver lista de categorías', 1, '2025-07-28 20:04:41'),
(10, 'Crear categorías', 'categorias.create', 'Crear nuevas categorías', 1, '2025-07-28 20:04:41'),
(11, 'Editar categorías', 'categorias.edit', 'Modificar categorías', 1, '2025-07-28 20:04:41'),
(12, 'Eliminar categorías', 'categorias.delete', 'Eliminar categorías', 1, '2025-07-28 20:04:41'),
(13, 'Ver clientes', 'clientes.view', 'Ver lista de clientes', 1, '2025-07-28 20:04:41'),
(14, 'Crear clientes', 'clientes.create', 'Crear nuevos clientes', 1, '2025-07-28 20:04:41'),
(15, 'Editar clientes', 'clientes.edit', 'Modificar clientes', 1, '2025-07-28 20:04:41'),
(16, 'Eliminar clientes', 'clientes.delete', 'Eliminar clientes', 1, '2025-07-28 20:04:41'),
(17, 'Ver ventas', 'ventas.view', 'Ver ventas', 1, '2025-07-28 20:04:41'),
(18, 'Crear ventas', 'ventas.create', 'Crear nuevas ventas', 1, '2025-07-28 20:04:41'),
(19, 'Editar ventas', 'ventas.edit', 'Modificar ventas', 1, '2025-07-28 20:04:41'),
(20, 'Cancelar ventas', 'ventas.cancel', 'Cancelar ventas', 1, '2025-07-28 20:04:41'),
(21, 'Ver lotes', 'lotes.view', 'Ver lotes', 1, '2025-07-28 20:04:41'),
(22, 'Crear lotes', 'lotes.create', 'Crear nuevos lotes', 1, '2025-07-28 20:04:41'),
(23, 'Editar lotes', 'lotes.edit', 'Modificar lotes', 1, '2025-07-28 20:04:41'),
(24, 'Eliminar lotes', 'lotes.delete', 'Eliminar lotes', 1, '2025-07-28 20:04:41'),
(25, 'Ver devoluciones', 'devoluciones.view', 'Ver devoluciones', 1, '2025-07-28 20:04:41'),
(26, 'Crear devoluciones', 'devoluciones.create', 'Crear devoluciones', 1, '2025-07-28 20:04:41'),
(27, 'Aprobar devoluciones', 'devoluciones.approve', 'Aprobar devoluciones', 1, '2025-07-28 20:04:41'),
(28, 'Ver cuentas bancarias', 'cuentas-bancarias.view', 'Ver cuentas bancarias', 1, '2025-07-28 20:04:41'),
(29, 'Crear cuentas bancarias', 'cuentas-bancarias.create', 'Crear cuentas bancarias', 1, '2025-07-28 20:04:41'),
(30, 'Editar cuentas bancarias', 'cuentas-bancarias.edit', 'Modificar cuentas bancarias', 1, '2025-07-28 20:04:41'),
(31, 'Eliminar cuentas bancarias', 'cuentas-bancarias.delete', 'Eliminar cuentas bancarias', 1, '2025-07-28 20:04:41'),
(32, 'Ver movimientos bancarios', 'movimientos-bancarios.view', 'Ver movimientos bancarios', 1, '2025-07-28 20:04:41'),
(33, 'Crear movimientos bancarios', 'movimientos-bancarios.create', 'Crear movimientos bancarios', 1, '2025-07-28 20:04:41'),
(34, 'Editar movimientos bancarios', 'movimientos-bancarios.edit', 'Modificar movimientos bancarios', 1, '2025-07-28 20:04:41'),
(35, 'Ver reportes', 'reportes.view', 'Ver reportes del sistema', 1, '2025-07-28 20:04:41'),
(36, 'Generar reportes', 'reportes.generate', 'Generar reportes', 1, '2025-07-28 20:04:41'),
(37, 'Exportar reportes', 'reportes.export', 'Exportar reportes', 1, '2025-07-28 20:04:41'),
(75, 'Ver Dashboard', 'dashboard.view', 'Permite ver el panel de control y estadísticas', 1, '2025-07-28 20:57:19'),
(97, 'Eliminar Ventas', 'ventas.delete', 'Permite eliminar ventas', 1, '2025-07-28 21:11:03'),
(112, 'Ver Configuración', 'configuracion.view', 'Permite ver configuración del sistema', 1, '2025-07-28 21:16:27'),
(113, 'Editar Configuración', 'configuracion.edit', 'Permite editar configuración del sistema', 1, '2025-07-28 21:16:27'),
(118, 'Eliminar Movimientos Bancarios', 'movimientos-bancarios.delete', 'Permite eliminar movimientos bancarios', 1, '2025-07-28 21:19:19'),
(122, 'Ver Reportes Financieros', 'reportes-financieros.view', 'Permite ver reportes financieros', 1, '2025-07-28 21:19:19'),
(123, 'Exportar Reportes Financieros', 'reportes-financieros.export', 'Permite exportar reportes financieros', 1, '2025-07-28 21:19:19'),
(158, 'Reporte de Ventas', 'reportes.ventas', 'Permite ver reporte de ventas', 1, '2025-07-28 21:28:47'),
(159, 'Ventas por Vendedor', 'reportes.vendedor', 'Permite ver ventas por vendedor', 1, '2025-07-28 21:28:47'),
(160, 'Ventas por Cliente', 'reportes.cliente', 'Permite ver ventas por cliente', 1, '2025-07-28 21:28:47'),
(161, 'Ventas por Categoría', 'reportes.categoria', 'Permite ver ventas por categoría', 1, '2025-07-28 21:28:47'),
(165, 'Editar Devoluciones', 'devoluciones.edit', 'Permite editar devoluciones', 1, '2025-07-28 21:28:47'),
(166, 'Eliminar Devoluciones', 'devoluciones.delete', 'Permite eliminar devoluciones', 1, '2025-07-28 21:28:47'),
(169, 'Ver Ventas Canceladas', 'ventas-canceladas.view', 'Permite ver el historial de ventas canceladas', 1, '2025-07-28 22:49:43'),
(231, 'vehiculos.view', 'vehiculos_view', 'Ver vehículos', 1, '2025-08-05 02:50:22'),
(232, 'vehiculos.create', 'vehiculos_create', 'Crear vehículos', 1, '2025-08-05 02:50:22'),
(233, 'vehiculos.edit', 'vehiculos_edit', 'Editar vehículos', 1, '2025-08-05 02:50:22'),
(234, 'vehiculos.delete', 'vehiculos_delete', 'Eliminar vehículos', 1, '2025-08-05 02:50:22'),
(235, 'cargas.view', 'cargas_view', 'Ver cargas de vehículos', 1, '2025-08-05 02:50:22'),
(236, 'cargas.create', 'cargas_create', 'Crear cargas de vehículos', 1, '2025-08-05 02:50:22'),
(237, 'cargas.edit', 'cargas_edit', 'Editar cargas de vehículos', 1, '2025-08-05 02:50:22'),
(238, 'cargas.delete', 'cargas_delete', 'Eliminar cargas de vehículos', 1, '2025-08-05 02:50:22'),
(239, 'ventas-vehiculos.view', 'ventas_vehiculos_view', 'Ver ventas de vehículos', 1, '2025-08-05 02:50:22'),
(240, 'ventas-vehiculos.create', 'ventas_vehiculos_create', 'Crear ventas de vehículos', 1, '2025-08-05 02:50:22'),
(241, 'ventas-vehiculos.edit', 'ventas_vehiculos_edit', 'Editar ventas de vehículos', 1, '2025-08-05 02:50:22'),
(242, 'ventas-vehiculos.delete', 'ventas_vehiculos_delete', 'Eliminar ventas de vehículos', 1, '2025-08-05 02:50:22'),
(243, 'devoluciones-vehiculos.view', 'devoluciones_vehiculos_view', 'Ver devoluciones de vehículos', 1, '2025-08-05 02:50:22'),
(244, 'devoluciones-vehiculos.create', 'devoluciones_vehiculos_create', 'Crear devoluciones de vehículos', 1, '2025-08-05 02:50:22'),
(245, 'devoluciones-vehiculos.edit', 'devoluciones_vehiculos_edit', 'Editar devoluciones de vehículos', 1, '2025-08-05 02:50:22'),
(246, 'devoluciones-vehiculos.delete', 'devoluciones_vehiculos_delete', 'Eliminar devoluciones de vehículos', 1, '2025-08-05 02:50:22'),
(247, 'reportes-vehiculos.view', 'reportes_vehiculos_view', 'Ver reportes de vehículos', 1, '2025-08-05 02:50:22'),
(248, 'Ver Zonas', 'zonas.view', NULL, 1, '2025-08-06 20:14:53'),
(249, 'Crear Zonas', 'zonas.create', NULL, 1, '2025-08-06 20:14:53'),
(250, 'Editar Zonas', 'zonas.edit', NULL, 1, '2025-08-06 20:14:53'),
(251, 'Eliminar Zonas', 'zonas.delete', NULL, 1, '2025-08-06 20:14:53'),
(252, 'Ver Asignaciones', 'asignaciones.view', NULL, 1, '2025-08-06 20:14:53'),
(253, 'Crear Asignaciones', 'asignaciones.create', NULL, 1, '2025-08-06 20:14:53'),
(254, 'Editar Asignaciones', 'asignaciones.edit', NULL, 1, '2025-08-06 20:14:53'),
(255, 'Eliminar Asignaciones', 'asignaciones.delete', NULL, 1, '2025-08-06 20:14:53'),
(256, 'Ver Rutas', 'rutas.view', NULL, 1, '2025-08-06 20:14:53'),
(257, 'Crear Rutas', 'rutas.create', NULL, 1, '2025-08-06 20:14:53'),
(258, 'Editar Rutas', 'rutas.edit', NULL, 1, '2025-08-06 20:14:53'),
(259, 'Eliminar Rutas', 'rutas.delete', NULL, 1, '2025-08-06 20:14:53'),
(260, 'Ver Pedidos', 'pedidos.view', 'Permite ver la lista de pedidos', 1, '2025-08-22 16:48:29'),
(261, 'Crear Pedidos', 'pedidos.create', 'Permite crear nuevos pedidos', 1, '2025-08-22 16:48:29'),
(262, 'Editar Pedidos', 'pedidos.edit', 'Permite editar pedidos existentes', 1, '2025-08-22 16:48:29'),
(263, 'Eliminar Pedidos', 'pedidos.delete', 'Permite eliminar pedidos', 1, '2025-08-22 16:48:29'),
(264, 'Aprobar Pedidos', 'pedidos.approve', 'Permite aprobar pedidos pendientes', 1, '2025-08-22 16:48:29'),
(265, 'Rechazar Pedidos', 'pedidos.reject', 'Permite rechazar pedidos pendientes', 1, '2025-08-22 16:48:29'),
(266, 'Entregar Pedidos', 'pedidos.deliver', 'Permite marcar pedidos como entregados', 1, '2025-08-22 16:48:29'),
(267, 'Reportes de Pedidos', 'pedidos.report', 'Permite generar reportes de pedidos', 1, '2025-08-22 16:48:29'),
(268, 'Ver Corte de Cajas', 'corte_cajas_view', 'Permite acceder al m├│dulo de corte de cajas para vendedores', 1, '2025-08-25 17:59:45');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `productos`
--

CREATE TABLE `productos` (
  `id` int(11) NOT NULL,
  `id_categoria` int(11) NOT NULL,
  `descripcion` text NOT NULL,
  `imagen` text NOT NULL,
  `stock` int(11) NOT NULL,
  `precio_compra` float NOT NULL,
  `precio_venta` float NOT NULL,
  `ventas` int(11) NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `productos`
--

INSERT INTO `productos` (`id`, `id_categoria`, `descripcion`, `imagen`, `stock`, `precio_compra`, `precio_venta`, `ventas`, `fecha`) VALUES
(61, 7, 'tostada amarilla', 'vistas/img/productos/121212/125.png', 50, 14, 19.6, 80, '2025-08-01 19:44:33'),
(62, 7, 'tostada azul', 'vistas/img/productos/222222/592.jpg', 39, 17, 23.8, 10, '2025-08-04 16:19:13'),
(63, 7, 'tostada grande', 'vistas/img/productos/333333/504.jpg', 300, 17, 23.8, 3, '2025-09-04 16:40:37'),
(64, 7, 'totopos', 'vistas/img/productos/444444/989.jpg', 140, 17, 17, 191, '2025-09-05 15:18:01'),
(65, 8, 'flan napolitano', 'vistas/img/productos/55555/540.jpg', 300, 12, 16.8, 60, '2025-09-04 16:39:55');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `roles`
--

CREATE TABLE `roles` (
  `id` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `permisos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `estado` tinyint(4) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Volcado de datos para la tabla `roles`
--

INSERT INTO `roles` (`id`, `nombre`, `descripcion`, `permisos`, `estado`, `created_at`, `updated_at`) VALUES
(1, 'Administrador', 'Control total del sistema', '[\"usuarios.view\",\"usuarios.create\",\"usuarios.edit\",\"usuarios.delete\",\"categorias.view\",\"categorias.create\",\"categorias.edit\",\"categorias.delete\",\"productos.view\",\"productos.create\",\"productos.edit\",\"productos.delete\",\"clientes.view\",\"clientes.create\",\"clientes.edit\",\"clientes.delete\",\"ventas.view\",\"ventas.create\",\"ventas.edit\",\"ventas.delete\",\"ventas.cancel\",\"lotes.view\",\"lotes.create\",\"lotes.edit\",\"lotes.delete\",\"devoluciones.view\",\"devoluciones.create\",\"devoluciones.edit\",\"devoluciones.delete\",\"cuentas-bancarias.view\",\"cuentas-bancarias.create\",\"cuentas-bancarias.edit\",\"cuentas-bancarias.delete\",\"movimientos-bancarios.view\",\"movimientos-bancarios.create\",\"movimientos-bancarios.edit\",\"movimientos-bancarios.delete\",\"reportes.view\",\"reportes.generate\",\"dashboard.view\"]', 1, '2025-07-28 20:04:41', '2025-07-31 19:47:56'),
(2, 'Especial', 'Gestión de productos y reportes', NULL, 1, '2025-07-28 20:04:41', '2025-07-28 20:04:41'),
(3, 'Vendedor', 'Ventas y clientes', NULL, 1, '2025-07-28 20:04:41', '2025-07-28 20:04:41'),
(4, 'Supervisor', 'Supervisión de ventas y reportes', NULL, 1, '2025-07-28 20:04:41', '2025-07-28 20:04:41'),
(5, 'Administrador', 'Control total del sistema', '[\"usuarios.view\",\"usuarios.create\",\"usuarios.edit\",\"usuarios.delete\",\"categorias.view\",\"categorias.create\",\"categorias.edit\",\"categorias.delete\",\"productos.view\",\"productos.create\",\"productos.edit\",\"productos.delete\",\"clientes.view\",\"clientes.create\",\"clientes.edit\",\"clientes.delete\",\"ventas.view\",\"ventas.create\",\"ventas.edit\",\"ventas.delete\",\"ventas.cancel\",\"lotes.view\",\"lotes.create\",\"lotes.edit\",\"lotes.delete\",\"devoluciones.view\",\"devoluciones.create\",\"devoluciones.edit\",\"devoluciones.delete\",\"cuentas-bancarias.view\",\"cuentas-bancarias.create\",\"cuentas-bancarias.edit\",\"cuentas-bancarias.delete\",\"movimientos-bancarios.view\",\"movimientos-bancarios.create\",\"movimientos-bancarios.edit\",\"movimientos-bancarios.delete\",\"reportes.view\",\"reportes.generate\",\"dashboard.view\"]', 1, '2025-07-28 20:20:43', '2025-07-31 19:47:56'),
(8, 'Supervisor', 'Supervisión de ventas y reportes', NULL, 1, '2025-07-28 20:20:43', '2025-07-28 20:20:43'),
(9, 'Aperturador', 'Acceso a inicio, clientes, ventas y productos', NULL, 1, '2025-08-01 17:48:47', '2025-08-01 17:48:47');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol_permisos`
--

CREATE TABLE `rol_permisos` (
  `id` int(11) NOT NULL,
  `rol_id` int(11) NOT NULL,
  `permiso_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol_permisos`
--

INSERT INTO `rol_permisos` (`id`, `rol_id`, `permiso_id`, `created_at`) VALUES
(1, 1, 10, '2025-07-28 20:04:41'),
(2, 1, 12, '2025-07-28 20:04:41'),
(3, 1, 11, '2025-07-28 20:04:41'),
(4, 1, 9, '2025-07-28 20:04:41'),
(5, 1, 14, '2025-07-28 20:04:41'),
(6, 1, 16, '2025-07-28 20:04:41'),
(7, 1, 15, '2025-07-28 20:04:41'),
(8, 1, 13, '2025-07-28 20:04:41'),
(9, 1, 29, '2025-07-28 20:04:41'),
(10, 1, 31, '2025-07-28 20:04:41'),
(11, 1, 30, '2025-07-28 20:04:41'),
(12, 1, 28, '2025-07-28 20:04:41'),
(13, 1, 27, '2025-07-28 20:04:41'),
(14, 1, 26, '2025-07-28 20:04:41'),
(15, 1, 25, '2025-07-28 20:04:41'),
(16, 1, 22, '2025-07-28 20:04:41'),
(17, 1, 24, '2025-07-28 20:04:41'),
(18, 1, 23, '2025-07-28 20:04:41'),
(19, 1, 21, '2025-07-28 20:04:41'),
(20, 1, 33, '2025-07-28 20:04:41'),
(21, 1, 34, '2025-07-28 20:04:41'),
(22, 1, 32, '2025-07-28 20:04:41'),
(23, 1, 6, '2025-07-28 20:04:41'),
(24, 1, 8, '2025-07-28 20:04:41'),
(25, 1, 7, '2025-07-28 20:04:41'),
(26, 1, 5, '2025-07-28 20:04:41'),
(27, 1, 37, '2025-07-28 20:04:41'),
(28, 1, 36, '2025-07-28 20:04:41'),
(29, 1, 35, '2025-07-28 20:04:41'),
(30, 1, 2, '2025-07-28 20:04:41'),
(31, 1, 4, '2025-07-28 20:04:41'),
(32, 1, 3, '2025-07-28 20:04:41'),
(33, 1, 1, '2025-07-28 20:04:41'),
(34, 1, 20, '2025-07-28 20:04:41'),
(35, 1, 18, '2025-07-28 20:04:41'),
(36, 1, 19, '2025-07-28 20:04:41'),
(37, 1, 17, '2025-07-28 20:04:41'),
(64, 2, 10, '2025-07-28 20:04:41'),
(65, 2, 12, '2025-07-28 20:04:41'),
(66, 2, 11, '2025-07-28 20:04:41'),
(67, 2, 9, '2025-07-28 20:04:41'),
(68, 2, 27, '2025-07-28 20:04:41'),
(69, 2, 26, '2025-07-28 20:04:41'),
(70, 2, 25, '2025-07-28 20:04:41'),
(71, 2, 22, '2025-07-28 20:04:41'),
(72, 2, 24, '2025-07-28 20:04:41'),
(73, 2, 23, '2025-07-28 20:04:41'),
(74, 2, 21, '2025-07-28 20:04:41'),
(75, 2, 6, '2025-07-28 20:04:41'),
(76, 2, 8, '2025-07-28 20:04:41'),
(77, 2, 7, '2025-07-28 20:04:41'),
(78, 2, 5, '2025-07-28 20:04:41'),
(79, 2, 37, '2025-07-28 20:04:41'),
(80, 2, 36, '2025-07-28 20:04:41'),
(81, 2, 35, '2025-07-28 20:04:41'),
(102, 4, 15, '2025-07-28 20:04:41'),
(103, 4, 13, '2025-07-28 20:04:41'),
(104, 4, 5, '2025-07-28 20:04:41'),
(105, 4, 37, '2025-07-28 20:04:41'),
(106, 4, 36, '2025-07-28 20:04:41'),
(107, 4, 35, '2025-07-28 20:04:41'),
(108, 4, 20, '2025-07-28 20:04:41'),
(109, 4, 19, '2025-07-28 20:04:41'),
(110, 4, 17, '2025-07-28 20:04:41'),
(117, 1, 75, '2025-07-28 20:57:19'),
(118, 5, 75, '2025-07-28 20:57:19'),
(123, 2, 75, '2025-07-28 20:57:20'),
(126, 5, 6, '2025-07-28 21:02:35'),
(127, 5, 8, '2025-07-28 21:02:35'),
(128, 5, 7, '2025-07-28 21:02:35'),
(129, 5, 5, '2025-07-28 21:02:35'),
(139, 5, 10, '2025-07-28 21:05:10'),
(140, 5, 12, '2025-07-28 21:05:10'),
(141, 5, 11, '2025-07-28 21:05:10'),
(142, 5, 9, '2025-07-28 21:05:10'),
(152, 5, 14, '2025-07-28 21:11:03'),
(153, 5, 16, '2025-07-28 21:11:03'),
(154, 5, 15, '2025-07-28 21:11:03'),
(155, 5, 13, '2025-07-28 21:11:03'),
(156, 5, 2, '2025-07-28 21:11:03'),
(157, 5, 4, '2025-07-28 21:11:03'),
(158, 5, 3, '2025-07-28 21:11:03'),
(159, 5, 1, '2025-07-28 21:11:03'),
(160, 5, 20, '2025-07-28 21:11:03'),
(161, 5, 18, '2025-07-28 21:11:03'),
(162, 1, 97, '2025-07-28 21:11:03'),
(163, 5, 97, '2025-07-28 21:11:03'),
(164, 5, 19, '2025-07-28 21:11:03'),
(165, 5, 17, '2025-07-28 21:11:03'),
(174, 2, 15, '2025-07-28 21:11:03'),
(176, 2, 13, '2025-07-28 21:11:03'),
(178, 2, 19, '2025-07-28 21:11:03'),
(180, 2, 17, '2025-07-28 21:11:03'),
(189, 5, 22, '2025-07-28 21:16:27'),
(190, 5, 24, '2025-07-28 21:16:27'),
(191, 5, 23, '2025-07-28 21:16:27'),
(192, 5, 21, '2025-07-28 21:16:27'),
(206, 5, 37, '2025-07-28 21:16:27'),
(207, 5, 35, '2025-07-28 21:16:27'),
(209, 1, 113, '2025-07-28 21:16:27'),
(210, 1, 112, '2025-07-28 21:16:27'),
(211, 5, 113, '2025-07-28 21:16:27'),
(212, 5, 112, '2025-07-28 21:16:27'),
(216, 5, 29, '2025-07-28 21:19:19'),
(217, 5, 31, '2025-07-28 21:19:19'),
(218, 5, 30, '2025-07-28 21:19:19'),
(219, 5, 28, '2025-07-28 21:19:19'),
(226, 2, 30, '2025-07-28 21:19:19'),
(227, 2, 28, '2025-07-28 21:19:19'),
(233, 1, 118, '2025-07-28 21:19:19'),
(234, 5, 33, '2025-07-28 21:19:19'),
(235, 5, 118, '2025-07-28 21:19:19'),
(236, 5, 34, '2025-07-28 21:19:19'),
(237, 5, 32, '2025-07-28 21:19:19'),
(240, 1, 123, '2025-07-28 21:19:19'),
(241, 1, 122, '2025-07-28 21:19:19'),
(242, 5, 123, '2025-07-28 21:19:19'),
(243, 5, 122, '2025-07-28 21:19:19'),
(247, 5, 27, '2025-07-28 21:28:47'),
(248, 5, 26, '2025-07-28 21:28:47'),
(249, 1, 166, '2025-07-28 21:28:47'),
(250, 5, 166, '2025-07-28 21:28:47'),
(251, 1, 165, '2025-07-28 21:28:47'),
(252, 5, 165, '2025-07-28 21:28:47'),
(253, 5, 25, '2025-07-28 21:28:47'),
(254, 1, 161, '2025-07-28 21:28:47'),
(255, 5, 161, '2025-07-28 21:28:47'),
(256, 1, 160, '2025-07-28 21:28:47'),
(257, 5, 160, '2025-07-28 21:28:47'),
(258, 5, 36, '2025-07-28 21:28:47'),
(259, 1, 159, '2025-07-28 21:28:47'),
(260, 5, 159, '2025-07-28 21:28:47'),
(261, 1, 158, '2025-07-28 21:28:47'),
(262, 5, 158, '2025-07-28 21:28:47'),
(295, 2, 14, '2025-07-28 21:28:47'),
(301, 2, 159, '2025-07-28 21:28:47'),
(303, 2, 158, '2025-07-28 21:28:47'),
(306, 2, 20, '2025-07-28 21:28:47'),
(308, 2, 18, '2025-07-28 21:28:47'),
(324, 1, 169, '2025-07-28 22:49:43'),
(325, 5, 169, '2025-07-28 22:49:43'),
(338, 9, 14, '2025-08-01 17:48:47'),
(339, 9, 13, '2025-08-01 17:48:47'),
(340, 9, 75, '2025-08-01 17:48:47'),
(341, 9, 5, '2025-08-01 17:48:47'),
(342, 9, 18, '2025-08-01 17:48:47'),
(343, 9, 17, '2025-08-01 17:48:47'),
(345, 3, 13, '2025-08-01 19:40:52'),
(346, 3, 75, '2025-08-01 19:40:52'),
(347, 3, 5, '2025-08-01 19:40:52'),
(348, 3, 18, '2025-08-01 19:40:52'),
(349, 3, 17, '2025-08-01 19:40:52'),
(350, 1, 231, '2025-08-05 02:50:22'),
(351, 1, 232, '2025-08-05 02:50:22'),
(352, 1, 233, '2025-08-05 02:50:22'),
(353, 1, 234, '2025-08-05 02:50:22'),
(354, 1, 235, '2025-08-05 02:50:22'),
(355, 1, 236, '2025-08-05 02:50:22'),
(356, 1, 237, '2025-08-05 02:50:22'),
(357, 1, 238, '2025-08-05 02:50:22'),
(358, 1, 239, '2025-08-05 02:50:22'),
(359, 1, 240, '2025-08-05 02:50:22'),
(360, 1, 241, '2025-08-05 02:50:22'),
(361, 1, 242, '2025-08-05 02:50:22'),
(362, 1, 243, '2025-08-05 02:50:22'),
(363, 1, 244, '2025-08-05 02:50:22'),
(364, 1, 245, '2025-08-05 02:50:22'),
(365, 1, 246, '2025-08-05 02:50:22'),
(366, 1, 247, '2025-08-05 02:50:22'),
(367, 9, 231, '2025-08-05 02:50:22'),
(368, 9, 235, '2025-08-05 02:50:22'),
(369, 9, 239, '2025-08-05 02:50:22'),
(370, 9, 240, '2025-08-05 02:50:22'),
(371, 3, 231, '2025-08-05 02:50:22'),
(372, 3, 235, '2025-08-05 02:50:22'),
(373, 3, 239, '2025-08-05 02:50:22'),
(374, 3, 240, '2025-08-05 02:50:22'),
(375, 1, 253, '2025-08-06 20:14:53'),
(376, 1, 255, '2025-08-06 20:14:53'),
(377, 1, 254, '2025-08-06 20:14:53'),
(378, 1, 252, '2025-08-06 20:14:53'),
(379, 1, 257, '2025-08-06 20:14:53'),
(380, 1, 259, '2025-08-06 20:14:53'),
(381, 1, 258, '2025-08-06 20:14:53'),
(382, 1, 256, '2025-08-06 20:14:53'),
(383, 1, 249, '2025-08-06 20:14:53'),
(384, 1, 251, '2025-08-06 20:14:53'),
(385, 1, 250, '2025-08-06 20:14:53'),
(386, 1, 248, '2025-08-06 20:14:53'),
(387, 1, 264, '2025-08-22 16:48:30'),
(388, 1, 261, '2025-08-22 16:48:30'),
(389, 1, 263, '2025-08-22 16:48:30'),
(390, 1, 266, '2025-08-22 16:48:30'),
(391, 1, 262, '2025-08-22 16:48:30'),
(392, 1, 265, '2025-08-22 16:48:30'),
(393, 1, 267, '2025-08-22 16:48:30'),
(394, 1, 260, '2025-08-22 16:48:30'),
(402, 2, 261, '2025-08-22 16:48:30'),
(403, 2, 262, '2025-08-22 16:48:30'),
(404, 2, 260, '2025-08-22 16:48:30'),
(405, 3, 264, '2025-08-22 16:48:30'),
(406, 3, 261, '2025-08-22 16:48:30'),
(407, 3, 266, '2025-08-22 16:48:30'),
(408, 3, 262, '2025-08-22 16:48:30'),
(409, 3, 265, '2025-08-22 16:48:30'),
(410, 3, 260, '2025-08-22 16:48:30'),
(412, 1, 268, '2025-08-25 17:59:45');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rutas`
--

CREATE TABLE `rutas` (
  `id` int(11) NOT NULL,
  `dia` text NOT NULL,
  `observaciones` text DEFAULT NULL,
  `estatus` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rutas`
--

INSERT INTO `rutas` (`id`, `dia`, `observaciones`, `estatus`, `created_at`) VALUES
(1, 'Lunes', '', 'Activo', '2025-09-04 17:14:33'),
(2, 'Martes', 'Ruta automática', 'Activo', '2025-09-04 17:52:24'),
(3, 'Jueves', 'Ruta automática', 'Activo', '2025-09-04 17:54:53'),
(4, 'Viernes', 'Ruta automática', 'Activo', '2025-09-04 17:54:54');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rutas_cliente`
--

CREATE TABLE `rutas_cliente` (
  `id` int(11) NOT NULL,
  `id_ruta` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `hora_estimada` time DEFAULT NULL,
  `orden_visita` int(11) NOT NULL,
  `estatus` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `observaciones` text DEFAULT NULL,
  `estatus_ruta` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rutas_cliente`
--

INSERT INTO `rutas_cliente` (`id`, `id_ruta`, `id_cliente`, `hora_estimada`, `orden_visita`, `estatus`, `created_at`, `observaciones`, `estatus_ruta`) VALUES
(1, 1, 31, NULL, 1, 'Activo', '2025-09-04 17:54:51', '', NULL),
(2, 1, 32, NULL, 2, 'Activo', '2025-09-04 17:54:51', '', NULL),
(3, 2, 33, NULL, 1, 'Activo', '2025-09-04 17:54:52', '', NULL),
(4, 3, 29, NULL, 1, 'Activo', '2025-09-04 17:54:54', '', NULL),
(5, 4, 28, NULL, 1, 'Activo', '2025-09-04 17:54:55', '', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rutas_vendedor`
--

CREATE TABLE `rutas_vendedor` (
  `id` int(11) NOT NULL,
  `id_ruta` int(11) NOT NULL,
  `id_vendedor` int(11) NOT NULL,
  `observaciones` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rutas_vendedor`
--

INSERT INTO `rutas_vendedor` (`id`, `id_ruta`, `id_vendedor`, `observaciones`) VALUES
(1, 1, 66, 'Asignación automática'),
(2, 2, 66, 'Asignación automática'),
(3, 3, 66, 'Asignación automática'),
(4, 4, 66, 'Asignación automática');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `stock_cliente`
--

CREATE TABLE `stock_cliente` (
  `id` int(11) NOT NULL,
  `fecha` date DEFAULT NULL,
  `id_vendedor` int(11) NOT NULL,
  `id_lote` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `observaciones` text NOT NULL,
  `aux` text NOT NULL,
  `axu2` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `userid` varchar(50) DEFAULT NULL,
  `nombre` text NOT NULL,
  `usuario` text NOT NULL,
  `password` text NOT NULL,
  `rol_id` int(11) DEFAULT NULL,
  `tipo_usuario` enum('ADMIN','VENDEDOR','APERTURADOR') NOT NULL DEFAULT 'VENDEDOR',
  `email` varchar(100) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `perfil` text NOT NULL,
  `foto` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `estado` int(11) NOT NULL,
  `ultimo_login` datetime NOT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `userid`, `nombre`, `usuario`, `password`, `rol_id`, `tipo_usuario`, `email`, `telefono`, `perfil`, `foto`, `created_at`, `updated_at`, `estado`, `ultimo_login`, `fecha`) VALUES
(60, 'USER0060', 'AdminLosPericos', 'LosPericosAdmin', '$2a$07$asxx54ahjppf45sd87a5augE7HnYDRxWxt3WPpf0.POAZa5PlRoR2', 1, 'VENDEDOR', 'LosPericosAdmin@tostadaslospericos.com', 'N/A', 'Administrador', 'vistas/img/usuarios/LosPericosAdmin/999.jpg', '2025-07-28 20:04:41', '2025-09-04 15:31:50', 1, '2025-09-04 10:31:51', '2025-09-04 15:31:50'),
(62, 'USER0062', 'AlanVentasPueba2', 'alanprueba2', '$2a$07$asxx54ahjppf45sd87a5auS3yNZUdNtzUN1bCjSjw6i941M1ONxa6', 3, 'VENDEDOR', 'alanprueba2@tostadaslospericos.com', 'N/A', 'Vendedor', 'vistas/img/usuarios/alanprueba2/648.jpg', '2025-07-28 20:04:41', '2025-07-28 20:04:42', 1, '2025-07-27 01:24:53', '2025-07-28 20:04:42'),
(63, 'USER0063', 'AlanTest', 'AlanTest', '$2a$07$asxx54ahjppf45sd87a5augE7HnYDRxWxt3WPpf0.POAZa5PlRoR2', 2, 'VENDEDOR', 'correo@prueba.com', '(123) 456-7890', 'Vendedor', 'vistas/img/usuarios/AlanTest/128.jpg', '2025-07-31 20:08:42', '2025-09-04 17:15:20', 1, '2025-08-22 16:56:57', '2025-09-04 17:15:20'),
(65, 'USER0064', 'apertudador', 'aperturador', '$2a$07$asxx54ahjppf45sd87a5augE7HnYDRxWxt3WPpf0.POAZa5PlRoR2', 9, 'VENDEDOR', 'correo@prueba.com.mx', '(111) 111-1111', '', 'vistas/img/usuarios/aperturador/457.jpg', '2025-08-01 18:37:12', '2025-08-25 20:05:41', 1, '2025-08-25 15:05:41', '2025-08-25 20:05:41'),
(66, 'USER0065', 'jose luis', 'JoseLuis', '$2a$07$asxx54ahjppf45sd87a5augE7HnYDRxWxt3WPpf0.POAZa5PlRoR2', 2, 'VENDEDOR', 'jaleman@s21sistem.com', '(505) 050-5050', 'Vendedor', 'vistas/img/usuarios/JoseLuis/626.jpg', '2025-08-12 23:00:56', '2025-09-04 17:15:31', 1, '2025-08-22 17:28:47', '2025-09-04 17:15:31'),
(68, 'V001', 'Vendedor Demo 1', 'vendedor1', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 'VENDEDOR', 'vendedor1@demo.com', NULL, '', '', '2025-08-28 20:46:49', '2025-08-28 20:46:49', 1, '0000-00-00 00:00:00', '2025-08-28 20:46:49'),
(69, 'V002', 'Vendedor Demo 2', 'vendedor2', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 'VENDEDOR', 'vendedor2@demo.com', NULL, '', '', '2025-08-28 20:46:49', '2025-08-28 20:46:49', 1, '0000-00-00 00:00:00', '2025-08-28 20:46:49');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vehiculos`
--

CREATE TABLE `vehiculos` (
  `id` int(11) NOT NULL,
  `matricula` varchar(100) NOT NULL,
  `nombre_vehiculo` varchar(100) NOT NULL,
  `usuario_id` int(11) DEFAULT NULL,
  `estado` enum('ACTIVO','INACTIVO','EN_MANTENIMIENTO') DEFAULT 'ACTIVO',
  `capacidad_maxima` decimal(10,2) DEFAULT 0.00,
  `fecha_creacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `observaciones` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `vehiculos`
--

INSERT INTO `vehiculos` (`id`, `matricula`, `nombre_vehiculo`, `usuario_id`, `estado`, `capacidad_maxima`, `fecha_creacion`, `fecha_actualizacion`, `observaciones`) VALUES
(4, 'V001', 'Camión de Reparto', 60, 'ACTIVO', 1000.00, '2025-08-05 03:49:12', '2025-08-05 03:49:12', 'Vehículo de prueba'),
(5, '1001', 'prueba', 60, 'ACTIVO', 2000.00, '2025-08-05 03:49:49', '2025-08-05 03:49:49', 'prueba');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ventas`
--

CREATE TABLE `ventas` (
  `id` int(11) NOT NULL,
  `codigo` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_vendedor` int(11) NOT NULL,
  `productos` text NOT NULL,
  `impuesto` float NOT NULL,
  `neto` float NOT NULL,
  `total` float NOT NULL,
  `metodo_pago` text NOT NULL,
  `estatus` varchar(20) DEFAULT 'CONFIRMADA',
  `fecha` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `fecha_cancelacion` datetime DEFAULT NULL,
  `motivo_cancelacion` text DEFAULT NULL,
  `cancelado_por` int(11) DEFAULT NULL,
  `tipo` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_spanish_ci;

--
-- Volcado de datos para la tabla `ventas`
--

INSERT INTO `ventas` (`id`, `codigo`, `id_cliente`, `id_vendedor`, `productos`, `impuesto`, `neto`, `total`, `metodo_pago`, `estatus`, `fecha`, `fecha_cancelacion`, `motivo_cancelacion`, `cancelado_por`, `tipo`) VALUES
(49, 10001, 28, 60, '[{\"id\":\"64\",\"descripcion\":\"totopos\",\"cantidad\":\"1\",\"stock\":\"249\",\"precio\":\"17\",\"total\":\"17\"}]', 0, 17, 17, 'Efectivo', 'CANCELADA', '2025-09-03 20:49:35', '2025-08-04 12:22:46', 'cancelacion por administracion', 60, 'app'),
(50, 10002, 35, 60, '[{\"id\":\"65\",\"descripcion\":\"flan napolitano\",\"cantidad\":\"30\",\"stock\":\"0\",\"precio\":\"16.8\",\"total\":\"504\",\"lotes\":[]}]', 0, 504, 504, 'Efectivo', 'CONFIRMADA', '2025-09-03 20:49:35', NULL, NULL, NULL, 'app'),
(51, 10002, 34, 60, '[{\"id\":\"64\",\"descripcion\":\"totopos\",\"cantidad\":\"100\",\"stock\":\"230\",\"precio\":\"17\",\"total\":\"1700\",\"lotes\":[{\"lote_id\":42,\"numero_lote\":\"004-23-25\",\"usado\":30},{\"lote_id\":43,\"numero_lote\":\"009-31-25\",\"usado\":70}]}]', 0, 1700, 1700, 'Efectivo', 'CONFIRMADA', '2025-09-05 15:10:35', NULL, NULL, NULL, 'sistema'),
(52, 10002, 33, 60, '[{\"id\":\"64\",\"descripcion\":\"totopos\",\"cantidad\":\"90\",\"stock\":\"140\",\"precio\":\"17\",\"total\":\"1530\",\"lotes\":[{\"lote_id\":43,\"numero_lote\":\"009-31-25\",\"usado\":90}]}]', 0, 1530, 1530, 'TC-4444444444', 'CONFIRMADA', '2025-09-05 15:18:02', NULL, NULL, NULL, 'sistema');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ventas_canceladas`
--

CREATE TABLE `ventas_canceladas` (
  `id` int(11) NOT NULL,
  `id_venta_original` int(11) NOT NULL,
  `codigo` varchar(50) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_vendedor` int(11) NOT NULL,
  `productos` text NOT NULL,
  `impuesto` float NOT NULL,
  `neto` float NOT NULL,
  `total` float NOT NULL,
  `metodo_pago` varchar(50) NOT NULL,
  `fecha_venta` datetime NOT NULL,
  `fecha_cancelacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `motivo_cancelacion` text NOT NULL,
  `cancelado_por` int(11) NOT NULL,
  `estado` varchar(20) DEFAULT 'CANCELADA',
  `descuento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ventas_canceladas`
--

INSERT INTO `ventas_canceladas` (`id`, `id_venta_original`, `codigo`, `id_cliente`, `id_vendedor`, `productos`, `impuesto`, `neto`, `total`, `metodo_pago`, `fecha_venta`, `fecha_cancelacion`, `motivo_cancelacion`, `cancelado_por`, `estado`, `descuento`) VALUES
(1, 39, '10002', 11, 60, '[{\"id\":\"61\",\"descripcion\":\"tostada amarilla\",\"cantidad\":\"100\",\"stock\":\"2900\",\"precio\":\"19.6\",\"total\":\"1960\"}]', 0, 1960, 1960, 'Efectivo', '2025-07-26 21:00:29', '2025-07-26 21:01:02', 'prueba', 60, 'CANCELADA', NULL),
(2, 40, '10002', 10, 62, '[{\"id\":\"61\",\"descripcion\":\"tostada amarilla\",\"cantidad\":\"200\",\"stock\":\"2700\",\"precio\":\"19.6\",\"total\":\"3920\"}]', 0, 3920, 3920, 'Efectivo', '2025-07-27 00:26:14', '2025-07-27 00:28:27', 'error de cobro por no imprimir tiket bla bla blaabsldalbdsalsdbalsdabslasldabslalsdbalsbdlabsda', 62, 'CANCELADA', NULL),
(3, 40, '10002', 10, 62, '[{\"id\":\"61\",\"descripcion\":\"tostada amarilla\",\"cantidad\":\"200\",\"stock\":\"2700\",\"precio\":\"19.6\",\"total\":\"3920\"}]', 0, 3920, 3920, 'Efectivo', '2025-07-27 00:26:14', '2025-07-27 00:29:33', 'error de cobro por no imprimir tiket bla bla blaabsldalbdsalsdbalsdabslasldabslalsdbalsbdlabsda', 62, 'CANCELADA', NULL),
(4, 43, '10002', 10, 60, '[{\"id\":\"61\",\"descripcion\":\"tostada amarilla\",\"cantidad\":\"30\",\"stock\":\"2930\",\"precio\":\"19.6\",\"total\":\"588\"}]', 0, 588, 588, 'Efectivo', '2025-07-27 00:56:59', '2025-07-28 16:51:34', 'prueba', 60, 'CANCELADA', NULL),
(5, 43, '10002', 10, 60, '[{\"id\":\"61\",\"descripcion\":\"tostada amarilla\",\"cantidad\":\"30\",\"stock\":\"2930\",\"precio\":\"19.6\",\"total\":\"588\"}]', 0, 588, 588, 'Efectivo', '2025-07-28 16:51:34', '2025-07-28 16:53:27', 'prueba', 60, 'CANCELADA', NULL);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `Almacen`
--
ALTER TABLE `Almacen`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `cargas_vehiculos`
--
ALTER TABLE `cargas_vehiculos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `categorias`
--
ALTER TABLE `categorias`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `corte_cajas`
--
ALTER TABLE `corte_cajas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `corte_cajas_detalle`
--
ALTER TABLE `corte_cajas_detalle`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `cuentas_bancarias`
--
ALTER TABLE `cuentas_bancarias`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `devoluciones`
--
ALTER TABLE `devoluciones`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `lotes`
--
ALTER TABLE `lotes`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `movimientos_bancarios`
--
ALTER TABLE `movimientos_bancarios`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `pagos_creditos`
--
ALTER TABLE `pagos_creditos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `permisos`
--
ALTER TABLE `permisos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `rol_permisos`
--
ALTER TABLE `rol_permisos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `rutas`
--
ALTER TABLE `rutas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `stock_cliente`
--
ALTER TABLE `stock_cliente`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `vehiculos`
--
ALTER TABLE `vehiculos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `ventas`
--
ALTER TABLE `ventas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `ventas_canceladas`
--
ALTER TABLE `ventas_canceladas`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `Almacen`
--
ALTER TABLE `Almacen`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `cargas_vehiculos`
--
ALTER TABLE `cargas_vehiculos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `categorias`
--
ALTER TABLE `categorias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `clientes`
--
ALTER TABLE `clientes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT de la tabla `corte_cajas`
--
ALTER TABLE `corte_cajas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `corte_cajas_detalle`
--
ALTER TABLE `corte_cajas_detalle`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `cuentas_bancarias`
--
ALTER TABLE `cuentas_bancarias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `devoluciones`
--
ALTER TABLE `devoluciones`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `lotes`
--
ALTER TABLE `lotes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=46;

--
-- AUTO_INCREMENT de la tabla `movimientos_bancarios`
--
ALTER TABLE `movimientos_bancarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `pagos_creditos`
--
ALTER TABLE `pagos_creditos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT de la tabla `permisos`
--
ALTER TABLE `permisos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=269;

--
-- AUTO_INCREMENT de la tabla `productos`
--
ALTER TABLE `productos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=66;

--
-- AUTO_INCREMENT de la tabla `roles`
--
ALTER TABLE `roles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `rol_permisos`
--
ALTER TABLE `rol_permisos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=413;

--
-- AUTO_INCREMENT de la tabla `rutas`
--
ALTER TABLE `rutas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `stock_cliente`
--
ALTER TABLE `stock_cliente`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=70;

--
-- AUTO_INCREMENT de la tabla `vehiculos`
--
ALTER TABLE `vehiculos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `ventas`
--
ALTER TABLE `ventas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=53;

--
-- AUTO_INCREMENT de la tabla `ventas_canceladas`
--
ALTER TABLE `ventas_canceladas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
