using Ecommerce.CpDatos.Interfaces;
using Ecommerce.CpEntities.Models;
using Ecommerce.CpNegocio.Services;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System.Collections.Generic;

namespace Ecommerce.WebApplication.Tests.Services
{
    [TestClass]
    public class ClienteServiceTest
    {
        [TestMethod]
        public void Crear_ClienteValido_DebeInsertarYHashearClave()
        {
            var repo = new ClienteRepositorioFake { InsertarResultado = 10 };
            var service = new ClienteService(repo);
            var cliente = new Clientes
            {
                NombreCliente = "Ana",
                Apellido1Cliente = "Lopez",
                CorreoCliente = "ana@mail.com",
                Clave = "MiClave123",
                Estado = true
            };

            var resultado = service.Crear(cliente, out string mensaje);

            Assert.AreEqual(10, resultado);
            Assert.IsTrue(repo.InsertarFueLlamado);
            Assert.AreNotEqual("MiClave123", repo.ClienteInsertado.Clave);
            Assert.AreEqual(string.Empty, mensaje);
        }

        [TestMethod]
        public void Crear_ClienteInvalido_NoDebeInsertarYDebeRetornarMensaje()
        {
            var repo = new ClienteRepositorioFake { InsertarResultado = 99 };
            var service = new ClienteService(repo);
            var cliente = new Clientes
            {
                NombreCliente = "",
                Apellido1Cliente = "Lopez",
                CorreoCliente = "ana@mail.com",
                Clave = "MiClave123"
            };

            var resultado = service.Crear(cliente, out string mensaje);

            Assert.AreEqual(0, resultado);
            Assert.IsFalse(repo.InsertarFueLlamado);
            Assert.AreEqual("El campo nombre es requerido.", mensaje);
        }

        private class ClienteRepositorioFake : IClienteRepositorio
        {
            public int InsertarResultado { get; set; }
            public bool InsertarFueLlamado { get; private set; }
            public Clientes ClienteInsertado { get; private set; }

            public bool Actualizar(Clientes clientes, out string mensaje) { mensaje = string.Empty; return true; }
            public bool CambiarContraseña(int idCliente, string nuevaContra, out string mensaje) { mensaje = string.Empty; return true; }
            public bool Eliminar(int id, out string mensaje) { mensaje = string.Empty; return true; }
            public int Insertar(Clientes clientes, out string mensaje)
            {
                InsertarFueLlamado = true;
                ClienteInsertado = clientes;
                mensaje = string.Empty;
                return InsertarResultado;
            }
            public Clientes ObtenerPorId(int id) { return null; }
            public List<Clientes> ObtenerTodo() { return new List<Clientes>(); }
            public bool ReestablecerContraseña(int idCliente, string nuevaContra, out string mensaje) { mensaje = string.Empty; return true; }
        }
    }
}
