--tp
USE GD2C_2026
GO

CREATE SCHEMA ESTRESHADAS;
go


-- TABLAS
create table ESTRESHADAS.provincia ( 
	id_provincia BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	nom_provincia varchar(255) NULL
)

create table ESTRESHADAS.localidad ( 
	id_localidad BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	id_provincia BIGINT NOT NULL REFERENCES ESTRESHADAS.provincia(id_provincia),
	nom_localidad varchar(255) NULL
)

CREATE TABLE ESTRESHADAS.local ( 
    id_local BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	id_localidad BIGINT NOT NULL REFERENCES ESTRESHADAS.localidad(id_localidad),
    nom_local VARCHAR(255) NULL,
    dir_local VARCHAR(255) NULL,
    tel_local VARCHAR(255) NULL,
    email_local VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.proveedor ( 
    id_proveedor BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	id_localidad BIGINT NOT NULL REFERENCES ESTRESHADAS.localidad(id_localidad),
    cuit_proveedor VARCHAR(255) NULL,
    raz_soc_proveedor VARCHAR(255) NULL,
    dir_proveedor VARCHAR(255) NULL,
    tel_proveedor VARCHAR(255) NULL,
    email_proveedor VARCHAR(255) NULL
)

create table ESTRESHADAS.cliente ( 
    id_cliente BIGINT IDENTITY(1,1) PRIMARY KEY,
    id_localidad BIGINT NOT NULL REFERENCES ESTRESHADAS.localidad(id_localidad),
    dni_cliente varchar(255) NULL,
    fec_nac_cliente datetime2(6) NULL,
    nom_cliente varchar(255) NULL,
    ape_cliente varchar(255) NULL,
    dir_cliente varchar(255) NULL,
    tel_cliente varchar(255) NULL,
    email_cliente varchar(255) NULL
)

create table ESTRESHADAS.empleado ( 
	id_empleado BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	id_localidad BIGINT NOT NULL REFERENCES ESTRESHADAS.localidad(id_localidad),
	id_local BIGINT NOT NULL REFERENCES ESTRESHADAS.local(id_local),
	dni_empleado varchar(255) NULL,
	fec_nac_empleado datetime2(6) NULL,
	fec_ingr_empleado datetime2(6) NULL,
	puesto_empleado varchar(255) NULL,
	nom_empleado varchar(255) NULL,
	ape_empleado varchar(255) NULL,
	domc_empleado varchar(255) NULL,
	tell_empleado varchar(255) NULL,
	email_empleado varchar(255) NULL
)

CREATE TABLE ESTRESHADAS.compra ( 
    id_compra BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_empleado BIGINT NOT NULL REFERENCES ESTRESHADAS.empleado(id_empleado),
    id_proveedor BIGINT NOT NULL REFERENCES ESTRESHADAS.proveedor(id_proveedor),
    nro_compra int NULL,
    total_compra numeric(38,2) NULL,
    fecha_compra datetime2(6) NULL
)

create table ESTRESHADAS.forma_pago ( 
	id_forma_pago BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	dscr_forma_pago varchar(255) NULL
)

create table ESTRESHADAS.venta ( 
    id_venta BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_empleado BIGINT NOT NULL REFERENCES ESTRESHADAS.empleado(id_empleado),
    id_cliente BIGINT NOT NULL REFERENCES ESTRESHADAS.cliente(id_cliente),
    id_forma_pago BIGINT NOT NULL REFERENCES ESTRESHADAS.forma_pago(id_forma_pago),
    nro_venta int NULL,
    fecha_venta datetime2(6) NULL,
    total_venta numeric(38,2) NULL
)

create table ESTRESHADAS.marca ( 
	id_marca BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	dscr_marca varchar(255) NULL
)

create table ESTRESHADAS.tipo_producto ( 
	id_tipo_producto BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	dscr_tipo_producto varchar(255) NULL
)

create table ESTRESHADAS.producto ( 
	id_producto BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	id_marca BIGINT NOT NULL REFERENCES ESTRESHADAS.marca(id_marca),
	id_tipo_producto BIGINT NOT NULL REFERENCES ESTRESHADAS.tipo_producto(id_tipo_producto),
	cod_producto varchar(255) NULL,
	nom_producto varchar(255) NULL,
	dscr_producto varchar(255) NULL,
	prec_producto numeric(38,2) NULL
)

CREATE TABLE ESTRESHADAS.detalle_compra ( 
    id_det_compra BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_compra BIGINT NOT NULL REFERENCES ESTRESHADAS.compra(id_compra),
    id_producto BIGINT NOT NULL REFERENCES ESTRESHADAS.producto(id_producto),
    cant_det_compra int NULL,
    precio_unitario numeric(38,2) NULL,
    subtotal_det_compra numeric(38,2) NULL
)

create table ESTRESHADAS.detalle_venta ( 
    id_det_venta BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_venta BIGINT NOT NULL REFERENCES ESTRESHADAS.venta(id_venta),
    id_producto BIGINT NOT NULL REFERENCES ESTRESHADAS.producto(id_producto),
    cant_det_venta int NULL,
    precio_unitario numeric(38,2) NULL,
    subtot_det_venta numeric(38,2) NULL
)

CREATE TABLE ESTRESHADAS.estado_bicicleta ( 
    id_est_bicicleta BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    desc_est_bici VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.estado_alquiler ( 
    id_est_alquiler BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    desc_est_alquiler VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.categoria_bicicleta ( 
    id_cat_bicicleta BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    dscr_cat_bici VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.modelo ( 
    id_modelo BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_cat_bicicleta BIGINT NOT NULL REFERENCES ESTRESHADAS.categoria_bicicleta(id_cat_bicicleta),
    nom_modelo VARCHAR(255) NULL,
    rodado_modelo VARCHAR(255) NULL,
    cuadro_modelo VARCHAR(255) NULL,
    color_modelo VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.categoria_accesorio ( 
    id_cat_accesorio BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    dscr_cat_accesorio VARCHAR(255) NULL
)

CREATE TABLE ESTRESHADAS.accesorio ( 
    id_producto BIGINT NOT NULL PRIMARY KEY REFERENCES ESTRESHADAS.producto(id_producto),
    id_cat_accesorio BIGINT NOT NULL REFERENCES ESTRESHADAS.categoria_accesorio(id_cat_accesorio),
    talle_accesorio VARCHAR(255) NULL,
    color_accesorio VARCHAR(255) NULL
);

CREATE TABLE ESTRESHADAS.bicicleta_venta ( 
    id_producto BIGINT NOT NULL PRIMARY KEY REFERENCES ESTRESHADAS.producto(id_producto),
    id_modelo BIGINT NOT NULL REFERENCES ESTRESHADAS.modelo(id_modelo),
    meses_garantia int NULL
);

CREATE TABLE ESTRESHADAS.bicicleta_alquiler ( 
    id_bici_alquiler BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nro_serie_bici_alquiler VARCHAR(255) NULL,
    id_marca BIGINT NOT NULL REFERENCES ESTRESHADAS.marca(id_marca),
    id_modelo BIGINT NOT NULL REFERENCES ESTRESHADAS.modelo(id_modelo),
	id_local BIGINT NOT NULL REFERENCES ESTRESHADAS.local(id_local),
	id_est_bicicleta BIGINT NOT NULL REFERENCES ESTRESHADAS.estado_bicicleta(id_est_bicicleta),
    precio_hora numeric(38,2) NULL,
    precio_dia numeric(38,2) NULL
)

CREATE TABLE ESTRESHADAS.alquiler ( 
    id_alquiler BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_empleado BIGINT NOT NULL REFERENCES ESTRESHADAS.empleado(id_empleado),
    id_cliente BIGINT NOT NULL REFERENCES ESTRESHADAS.cliente(id_cliente),
    id_bici_alquiler BIGINT NOT NULL REFERENCES ESTRESHADAS.bicicleta_alquiler(id_bici_alquiler),
	id_forma_pago BIGINT NOT NULL REFERENCES ESTRESHADAS.forma_pago(id_forma_pago),
	id_est_alquiler BIGINT NOT NULL REFERENCES ESTRESHADAS.estado_alquiler(id_est_alquiler),
    fec_init datetime2(6) NULL,
    fec_devolucion datetime2(6) NULL,
    fec_real_devolucion datetime2(6) NULL,
    nro_alquiler int NULL,
    importe_alquiler NUMERIC(38,2) NULL
)

create table ESTRESHADAS.estado_reparacion ( 
    id_est_reparacion BIGINT IDENTITY(1,1) PRIMARY KEY,
    desc_est_reparacion varchar(255) NULL
)

create table ESTRESHADAS.reparacion ( 
    id_reparacion BIGINT IDENTITY(1,1) PRIMARY KEY,
    id_cliente BIGINT NOT NULL REFERENCES ESTRESHADAS.cliente(id_cliente),
    id_empleado BIGINT NOT NULL REFERENCES ESTRESHADAS.empleado(id_empleado),
    id_modelo BIGINT NOT NULL REFERENCES ESTRESHADAS.modelo(id_modelo),
    id_est_reparacion BIGINT NOT NULL REFERENCES ESTRESHADAS.estado_reparacion(id_est_reparacion),
    nro_reparacion int NULL,
    nro_serie_bici_cli varchar(255) NULL,
    fecha_ingreso datetime2(6) NULL,
    fecha_entrega_estm datetime2(6) NULL,
    fecha_entrega_real datetime2(6) NULL,
    diagnostico varchar(255) NULL,
    precio_mano_obra numeric(38,2) NULL,
    precio_repuestos numeric(38,2) NULL,
    precio_total numeric(38,2) NULL
)

create table ESTRESHADAS.categoria_repuesto ( 
    id_categoria BIGINT IDENTITY(1,1) PRIMARY KEY,
    desc_categoria varchar(255) NULL
)

create table ESTRESHADAS.Repuesto ( 
    id_repuesto BIGINT IDENTITY(1,1) PRIMARY KEY,
    id_categoria BIGINT NOT NULL REFERENCES ESTRESHADAS.categoria_repuesto(id_categoria),
    cod_repuesto varchar(255) NULL,
    precio_repuesto numeric(38,2) NULL,
    desc_repuesto varchar(255) NULL,
    compatibilidad varchar(255) NULL
)

create table ESTRESHADAS.detalle_reparacion ( 
    id_detReparacion BIGINT IDENTITY(1,1) PRIMARY KEY,
    id_reparacion BIGINT NOT NULL REFERENCES ESTRESHADAS.reparacion(id_Reparacion),
    id_repuesto BIGINT NOT NULL REFERENCES ESTRESHADAS.repuesto(id_repuesto),
    subtotal numeric(38,2) NULL,
    precio_unitario numeric(38,2) NULL,
    cantidad int NULL
)
GO


-- MIGRACIONES
CREATE PROCEDURE ESTRESHADAS.migracion_provincia
AS
BEGIN
    INSERT INTO ESTRESHADAS.provincia (nom_provincia)
    SELECT DISTINCT origen.nom_provincia -- asegura q la tabla resultante (origen) no tenga duplicados
    FROM (
        SELECT cliente_provincia AS nom_provincia FROM gd_esquema.Maestra
        UNION -- junta nombres de las columnas sin duplicar en 1 columna
        SELECT empleado_provincia FROM gd_esquema.Maestra
        UNION
        SELECT proveedor_provincia FROM gd_esquema.Maestra
        UNION
        SELECT local_provincia FROM gd_esquema.Maestra
    ) AS origen
    WHERE origen.nom_provincia IS NOT NULL; -- descartar registros null
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_localidad
AS
BEGIN
    INSERT INTO ESTRESHADAS.localidad (id_provincia, nom_localidad)
    SELECT P.id_provincia, origen.nom_localidad
    FROM (
    -- 2 prov distintas pueden tener 1 loc con el mismo nombre
        SELECT M.Cliente_Provincia AS nom_provincia, -- asi q junto en parejas (prov,loc)
               M.Cliente_Localidad AS nom_localidad
        FROM gd_esquema.Maestra M

        UNION -- elimina las parejas que sean idénticas
        SELECT M.Empleado_Provincia, M.Empleado_Localidad
        FROM gd_esquema.Maestra M

        UNION
        SELECT M.Proveedor_Provincia, M.Proveedor_Localidad
        FROM gd_esquema.Maestra M

        UNION
        SELECT M.Local_Provincia, M.Local_Localidad
        FROM gd_esquema.Maestra M
    ) AS origen
    INNER JOIN ESTRESHADAS.provincia P -- o.nom se transforma en o.id_prov si es igual a un p.nom
        ON P.nom_provincia = origen.nom_provincia
    WHERE origen.nom_localidad IS NOT NULL; -- no registramos nom_loc vacios
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_cliente
AS
BEGIN
    ;WITH PrimerRegistroCliente AS (
        SELECT
            M.*,
            ROW_NUMBER() OVER (
                PARTITION BY M.Cliente_Dni_Cliente
                ORDER BY M.Id
            ) AS rn
        FROM gd_esquema.Maestra M
        WHERE M.Cliente_Dni_Cliente IS NOT NULL
    )
    INSERT INTO ESTRESHADAS.Cliente (id_localidad, dni_cliente, fec_nac_cliente, nom_cliente, ape_cliente, dir_cliente, tel_cliente, email_cliente)
    SELECT
        L.id_localidad,
        M.Cliente_Dni_Cliente,
        M.Cliente_Fecha_Nacimiento_Cliente,
        M.Cliente_Nombre_Cliente,
        M.Cliente_Apellido_Cliente,
        M.Cliente_Direccion_Cliente,
        M.Cliente_Telefono_Cliente,
        M.Cliente_Email_Cliente
    FROM PrimerRegistroCliente M
    -- 1. Buscamos primero la provincia del cliente
    INNER JOIN ESTRESHADAS.provincia P
        ON P.nom_provincia = M.Cliente_Provincia
    -- 2. Buscamos la localidad asegurando que pertenezca a esa provincia específica
    INNER JOIN ESTRESHADAS.localidad L
        ON L.nom_localidad = M.Cliente_Localidad
            AND L.id_provincia = P.id_provincia
    WHERE M.rn = 1
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Cliente C_EXISTENTE
          WHERE C_EXISTENTE.dni_cliente = M.Cliente_Dni_Cliente
      );
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_local
AS
BEGIN
    INSERT INTO ESTRESHADAS.Local (id_localidad, nom_local, dir_local, tel_local, email_local)
    SELECT DISTINCT
        L.id_localidad,
        M.Local_Nombre_Local,
        M.Local_Direccion_Local,
        M.Local_Telefono_Local,
        M.Local_Email_Local
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.provincia P
        ON P.nom_provincia = M.Local_Provincia
    INNER JOIN ESTRESHADAS.localidad L
        ON L.nom_localidad = M.Local_Localidad
            AND L.id_provincia = P.id_provincia
    WHERE M.Local_Nombre_Local IS NOT NULL
      AND M.Local_Direccion_Local IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_empleado
AS
BEGIN
    ;WITH PrimeraOperacionEmpleado AS (
        SELECT
            M.*,
            ROW_NUMBER() OVER (
                PARTITION BY M.Empleado_Dni_Empleado
                ORDER BY M.Id
            ) AS rn
        FROM gd_esquema.Maestra M
        WHERE M.Empleado_Dni_Empleado IS NOT NULL
          AND (
              M.Venta_Nro_Venta IS NOT NULL
              OR M.Compra_Nro_Compra IS NOT NULL
              OR M.Reparacion_Nro_Reparacion IS NOT NULL
              OR M.Alquiler_Nro_Alquiler IS NOT NULL
          )
    )
    INSERT INTO ESTRESHADAS.empleado (id_localidad, id_local, dni_empleado, fec_nac_empleado,
        fec_ingr_empleado, puesto_empleado, nom_empleado, ape_empleado, domc_empleado, tell_empleado, email_empleado)
    SELECT DISTINCT
        L.id_localidad,
        LO.id_local,
        M.Empleado_Dni_Empleado,
        M.Empleado_Fecha_Nac_Empleado,
        M.Empleado_Fecha_Ingreso_Empleado,
        M.Empleado_Puesto_Empleado,
        M.Empleado_Nombre_Empleado,
        M.Empleado_Apellido_Empleado,
        M.Empleado_Domicilio_Empleado,
        M.Empleado_Telefono_Empleado,
        M.Empleado_Email_Empleado
    FROM PrimeraOperacionEmpleado M
    INNER JOIN ESTRESHADAS.provincia P
        ON P.nom_provincia = M.Empleado_Provincia
    INNER JOIN ESTRESHADAS.localidad L
        ON L.nom_localidad = M.Empleado_Localidad
            AND L.id_provincia = P.id_provincia
    INNER JOIN ESTRESHADAS.Local LO
        ON LO.nom_local = M.Local_Nombre_Local
        AND LO.dir_local = M.Local_Direccion_Local
    INNER JOIN ESTRESHADAS.localidad L_LOCAL
        ON L_LOCAL.id_localidad = LO.id_localidad
        AND L_LOCAL.nom_localidad = M.Local_Localidad
    INNER JOIN ESTRESHADAS.provincia P_LOCAL
        ON P_LOCAL.id_provincia = L_LOCAL.id_provincia
        AND P_LOCAL.nom_provincia = M.Local_Provincia
    WHERE M.rn = 1
      AND M.Empleado_Provincia IS NOT NULL
      AND M.Empleado_Localidad IS NOT NULL
      AND M.Local_Nombre_Local IS NOT NULL
      AND M.Local_Direccion_Local IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Empleado E_EXISTENTE
          WHERE E_EXISTENTE.dni_empleado = M.Empleado_Dni_Empleado
      );
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_proveedor
AS
BEGIN
    INSERT INTO ESTRESHADAS.Proveedor (id_localidad, cuit_proveedor, raz_soc_proveedor, dir_proveedor, tel_proveedor, email_proveedor)
    SELECT DISTINCT
        L.id_localidad,
        M.Proveedor_Cuit_Proveedor,
        M.Proveedor_Razon_Social_Proveedor,
        M.Proveedor_Direccion_Proveedor,
        M.Proveedor_Telefono_Proveedor,
        M.Proveedor_Email_Proveedor
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.provincia P
        ON P.nom_provincia = M.Proveedor_Provincia
    INNER JOIN ESTRESHADAS.localidad L
        ON L.nom_localidad = M.Proveedor_Localidad
            AND L.id_provincia = P.id_provincia
    WHERE M.Proveedor_Cuit_Proveedor IS NOT NULL
      AND M.Proveedor_Provincia IS NOT NULL
      AND M.Proveedor_Localidad IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_estado_reparacion
AS
BEGIN
    INSERT INTO ESTRESHADAS.Estado_Reparacion (desc_est_reparacion)
    SELECT DISTINCT M.Estado_Reparacion_Estado_Reparacion
    FROM gd_esquema.Maestra M
    WHERE M.Estado_Reparacion_Estado_Reparacion IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_reparacion
AS
BEGIN
    INSERT INTO ESTRESHADAS.Reparacion (id_cliente, id_empleado, id_modelo,
        id_est_reparacion, nro_reparacion, nro_serie_bici_cli, fecha_ingreso,
        fecha_entrega_estm, fecha_entrega_real, diagnostico,
        precio_mano_obra, precio_repuestos, precio_total)
    SELECT DISTINCT
        C.id_cliente,
        E.id_empleado,
        MO.id_modelo,
        EP.id_est_reparacion,
        M.Reparacion_Nro_Reparacion,
        M.Reparacion_Numero_Serie_Bici_Reparacion,
        M.Reparacion_Fecha_Ingreso_Reparacion,
        M.Reparacion_Fecha_Entrega_Estimada_Reparacion,
        M.Reparacion_Fecha_Entrega_Real_Reparacion,
        M.Reparacion_Diagnostico_Reparacion,
        M.Reparacion_Precio_Mano_Obra_Reparacion,
        M.Reparacion_Precio_Repuestos_Reparacion,
        M.Reparacion_Precio_Total_Reparacion
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Cliente C
        ON C.dni_cliente = M.Cliente_Dni_Cliente
    INNER JOIN ESTRESHADAS.Empleado E
        ON E.dni_empleado = M.Empleado_Dni_Empleado
    INNER JOIN ESTRESHADAS.Modelo MO
        ON (MO.nom_modelo = M.Modelo_Bicicleta_Modelo_Bicicleta)
        AND (MO.rodado_modelo = M.Modelo_Bicicleta_Rodado_Modelo_Bicicleta)
        AND (MO.cuadro_modelo = M.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta)
        AND (MO.color_modelo = M.Modelo_Bicicleta_Color_Modelo_Bicicleta)
    INNER JOIN ESTRESHADAS.Categoria_Bicicleta CB
        ON CB.id_cat_bicicleta = MO.id_cat_bicicleta
        AND (CB.dscr_cat_bici = M.Categoria_Bicicleta_Categoria_Bicicleta)
    INNER JOIN ESTRESHADAS.Estado_Reparacion EP
        ON (EP.desc_est_reparacion = M.Estado_Reparacion_Estado_Reparacion)
    WHERE M.Reparacion_Nro_Reparacion IS NOT NULL
      AND M.Cliente_Dni_Cliente IS NOT NULL
      AND M.Empleado_Dni_Empleado IS NOT NULL
      AND M.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL
      AND M.Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL
      AND M.Estado_Reparacion_Estado_Reparacion IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Reparacion R_EXISTENTE
          WHERE R_EXISTENTE.nro_reparacion = M.Reparacion_Nro_Reparacion
      );
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_categoria_repuesto
AS
BEGIN
    INSERT INTO ESTRESHADAS.Categoria_Repuesto (desc_categoria)
    SELECT DISTINCT M.Categoria_Repuestos_Categoria_Respuesto
    FROM gd_esquema.Maestra M
    WHERE M.Categoria_Repuestos_Categoria_Respuesto IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_repuesto
AS
BEGIN
    INSERT INTO ESTRESHADAS.Repuesto (id_categoria, cod_repuesto, precio_repuesto, desc_repuesto, compatibilidad)
    SELECT DISTINCT
        CR.id_categoria,
        M.Repuesto_Cod_Repuesto,
        M.Repuesto_Precio_Repuesto,
        M.Repuesto_Desc_Repuesto,
        M.Repuesto_Compatibilidad_Repuesto
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Categoria_Repuesto CR
        ON (CR.desc_categoria = M.Categoria_Repuestos_Categoria_Respuesto)
    WHERE M.Repuesto_Cod_Repuesto IS NOT NULL
      AND M.Categoria_Repuestos_Categoria_Respuesto IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_detalle_reparacion
AS
BEGIN
    ;WITH Origen AS (
        SELECT
            R.id_reparacion,
            REPU.id_repuesto,
            M.Detalle_Reparacion_Subtotal_Repuesto AS subtotal,
            M.Detalle_Reparacion_Precio_Unitario_Repuesto AS precio_unitario,
            M.Detalle_Reparacion_Cantidad_Repuesto AS cantidad,
            ROW_NUMBER() OVER (
                PARTITION BY R.id_reparacion, REPU.id_repuesto,
                    M.Detalle_Reparacion_Subtotal_Repuesto,
                    M.Detalle_Reparacion_Precio_Unitario_Repuesto,
                    M.Detalle_Reparacion_Cantidad_Repuesto
                ORDER BY M.Id
            ) AS ocurrencia
        FROM gd_esquema.Maestra M
        INNER JOIN ESTRESHADAS.Reparacion R
            ON R.nro_reparacion = M.Reparacion_Nro_Reparacion
        INNER JOIN ESTRESHADAS.Repuesto REPU
            ON REPU.cod_repuesto = M.Repuesto_Cod_Repuesto
        WHERE M.Reparacion_Nro_Reparacion IS NOT NULL
          AND M.Repuesto_Cod_Repuesto IS NOT NULL
    ), Existentes AS (
        SELECT id_reparacion, id_repuesto, subtotal, precio_unitario, cantidad, COUNT_BIG(*) AS cantidad_existente
        FROM ESTRESHADAS.Detalle_Reparacion
        GROUP BY id_reparacion, id_repuesto, subtotal, precio_unitario, cantidad
    )
    INSERT INTO ESTRESHADAS.Detalle_Reparacion (id_reparacion, id_repuesto, subtotal, precio_unitario, cantidad)
    SELECT O.id_reparacion, O.id_repuesto, O.subtotal, O.precio_unitario, O.cantidad
    FROM Origen O
    LEFT JOIN Existentes E
        ON E.id_reparacion = O.id_reparacion
        AND E.id_repuesto = O.id_repuesto
        AND (E.subtotal = O.subtotal OR (E.subtotal IS NULL AND O.subtotal IS NULL))
        AND (E.precio_unitario = O.precio_unitario OR (E.precio_unitario IS NULL AND O.precio_unitario IS NULL))
        AND (E.cantidad = O.cantidad OR (E.cantidad IS NULL AND O.cantidad IS NULL))
    WHERE O.ocurrencia > ISNULL(E.cantidad_existente, 0);
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_compra
AS
BEGIN
    INSERT INTO ESTRESHADAS.Compra (id_empleado, id_proveedor, nro_compra, total_compra, fecha_compra)
    SELECT DISTINCT
        E.id_empleado,
        P.id_proveedor,
        M.Compra_Nro_Compra,
        M.Compra_Total_Compra,
        M.Compra_Fecha_Compra
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Empleado E
        ON E.dni_empleado = M.Empleado_Dni_Empleado
    INNER JOIN ESTRESHADAS.Proveedor P
        ON P.cuit_proveedor = M.Proveedor_Cuit_Proveedor
    WHERE M.Compra_Nro_Compra IS NOT NULL
      AND M.Empleado_Dni_Empleado IS NOT NULL
      AND M.Proveedor_Cuit_Proveedor IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Compra C_EXISTENTE
          WHERE C_EXISTENTE.nro_compra = M.Compra_Nro_Compra
      );
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_detalle_compra
AS
BEGIN
    ;WITH Origen AS (
        SELECT
            C.id_compra,
            PR.id_producto,
            M.Detalle_Compra_Precio_Unitario_Prod_Compra AS precio_unitario,
            M.Detalle_Compra_Cantidad_Prod_Compra AS cantidad,
            M.Detalle_Compra_Precio_Unitario_Prod_Compra * M.Detalle_Compra_Cantidad_Prod_Compra AS subtotal,
            ROW_NUMBER() OVER (
                PARTITION BY C.id_compra, PR.id_producto,
                    M.Detalle_Compra_Precio_Unitario_Prod_Compra,
                    M.Detalle_Compra_Cantidad_Prod_Compra
                ORDER BY M.Id
            ) AS ocurrencia
        FROM gd_esquema.Maestra M
        INNER JOIN ESTRESHADAS.Compra C
            ON C.nro_compra = M.Compra_Nro_Compra
        INNER JOIN ESTRESHADAS.Producto PR
            ON PR.cod_producto = M.Producto_Cod_Producto
        WHERE M.Compra_Nro_Compra IS NOT NULL
          AND M.Producto_Cod_Producto IS NOT NULL
    ), Existentes AS (
        SELECT id_compra, id_producto, precio_unitario, cant_det_compra, subtotal_det_compra, COUNT_BIG(*) AS cantidad_existente
        FROM ESTRESHADAS.Detalle_Compra
        GROUP BY id_compra, id_producto, precio_unitario, cant_det_compra, subtotal_det_compra
    )
    INSERT INTO ESTRESHADAS.Detalle_Compra (id_compra, id_producto, precio_unitario, cant_det_compra, subtotal_det_compra)
    SELECT O.id_compra, O.id_producto, O.precio_unitario, O.cantidad, O.subtotal
    FROM Origen O
    LEFT JOIN Existentes E
        ON E.id_compra = O.id_compra
        AND E.id_producto = O.id_producto
        AND (E.precio_unitario = O.precio_unitario OR (E.precio_unitario IS NULL AND O.precio_unitario IS NULL))
        AND (E.cant_det_compra = O.cantidad OR (E.cant_det_compra IS NULL AND O.cantidad IS NULL))
        AND (E.subtotal_det_compra = O.subtotal OR (E.subtotal_det_compra IS NULL AND O.subtotal IS NULL))
    WHERE O.ocurrencia > ISNULL(E.cantidad_existente, 0);
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_estado_bicicleta
AS
BEGIN
    INSERT INTO ESTRESHADAS.Estado_Bicicleta (desc_est_bici)
    SELECT DISTINCT M.Estado_Bici_Alquiler_Estado_Bici_Alquiler
    FROM gd_esquema.Maestra M
    WHERE M.Estado_Bici_Alquiler_Estado_Bici_Alquiler IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_estado_alquiler
AS
BEGIN
    INSERT INTO ESTRESHADAS.Estado_Alquiler (desc_est_alquiler)
    SELECT DISTINCT M.Estado_Alquiler_Estado_Alquiler
    FROM gd_esquema.Maestra M
    WHERE M.Estado_Alquiler_Estado_Alquiler IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_marca
AS
BEGIN
    INSERT INTO ESTRESHADAS.Marca (dscr_marca)
    SELECT DISTINCT M.Marca_Marca
    FROM gd_esquema.Maestra M
    WHERE M.Marca_Marca IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_tipo_producto
AS
BEGIN
    INSERT INTO ESTRESHADAS.Tipo_Producto (dscr_tipo_producto)
    SELECT DISTINCT M.Tipo_Producto_Tipo_Producto
    FROM gd_esquema.Maestra M
    WHERE M.Tipo_Producto_Tipo_Producto IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_producto
AS
BEGIN
    INSERT INTO ESTRESHADAS.Producto (id_marca, id_tipo_producto, cod_producto, nom_producto, dscr_producto, prec_producto)
    SELECT DISTINCT
        MA.id_marca,
        TP.id_tipo_producto,
        M.Producto_Cod_Producto,
        M.Producto_Nombre_Producto,
        M.Producto_Descripcion_Producto,
        M.Producto_Precio_Venta_Producto
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Marca MA
        ON (MA.dscr_marca = M.Marca_Marca)
    INNER JOIN ESTRESHADAS.Tipo_Producto TP
        ON (TP.dscr_tipo_producto = M.Tipo_Producto_Tipo_Producto)
    WHERE M.Producto_Cod_Producto IS NOT NULL
      AND M.Marca_Marca IS NOT NULL
      AND M.Tipo_Producto_Tipo_Producto IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_categoria_accesorio
AS
BEGIN
    INSERT INTO ESTRESHADAS.Categoria_Accesorio (dscr_cat_accesorio)
    SELECT DISTINCT M.Categoria_Accesorios_Categoria_Accesorio
    FROM gd_esquema.Maestra M
    WHERE M.Categoria_Accesorios_Categoria_Accesorio IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_categoria_bicicleta
AS
BEGIN
    INSERT INTO ESTRESHADAS.Categoria_Bicicleta (dscr_cat_bici)
    SELECT DISTINCT M.Categoria_Bicicleta_Categoria_Bicicleta
    FROM gd_esquema.Maestra M
    WHERE M.Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_forma_pago
AS
BEGIN
    INSERT INTO ESTRESHADAS.forma_pago (dscr_forma_pago)
    SELECT DISTINCT M.Forma_Pago_Forma_Pago
    FROM gd_esquema.Maestra M
    WHERE M.Forma_Pago_Forma_Pago IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_venta
AS
BEGIN
    INSERT INTO ESTRESHADAS.Venta (
        id_empleado, id_cliente, id_forma_pago,
        nro_venta, fecha_venta, total_venta
    )
    SELECT DISTINCT
        E.id_empleado,
        C.id_cliente,
        FP.id_forma_pago,
        M.Venta_Nro_Venta,
        M.Venta_Fecha_Hora_Venta,
        M.Venta_Total_Venta
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Empleado E
        ON E.dni_empleado = M.Empleado_Dni_Empleado
    INNER JOIN ESTRESHADAS.Cliente C
        ON C.dni_cliente = M.Cliente_Dni_Cliente
    INNER JOIN ESTRESHADAS.Forma_Pago FP
        ON (FP.dscr_forma_pago = M.Forma_Pago_Forma_Pago)
    WHERE M.Venta_Nro_Venta IS NOT NULL
      AND M.Empleado_Dni_Empleado IS NOT NULL
      AND M.Cliente_Dni_Cliente IS NOT NULL
      AND M.Forma_Pago_Forma_Pago IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Venta V_EXISTENTE
          WHERE V_EXISTENTE.nro_venta = M.Venta_Nro_Venta
      );
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_det_venta
AS
BEGIN
    ;WITH Origen AS (
        SELECT
            V.id_venta,
            P.id_producto,
            M.Detalle_Venta_Cantidad_Prod_Venta AS cantidad,
            M.Detalle_Venta_Precio_Unitario_Prod_Venta AS precio_unitario,
            M.Detalle_Venta_Subtotal_Prod_Venta AS subtotal,
            ROW_NUMBER() OVER (
                PARTITION BY V.id_venta, P.id_producto,
                    M.Detalle_Venta_Cantidad_Prod_Venta,
                    M.Detalle_Venta_Precio_Unitario_Prod_Venta,
                    M.Detalle_Venta_Subtotal_Prod_Venta
                ORDER BY M.Id
            ) AS ocurrencia
        FROM gd_esquema.Maestra M
        INNER JOIN ESTRESHADAS.venta V
            ON V.nro_venta = M.Venta_Nro_Venta
        INNER JOIN ESTRESHADAS.producto P
            ON P.cod_producto = M.Producto_Cod_Producto
        WHERE M.Venta_Nro_Venta IS NOT NULL
          AND M.Producto_Cod_Producto IS NOT NULL
    ), Existentes AS (
        SELECT id_venta, id_producto, cant_det_venta, precio_unitario, subtot_det_venta, COUNT_BIG(*) AS cantidad_existente
        FROM ESTRESHADAS.Detalle_Venta
        GROUP BY id_venta, id_producto, cant_det_venta, precio_unitario, subtot_det_venta
    )
    INSERT INTO ESTRESHADAS.detalle_venta(
        id_venta, id_producto, cant_det_venta, precio_unitario, subtot_det_venta
    )
    SELECT O.id_venta, O.id_producto, O.cantidad, O.precio_unitario, O.subtotal
    FROM Origen O
    LEFT JOIN Existentes E
        ON E.id_venta = O.id_venta
        AND E.id_producto = O.id_producto
        AND (E.cant_det_venta = O.cantidad OR (E.cant_det_venta IS NULL AND O.cantidad IS NULL))
        AND (E.precio_unitario = O.precio_unitario OR (E.precio_unitario IS NULL AND O.precio_unitario IS NULL))
        AND (E.subtot_det_venta = O.subtotal OR (E.subtot_det_venta IS NULL AND O.subtotal IS NULL))
    WHERE O.ocurrencia > ISNULL(E.cantidad_existente, 0);
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_accesorio
AS
BEGIN
    INSERT INTO ESTRESHADAS.Accesorio (id_producto, id_cat_accesorio, talle_accesorio, color_accesorio)
    SELECT DISTINCT
        P.id_producto,
        CA.id_cat_accesorio,
        M.Accesorio_Talle_Accesorio,
        M.Accesorio_Color_Accesorio
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Producto P
        ON P.cod_producto = M.Producto_Cod_Producto
    INNER JOIN ESTRESHADAS.Tipo_Producto TP
        ON TP.id_tipo_producto = P.id_tipo_producto
        AND (TP.dscr_tipo_producto = M.Tipo_Producto_Tipo_Producto)
    INNER JOIN ESTRESHADAS.Categoria_Accesorio CA
        ON (CA.dscr_cat_accesorio = M.Categoria_Accesorios_Categoria_Accesorio)
    WHERE M.Producto_Cod_Producto IS NOT NULL
      AND M.Categoria_Accesorios_Categoria_Accesorio IS NOT NULL
      AND UPPER(LTRIM(RTRIM(TP.dscr_tipo_producto))) LIKE '%ACCESORIO%';
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_modelo
AS
BEGIN
    INSERT INTO ESTRESHADAS.Modelo (id_cat_bicicleta, nom_modelo, rodado_modelo, cuadro_modelo, color_modelo)
    SELECT DISTINCT
        CB.id_cat_bicicleta,
        M.Modelo_Bicicleta_Modelo_Bicicleta,
        M.Modelo_Bicicleta_Rodado_Modelo_Bicicleta,
        M.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta,
        M.Modelo_Bicicleta_Color_Modelo_Bicicleta
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Categoria_Bicicleta CB
        ON (CB.dscr_cat_bici = M.Categoria_Bicicleta_Categoria_Bicicleta)
    WHERE M.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL
      AND M.Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_bicicleta_venta
AS
BEGIN
    INSERT INTO ESTRESHADAS.bicicleta_venta (id_producto, id_modelo, meses_garantia)
    SELECT DISTINCT
        P.id_producto,
        MO.id_modelo,
        M.Bicicleta_Venta_Meses_Garantia_Bici_Venta
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Producto P
        ON P.cod_producto = M.Producto_Cod_Producto
    INNER JOIN ESTRESHADAS.Tipo_Producto TP
        ON TP.id_tipo_producto = P.id_tipo_producto
        AND (TP.dscr_tipo_producto = M.Tipo_Producto_Tipo_Producto)
    INNER JOIN ESTRESHADAS.modelo MO
        ON MO.nom_modelo = M.Modelo_Bicicleta_Modelo_Bicicleta
        AND (MO.rodado_modelo = M.Modelo_Bicicleta_Rodado_Modelo_Bicicleta)
        AND (MO.cuadro_modelo = M.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta)
        AND (MO.color_modelo = M.Modelo_Bicicleta_Color_Modelo_Bicicleta)
    INNER JOIN ESTRESHADAS.Categoria_Bicicleta CB
        ON CB.id_cat_bicicleta = MO.id_cat_bicicleta
        AND (CB.dscr_cat_bici = M.Categoria_Bicicleta_Categoria_Bicicleta)
    WHERE M.Producto_Cod_Producto IS NOT NULL
      AND M.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL
      AND M.Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL
      AND UPPER(LTRIM(RTRIM(TP.dscr_tipo_producto))) LIKE '%BICI%';
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_bicicleta_alquiler
AS
BEGIN
    INSERT INTO ESTRESHADAS.Bicicleta_Alquiler (nro_serie_bici_alquiler, id_marca, id_modelo, id_local, id_est_bicicleta, precio_hora, precio_dia)
    SELECT DISTINCT
        M.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler,
        MA.id_marca,
        MO.id_modelo,
        L.id_local,
        EB.id_est_bicicleta,
        M.Bicicleta_Alquiler_Precio_Bici_Alquiler_Hora,
        M.Bicicleta_Alquiler_Precio_Bici_Alquiler_Dia
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Marca MA
        ON MA.dscr_marca = M.Marca_Marca
    INNER JOIN ESTRESHADAS.Modelo MO
        ON MO.nom_modelo = M.Modelo_Bicicleta_Modelo_Bicicleta
        AND (MO.rodado_modelo = M.Modelo_Bicicleta_Rodado_Modelo_Bicicleta)
        AND (MO.cuadro_modelo = M.Modelo_Bicicleta_Cuadro_Modelo_Bicicleta)
        AND (MO.color_modelo = M.Modelo_Bicicleta_Color_Modelo_Bicicleta)
    INNER JOIN ESTRESHADAS.Categoria_Bicicleta CB
        ON CB.id_cat_bicicleta = MO.id_cat_bicicleta
        AND (CB.dscr_cat_bici = M.Categoria_Bicicleta_Categoria_Bicicleta)
    INNER JOIN ESTRESHADAS.Local L
        ON L.nom_local = M.Local_Nombre_Local
    INNER JOIN ESTRESHADAS.Localidad LOC
        ON LOC.id_localidad = L.id_localidad
        AND (LOC.nom_localidad = M.Local_Localidad)
    INNER JOIN ESTRESHADAS.Provincia PROV
        ON PROV.id_provincia = LOC.id_provincia
        AND (PROV.nom_provincia = M.Local_Provincia)
    INNER JOIN ESTRESHADAS.Estado_Bicicleta EB
        ON EB.desc_est_bici = M.Estado_Bici_Alquiler_Estado_Bici_Alquiler
    WHERE M.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler IS NOT NULL
      AND M.Marca_Marca IS NOT NULL
      AND M.Modelo_Bicicleta_Modelo_Bicicleta IS NOT NULL
      AND M.Categoria_Bicicleta_Categoria_Bicicleta IS NOT NULL
      AND M.Local_Nombre_Local IS NOT NULL
      AND M.Local_Localidad IS NOT NULL
      AND M.Local_Provincia IS NOT NULL
      AND M.Estado_Bici_Alquiler_Estado_Bici_Alquiler IS NOT NULL;
END;
GO

CREATE PROCEDURE ESTRESHADAS.migracion_alquiler
AS
BEGIN
    INSERT INTO ESTRESHADAS.Alquiler (id_empleado, id_cliente, id_bici_alquiler, id_forma_pago, id_est_alquiler, fec_init, fec_devolucion, fec_real_devolucion, importe_alquiler, nro_alquiler)
    SELECT DISTINCT
        E.id_empleado,
        C.id_cliente,
        BA.id_bici_alquiler,
        FP.id_forma_pago,
        EA.id_est_alquiler,
        M.Alquiler_Fecha_Inicio_Alquiler,
        M.Alquiler_Fecha_Fin_Pactada_Alquiler,
        M.Alquiler_Fecha_Devolucion_Real_Alquiler,
        M.Alquiler_Importe_Total_Alquiler,
        M.Alquiler_Nro_Alquiler
    FROM gd_esquema.Maestra M
    INNER JOIN ESTRESHADAS.Empleado E
        ON E.dni_empleado = M.Empleado_Dni_Empleado
    INNER JOIN ESTRESHADAS.Cliente C
        ON C.dni_cliente = M.Cliente_Dni_Cliente
    INNER JOIN ESTRESHADAS.Bicicleta_Alquiler BA
        ON BA.nro_serie_bici_alquiler = M.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler
    INNER JOIN ESTRESHADAS.Forma_Pago FP
        ON FP.dscr_forma_pago = M.Forma_Pago_Forma_Pago
    INNER JOIN ESTRESHADAS.Estado_Alquiler EA
        ON EA.desc_est_alquiler = M.Estado_Alquiler_Estado_Alquiler
    WHERE M.Alquiler_Nro_Alquiler IS NOT NULL
      AND M.Empleado_Dni_Empleado IS NOT NULL
      AND M.Cliente_Dni_Cliente IS NOT NULL
      AND M.Bicicleta_Alquiler_Nro_Serie_Bici_Alquiler IS NOT NULL
      AND M.Forma_Pago_Forma_Pago IS NOT NULL
      AND M.Estado_Alquiler_Estado_Alquiler IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM ESTRESHADAS.Alquiler A_EXISTENTE
          WHERE A_EXISTENTE.nro_alquiler = M.Alquiler_Nro_Alquiler
      );
END;
GO

-- EJECUCION DE MIGRACIONES (ejecutar una sola vez)
EXEC ESTRESHADAS.migracion_provincia;
EXEC ESTRESHADAS.migracion_localidad;
EXEC ESTRESHADAS.migracion_local;
EXEC ESTRESHADAS.migracion_cliente;
EXEC ESTRESHADAS.migracion_empleado;
EXEC ESTRESHADAS.migracion_proveedor;
EXEC ESTRESHADAS.migracion_marca;
EXEC ESTRESHADAS.migracion_tipo_producto;
EXEC ESTRESHADAS.migracion_categoria_accesorio;
EXEC ESTRESHADAS.migracion_categoria_bicicleta;
EXEC ESTRESHADAS.migracion_forma_pago;
EXEC ESTRESHADAS.migracion_estado_bicicleta;
EXEC ESTRESHADAS.migracion_estado_alquiler;
EXEC ESTRESHADAS.migracion_estado_reparacion;
EXEC ESTRESHADAS.migracion_producto;
EXEC ESTRESHADAS.migracion_modelo;
EXEC ESTRESHADAS.migracion_accesorio;
EXEC ESTRESHADAS.migracion_bicicleta_venta;
EXEC ESTRESHADAS.migracion_bicicleta_alquiler;
EXEC ESTRESHADAS.migracion_compra;
EXEC ESTRESHADAS.migracion_detalle_compra;
EXEC ESTRESHADAS.migracion_venta;
EXEC ESTRESHADAS.migracion_det_venta;
EXEC ESTRESHADAS.migracion_categoria_repuesto;
EXEC ESTRESHADAS.migracion_repuesto;
EXEC ESTRESHADAS.migracion_reparacion;
EXEC ESTRESHADAS.migracion_detalle_reparacion;
EXEC ESTRESHADAS.migracion_alquiler;
GO
