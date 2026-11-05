Imports Dapper

' Llenado de combos comunes del modulo IG (cuentas contables y cajas)
Public Class IgCombos

    ' Cuentas contables activas que aceptan movimiento. tipo = "" (todas) o p.ej. "ACTIVO"
    Public Shared Sub CuentasContables(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                                       ByVal textoVacio As String, Optional ByVal tipo As String = "")
        ddl.Items.Clear()
        ddl.Items.Add(New System.Web.UI.WebControls.ListItem(textoVacio, "0"))
        Using db = DbConnectionFactory.CrearConexion()
            Dim lista = db.Query(Of dtoIgCuentaContable)("EXEC spIgCuentasContables_List @IdCompania",
                                                          New With {.IdCompania = idCompania}).ToList()
            For Each c In lista
                If c.Estado.Trim() = "A" AndAlso c.AceptaMovimiento AndAlso (tipo = "" OrElse c.TipoCuenta = tipo) Then
                    ddl.Items.Add(New System.Web.UI.WebControls.ListItem(c.Codigo & " - " & c.Nombre, c.IdCuentaContable.ToString()))
                End If
            Next
        End Using
    End Sub

    ' Cuentas bancarias de la compania ("Banco - Descripcion (No) MON")
    Public Shared Sub CuentasBancarias(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                                       ByVal textoVacio As String)
        ddl.Items.Clear()
        ddl.Items.Add(New System.Web.UI.WebControls.ListItem(textoVacio, "0"))
        Using db = DbConnectionFactory.CrearConexion()
            Dim lista = db.Query(Of dtoIgCuentaCombo)(
                "SELECT c.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda, c.Estado " &
                "FROM IgCuentas c INNER JOIN IgBancos b ON b.IdBanco = c.IdBanco " &
                "WHERE c.IdCompania = @IdCompania ORDER BY b.Nombre, c.NumCuenta",
                New With {.IdCompania = idCompania}).ToList()
            For Each c In lista
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(
                    c.NombreBanco & " - " & c.DescCuenta & " (" & c.NumCuenta & ") " & c.Moneda, c.IdCuenta.ToString()))
            Next
        End Using
    End Sub

    ' Cajas activas
    Public Shared Sub Cajas(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                            ByVal textoVacio As String, Optional ByVal soloActivas As Boolean = True)
        ddl.Items.Clear()
        ddl.Items.Add(New System.Web.UI.WebControls.ListItem(textoVacio, "0"))
        Using db = DbConnectionFactory.CrearConexion()
            Dim lista = db.Query(Of dtoIgCaja)("EXEC spIgCajas_List @IdCompania", New With {.IdCompania = idCompania}).ToList()
            For Each c In lista
                If Not soloActivas OrElse c.Estado.Trim() = "A" Then
                    ddl.Items.Add(New System.Web.UI.WebControls.ListItem(c.Nombre & " (" & c.Moneda & ")", c.IdCaja.ToString()))
                End If
            Next
        End Using
    End Sub

    Private Shared Sub Vaciar(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal textoVacio As String)
        ddl.Items.Clear()
        If textoVacio IsNot Nothing Then ddl.Items.Add(New System.Web.UI.WebControls.ListItem(textoVacio, "0"))
    End Sub

    ' Tipos de operacion (Ingresos / Gastos)
    Public Shared Sub TiposOperaciones(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal textoVacio As String)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each t In db.Query(Of dtoIgTipoSimple)("EXEC spIgTiposOperaciones_List").ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(t.Descripcion, t.Id.ToString()))
            Next
        End Using
    End Sub

    ' Tipos de cuenta activos (+ el actual aunque este inactivo)
    Public Shared Sub TiposCuentas(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal textoVacio As String,
                                   Optional ByVal idActual As Integer = 0)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each t In db.Query(Of dtoIgItem)("EXEC spIgTiposCuentas_Combo @IdActual", New With {.IdActual = idActual}).ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(t.Descripcion, t.Id.ToString()))
            Next
        End Using
    End Sub

    ' Tipos de documento activos; el valor del item es el CODIGO (DP, CK...) que reciben los SP de operaciones
    Public Shared Sub TiposDocumentos(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal textoVacio As String,
                                      Optional ByVal idActual As Integer = 0)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each t In db.Query(Of dtoIgTipoDocumento)("EXEC spIgTiposDocumentos_Combo @IdActual", New With {.IdActual = idActual}).ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(t.Descripcion, t.IdTipDoc.Trim()))
            Next
        End Using
    End Sub

    ' Grupos activos de la compania (+ el actual aunque este inactivo)
    Public Shared Sub Grupos(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                             ByVal textoVacio As String, Optional ByVal idGrupoActual As Integer = 0)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each g In db.Query(Of dtoIgGrupo)("EXEC spIgGrupos_Combo @IdCompania, @IdGrupoActual",
                                                   New With {.IdCompania = idCompania, .IdGrupoActual = idGrupoActual}).ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(g.Descripcion, g.IdGrupo.ToString()))
            Next
        End Using
    End Sub

    ' Conceptos activos de un origen (0 = todos) (+ el actual aunque este inactivo)
    Public Shared Sub Conceptos(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                                ByVal origen As Integer, ByVal textoVacio As String, Optional ByVal idActual As Integer = 0)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each c In db.Query(Of dtoIgConceptoItem)("EXEC spIgConceptos_Combo @IdCompania, @Origen, @IdActual",
                                                          New With {.IdCompania = idCompania, .Origen = origen, .IdActual = idActual}).ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(c.Descripcion, c.IdConcepto.ToString()))
            Next
        End Using
    End Sub

    ' Tipos de factura (los que alimentan conceptos de ingreso en la carga automatica)
    Public Shared Sub TiposFactura(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal textoVacio As String)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            For Each t In db.Query(Of dtoIgItem)("SELECT Id = IdCodigo, Descripcion = DescCodigo FROM viTipoFacturas ORDER BY IdCodigo").ToList()
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(t.Descripcion, t.Id.ToString()))
            Next
        End Using
    End Sub

    ' Cuentas bancarias activas (+ la actual aunque este inactiva)
    Public Shared Sub CuentasActivas(ByVal ddl As System.Web.UI.WebControls.DropDownList, ByVal idCompania As Integer,
                                     ByVal textoVacio As String, Optional ByVal idActual As Integer = 0)
        Vaciar(ddl, textoVacio)
        Using db = DbConnectionFactory.CrearConexion()
            Dim lista = db.Query(Of dtoIgCuentaCombo)(
                "SELECT c.IdCuenta, c.DescCuenta, c.NumCuenta, NombreBanco = b.Nombre, c.Moneda, c.Estado " &
                "FROM IgCuentas c INNER JOIN IgBancos b ON b.IdBanco = c.IdBanco " &
                "WHERE c.IdCompania = @IdCompania AND (c.IdEstado = 1 OR c.IdCuenta = @IdActual) ORDER BY b.Nombre, c.NumCuenta",
                New With {.IdCompania = idCompania, .IdActual = idActual}).ToList()
            For Each c In lista
                ddl.Items.Add(New System.Web.UI.WebControls.ListItem(
                    c.NombreBanco & " - " & c.DescCuenta & " (" & c.NumCuenta & ") " & c.Moneda & If(c.Estado.Trim() = "A", "", " [inactiva]"),
                    c.IdCuenta.ToString()))
            Next
        End Using
    End Sub

End Class
