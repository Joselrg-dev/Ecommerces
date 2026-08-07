/*
    Script local para reconstruir la base de datos del proyecto Ecommerce.

    Uso sugerido con SQL Server Express/LocalDB:
      sqlcmd -S "(localdb)\\MSSQLLocalDB" -E -i database\\ecommerce_local.sql

    Cadena de conexión local sugerida para la aplicación:
      Data Source=(localdb)\\MSSQLLocalDB;Initial Catalog=ecommerceDB;Integrated Security=True;MultipleActiveResultSets=True;App=EntityFramework
*/

IF DB_ID(N'ecommerceDB') IS NULL
BEGIN
    CREATE DATABASE ecommerceDB;
END;
GO

USE ecommerceDB;
GO

IF SCHEMA_ID(N'sr') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA sr');
END;
GO

-- El script es reejecutable: elimina primero objetos dependientes y los vuelve a crear.
DROP PROCEDURE IF EXISTS dbo.sp_reporteVentas;
DROP PROCEDURE IF EXISTS dbo.sp_reporteDashboard;
DROP PROCEDURE IF EXISTS dbo.sp_eliminarProducto;
DROP PROCEDURE IF EXISTS dbo.sp_actualizarProducto;
DROP PROCEDURE IF EXISTS dbo.sp_registrarProducto;
DROP PROCEDURE IF EXISTS dbo.sp_eliminarEmpleado;
DROP PROCEDURE IF EXISTS dbo.sp_actualizarEmpleado;
DROP PROCEDURE IF EXISTS dbo.sp_registrarEmpleado;
DROP PROCEDURE IF EXISTS dbo.sp_eliminarCliente;
DROP PROCEDURE IF EXISTS dbo.sp_actualizarCliente;
DROP PROCEDURE IF EXISTS dbo.sp_registrarCliente;
DROP PROCEDURE IF EXISTS dbo.sp_eliminarCategoria;
DROP PROCEDURE IF EXISTS dbo.sp_actualizarCategoria;
DROP PROCEDURE IF EXISTS dbo.sp_registrarCategoria;
DROP PROCEDURE IF EXISTS dbo.sp_eliminarRol;
DROP PROCEDURE IF EXISTS dbo.sp_actualizarRol;
DROP PROCEDURE IF EXISTS dbo.sp_registrarRol;
GO

DROP TABLE IF EXISTS sr.DetalleFacturaVentas;
DROP TABLE IF EXISTS sr.FacturaVentas;
DROP TABLE IF EXISTS sr.Inventarios;
DROP TABLE IF EXISTS sr.Productos;
DROP TABLE IF EXISTS sr.Empleados;
DROP TABLE IF EXISTS sr.Clientes;
DROP TABLE IF EXISTS sr.Categorias;
DROP TABLE IF EXISTS sr.Roles;
GO

CREATE TABLE sr.Roles
(
    IdRol INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Roles PRIMARY KEY,
    NombreRol VARCHAR(50) NOT NULL,
    DescripcionRol TEXT NULL,
    Estado BIT NULL CONSTRAINT DF_Roles_Estado DEFAULT (1),
    FechaRegistro DATETIME NULL CONSTRAINT DF_Roles_FechaRegistro DEFAULT (GETDATE())
);

CREATE TABLE sr.Categorias
(
    IdCategoria INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categorias PRIMARY KEY,
    NombreCategoria VARCHAR(100) NOT NULL,
    DescripcionCategoria TEXT NULL,
    Estado BIT NULL CONSTRAINT DF_Categorias_Estado DEFAULT (1),
    FechaRegistro DATETIME NULL CONSTRAINT DF_Categorias_FechaRegistro DEFAULT (GETDATE())
);

CREATE TABLE sr.Clientes
(
    IdCliente INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Clientes PRIMARY KEY,
    NombreCliente VARCHAR(100) NOT NULL,
    Apellido1Cliente VARCHAR(100) NOT NULL,
    Apellido2Cliente VARCHAR(100) NULL,
    TelefonoCliente NVARCHAR(25) NULL,
    CorreoCliente VARCHAR(100) NULL,
    Clave VARCHAR(100) NULL,
    Estado BIT NULL CONSTRAINT DF_Clientes_Estado DEFAULT (1),
    Reestablecer BIT NULL CONSTRAINT DF_Clientes_Reestablecer DEFAULT (0),
    FechaRegistro DATETIME NULL CONSTRAINT DF_Clientes_FechaRegistro DEFAULT (GETDATE())
);

CREATE TABLE sr.Empleados
(
    IdEmpleado INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Empleados PRIMARY KEY,
    CodigoEmpleado VARCHAR(10) NOT NULL,
    NombreEmpleado VARCHAR(100) NOT NULL,
    Apellido1Empleado VARCHAR(100) NOT NULL,
    Apellido2Empleado VARCHAR(100) NULL,
    TelefonoEmpleado VARCHAR(25) NULL,
    DireccionEmpleado VARCHAR(255) NULL,
    CorreoEmpleado VARCHAR(100) NOT NULL,
    Clave VARCHAR(100) NULL,
    Estado BIT NULL CONSTRAINT DF_Empleados_Estado DEFAULT (1),
    Reestablecer BIT NULL CONSTRAINT DF_Empleados_Reestablecer DEFAULT (0),
    FechaRegistro DATETIME NULL CONSTRAINT DF_Empleados_FechaRegistro DEFAULT (GETDATE()),
    IdRol INT NULL,
    CONSTRAINT FK_Empleados_Roles FOREIGN KEY (IdRol) REFERENCES sr.Roles(IdRol)
);

CREATE TABLE sr.Productos
(
    IdProducto INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Productos PRIMARY KEY,
    CodigoProducto VARCHAR(10) NOT NULL,
    NombreProducto VARCHAR(100) NOT NULL,
    DescripcionProducto TEXT NULL,
    Cantidad INT NULL,
    Precio DECIMAL(10,2) NULL,
    ImagenUrl NVARCHAR(MAX) NULL,
    NombreImagen VARCHAR(100) NULL,
    Estado BIT NULL CONSTRAINT DF_Productos_Estado DEFAULT (1),
    FechaRegistro DATETIME NULL CONSTRAINT DF_Productos_FechaRegistro DEFAULT (GETDATE()),
    IdCategoria INT NULL,
    CONSTRAINT FK_Productos_Categorias FOREIGN KEY (IdCategoria) REFERENCES sr.Categorias(IdCategoria)
);

CREATE TABLE sr.Inventarios
(
    IdInventario INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Inventarios PRIMARY KEY,
    IdProducto INT NULL,
    CantidadProductos INT NULL,
    CONSTRAINT FK_Inventarios_Productos FOREIGN KEY (IdProducto) REFERENCES sr.Productos(IdProducto)
);

CREATE TABLE sr.FacturaVentas
(
    IdFacturaVenta INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FacturaVentas PRIMARY KEY,
    CodigoFactura VARCHAR(10) NOT NULL,
    TipoFactura VARCHAR(1) NULL,
    CantidadVentas INT NULL,
    PrecioVentas FLOAT NULL,
    DescripcionVentas TEXT NULL,
    FechaFacturaVentas DATE NULL,
    IdEmpleado INT NULL,
    IdCliente INT NULL,
    CONSTRAINT FK_FacturaVentas_Empleados FOREIGN KEY (IdEmpleado) REFERENCES sr.Empleados(IdEmpleado),
    CONSTRAINT FK_FacturaVentas_Clientes FOREIGN KEY (IdCliente) REFERENCES sr.Clientes(IdCliente)
);

CREATE TABLE sr.DetalleFacturaVentas
(
    IdDetalleVenta INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DetalleFacturaVentas PRIMARY KEY,
    IdFacturaVenta INT NULL,
    IdProducto INT NULL,
    Cantidad INT NULL,
    PrecioUnitario FLOAT NULL,
    DescuentoVentas FLOAT NULL,
    MontoTotalVentas FLOAT NULL,
    CONSTRAINT FK_DetalleFacturaVentas_FacturaVentas FOREIGN KEY (IdFacturaVenta) REFERENCES sr.FacturaVentas(IdFacturaVenta),
    CONSTRAINT FK_DetalleFacturaVentas_Productos FOREIGN KEY (IdProducto) REFERENCES sr.Productos(IdProducto)
);
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrarRol
    @NombreRol VARCHAR(50), @DescripcionRol VARCHAR(MAX) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO sr.Roles (NombreRol, DescripcionRol, Estado, FechaRegistro)
    VALUES (@NombreRol, @DescripcionRol, @Estado, GETDATE());
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarRol
    @IdRol INT, @NombreRol VARCHAR(50), @DescripcionRol VARCHAR(MAX) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Roles SET NombreRol = @NombreRol, DescripcionRol = @DescripcionRol, Estado = @Estado WHERE IdRol = @IdRol;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_eliminarRol @IdRol INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Roles SET Estado = 0 WHERE IdRol = @IdRol;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrarCategoria
    @NombreCategoria VARCHAR(100), @DescripcionCategoria VARCHAR(MAX) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO sr.Categorias (NombreCategoria, DescripcionCategoria, Estado, FechaRegistro)
    VALUES (@NombreCategoria, @DescripcionCategoria, @Estado, GETDATE());
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarCategoria
    @IdCategoria INT, @NombreCategoria VARCHAR(100), @DescripcionCategoria VARCHAR(MAX) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Categorias SET NombreCategoria = @NombreCategoria, DescripcionCategoria = @DescripcionCategoria, Estado = @Estado WHERE IdCategoria = @IdCategoria;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_eliminarCategoria @IdCategoria INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Categorias SET Estado = 0 WHERE IdCategoria = @IdCategoria;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrarCliente
    @NombreCliente VARCHAR(100), @Apellido1Cliente VARCHAR(100), @Apellido2Cliente VARCHAR(100) = NULL,
    @TelefonoCliente NVARCHAR(25) = NULL, @CorreoCliente VARCHAR(100) = NULL, @ClaveCliente VARCHAR(100) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO sr.Clientes (NombreCliente, Apellido1Cliente, Apellido2Cliente, TelefonoCliente, CorreoCliente, Clave, Estado, Reestablecer, FechaRegistro)
    VALUES (@NombreCliente, @Apellido1Cliente, @Apellido2Cliente, @TelefonoCliente, @CorreoCliente, @ClaveCliente, @Estado, 0, GETDATE());
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarCliente
    @IdCliente INT, @NombreCliente VARCHAR(100), @Apellido1Cliente VARCHAR(100), @Apellido2Cliente VARCHAR(100) = NULL,
    @TelefonoCliente NVARCHAR(25) = NULL, @CorreoCliente VARCHAR(100) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Clientes
    SET NombreCliente = @NombreCliente, Apellido1Cliente = @Apellido1Cliente, Apellido2Cliente = @Apellido2Cliente,
        TelefonoCliente = @TelefonoCliente, CorreoCliente = @CorreoCliente, Estado = @Estado
    WHERE IdCliente = @IdCliente;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_eliminarCliente @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Clientes SET Estado = 0 WHERE IdCliente = @IdCliente;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrarEmpleado
    @CodigoEmpleado VARCHAR(10), @NombreEmpleado VARCHAR(100), @Apellido1Empleado VARCHAR(100), @Apellido2Empleado VARCHAR(100) = NULL,
    @IdRol INT = NULL, @DireccionEmpleado VARCHAR(255) = NULL, @TelefonoEmpleado VARCHAR(25) = NULL,
    @CorreoEmpleado VARCHAR(100), @ClaveEmpleado VARCHAR(100) = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO sr.Empleados (CodigoEmpleado, NombreEmpleado, Apellido1Empleado, Apellido2Empleado, TelefonoEmpleado, DireccionEmpleado, CorreoEmpleado, Clave, Estado, Reestablecer, FechaRegistro, IdRol)
    VALUES (@CodigoEmpleado, @NombreEmpleado, @Apellido1Empleado, @Apellido2Empleado, @TelefonoEmpleado, @DireccionEmpleado, @CorreoEmpleado, @ClaveEmpleado, @Estado, 0, GETDATE(), @IdRol);
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarEmpleado
    @IdEmpleado INT, @CodigoEmpleado VARCHAR(10), @NombreEmpleado VARCHAR(100), @Apellido1Empleado VARCHAR(100), @Apellido2Empleado VARCHAR(100) = NULL,
    @DireccionEmpleado VARCHAR(255) = NULL, @TelefonoEmpleado VARCHAR(25) = NULL, @CorreoEmpleado VARCHAR(100), @IdRol INT = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Empleados
    SET CodigoEmpleado = @CodigoEmpleado, NombreEmpleado = @NombreEmpleado, Apellido1Empleado = @Apellido1Empleado,
        Apellido2Empleado = @Apellido2Empleado, DireccionEmpleado = @DireccionEmpleado, TelefonoEmpleado = @TelefonoEmpleado,
        CorreoEmpleado = @CorreoEmpleado, IdRol = @IdRol, Estado = @Estado
    WHERE IdEmpleado = @IdEmpleado;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_eliminarEmpleado @IdEmpleado INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Empleados SET Estado = 0 WHERE IdEmpleado = @IdEmpleado;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrarProducto
    @CodigoProducto VARCHAR(10), @NombreProducto VARCHAR(100), @DescripcionProducto VARCHAR(MAX) = NULL,
    @Cantidad INT = NULL, @Precio DECIMAL(10,2) = NULL, @IdCategoria INT = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO sr.Productos (CodigoProducto, NombreProducto, DescripcionProducto, Cantidad, Precio, IdCategoria, Estado, FechaRegistro)
    VALUES (@CodigoProducto, @NombreProducto, @DescripcionProducto, @Cantidad, @Precio, @IdCategoria, @Estado, GETDATE());
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarProducto
    @IdProducto INT, @CodigoProducto VARCHAR(10), @NombreProducto VARCHAR(100), @DescripcionProducto VARCHAR(MAX) = NULL,
    @Cantidad INT = NULL, @Precio DECIMAL(10,2) = NULL, @IdCategoria INT = NULL, @Estado BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Productos
    SET CodigoProducto = @CodigoProducto, NombreProducto = @NombreProducto, DescripcionProducto = @DescripcionProducto,
        Cantidad = @Cantidad, Precio = @Precio, IdCategoria = @IdCategoria, Estado = @Estado
    WHERE IdProducto = @IdProducto;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_eliminarProducto @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sr.Productos SET Estado = 0 WHERE IdProducto = @IdProducto;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_reporteDashboard
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(1) FROM sr.Clientes WHERE ISNULL(Estado, 1) = 1) AS TotalCliente,
        (SELECT COUNT(1) FROM sr.Productos WHERE ISNULL(Estado, 1) = 1) AS TotalProductos,
        (SELECT COUNT(1) FROM sr.FacturaVentas) AS TotalVentas;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_reporteVentas
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CONVERT(VARCHAR(10), fv.FechaFacturaVentas, 103) AS FechaVenta,
        fv.CodigoFactura,
        LTRIM(RTRIM(CONCAT(cl.NombreCliente, ' ', cl.Apellido1Cliente, ' ', ISNULL(cl.Apellido2Cliente, '')))) AS Cliente,
        pr.NombreProducto AS Producto,
        ISNULL(dfv.Cantidad, 0) AS Cantidad,
        CAST(ISNULL(dfv.PrecioUnitario, pr.Precio) AS DECIMAL(10,2)) AS Precio,
        CAST(ISNULL(dfv.MontoTotalVentas, ISNULL(dfv.Cantidad, 0) * ISNULL(dfv.PrecioUnitario, CONVERT(FLOAT, ISNULL(pr.Precio, 0)))) AS DECIMAL(10,2)) AS Total
    FROM sr.FacturaVentas fv
    INNER JOIN sr.Clientes cl ON cl.IdCliente = fv.IdCliente
    INNER JOIN sr.DetalleFacturaVentas dfv ON dfv.IdFacturaVenta = fv.IdFacturaVenta
    INNER JOIN sr.Productos pr ON pr.IdProducto = dfv.IdProducto
    ORDER BY fv.FechaFacturaVentas DESC, fv.CodigoFactura DESC;
END;
GO

INSERT INTO sr.Roles (NombreRol, DescripcionRol, Estado, FechaRegistro)
VALUES ('Administrador', 'Rol con acceso administrativo para trabajo local.', 1, GETDATE());

INSERT INTO sr.Categorias (NombreCategoria, DescripcionCategoria, Estado, FechaRegistro)
VALUES
    ('Electrónica', 'Productos electrónicos de ejemplo.', 1, GETDATE()),
    ('Accesorios', 'Accesorios de ejemplo para validar listados.', 1, GETDATE());

INSERT INTO sr.Empleados (CodigoEmpleado, NombreEmpleado, Apellido1Empleado, Apellido2Empleado, TelefonoEmpleado, DireccionEmpleado, CorreoEmpleado, Clave, Estado, Reestablecer, FechaRegistro, IdRol)
VALUES ('ADM001', 'Usuario', 'Administrador', NULL, '0000-0000', 'Local', 'admin@local.test', 'admin123', 1, 0, GETDATE(), 1);

INSERT INTO sr.Clientes (NombreCliente, Apellido1Cliente, Apellido2Cliente, TelefonoCliente, CorreoCliente, Clave, Estado, Reestablecer, FechaRegistro)
VALUES ('Cliente', 'Local', NULL, '8888-8888', 'cliente@local.test', 'cliente123', 1, 0, GETDATE());

INSERT INTO sr.Productos (CodigoProducto, NombreProducto, DescripcionProducto, Cantidad, Precio, Estado, FechaRegistro, IdCategoria)
VALUES
    ('PROD001', 'Laptop local', 'Producto de ejemplo para pruebas locales.', 10, 750.00, 1, GETDATE(), 1),
    ('PROD002', 'Mouse local', 'Accesorio de ejemplo para pruebas locales.', 25, 15.50, 1, GETDATE(), 2);

INSERT INTO sr.Inventarios (IdProducto, CantidadProductos)
VALUES (1, 10), (2, 25);
GO

PRINT 'Base de datos ecommerceDB creada y poblada para trabajo local.';
GO
