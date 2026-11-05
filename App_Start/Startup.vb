' Este archivo se movio a App_Code\Startup.Auth.vb (ver Startup.vb para el detalle).
' No agregar codigo aqui para evitar una definicion duplicada de la clase Startup.
Imports Microsoft.Owin
Imports Owin

<Assembly: OwinStartupAttribute(GetType(Startup))>

Partial Public Class Startup
    Public Sub Configuration(app As IAppBuilder)
        ConfigureAuth(app)
    End Sub
End Class
