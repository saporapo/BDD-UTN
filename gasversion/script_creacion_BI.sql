/*
  Modelo BI para ESTRESHADAS (SQL Server 2022)
  Ejecutar luego de tp-bdd-2026.sql, en GD2C_2026.
  Todas las tablas y vistas BI llevan prefijo BI_. Carga inicial full-refresh.
*/
USE GD2C_2026;
GO
SET NOCOUNT ON;
GO

-------------------------------------------
-- ELIMINAR VISTAS
-------------------------------------------
-- Se eliminan primero las vistas porque dependen de las tablas de hechos y dimensiones.
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_FacturacionMensualNegocio;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_ComprasMensualesLocal;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_UnidadesCompradasTrimestre;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_PorcentajeFacturacionReparaciones;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_RankingCategoriaRepuestosMes;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_DesvioReparacionesTrimestre;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_TopCategoriasBiciAlquiladasAnio;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_PromedioHorasAlquilerLocalMes;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_PorcentajeVentasTrimestre;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_TicketPromedioMensual;
DROP VIEW IF EXISTS ESTRESHADAS.BI_VW_FacturacionVentasMensual;
-------------------------------------------
-- ELIMINAR TABLAS (hechos primero, luego dimensiones)
-------------------------------------------
-- HECHOS
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactCompras;
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactUsoRepuestos;
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactIngresosReparacion;
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactReparaciones;
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactAlquileres;
DROP TABLE IF EXISTS ESTRESHADAS.BI_FactVentas;
-- DIMENSIONES
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimCategoriaRepuesto;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimCategoriaBicicleta;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimTipoIngresoReparacion;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimTipoProducto;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimRangoEtario;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimLocal;
DROP TABLE IF EXISTS ESTRESHADAS.BI_DimTiempo;
GO

-------------------------------------------
-- CREAR DIMENSIONES
-------------------------------------------
-- La dimensión tiempo contiene una fila por cada fecha del período encontrado en el sistema.
CREATE TABLE ESTRESHADAS.BI_DimTiempo (
    fecha_key int NOT NULL CONSTRAINT PK_BI_DimTiempo PRIMARY KEY,
    fecha date NOT NULL UNIQUE,
    anio smallint NOT NULL,
    trimestre tinyint NOT NULL,
    mes tinyint NOT NULL,
    nombre_mes varchar(12) NOT NULL
);
GO

-- La dimensión local agrega datos descriptivos para poder segmentar los indicadores.
CREATE TABLE ESTRESHADAS.BI_DimLocal (
    local_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_DimLocal PRIMARY KEY,
    id_local bigint NOT NULL UNIQUE,
    nombre_local varchar(255) NULL,
    localidad varchar(255) NULL,
    provincia varchar(255) NULL
);
GO

-- Rangos etarios sin solapamientos para asignar cada cliente a un único grupo.
CREATE TABLE ESTRESHADAS.BI_DimRangoEtario (
    rango_etario_key tinyint NOT NULL CONSTRAINT PK_BI_DimRangoEtario PRIMARY KEY,
    descripcion varchar(60) NOT NULL UNIQUE,
    edad_desde tinyint NULL,
    edad_hasta tinyint NULL
);
GO

-- Dimensión de tipo de producto para distinguir bicicletas y accesorios.
CREATE TABLE ESTRESHADAS.BI_DimTipoProducto (
    tipo_producto_key tinyint NOT NULL CONSTRAINT PK_BI_DimTipoProducto PRIMARY KEY,
    descripcion varchar(30) NOT NULL UNIQUE
);
GO

-- Categoría de bicicletas preservando el identificador de la tabla transaccional.
CREATE TABLE ESTRESHADAS.BI_DimCategoriaBicicleta (
    categoria_bicicleta_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_DimCategoriaBicicleta PRIMARY KEY,
    id_cat_bicicleta bigint NOT NULL UNIQUE,
    descripcion varchar(255) NULL
);
GO
-- Categoría de repuestos preservando el identificador de la tabla transaccional.
CREATE TABLE ESTRESHADAS.BI_DimCategoriaRepuesto (
    categoria_repuesto_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_DimCategoriaRepuesto PRIMARY KEY,
    id_categoria bigint NOT NULL UNIQUE,
    descripcion varchar(255) NULL
);
GO

-- Tipos de ingreso de reparación para separar mano de obra y repuestos.
CREATE TABLE ESTRESHADAS.BI_DimTipoIngresoReparacion (
    tipo_ingreso_key tinyint NOT NULL CONSTRAINT PK_BI_DimTipoIngresoReparacion PRIMARY KEY,
    descripcion varchar(30) NOT NULL UNIQUE
);
GO

-------------------------------------------
-- CREAR TABLAS DE HECHOS
-------------------------------------------
-- Una fila por detalle vendido; el importe es el subtotal de ese renglón.
CREATE TABLE ESTRESHADAS.BI_FactVentas (
    venta_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactVentas PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    rango_etario_key tinyint NULL,
    tipo_producto_key tinyint NOT NULL,
    categoria_bicicleta_key bigint NULL,
    cantidad int NULL,
    importe decimal(38,2) NULL,
    total_unidades int NULL,
    CONSTRAINT FK_BI_FV_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FV_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key),
    CONSTRAINT FK_BI_FV_Edad FOREIGN KEY (rango_etario_key) REFERENCES ESTRESHADAS.BI_DimRangoEtario(rango_etario_key),
    CONSTRAINT FK_BI_FV_Tipo FOREIGN KEY (tipo_producto_key) REFERENCES ESTRESHADAS.BI_DimTipoProducto(tipo_producto_key),
    CONSTRAINT FK_BI_FV_CatBici FOREIGN KEY (categoria_bicicleta_key) REFERENCES ESTRESHADAS.BI_DimCategoriaBicicleta(categoria_bicicleta_key)
);
GO

-- Una fila por alquiler, relacionada con la fecha, local y categoría de bicicleta.
CREATE TABLE ESTRESHADAS.BI_FactAlquileres (
    alquiler_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactAlquileres PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    categoria_bicicleta_key bigint NULL,
    horas_alquiler decimal(18,2) NULL,
    importe decimal(38,2) NULL,
    cantidad int NULL,
    alquileres_con_horas int NULL, 
    CONSTRAINT FK_BI_FA_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FA_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key),
    CONSTRAINT FK_BI_FA_CatBici FOREIGN KEY (categoria_bicicleta_key) REFERENCES ESTRESHADAS.BI_DimCategoriaBicicleta(categoria_bicicleta_key)
);
GO

-- Una fila por reparación; el desvío compara la entrega real con la fecha estimada.
CREATE TABLE ESTRESHADAS.BI_FactReparaciones (
    reparacion_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactReparaciones PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    desvio_dias int NULL,
    cantidad int NULL,
    reparaciones_con_desvio int NULL,
    CONSTRAINT FK_BI_FR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key)
);
GO

-- Dos filas por reparación: una para mano de obra y otra para repuestos.
CREATE TABLE ESTRESHADAS.BI_FactIngresosReparacion (
    ingreso_reparacion_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactIngresosReparacion PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    tipo_ingreso_key tinyint NOT NULL,
    importe decimal(38,2) NULL,
    CONSTRAINT FK_BI_FIR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FIR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key),
    CONSTRAINT FK_BI_FIR_Tipo FOREIGN KEY (tipo_ingreso_key) REFERENCES ESTRESHADAS.BI_DimTipoIngresoReparacion(tipo_ingreso_key)
);
GO

-- Una fila por renglón de repuesto utilizado en una reparación.
CREATE TABLE ESTRESHADAS.BI_FactUsoRepuestos (
    uso_repuesto_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactUsoRepuestos PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    categoria_repuesto_key bigint NOT NULL,
    cantidad int NULL,
    importe decimal(38,2) NULL,
    CONSTRAINT FK_BI_FUR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FUR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key),
    CONSTRAINT FK_BI_FUR_Categoria FOREIGN KEY (categoria_repuesto_key) REFERENCES ESTRESHADAS.BI_DimCategoriaRepuesto(categoria_repuesto_key)
);
GO

-- Una fila por detalle comprado; el local se obtiene del empleado que registró la compra.
CREATE TABLE ESTRESHADAS.BI_FactCompras (
    compra_key bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_BI_FactCompras PRIMARY KEY,
    fecha_key int NULL,
    local_key bigint NULL,
    tipo_producto_key tinyint NOT NULL,
    cantidad int NULL,
    importe decimal(38,2) NULL,
    total_unidades int NULL,
    CONSTRAINT FK_BI_FC_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo(fecha_key),
    CONSTRAINT FK_BI_FC_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal(local_key),
    CONSTRAINT FK_BI_FC_Tipo FOREIGN KEY (tipo_producto_key) REFERENCES ESTRESHADAS.BI_DimTipoProducto(tipo_producto_key)
);
GO

-------------------------------------------
-- CARGAR DIMENSIONES
-------------------------------------------
-- Se insertan los valores de referencia y los catálogos desde el modelo transaccional.
INSERT INTO ESTRESHADAS.BI_DimRangoEtario (rango_etario_key, descripcion, edad_desde, edad_hasta)
VALUES (1,'Hasta 25 años',NULL,25),(2,'26 a 34 años',26,34),(3,'35 a 50 años',35,50),(4,'Más de 50 años',51,NULL);
INSERT INTO ESTRESHADAS.BI_DimTipoProducto (tipo_producto_key, descripcion)
VALUES (1,'Bicicleta'),(2,'Accesorio');
INSERT INTO ESTRESHADAS.BI_DimTipoIngresoReparacion (tipo_ingreso_key, descripcion)
VALUES (1,'Mano de Obra'),(2,'Repuestos');
INSERT INTO ESTRESHADAS.BI_DimCategoriaBicicleta (id_cat_bicicleta, descripcion)
SELECT id_cat_bicicleta, dscr_cat_bici FROM ESTRESHADAS.categoria_bicicleta;
INSERT INTO ESTRESHADAS.BI_DimCategoriaRepuesto (id_categoria, descripcion)
SELECT id_categoria, desc_categoria FROM ESTRESHADAS.categoria_repuesto;
INSERT INTO ESTRESHADAS.BI_DimLocal (id_local, nombre_local, localidad, provincia)
SELECT l.id_local, l.nom_local, lo.nom_localidad, p.nom_provincia
FROM ESTRESHADAS.local l
JOIN ESTRESHADAS.localidad lo ON lo.id_localidad=l.id_localidad
JOIN ESTRESHADAS.provincia p ON p.id_provincia=lo.id_provincia;
GO

-- Se genera cada fecha entre el primer y último evento con fecha disponible.
DECLARE @desde date, @hasta date;
SELECT @desde=MIN(f), @hasta=MAX(f)
FROM (
 SELECT CAST(fecha_venta AS date) f FROM ESTRESHADAS.venta WHERE fecha_venta IS NOT NULL
 UNION ALL SELECT CAST(fecha_compra AS date) FROM ESTRESHADAS.compra WHERE fecha_compra IS NOT NULL
 UNION ALL SELECT CAST(fec_init AS date) FROM ESTRESHADAS.alquiler WHERE fec_init IS NOT NULL
 UNION ALL SELECT CAST(fecha_ingreso AS date) FROM ESTRESHADAS.reparacion WHERE fecha_ingreso IS NOT NULL
) F;
IF @desde IS NOT NULL
BEGIN
 ;WITH calendario AS (
   SELECT @desde AS fecha
   UNION ALL SELECT DATEADD(day,1,fecha) FROM calendario WHERE fecha < @hasta
 )
 INSERT INTO ESTRESHADAS.BI_DimTiempo(fecha_key,fecha,anio,trimestre,mes,nombre_mes)
 SELECT CONVERT(int,CONVERT(char(8),fecha,112)), fecha, YEAR(fecha), DATEPART(QUARTER,fecha), MONTH(fecha),
        CHOOSE(MONTH(fecha),'Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre')
 FROM calendario OPTION (MAXRECURSION 0);
END;
GO

-------------------------------------------
-- CARGAR TABLAS DE HECHOS
-------------------------------------------
-- Ventas: se determina producto, local, fecha y rango etario del cliente al momento de la venta.
INSERT INTO ESTRESHADAS.BI_FactVentas(fecha_key, local_key, rango_etario_key, tipo_producto_key, categoria_bicicleta_key, cantidad, importe, total_unidades)
SELECT 
       CASE WHEN v.fecha_venta IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(v.fecha_venta AS date),112)) END,
       dl.local_key,
       CASE WHEN c.fec_nac_cliente IS NULL OR v.fecha_venta IS NULL THEN NULL
            WHEN edad.edad <= 25 THEN 1 WHEN edad.edad <= 34 THEN 2 WHEN edad.edad <= 50 THEN 3 ELSE 4 END,
       CASE WHEN LOWER(tp.dscr_tipo_producto) LIKE '%bici%' THEN 1 ELSE 2 END,
       dcb.categoria_bicicleta_key, 
       COUNT(DISTINCT v.id_venta), SUM(dv.subtot_det_venta), SUM(dv.cant_det_venta)
FROM ESTRESHADAS.detalle_venta dv
JOIN ESTRESHADAS.venta v ON v.id_venta=dv.id_venta
JOIN ESTRESHADAS.producto pr ON pr.id_producto=dv.id_producto
JOIN ESTRESHADAS.tipo_producto tp ON tp.id_tipo_producto=pr.id_tipo_producto
JOIN ESTRESHADAS.empleado e ON e.id_empleado=v.id_empleado
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=e.id_local
LEFT JOIN ESTRESHADAS.cliente c ON c.id_cliente=v.id_cliente
OUTER APPLY (SELECT DATEDIFF(YEAR,CAST(c.fec_nac_cliente AS date),CAST(v.fecha_venta AS date)) - CASE WHEN DATEADD(YEAR,DATEDIFF(YEAR,CAST(c.fec_nac_cliente AS date),CAST(v.fecha_venta AS date)),CAST(c.fec_nac_cliente AS date)) > CAST(v.fecha_venta AS date) THEN 1 ELSE 0 END edad) edad
LEFT JOIN ESTRESHADAS.bicicleta_venta bv ON bv.id_producto=pr.id_producto
LEFT JOIN ESTRESHADAS.modelo mo ON mo.id_modelo=bv.id_modelo
LEFT JOIN ESTRESHADAS.BI_DimCategoriaBicicleta dcb ON dcb.id_cat_bicicleta=mo.id_cat_bicicleta
GROUP BY 
       CASE WHEN v.fecha_venta IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(v.fecha_venta AS date),112)) END,
       dl.local_key,
       CASE WHEN c.fec_nac_cliente IS NULL OR v.fecha_venta IS NULL THEN NULL
            WHEN edad.edad <= 25 THEN 1 WHEN edad.edad <= 34 THEN 2 WHEN edad.edad <= 50 THEN 3 ELSE 4 END,
       CASE WHEN LOWER(tp.dscr_tipo_producto) LIKE '%bici%' THEN 1 ELSE 2 END,
       dcb.categoria_bicicleta_key;
GO

-- Alquileres: las horas observadas se calculan hasta la devolución real; el local corresponde a la bicicleta.
INSERT INTO ESTRESHADAS.BI_FactAlquileres(fecha_key, local_key, categoria_bicicleta_key, horas_alquiler, importe, cantidad, alquileres_con_horas)
SELECT 
       CASE WHEN a.fec_init IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(a.fec_init AS date),112)) END,
       dl.local_key, dcb.categoria_bicicleta_key,
       SUM(CASE WHEN a.fec_real_devolucion IS NULL OR a.fec_init IS NULL THEN NULL ELSE DATEDIFF(SECOND,a.fec_init,a.fec_real_devolucion)/3600.0 END),
       SUM(a.importe_alquiler),
       COUNT(a.id_alquiler),
       COUNT(CASE WHEN a.fec_real_devolucion IS NULL OR a.fec_init IS NULL THEN NULL ELSE 1 END)
FROM ESTRESHADAS.alquiler a
JOIN ESTRESHADAS.bicicleta_alquiler ba ON ba.id_bici_alquiler=a.id_bici_alquiler
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=ba.id_local
JOIN ESTRESHADAS.modelo mo ON mo.id_modelo=ba.id_modelo
LEFT JOIN ESTRESHADAS.BI_DimCategoriaBicicleta dcb ON dcb.id_cat_bicicleta=mo.id_cat_bicicleta
GROUP BY 
       CASE WHEN a.fec_init IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(a.fec_init AS date),112)) END,
       dl.local_key, dcb.categoria_bicicleta_key;
GO

-- Reparaciones: un desvío positivo indica demora y uno negativo indica entrega anticipada.
INSERT INTO ESTRESHADAS.BI_FactReparaciones(fecha_key, local_key, desvio_dias, cantidad, reparaciones_con_desvio)
SELECT 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key,
       SUM(CASE WHEN r.fecha_entrega_real IS NULL OR r.fecha_entrega_estm IS NULL THEN NULL ELSE DATEDIFF(DAY,CAST(r.fecha_entrega_estm AS date),CAST(r.fecha_entrega_real AS date)) END),
       COUNT(r.id_reparacion),
       COUNT(CASE WHEN r.fecha_entrega_real IS NULL OR r.fecha_entrega_estm IS NULL THEN NULL ELSE 1 END)
FROM ESTRESHADAS.reparacion r
JOIN ESTRESHADAS.empleado e ON e.id_empleado=r.id_empleado
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=e.id_local
GROUP BY 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key;
GO

-- Ingresos de reparación: se cargan mano de obra y repuestos sin sumar el total de cabecera.
INSERT INTO ESTRESHADAS.BI_FactIngresosReparacion(fecha_key, local_key, tipo_ingreso_key, importe)
SELECT 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key, v.tipo_ingreso_key, SUM(v.importe)
FROM ESTRESHADAS.reparacion r
JOIN ESTRESHADAS.empleado e ON e.id_empleado=r.id_empleado
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=e.id_local
CROSS APPLY (VALUES (CONVERT(tinyint,1),r.precio_mano_obra),(CONVERT(tinyint,2),r.precio_repuestos)) v(tipo_ingreso_key,importe)
GROUP BY 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key, v.tipo_ingreso_key;
GO

-- Uso de repuestos: cada detalle conserva su cantidad, subtotal y categoría.
INSERT INTO ESTRESHADAS.BI_FactUsoRepuestos(fecha_key, local_key, categoria_repuesto_key, cantidad, importe)
SELECT 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key, dcr.categoria_repuesto_key, SUM(dr.cantidad), SUM(dr.subtotal)
FROM ESTRESHADAS.detalle_reparacion dr
JOIN ESTRESHADAS.reparacion r ON r.id_reparacion=dr.id_reparacion
JOIN ESTRESHADAS.empleado e ON e.id_empleado=r.id_empleado
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=e.id_local
JOIN ESTRESHADAS.Repuesto rp ON rp.id_repuesto=dr.id_repuesto
JOIN ESTRESHADAS.BI_DimCategoriaRepuesto dcr ON dcr.id_categoria=rp.id_categoria
GROUP BY 
       CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(r.fecha_ingreso AS date),112)) END,
       dl.local_key, dcr.categoria_repuesto_key;
GO

-- Compras: cada detalle conserva su cantidad e importe; el local se atribuye al empleado registrante.
INSERT INTO ESTRESHADAS.BI_FactCompras(fecha_key, local_key, tipo_producto_key, cantidad, importe, total_unidades)
SELECT 
       CASE WHEN c.fecha_compra IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(c.fecha_compra AS date),112)) END,
       dl.local_key, 
       CASE WHEN LOWER(tp.dscr_tipo_producto) LIKE '%bici%' THEN 1 ELSE 2 END,
       COUNT(DISTINCT c.id_compra), SUM(dc.subtotal_det_compra), SUM(dc.cant_det_compra)
FROM ESTRESHADAS.detalle_compra dc
JOIN ESTRESHADAS.compra c ON c.id_compra=dc.id_compra
JOIN ESTRESHADAS.producto pr ON pr.id_producto=dc.id_producto
JOIN ESTRESHADAS.tipo_producto tp ON tp.id_tipo_producto=pr.id_tipo_producto
JOIN ESTRESHADAS.empleado e ON e.id_empleado=c.id_empleado
JOIN ESTRESHADAS.BI_DimLocal dl ON dl.id_local=e.id_local
GROUP BY 
       CASE WHEN c.fecha_compra IS NULL THEN NULL ELSE CONVERT(int,CONVERT(char(8),CAST(c.fecha_compra AS date),112)) END,
       dl.local_key, CASE WHEN LOWER(tp.dscr_tipo_producto) LIKE '%bici%' THEN 1 ELSE 2 END;
GO

-------------------------------------------
-- CREAR VISTAS PARA LOS INDICADORES
-------------------------------------------
-- Cada vista resume los hechos al nivel de tiempo y dimensiones solicitado por el enunciado.
-- Indicador 1: facturación total de ventas por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_FacturacionVentasMensual AS
SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,SUM(f.importe) facturacion_ventas
FROM ESTRESHADAS.BI_FactVentas f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key
GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local;
GO
-- Indicador 2: ticket promedio mensual por tipo de producto y rango etario.
CREATE VIEW ESTRESHADAS.BI_VW_TicketPromedioMensual AS
SELECT t.anio,t.trimestre,t.mes,tp.descripcion tipo_producto,ra.descripcion rango_etario,
       CAST(SUM(f.importe) AS decimal(38,4)) / NULLIF(SUM(f.cantidad),0) ticket_promedio
FROM ESTRESHADAS.BI_FactVentas f
JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key
JOIN ESTRESHADAS.BI_DimTipoProducto tp ON tp.tipo_producto_key=f.tipo_producto_key
JOIN ESTRESHADAS.BI_DimRangoEtario ra ON ra.rango_etario_key=f.rango_etario_key
GROUP BY t.anio,t.trimestre,t.mes,tp.descripcion,ra.descripcion;
GO
-- Indicador 3: porcentaje de ventas trimestrales por tipo de producto y local.
CREATE VIEW ESTRESHADAS.BI_VW_PorcentajeVentasTrimestre AS
WITH s AS (
 SELECT t.anio,t.trimestre,l.local_key,l.id_local,l.nombre_local,tp.descripcion tipo_producto,SUM(f.importe) importe
 FROM ESTRESHADAS.BI_FactVentas f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key
 JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key JOIN ESTRESHADAS.BI_DimTipoProducto tp ON tp.tipo_producto_key=f.tipo_producto_key
 GROUP BY t.anio,t.trimestre,l.local_key,l.id_local,l.nombre_local,tp.descripcion
)
SELECT anio,trimestre,local_key,id_local,nombre_local,tipo_producto,importe,
       100.0*importe/NULLIF(SUM(importe) OVER(PARTITION BY anio,trimestre,local_key),0) porcentaje_ventas
FROM s;
GO
-- Indicador 4: promedio de horas de alquiler por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_PromedioHorasAlquilerLocalMes AS
SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,
       SUM(f.horas_alquiler)/NULLIF(SUM(f.alquileres_con_horas), 0) AS promedio_horas
FROM ESTRESHADAS.BI_FactAlquileres f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key
GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local;
GO
-- Indicador 5: cinco categorías de bicicleta más alquiladas por año.
CREATE VIEW ESTRESHADAS.BI_VW_TopCategoriasBiciAlquiladasAnio AS
WITH s AS (
 SELECT t.anio,c.descripcion categoria_bicicleta,SUM(f.cantidad) cantidad_alquileres
 FROM ESTRESHADAS.BI_FactAlquileres f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key
 JOIN ESTRESHADAS.BI_DimCategoriaBicicleta c ON c.categoria_bicicleta_key=f.categoria_bicicleta_key
 GROUP BY t.anio,c.descripcion
), r AS (SELECT *, DENSE_RANK() OVER(PARTITION BY anio ORDER BY cantidad_alquileres DESC) posicion FROM s)
SELECT anio,posicion,categoria_bicicleta,cantidad_alquileres FROM r WHERE posicion<=5;
GO
-- Indicador 6: desvío promedio de reparaciones por local y trimestre.
CREATE VIEW ESTRESHADAS.BI_VW_DesvioReparacionesTrimestre AS
SELECT t.anio,t.trimestre,l.local_key,l.id_local,l.nombre_local,
       CAST(SUM(f.desvio_dias) AS decimal(18,2)) / NULLIF(SUM(f.reparaciones_con_desvio), 0) desvio_promedio_dias
FROM ESTRESHADAS.BI_FactReparaciones f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key
GROUP BY t.anio,t.trimestre,l.local_key,l.id_local,l.nombre_local;
GO
-- Indicador 7: ranking mensual de categorías de repuestos por unidades usadas.
CREATE VIEW ESTRESHADAS.BI_VW_RankingCategoriaRepuestosMes AS
WITH s AS (
 SELECT t.anio,t.mes,c.descripcion categoria_repuesto,SUM(COALESCE(f.cantidad,0)) cantidad_utilizada
 FROM ESTRESHADAS.BI_FactUsoRepuestos f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key
 JOIN ESTRESHADAS.BI_DimCategoriaRepuesto c ON c.categoria_repuesto_key=f.categoria_repuesto_key
 GROUP BY t.anio,t.mes,c.descripcion
), r AS (SELECT *, DENSE_RANK() OVER(PARTITION BY anio,mes ORDER BY cantidad_utilizada DESC) posicion FROM s)
SELECT anio,mes,posicion,categoria_repuesto,cantidad_utilizada FROM r;
GO
-- Indicador 8: participación de mano de obra y repuestos en la facturación de reparaciones.
CREATE VIEW ESTRESHADAS.BI_VW_PorcentajeFacturacionReparaciones AS
WITH s AS (
 SELECT t.anio,t.trimestre,ti.descripcion tipo_ingreso,SUM(f.importe) importe
 FROM ESTRESHADAS.BI_FactIngresosReparacion f 
 JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key
 JOIN ESTRESHADAS.BI_DimTipoIngresoReparacion ti ON ti.tipo_ingreso_key=f.tipo_ingreso_key
 GROUP BY t.anio,t.trimestre,ti.descripcion
)
SELECT anio,trimestre,tipo_ingreso,importe,
       100.0*importe/NULLIF(SUM(importe) OVER(PARTITION BY anio,trimestre),0) porcentaje_facturacion
FROM s;
GO
-- Indicador 9: promedio de unidades compradas por tipo de producto y trimestre.
CREATE VIEW ESTRESHADAS.BI_VW_UnidadesCompradasTrimestre AS
SELECT t.anio,t.trimestre,tp.descripcion tipo_producto,
       CAST(SUM(f.total_unidades) AS decimal(18,2)) / NULLIF(SUM(f.cantidad), 0) AS promedio_unidades
FROM ESTRESHADAS.BI_FactCompras f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimTipoProducto tp ON tp.tipo_producto_key=f.tipo_producto_key
GROUP BY t.anio,t.trimestre,tp.descripcion;
GO
-- Indicador 10: importe total de compras por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_ComprasMensualesLocal AS
SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,SUM(f.importe) importe_total_compras
FROM ESTRESHADAS.BI_FactCompras f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key
GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local;
GO
-- Indicador 11: facturación mensual por local sumando ventas, alquileres y reparaciones.
CREATE VIEW ESTRESHADAS.BI_VW_FacturacionMensualNegocio AS
SELECT anio,trimestre,mes,local_key,id_local,nombre_local,
       SUM(facturacion_ventas) facturacion_ventas,SUM(facturacion_alquileres) facturacion_alquileres,
       SUM(facturacion_reparaciones) facturacion_reparaciones,
       SUM(facturacion_ventas+facturacion_alquileres+facturacion_reparaciones) facturacion_total
FROM (
 SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,SUM(f.importe) facturacion_ventas,CAST(0 AS decimal(38,2)) facturacion_alquileres,CAST(0 AS decimal(38,2)) facturacion_reparaciones
 FROM ESTRESHADAS.BI_FactVentas f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local
 UNION ALL
 SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,0,SUM(f.importe),0
 FROM ESTRESHADAS.BI_FactAlquileres f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local
 UNION ALL
 SELECT t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local,0,0,SUM(f.importe)
 FROM ESTRESHADAS.BI_FactIngresosReparacion f JOIN ESTRESHADAS.BI_DimTiempo t ON t.fecha_key=f.fecha_key JOIN ESTRESHADAS.BI_DimLocal l ON l.local_key=f.local_key GROUP BY t.anio,t.trimestre,t.mes,l.local_key,l.id_local,l.nombre_local
) q GROUP BY anio,trimestre,mes,local_key,id_local,nombre_local;
GO

