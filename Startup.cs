using Microsoft.Owin;
using Owin;

[assembly: OwinStartup(typeof(wfFacturacion.StartupOwin))]

namespace wfFacturacion
{
    public partial class StartupOwin
    {
        public void Configuration(IAppBuilder app)
        {
            //AuthStartup.ConfigureAuth(app);
        }
    }
}
