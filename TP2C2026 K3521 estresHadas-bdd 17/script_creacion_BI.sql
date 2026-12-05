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
    fecha_key  INT          NOT NULL CONSTRAINT PK_BI_DimTiempo PRIMARY KEY,
    fecha      DATE         NOT NULL UNIQUE,
    anio       SMALLINT     NOT NULL,
    trimestre  TINYINT      NOT NULL,
    mes        TINYINT      NOT NULL,
    nombre_mes VARCHAR (12) NOT NULL
);


GO
-- La dimensión local agrega datos descriptivos para poder segmentar los indicadores.
CREATE TABLE ESTRESHADAS.BI_DimLocal (
    local_key    BIGINT        IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_DimLocal PRIMARY KEY,
    id_local     BIGINT        NOT NULL UNIQUE,
    nombre_local VARCHAR (255) NULL,
    localidad    VARCHAR (255) NULL,
    provincia    VARCHAR (255) NULL
);


GO
-- Rangos etarios sin solapamientos para asignar cada cliente a un único grupo.
CREATE TABLE ESTRESHADAS.BI_DimRangoEtario (
    rango_etario_key TINYINT      NOT NULL CONSTRAINT PK_BI_DimRangoEtario PRIMARY KEY,
    descripcion      VARCHAR (60) NOT NULL UNIQUE,
    edad_desde       TINYINT      NULL,
    edad_hasta       TINYINT      NULL
);


GO
-- Dimensión de tipo de producto para distinguir bicicletas y accesorios.
CREATE TABLE ESTRESHADAS.BI_DimTipoProducto (
    tipo_producto_key TINYINT      NOT NULL CONSTRAINT PK_BI_DimTipoProducto PRIMARY KEY,
    descripcion       VARCHAR (30) NOT NULL UNIQUE
);


GO
-- Categoría de bicicletas preservando el identificador de la tabla transaccional.
CREATE TABLE ESTRESHADAS.BI_DimCategoriaBicicleta (
    categoria_bicicleta_key BIGINT        IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_DimCategoriaBicicleta PRIMARY KEY,
    id_cat_bicicleta        BIGINT        NOT NULL UNIQUE,
    descripcion             VARCHAR (255) NULL
);


GO
-- Categoría de repuestos preservando el identificador de la tabla transaccional.
CREATE TABLE ESTRESHADAS.BI_DimCategoriaRepuesto (
    categoria_repuesto_key BIGINT        IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_DimCategoriaRepuesto PRIMARY KEY,
    id_categoria           BIGINT        NOT NULL UNIQUE,
    descripcion            VARCHAR (255) NULL
);


GO
-- Tipos de ingreso de reparación para separar mano de obra y repuestos.
CREATE TABLE ESTRESHADAS.BI_DimTipoIngresoReparacion (
    tipo_ingreso_key TINYINT      NOT NULL CONSTRAINT PK_BI_DimTipoIngresoReparacion PRIMARY KEY,
    descripcion      VARCHAR (30) NOT NULL UNIQUE
);


GO
-------------------------------------------
-- CREAR TABLAS DE HECHOS
-------------------------------------------
-- Grano: fecha, local, rango etario y tipo de producto.
-- No incluye categoria de bicicleta: con ella una venta con dos categorias se contaba
-- dos veces y cantidad_ventas dejaba de equivaler a tickets (ningun indicador de ventas la usa).
CREATE TABLE ESTRESHADAS.BI_FactVentas (
    venta_key               BIGINT          IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactVentas PRIMARY KEY,
    fecha_key               INT             NULL,
    local_key               BIGINT          NULL,
    rango_etario_key        TINYINT         NULL,
    tipo_producto_key       TINYINT         NOT NULL,
    cantidad_ventas         BIGINT          NULL,
    total_unidades          BIGINT          NULL,
    importe_total           DECIMAL (38, 2) NULL,
    CONSTRAINT FK_BI_FV_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FV_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key),
    CONSTRAINT FK_BI_FV_Edad FOREIGN KEY (rango_etario_key) REFERENCES ESTRESHADAS.BI_DimRangoEtario (rango_etario_key),
    CONSTRAINT FK_BI_FV_Tipo FOREIGN KEY (tipo_producto_key) REFERENCES ESTRESHADAS.BI_DimTipoProducto (tipo_producto_key)
);


GO
-- Grano: fecha, local y categoría de bicicleta.
CREATE TABLE ESTRESHADAS.BI_FactAlquileres (
    alquiler_key            BIGINT          IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactAlquileres PRIMARY KEY,
    fecha_key               INT             NULL,
    local_key               BIGINT          NULL,
    categoria_bicicleta_key BIGINT          NULL,
    cantidad_alquileres     BIGINT          NOT NULL,
    cantidad_horas_alquiler BIGINT          NOT NULL,
    suma_horas_alquiler     DECIMAL (38, 4) NULL,
    importe                 DECIMAL (38, 2) NULL,
    CONSTRAINT FK_BI_FA_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FA_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key),
    CONSTRAINT FK_BI_FA_CatBici FOREIGN KEY (categoria_bicicleta_key) REFERENCES ESTRESHADAS.BI_DimCategoriaBicicleta (categoria_bicicleta_key)
);


GO
-- Grano: fecha de ingreso y local.
CREATE TABLE ESTRESHADAS.BI_FactReparaciones (
    reparacion_key        BIGINT IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactReparaciones PRIMARY KEY,
    fecha_key             INT    NULL,
    local_key             BIGINT NULL,
    cantidad_reparaciones BIGINT NOT NULL,
    cantidad_desvios      BIGINT NOT NULL,
    suma_desvio_dias      BIGINT NULL,
    CONSTRAINT FK_BI_FR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key)
);


GO
-- Grano: fecha de ingreso, local y tipo de ingreso.
CREATE TABLE ESTRESHADAS.BI_FactIngresosReparacion (
    ingreso_reparacion_key BIGINT          IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactIngresosReparacion PRIMARY KEY,
    fecha_key              INT             NULL,
    local_key              BIGINT          NULL,
    tipo_ingreso_key       TINYINT         NOT NULL,
    importe                DECIMAL (38, 2) NULL,
    CONSTRAINT FK_BI_FIR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FIR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key),
    CONSTRAINT FK_BI_FIR_Tipo FOREIGN KEY (tipo_ingreso_key) REFERENCES ESTRESHADAS.BI_DimTipoIngresoReparacion (tipo_ingreso_key)
);


GO
-- Grano: fecha de ingreso, local y categoría de repuesto.
CREATE TABLE ESTRESHADAS.BI_FactUsoRepuestos (
    uso_repuesto_key       BIGINT          IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactUsoRepuestos PRIMARY KEY,
    fecha_key              INT             NULL,
    local_key              BIGINT          NULL,
    categoria_repuesto_key BIGINT          NOT NULL,
    cantidad               BIGINT          NULL,
    importe                DECIMAL (38, 2) NULL,
    CONSTRAINT FK_BI_FUR_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FUR_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key),
    CONSTRAINT FK_BI_FUR_Categoria FOREIGN KEY (categoria_repuesto_key) REFERENCES ESTRESHADAS.BI_DimCategoriaRepuesto (categoria_repuesto_key)
);


GO
-- Grano: fecha, local y tipo de producto. Se agregan antes las unidades por
-- compra y tipo para conservar el promedio de unidades por compra.
CREATE TABLE ESTRESHADAS.BI_FactCompras (
    compra_key        BIGINT          IDENTITY (1, 1) NOT NULL CONSTRAINT PK_BI_FactCompras PRIMARY KEY,
    fecha_key         INT             NULL,
    local_key         BIGINT          NULL,
    tipo_producto_key TINYINT         NOT NULL,
    cantidad_compras  BIGINT          NULL,
    total_unidades    BIGINT          NULL,
    importe_total     DECIMAL (38, 2) NULL,
    CONSTRAINT FK_BI_FC_Tiempo FOREIGN KEY (fecha_key) REFERENCES ESTRESHADAS.BI_DimTiempo (fecha_key),
    CONSTRAINT FK_BI_FC_Local FOREIGN KEY (local_key) REFERENCES ESTRESHADAS.BI_DimLocal (local_key),
    CONSTRAINT FK_BI_FC_Tipo FOREIGN KEY (tipo_producto_key) REFERENCES ESTRESHADAS.BI_DimTipoProducto (tipo_producto_key)
);


GO
-------------------------------------------
-- CARGAR DIMENSIONES
-------------------------------------------
-- Se insertan los valores de referencia y los catálogos desde el modelo transaccional.
INSERT  INTO ESTRESHADAS.BI_DimRangoEtario (
    rango_etario_key,
    descripcion,
    edad_desde,
    edad_hasta
)
VALUES                                     (1, 'Hasta 25 años', NULL, 25),
                                           (2, '26 a 34 años', 26, 34),
                                           (3, '35 a 50 años', 35, 50),
                                           (4, 'Más de 50 años', 51, NULL);

INSERT  INTO ESTRESHADAS.BI_DimTipoProducto (
    tipo_producto_key,
    descripcion
)
VALUES                                      (1, 'Bicicleta'),
                                            (2, 'Accesorio');

INSERT  INTO ESTRESHADAS.BI_DimTipoIngresoReparacion (
    tipo_ingreso_key,
    descripcion
)
VALUES                                               (1, 'Mano de Obra'),
                                                     (2, 'Repuestos');

INSERT INTO ESTRESHADAS.BI_DimCategoriaBicicleta (
    id_cat_bicicleta,
    descripcion
)
SELECT id_cat_bicicleta,
       dscr_cat_bici
FROM   ESTRESHADAS.categoria_bicicleta;

INSERT INTO ESTRESHADAS.BI_DimCategoriaRepuesto (
    id_categoria,
    descripcion
)
SELECT id_categoria,
       desc_categoria
FROM   ESTRESHADAS.categoria_repuesto;

INSERT INTO ESTRESHADAS.BI_DimLocal (
    id_local,
    nombre_local,
    localidad,
    provincia
)
SELECT l.id_local,
       l.nom_local,
       lo.nom_localidad,
       p.nom_provincia
FROM   ESTRESHADAS.local AS l
       INNER JOIN
       ESTRESHADAS.localidad AS lo
       ON lo.id_localidad = l.id_localidad
       INNER JOIN
       ESTRESHADAS.provincia AS p
       ON p.id_provincia = lo.id_provincia;


GO
-- Se genera cada fecha entre el primer y último evento con fecha disponible.
DECLARE @desde AS DATE, @hasta AS DATE;

SELECT @desde = MIN(f),
       @hasta = MAX(f)
FROM   (SELECT CAST (fecha_venta AS DATE) f
        FROM   ESTRESHADAS.venta
        WHERE  fecha_venta IS NOT NULL
        UNION ALL
        SELECT CAST (fecha_compra AS DATE)
        FROM   ESTRESHADAS.compra
        WHERE  fecha_compra IS NOT NULL
        UNION ALL
        SELECT CAST (fec_init AS DATE)
        FROM   ESTRESHADAS.alquiler
        WHERE  fec_init IS NOT NULL
        UNION ALL
        SELECT CAST (fecha_ingreso AS DATE)
        FROM   ESTRESHADAS.reparacion
        WHERE  fecha_ingreso IS NOT NULL) AS F;

IF @desde IS NOT NULL
    BEGIN
        WITH calendario
        AS   (SELECT @desde AS fecha
              UNION ALL
              SELECT DATEADD(day, 1, fecha)
              FROM   calendario
              WHERE  fecha < @hasta)
        INSERT INTO ESTRESHADAS.BI_DimTiempo (
            fecha_key,
            fecha,
            anio,
            trimestre,
            mes,
            nombre_mes
        )
        SELECT CONVERT (INT, CONVERT (CHAR (8), fecha, 112)),
               fecha,
               YEAR(fecha),
               DATEPART(QUARTER, fecha),
               MONTH(fecha),
               CHOOSE (
                   MONTH (fecha),
                   'Enero',
                   'Febrero',
                   'Marzo',
                   'Abril',
                   'Mayo',
                   'Junio',
                   'Julio',
                   'Agosto',
                   'Septiembre',
                   'Octubre',
                   'Noviembre',
                   'Diciembre'
               )
        FROM   calendario
        OPTION (
            MAXRECURSION 0
        );
    END


GO
-------------------------------------------
-- CARGAR TABLAS DE HECHOS
-------------------------------------------
-- Ventas: una fila por fecha, local, rango etario y tipo de producto.
-- Primero se consolida cada venta por tipo (una venta mixta aporta un ticket a cada tipo);
-- luego se precalculan cantidad de ventas (tickets), unidades e importe.
WITH venta_tipo
AS   (SELECT   CASE WHEN v.fecha_venta IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (v.fecha_venta AS DATE), 112)) END AS fecha_key,
               dl.local_key,
               CASE WHEN c.fec_nac_cliente IS NULL
                         OR v.fecha_venta IS NULL THEN NULL WHEN edad.edad <= 25 THEN 1 WHEN edad.edad <= 34 THEN 2 WHEN edad.edad <= 50 THEN 3 ELSE 4 END AS rango_etario_key,
               CASE WHEN bv.id_producto IS NOT NULL THEN 1 ELSE 2 END AS tipo_producto_key,
               v.id_venta,
               SUM(CAST (dv.cant_det_venta AS BIGINT)) AS unidades_venta,
               SUM(CAST (dv.subtot_det_venta AS DECIMAL (38, 2))) AS importe_venta
      FROM     ESTRESHADAS.detalle_venta AS dv
               INNER JOIN
               ESTRESHADAS.venta AS v
               ON v.id_venta = dv.id_venta
               INNER JOIN
               ESTRESHADAS.producto AS pr
               ON pr.id_producto = dv.id_producto
               INNER JOIN
               ESTRESHADAS.empleado AS e
               ON e.id_empleado = v.id_empleado
               INNER JOIN
               ESTRESHADAS.BI_DimLocal AS dl
               ON dl.id_local = e.id_local
               LEFT OUTER JOIN
               ESTRESHADAS.cliente AS c
               ON c.id_cliente = v.id_cliente
               LEFT OUTER JOIN
               ESTRESHADAS.bicicleta_venta AS bv
               ON bv.id_producto = pr.id_producto
               OUTER APPLY (SELECT DATEDIFF(YEAR, CAST (c.fec_nac_cliente AS DATE), CAST (v.fecha_venta AS DATE)) - CASE WHEN DATEADD (
                                                                                                                                  YEAR,
                                                                                                                                  DATEDIFF (
                                                                                                                                      YEAR,
                                                                                                                                      CAST (c.fec_nac_cliente AS DATE),
                                                                                                                                      CAST (v.fecha_venta AS DATE)
                                                                                                                                  ),
                                                                                                                                  CAST (c.fec_nac_cliente AS DATE)
                                                                                                                              ) > CAST (v.fecha_venta AS DATE) THEN 1 ELSE 0 END AS edad) AS edad
      GROUP BY CASE WHEN v.fecha_venta IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (v.fecha_venta AS DATE), 112)) END,
               dl.local_key,
               CASE WHEN c.fec_nac_cliente IS NULL
                         OR v.fecha_venta IS NULL THEN NULL WHEN edad.edad <= 25 THEN 1 WHEN edad.edad <= 34 THEN 2 WHEN edad.edad <= 50 THEN 3 ELSE 4 END,
               CASE WHEN bv.id_producto IS NOT NULL THEN 1 ELSE 2 END,
               v.id_venta)
INSERT INTO ESTRESHADAS.BI_FactVentas (
    fecha_key,
    local_key,
    rango_etario_key,
    tipo_producto_key,
    cantidad_ventas,
    total_unidades,
    importe_total
)
SELECT   fecha_key,
         local_key,
         rango_etario_key,
         tipo_producto_key,
         COUNT_BIG(*) AS cantidad_ventas,
         SUM(unidades_venta) AS total_unidades,
         SUM(importe_venta) AS importe_total
FROM     venta_tipo
GROUP BY fecha_key,
         local_key,
         rango_etario_key,
         tipo_producto_key;


GO
-- Alquileres: se guardan cantidad y sumas para reconstruir promedios y ranking.
INSERT INTO ESTRESHADAS.BI_FactAlquileres (
    fecha_key,
    local_key,
    categoria_bicicleta_key,
    cantidad_alquileres,
    cantidad_horas_alquiler,
    suma_horas_alquiler,
    importe
)
SELECT   CASE WHEN a.fec_init IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (a.fec_init AS DATE), 112)) END,
         dl.local_key,
         dcb.categoria_bicicleta_key,
         COUNT_BIG(*),
         COUNT_BIG(CASE WHEN a.fec_real_devolucion IS NOT NULL
                             AND a.fec_init IS NOT NULL THEN 1 END),
         SUM (
             CAST (CASE WHEN a.fec_real_devolucion IS NULL
                             OR a.fec_init IS NULL THEN NULL ELSE DATEDIFF (
                                                                      SECOND,
                                                                      a.fec_init,
                                                                      a.fec_real_devolucion
                                                                  ) / 3600.0 END AS DECIMAL (38, 4))
         ),
         SUM(CAST (a.importe_alquiler AS DECIMAL (38, 2)))
FROM     ESTRESHADAS.alquiler AS a
         INNER JOIN
         ESTRESHADAS.bicicleta_alquiler AS ba
         ON ba.id_bici_alquiler = a.id_bici_alquiler
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS dl
         ON dl.id_local = ba.id_local
         INNER JOIN
         ESTRESHADAS.modelo AS mo
         ON mo.id_modelo = ba.id_modelo
         LEFT OUTER JOIN
         ESTRESHADAS.BI_DimCategoriaBicicleta AS dcb
         ON dcb.id_cat_bicicleta = mo.id_cat_bicicleta
GROUP BY CASE WHEN a.fec_init IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (a.fec_init AS DATE), 112)) END,
         dl.local_key,
         dcb.categoria_bicicleta_key;


GO
-- Reparaciones: los casos sin ambas fechas no forman parte del promedio.
INSERT INTO ESTRESHADAS.BI_FactReparaciones (
    fecha_key,
    local_key,
    cantidad_reparaciones,
    cantidad_desvios,
    suma_desvio_dias
)
SELECT   CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key,
         COUNT_BIG(*),
         COUNT_BIG(CASE WHEN r.fecha_entrega_real IS NOT NULL
                             AND r.fecha_entrega_estm IS NOT NULL THEN 1 END),
         SUM (
             CAST (CASE WHEN r.fecha_entrega_real IS NULL
                             OR r.fecha_entrega_estm IS NULL THEN NULL ELSE DATEDIFF (
                 DAY,
                 CAST (r.fecha_entrega_estm AS DATE),
                 CAST (r.fecha_entrega_real AS DATE)
             ) END AS BIGINT)
         )
FROM     ESTRESHADAS.reparacion AS r
         INNER JOIN
         ESTRESHADAS.empleado AS e
         ON e.id_empleado = r.id_empleado
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS dl
         ON dl.id_local = e.id_local
GROUP BY CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key;


GO
-- Ingresos de reparación: se agregan por trimestre consultable, fecha, local y tipo.
INSERT INTO ESTRESHADAS.BI_FactIngresosReparacion (
    fecha_key,
    local_key,
    tipo_ingreso_key,
    importe
)
SELECT   CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key,
         v.tipo_ingreso_key,
         SUM(CAST (v.importe AS DECIMAL (38, 2)))
FROM     ESTRESHADAS.reparacion AS r
         INNER JOIN
         ESTRESHADAS.empleado AS e
         ON e.id_empleado = r.id_empleado
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS dl
         ON dl.id_local = e.id_local
         CROSS APPLY (VALUES (CONVERT (TINYINT, 1), r.precio_mano_obra), (CONVERT (TINYINT, 2), r.precio_repuestos)) AS v(tipo_ingreso_key, importe)
GROUP BY CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key,
         v.tipo_ingreso_key;


GO
-- Uso de repuestos: suma de unidades e importes por fecha, local y categoría.
INSERT INTO ESTRESHADAS.BI_FactUsoRepuestos (
    fecha_key,
    local_key,
    categoria_repuesto_key,
    cantidad,
    importe
)
SELECT   CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key,
         dcr.categoria_repuesto_key,
         SUM(CAST (dr.cantidad AS BIGINT)),
         SUM(CAST (dr.subtotal AS DECIMAL (38, 2)))
FROM     ESTRESHADAS.detalle_reparacion AS dr
         INNER JOIN
         ESTRESHADAS.reparacion AS r
         ON r.id_reparacion = dr.id_reparacion
         INNER JOIN
         ESTRESHADAS.empleado AS e
         ON e.id_empleado = r.id_empleado
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS dl
         ON dl.id_local = e.id_local
         INNER JOIN
         ESTRESHADAS.Repuesto AS rp
         ON rp.id_repuesto = dr.id_repuesto
         INNER JOIN
         ESTRESHADAS.BI_DimCategoriaRepuesto AS dcr
         ON dcr.id_categoria = rp.id_categoria
GROUP BY CASE WHEN r.fecha_ingreso IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (r.fecha_ingreso AS DATE), 112)) END,
         dl.local_key,
         dcr.categoria_repuesto_key;


GO
-- Compras: se suman primero las cantidades de cada compra y tipo de producto;
-- el hecho final acumula esas cantidades y cuenta compras para el promedio correcto.
WITH compra_tipo
AS   (SELECT   c.id_compra,
               CASE WHEN c.fecha_compra IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (c.fecha_compra AS DATE), 112)) END fecha_key,
               dl.local_key,
               CASE WHEN bv.id_producto IS NOT NULL THEN 1 ELSE 2 END tipo_producto_key,
               SUM(CAST (dc.cant_det_compra AS BIGINT)) unidades_compra,
               SUM(CAST (dc.subtotal_det_compra AS DECIMAL (38, 2))) importe_compra
      FROM     ESTRESHADAS.detalle_compra AS dc
               INNER JOIN
               ESTRESHADAS.compra AS c
               ON c.id_compra = dc.id_compra
               INNER JOIN
               ESTRESHADAS.producto AS pr
               ON pr.id_producto = dc.id_producto
               LEFT OUTER JOIN
               ESTRESHADAS.bicicleta_venta AS bv
               ON bv.id_producto = pr.id_producto
               INNER JOIN
               ESTRESHADAS.empleado AS e
               ON e.id_empleado = c.id_empleado
               INNER JOIN
               ESTRESHADAS.BI_DimLocal AS dl
               ON dl.id_local = e.id_local
      GROUP BY c.id_compra,
               CASE WHEN c.fecha_compra IS NULL THEN NULL ELSE CONVERT (INT, CONVERT (CHAR (8), CAST (c.fecha_compra AS DATE), 112)) END,
               dl.local_key,
               CASE WHEN bv.id_producto IS NOT NULL THEN 1 ELSE 2 END)
INSERT INTO ESTRESHADAS.BI_FactCompras (
    fecha_key,
    local_key,
    tipo_producto_key,
    cantidad_compras,
    total_unidades,
    importe_total
)
SELECT   fecha_key,
         local_key,
         tipo_producto_key,
         COUNT_BIG(*),
         SUM(unidades_compra),
         SUM(importe_compra)
FROM     compra_tipo
GROUP BY fecha_key,
         local_key,
         tipo_producto_key;


GO
-------------------------------------------
-- CREAR VISTAS PARA LOS INDICADORES
-------------------------------------------
-- Cada vista resume los hechos al nivel de tiempo y dimensiones solicitado por el enunciado.
-- Indicador 1: facturación total de ventas por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_FacturacionVentasMensual
AS
SELECT   t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local,
         SUM(f.importe_total) facturacion_ventas
FROM     ESTRESHADAS.BI_FactVentas AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS l
         ON l.local_key = f.local_key
GROUP BY t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local;


GO
-- Indicador 2: ticket promedio mensual por tipo de producto y rango etario.
-- Se calcula sobre el hecho: importe total / cantidad de tickets (cantidad_ventas).
CREATE VIEW ESTRESHADAS.BI_VW_TicketPromedioMensual
AS
SELECT   t.anio,
         t.trimestre,
         t.mes,
         tp.descripcion AS tipo_producto,
         ra.descripcion AS rango_etario,
         SUM(f.importe_total) / NULLIF (SUM(f.cantidad_ventas), 0) AS ticket_promedio
FROM     ESTRESHADAS.BI_FactVentas AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimTipoProducto AS tp
         ON tp.tipo_producto_key = f.tipo_producto_key
         INNER JOIN
         ESTRESHADAS.BI_DimRangoEtario AS ra
         ON ra.rango_etario_key = f.rango_etario_key
GROUP BY t.anio,
         t.trimestre,
         t.mes,
         tp.descripcion,
         ra.descripcion;


GO
-- Indicador 3: porcentaje de ventas trimestrales por tipo de producto y local.
CREATE VIEW ESTRESHADAS.BI_VW_PorcentajeVentasTrimestre
AS
WITH   s
AS     (SELECT   t.anio,
                 t.trimestre,
                 l.local_key,
                 l.id_local,
                 l.nombre_local,
                 tp.descripcion tipo_producto,
                 SUM(f.importe_total) importe
        FROM     ESTRESHADAS.BI_FactVentas AS f
                 INNER JOIN
                 ESTRESHADAS.BI_DimTiempo AS t
                 ON t.fecha_key = f.fecha_key
                 INNER JOIN
                 ESTRESHADAS.BI_DimLocal AS l
                 ON l.local_key = f.local_key
                 INNER JOIN
                 ESTRESHADAS.BI_DimTipoProducto AS tp
                 ON tp.tipo_producto_key = f.tipo_producto_key
        GROUP BY t.anio,
                 t.trimestre,
                 l.local_key,
                 l.id_local,
                 l.nombre_local,
                 tp.descripcion)
SELECT anio,
       trimestre,
       local_key,
       id_local,
       nombre_local,
       tipo_producto,
       importe,
       100.0 * importe / NULLIF (SUM(importe) OVER (PARTITION BY anio,
                                                                 trimestre,
                                                                 local_key), 0) porcentaje_ventas
FROM   s;


GO
-- Indicador 4: promedio de horas de alquiler por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_PromedioHorasAlquilerLocalMes
AS
SELECT   t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local,
         SUM(f.suma_horas_alquiler) / NULLIF (SUM(CAST (f.cantidad_horas_alquiler AS DECIMAL (38, 4))), 0) promedio_horas
FROM     ESTRESHADAS.BI_FactAlquileres AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS l
         ON l.local_key = f.local_key
WHERE    f.cantidad_horas_alquiler > 0
GROUP BY t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local;


GO
-- Indicador 5: cinco categorías de bicicleta más alquiladas por año.
CREATE VIEW ESTRESHADAS.BI_VW_TopCategoriasBiciAlquiladasAnio
AS
WITH   s
AS     (SELECT   t.anio,
                 c.descripcion categoria_bicicleta,
                 SUM(f.cantidad_alquileres) cantidad_alquileres
        FROM     ESTRESHADAS.BI_FactAlquileres AS f
                 INNER JOIN
                 ESTRESHADAS.BI_DimTiempo AS t
                 ON t.fecha_key = f.fecha_key
                 INNER JOIN
                 ESTRESHADAS.BI_DimCategoriaBicicleta AS c
                 ON c.categoria_bicicleta_key = f.categoria_bicicleta_key
        GROUP BY t.anio,
                 c.descripcion),
       r
AS     (SELECT *,
               DENSE_RANK() OVER (PARTITION BY anio ORDER BY cantidad_alquileres DESC) posicion
        FROM   s)
SELECT anio,
       posicion,
       categoria_bicicleta,
       cantidad_alquileres
FROM   r
WHERE  posicion <= 5;


GO
-- Indicador 6: desvío promedio de reparaciones por local y trimestre.
CREATE VIEW ESTRESHADAS.BI_VW_DesvioReparacionesTrimestre
AS
SELECT   t.anio,
         t.trimestre,
         l.local_key,
         l.id_local,
         l.nombre_local,
         SUM(CAST (f.suma_desvio_dias AS DECIMAL (38, 2))) / NULLIF (SUM(CAST (f.cantidad_desvios AS DECIMAL (38, 2))), 0) desvio_promedio_dias
FROM     ESTRESHADAS.BI_FactReparaciones AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS l
         ON l.local_key = f.local_key
WHERE    f.cantidad_desvios > 0
GROUP BY t.anio,
         t.trimestre,
         l.local_key,
         l.id_local,
         l.nombre_local;


GO
-- Indicador 7: ranking mensual de categorías de repuestos por unidades usadas.
CREATE VIEW ESTRESHADAS.BI_VW_RankingCategoriaRepuestosMes
AS
WITH   s
AS     (SELECT   t.anio,
                 t.mes,
                 c.descripcion categoria_repuesto,
                 SUM(COALESCE (f.cantidad, 0)) cantidad_utilizada
        FROM     ESTRESHADAS.BI_FactUsoRepuestos AS f
                 INNER JOIN
                 ESTRESHADAS.BI_DimTiempo AS t
                 ON t.fecha_key = f.fecha_key
                 INNER JOIN
                 ESTRESHADAS.BI_DimCategoriaRepuesto AS c
                 ON c.categoria_repuesto_key = f.categoria_repuesto_key
        GROUP BY t.anio,
                 t.mes,
                 c.descripcion),
       r
AS     (SELECT *,
               DENSE_RANK() OVER (PARTITION BY anio,
                                               mes ORDER BY cantidad_utilizada DESC) posicion
        FROM   s)
SELECT anio,
       mes,
       posicion,
       categoria_repuesto,
       cantidad_utilizada
FROM   r;


GO
-- Indicador 8: participación de cada tipo de ingreso en la facturación trimestral total, sin separar por local.
CREATE VIEW ESTRESHADAS.BI_VW_PorcentajeFacturacionReparaciones
AS
WITH   s
AS     (SELECT   t.anio,
                 t.trimestre,
                 ti.descripcion tipo_ingreso,
                 SUM(f.importe) importe
        FROM     ESTRESHADAS.BI_FactIngresosReparacion AS f
                 INNER JOIN
                 ESTRESHADAS.BI_DimTiempo AS t
                 ON t.fecha_key = f.fecha_key
                 INNER JOIN
                 ESTRESHADAS.BI_DimTipoIngresoReparacion AS ti
                 ON ti.tipo_ingreso_key = f.tipo_ingreso_key
        GROUP BY t.anio,
                 t.trimestre,
                 ti.descripcion)
SELECT anio,
       trimestre,
       tipo_ingreso,
       importe,
       100.0 * importe / NULLIF (SUM(importe) OVER (PARTITION BY anio,
                                                                 trimestre), 0) AS porcentaje_facturacion
FROM   s;


GO
-- Indicador 9: unidades totales compradas por operación y tipo, promediadas por trimestre.
CREATE VIEW ESTRESHADAS.BI_VW_UnidadesCompradasTrimestre
AS
SELECT   t.anio,
         t.trimestre,
         tp.descripcion AS tipo_producto,
         CAST (SUM(f.total_unidades) AS DECIMAL (18, 2)) / NULLIF (SUM(f.cantidad_compras), 0) AS promedio_unidades
FROM     ESTRESHADAS.BI_FactCompras AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimTipoProducto AS tp
         ON tp.tipo_producto_key = f.tipo_producto_key
GROUP BY t.anio,
         t.trimestre,
         tp.descripcion;


GO
-- Indicador 10: importe total de compras por local y mes.
CREATE VIEW ESTRESHADAS.BI_VW_ComprasMensualesLocal
AS
SELECT   t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local,
         SUM(f.importe_total) importe_total_compras
FROM     ESTRESHADAS.BI_FactCompras AS f
         INNER JOIN
         ESTRESHADAS.BI_DimTiempo AS t
         ON t.fecha_key = f.fecha_key
         INNER JOIN
         ESTRESHADAS.BI_DimLocal AS l
         ON l.local_key = f.local_key
GROUP BY t.anio,
         t.trimestre,
         t.mes,
         l.local_key,
         l.id_local,
         l.nombre_local;


GO
-- Indicador 11: facturación mensual por local sumando ventas, alquileres y reparaciones.
CREATE VIEW ESTRESHADAS.BI_VW_FacturacionMensualNegocio
AS
SELECT   anio,
         trimestre,
         mes,
         local_key,
         id_local,
         nombre_local,
         SUM(facturacion_ventas) facturacion_ventas,
         SUM(facturacion_alquileres) facturacion_alquileres,
         SUM(facturacion_reparaciones) facturacion_reparaciones,
         SUM(facturacion_ventas + facturacion_alquileres + facturacion_reparaciones) facturacion_total
FROM     (SELECT   t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local,
                   SUM(f.importe_total) facturacion_ventas,
                   CAST (0 AS DECIMAL (38, 2)) facturacion_alquileres,
                   CAST (0 AS DECIMAL (38, 2)) facturacion_reparaciones
          FROM     ESTRESHADAS.BI_FactVentas AS f
                   INNER JOIN
                   ESTRESHADAS.BI_DimTiempo AS t
                   ON t.fecha_key = f.fecha_key
                   INNER JOIN
                   ESTRESHADAS.BI_DimLocal AS l
                   ON l.local_key = f.local_key
          GROUP BY t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local
          UNION ALL
          SELECT   t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local,
                   0,
                   SUM(f.importe),
                   0
          FROM     ESTRESHADAS.BI_FactAlquileres AS f
                   INNER JOIN
                   ESTRESHADAS.BI_DimTiempo AS t
                   ON t.fecha_key = f.fecha_key
                   INNER JOIN
                   ESTRESHADAS.BI_DimLocal AS l
                   ON l.local_key = f.local_key
          GROUP BY t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local
          UNION ALL
          SELECT   t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local,
                   0,
                   0,
                   SUM(f.importe)
          FROM     ESTRESHADAS.BI_FactIngresosReparacion AS f
                   INNER JOIN
                   ESTRESHADAS.BI_DimTiempo AS t
                   ON t.fecha_key = f.fecha_key
                   INNER JOIN
                   ESTRESHADAS.BI_DimLocal AS l
                   ON l.local_key = f.local_key
          GROUP BY t.anio,
                   t.trimestre,
                   t.mes,
                   l.local_key,
                   l.id_local,
                   l.nombre_local) AS q
GROUP BY anio,
         trimestre,
         mes,
         local_key,
         id_local,
         nombre_local;


GO