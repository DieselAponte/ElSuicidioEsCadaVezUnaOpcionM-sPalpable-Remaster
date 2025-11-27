
-- 1. Reiniciar Esquema
DROP SCHEMA IF EXISTS farmacia CASCADE;
CREATE SCHEMA farmacia;
-- 2. Tablas Maestras (Nivel 0)
CREATE TABLE farmacia.roles (
    id_rol SERIAL PRIMARY KEY,
    nombre_rol VARCHAR(50) NOT NULL UNIQUE,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.areas (
    id_area SERIAL PRIMARY KEY,
    nombre_area VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.tipos_producto (
    id_tipo SERIAL PRIMARY KEY,
    nombre_tipo VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.formas_farmaceuticas (
    id_forma SERIAL PRIMARY KEY,
    nombre_forma VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.proveedores (
    id_proveedor SERIAL PRIMARY KEY,
    nombre_proveedor VARCHAR(150) NOT NULL,
    ruc VARCHAR(20) NOT NULL UNIQUE,
    direccion VARCHAR(255),
    telefono VARCHAR(20),
    correo VARCHAR(100),
    estado BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.almacenes (
    id_almacen SERIAL PRIMARY KEY,
    nombre_almacen VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(255),
    capacidad INTEGER,
    estado BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.vehiculos (
    id_vehiculo SERIAL PRIMARY KEY,
    placa VARCHAR(20) NOT NULL UNIQUE,
    marca VARCHAR(50),
    modelo VARCHAR(50),
    capacidad_carga DECIMAL(10,2),
    estado VARCHAR(20) DEFAULT 'Disponible',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 3. Tablas Dependientes (Nivel 1)
CREATE TABLE farmacia.usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre_usuario VARCHAR(100) NOT NULL UNIQUE,
    contrasena VARCHAR(255) NOT NULL,
    correo VARCHAR(150) UNIQUE,
    id_rol INTEGER REFERENCES farmacia.roles(id_rol),
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.departamentos (
    id_departamento SERIAL PRIMARY KEY,
    nombre_departamento VARCHAR(100) NOT NULL UNIQUE,
    id_area INTEGER REFERENCES farmacia.areas(id_area),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.productos (
    id_producto SERIAL PRIMARY KEY,
    nombre_producto VARCHAR(150) NOT NULL UNIQUE,
    descripcion_producto TEXT,
    codigo_digemid VARCHAR(50) UNIQUE,
    registro_sanitario VARCHAR(50) UNIQUE,
    id_tipo INTEGER REFERENCES farmacia.tipos_producto(id_tipo),
    id_forma INTEGER REFERENCES farmacia.formas_farmaceuticas(id_forma),
    condiciones_almacenamiento VARCHAR(100) DEFAULT 'Ambiente',
    condiciones_transporte VARCHAR(100) DEFAULT 'Estándar',
    estado BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 4. Tablas Transaccionales (Nivel 2)
CREATE TABLE farmacia.lotes_producto (
    id_lote SERIAL PRIMARY KEY,
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    numero_lote VARCHAR(50) NOT NULL,
    fecha_fabricacion DATE,
    fecha_vencimiento DATE NOT NULL,
    stock_inicial INTEGER NOT NULL,
    stock_actual INTEGER NOT NULL,
    estado BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(id_producto, numero_lote)
);
CREATE TABLE farmacia.producto_proveedor (
    id_producto_proveedor SERIAL PRIMARY KEY,
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    id_proveedor INTEGER NOT NULL REFERENCES farmacia.proveedores(id_proveedor),
    precio_referencial DECIMAL(10,2),
    moneda VARCHAR(10) DEFAULT 'PEN',
    tiempo_entrega_dias INTEGER,
    estado BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(id_producto, id_proveedor)
);
CREATE TABLE farmacia.requerimientos (
    id_requerimiento SERIAL PRIMARY KEY,
    id_usuario_solicitante INTEGER NOT NULL, -- Referencia lógica a usuarios
    id_departamento INTEGER NOT NULL REFERENCES farmacia.departamentos(id_departamento),
    fecha_solicitud DATE DEFAULT CURRENT_DATE,
    fecha_limite DATE,
    prioridad VARCHAR(20) DEFAULT 'Media',
    estado VARCHAR(50) DEFAULT 'Pendiente',
    observacion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.inventario (
    id_inventario SERIAL PRIMARY KEY,
    id_almacen INTEGER NOT NULL REFERENCES farmacia.almacenes(id_almacen),
    id_lote INTEGER NOT NULL REFERENCES farmacia.lotes_producto(id_lote),
    stock_actual INTEGER NOT NULL,
    stock_minimo INTEGER DEFAULT 0,
    stock_maximo INTEGER,
    ubicacion_especifica VARCHAR(100),
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(id_almacen, id_lote)
);
-- 5. Tablas Transaccionales (Nivel 3)
CREATE TABLE farmacia.detalle_requerimiento (
    id_detalle_requerimiento SERIAL PRIMARY KEY,
    id_requerimiento INTEGER NOT NULL REFERENCES farmacia.requerimientos(id_requerimiento),
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    cantidad INTEGER NOT NULL,
    cantidad_atendida INTEGER DEFAULT 0,
    observacion TEXT
);
CREATE TABLE farmacia.solicitud_compra (
    id_solicitud SERIAL PRIMARY KEY,
    id_requerimiento INTEGER NOT NULL REFERENCES farmacia.requerimientos(id_requerimiento),
    id_usuario_solicitante INTEGER NOT NULL,
    motivo TEXT,
    estado VARCHAR(50) DEFAULT 'Pendiente',
    productos_recibidos BOOLEAN DEFAULT FALSE,
    fecha_solicitud DATE DEFAULT CURRENT_DATE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.ordenes_distribucion (
    id_orden_dist SERIAL PRIMARY KEY,
    id_requerimiento INTEGER NOT NULL REFERENCES farmacia.requerimientos(id_requerimiento),
    id_usuario_creacion INTEGER NOT NULL,
    fecha_distribucion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado VARCHAR(20) DEFAULT 'PENDIENTE',
    prioridad VARCHAR(20),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 6. Tablas Transaccionales (Nivel 4)
CREATE TABLE farmacia.detalle_solicitud_compra (
    id_detalle_solicitud SERIAL PRIMARY KEY,
    id_solicitud INTEGER NOT NULL REFERENCES farmacia.solicitud_compra(id_solicitud),
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    id_detalle_requerimiento INTEGER REFERENCES farmacia.detalle_requerimiento(id_detalle_requerimiento),
    cantidad_solicitada INTEGER NOT NULL,
    cantidad_aprobada INTEGER DEFAULT 0,
    estado VARCHAR(20) DEFAULT 'Pendiente'
);
CREATE TABLE farmacia.ordenes_compra (
    id_orden SERIAL PRIMARY KEY,
    id_solicitud INTEGER NOT NULL REFERENCES farmacia.solicitud_compra(id_solicitud),
    id_proveedor INTEGER NOT NULL REFERENCES farmacia.proveedores(id_proveedor),
    numero_orden VARCHAR(50) UNIQUE,
    fecha_emision DATE DEFAULT CURRENT_DATE,
    fecha_entrega_estimada DATE,
    estado VARCHAR(20) DEFAULT 'PENDIENTE',
    observaciones TEXT,
    subtotal DECIMAL(12,2) DEFAULT 0,
    igv DECIMAL(12,2) DEFAULT 0,
    total DECIMAL(12,2) DEFAULT 0,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.detalle_orden_distribucion (
    id_detalle_dist SERIAL PRIMARY KEY,
    id_orden_dist INTEGER NOT NULL REFERENCES farmacia.ordenes_distribucion(id_orden_dist),
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    id_lote INTEGER NOT NULL REFERENCES farmacia.lotes_producto(id_lote),
    cantidad INTEGER NOT NULL,
    estado_entrega VARCHAR(20) DEFAULT 'PENDIENTE',
    condiciones_transporte VARCHAR(100),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE farmacia.incidencias_transporte (
    id_incidencia_transporte SERIAL PRIMARY KEY,
    id_vehiculo INTEGER NOT NULL REFERENCES farmacia.vehiculos(id_vehiculo),
    id_orden_dist INTEGER REFERENCES farmacia.ordenes_distribucion(id_orden_dist),
    id_detalle_dist INTEGER REFERENCES farmacia.detalle_orden_distribucion(id_detalle_dist),
    tipo_incidencia VARCHAR(100) NOT NULL,
    descripcion TEXT,
    impacto VARCHAR(30) DEFAULT 'Moderado',
    estado VARCHAR(20) DEFAULT 'Pendiente',
    fecha_incidencia TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_resolucion TIMESTAMP,
    id_usuario_reporta INTEGER REFERENCES farmacia.usuarios(id_usuario),
    observaciones TEXT
);
CREATE TABLE farmacia.movimiento_inventario (
    id_movimiento SERIAL PRIMARY KEY,
    id_inventario INTEGER NOT NULL REFERENCES farmacia.inventario(id_inventario),
    tipo_movimiento VARCHAR(50) NOT NULL,
    cantidad INTEGER NOT NULL,
    motivo VARCHAR(255),
    fecha_movimiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_usuario_registro INTEGER NOT NULL
);
-- 7. Tablas Transaccionales (Nivel 5)
CREATE TABLE farmacia.detalle_orden_compra (
    id_detalle_orden SERIAL PRIMARY KEY,
    id_orden INTEGER NOT NULL REFERENCES farmacia.ordenes_compra(id_orden),
    id_producto INTEGER NOT NULL REFERENCES farmacia.productos(id_producto),
    id_detalle_solicitud INTEGER REFERENCES farmacia.detalle_solicitud_compra(id_detalle_solicitud),
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(12,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    estado VARCHAR(20) DEFAULT 'PENDIENTE'
);
