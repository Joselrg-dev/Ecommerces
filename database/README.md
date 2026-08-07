# Base de datos local

Este directorio contiene el script para reconstruir la base de datos SQL Server que usa la aplicación en un entorno local.

## Requisitos

- SQL Server Express o SQL Server LocalDB.
- `sqlcmd` disponible en la terminal.

## Crear o recrear la base de datos

Desde la raíz del repositorio ejecuta:

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -E -i database\ecommerce_local.sql
```

El script crea la base `ecommerceDB`, el esquema `sr`, las tablas usadas por Entity Framework, los procedimientos almacenados invocados por los repositorios y datos semilla mínimos para iniciar sesión y probar listados.

## Cadena de conexión local sugerida

Configura la variable de entorno `ECOMMERCE_DB_CONNECTION` antes de levantar la aplicación:

```powershell
$env:ECOMMERCE_DB_CONNECTION = "Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=ecommerceDB;Integrated Security=True;MultipleActiveResultSets=True;App=EntityFramework"
```

Credenciales semilla para pruebas locales:

- Empleado: `admin@local.test` / `admin123`
- Cliente: `cliente@local.test` / `cliente123`
