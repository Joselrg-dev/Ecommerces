using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Ecommerce.CpCommons
{
    public class DbConnectionHelper
    {
        public static SqlConnection GetConnection()
        {
            var envConnectionString = Environment.GetEnvironmentVariable("ECOMMERCE_DB_CONNECTION");
            if (!string.IsNullOrWhiteSpace(envConnectionString))
                return new SqlConnection(envConnectionString);

            var configuredConnection = ConfigurationManager.ConnectionStrings["EcommerceDB"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(configuredConnection) || configuredConnection.Contains("__EcommerceDB_Connection__"))
                throw new ConfigurationErrorsException("No se encontró una cadena de conexión válida para EcommerceDB. Configure la variable de entorno ECOMMERCE_DB_CONNECTION o Web.config transformado por ambiente.");

            return new SqlConnection(configuredConnection);
        }
    }
}

