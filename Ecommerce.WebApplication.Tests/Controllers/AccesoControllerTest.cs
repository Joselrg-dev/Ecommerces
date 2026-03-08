using Ecommerce.WebApplication.Controllers;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System.Web.Mvc;

namespace Ecommerce.WebApplication.Tests.Controllers
{
    [TestClass]
    public class AccesoControllerTest
    {
        [TestMethod]
        public void Index_Get_DebeRetornarVista()
        {
            var controller = new AccesoController();

            var result = controller.Index() as ViewResult;

            Assert.IsNotNull(result);
        }

        [TestMethod]
        public void CambiarClave_Post_IdInvalido_DebeRetornarVistaConError()
        {
            var controller = new AccesoController();

            var result = controller.CambiarClave("abc", "actual", "nueva12345", "nueva12345") as ViewResult;

            Assert.IsNotNull(result);
            Assert.AreEqual("El Id de empleado no es válido.", controller.ViewBag.Error);
        }
    }
}
