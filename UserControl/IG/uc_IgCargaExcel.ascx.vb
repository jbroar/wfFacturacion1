Imports Dapper
Imports System.Data
Imports System.Data.OleDb
Imports System.Globalization
Imports System.Text

' Fila leida del archivo (admitida o rechazada). Serializable para conservarla en ViewState entre
' PROCESAR y GUARDAR.
<Serializable>
Public Class IgCargaFila
    Public Property Linea As Integer
    Public Property Fecha As Date
    Public Property FechaTexto As String
    Public Property TipDoc As String
    Public Property Numero As Integer
    Public Property NumeroTexto As String
    Public Property IdCuenta As Integer
    Public Property NumCuenta As String
    Public Property IdConcepto As Integer
    Public Property Concepto As String
    Public Property Importe As Decimal
    Public Property ImporteTexto As String
    Public Property Beneficiario As String
    Public Property Nota As String
    Public Property Motivo As String
End Class

' Carga masiva de operaciones (depositos / cheques...) desde Excel o CSV. Lo usan cuatro pantallas
' (ig_CargarOpXLS, ig_CargarDep_Ck_XLS, ig_CargarChequesXLS e ig_Cons_IG) que solo cambian el titulo y los
' tipos de documento permitidos.
'
' - Las columnas se identifican por el NOMBRE del encabezado (antes eran posiciones fijas).
' - El concepto se busca por descripcion y la cuenta por numero (antes: ids de concepto y cuenta 216 fijos).
' - Todo se valida antes de guardar; las filas con problemas se rechazan con su motivo.
' - El guardado usa spIgOperaciones_Mant, que repite las reglas de negocio.
Partial Public Class uc_IgCargaExcel
    Inherits System.Web.UI.UserControl

    Private Const MAX_FILAS As Integer = 5000

#Region "Propiedades"

    Public Property Titulo As String
        Get
            Return CStr(If(ViewState("Titulo"), "CARGA DE OPERACIONES"))
        End Get
        Set(value As String)
            ViewState("Titulo") = value
        End Set
    End Property

    ' Codigos de tipo de documento admitidos, separados por coma ("DP,CK", "CK"). Vacio = cualquier tipo activo.
    Public Property TiposPermitidos As String
        Get
            Return CStr(If(ViewState("TiposPermitidos"), ""))
        End Get
        Set(value As String)
            ViewState("TiposPermitidos") = value
        End Set
    End Property

    Private Property Admitidas As List(Of IgCargaFila)
        Get
            Dim l = TryCast(ViewState("Admitidas"), List(Of IgCargaFila))
            Return If(l, New List(Of IgCargaFila))
        End Get
        Set(value As List(Of IgCargaFila))
            ViewState("Admitidas") = value
        End Set
    End Property

    Private Property Rechazadas As List(Of IgCargaFila)
        Get
            Dim l = TryCast(ViewState("Rechazadas"), List(Of IgCargaFila))
            Return If(l, New List(Of IgCargaFila))
        End Get
        Set(value As List(Of IgCargaFila))
            ViewState("Rechazadas") = value
        End Set
    End Property

#End Region

    Dim pCompania As Integer

    Private ReadOnly Property TipoFijo As String
        Get
            Dim t = TiposPermitidos.Split(","c).Select(Function(x) x.Trim().ToUpperInvariant()).Where(Function(x) x <> "").ToList()
            Return If(t.Count = 1, t(0), "")
        End Get
    End Property

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If (Class_Seccion.Compania > 0 And Class_Seccion.Compania < 9999) And Class_Seccion.IdUsuario > 0 Then
            pCompania = Class_Seccion.Compania
        Else
            Response.Redirect("~/Main.aspx")
        End If
        If Not Page.IsPostBack Then
            lblTitulo.Text = Titulo
            lblFormato.Text = If(TipoFijo = "", "Fecha, Tipo, [Numero], [Cuenta], Concepto, Importe, [Beneficiario], [Nota]",
                                 "Fecha, [Numero], [Cuenta], Concepto, Importe, [Beneficiario], [Nota]") &
                              "  (entre corchetes = opcional; el beneficiario es obligatorio en cheques; sin columna Cuenta se usa la cuenta por defecto)"
            Try
                IgCombos.CuentasActivas(ddlCuentaDefecto, pCompania, "-- Segun el archivo --")
            Catch ex As Exception
                lblMensaje.Text = "No se pudo cargar la lista de cuentas. (" & ex.Message & ")"
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As EventArgs) Handles Me.PreRender
        pnlMensaje.Visible = lblMensaje.Text <> Nothing
    End Sub

#Region "Utilidades de texto"

    ' Minusculas, sin acentos y solo letras/digitos: "N.o de Cuenta" -> "nodecuenta"
    Private Shared Function Norm(ByVal s As String) As String
        If s Is Nothing Then Return ""
        Dim d = s.Trim().ToLowerInvariant().Normalize(NormalizationForm.FormD)
        Dim sb As New StringBuilder()
        For Each c In d
            If CharUnicodeInfo.GetUnicodeCategory(c) <> UnicodeCategory.NonSpacingMark AndAlso Char.IsLetterOrDigit(c) Then sb.Append(c)
        Next
        Return sb.ToString()
    End Function

    Private Shared Function Txt(ByVal v As Object) As String
        If v Is Nothing OrElse IsDBNull(v) Then Return ""
        Return Convert.ToString(v, CultureInfo.InvariantCulture).Trim()
    End Function

    Private Shared Function ParseFecha(ByVal v As Object, ByRef f As Date) As Boolean
        If v Is Nothing OrElse IsDBNull(v) Then Return False
        If TypeOf v Is Date Then
            f = CDate(v).Date
            Return True
        End If
        Dim s As String = Txt(v)
        If s = "" Then Return False
        Dim serie As Double
        ' Fecha de Excel guardada como numero de serie
        If Double.TryParse(s, NumberStyles.Float, CultureInfo.InvariantCulture, serie) AndAlso serie > 20000 AndAlso serie < 80000 Then
            f = Date.FromOADate(serie).Date
            Return True
        End If
        Dim formatos = {"d/M/yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "d-M-yyyy", "dd-MM-yyyy", "yyyy/MM/dd", "d/M/yy",
                        "d/M/yyyy H:mm:ss", "d/M/yyyy HH:mm:ss", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd H:mm:ss"}
        If Date.TryParseExact(s, formatos, CultureInfo.InvariantCulture, DateTimeStyles.None, f) Then
            f = f.Date
            Return True
        End If
        Return False
    End Function

    Private Shared Function ParseImporte(ByVal v As Object, ByRef m As Decimal) As Boolean
        If v Is Nothing OrElse IsDBNull(v) Then Return False
        Dim s As String = Txt(v).Replace("$", "").Replace("RD", "").Replace(",", "").Replace(" ", "")
        Return Decimal.TryParse(s, NumberStyles.Number, CultureInfo.InvariantCulture, m)
    End Function

#End Region

#Region "Lectura del archivo"

    ' Linea CSV con comillas; delim = "," o ";"
    Private Shared Function PartirLineaCsv(ByVal linea As String, ByVal delim As Char) As List(Of String)
        Dim r As New List(Of String)
        Dim sb As New StringBuilder()
        Dim entreComillas As Boolean = False
        Dim i As Integer = 0
        While i < linea.Length
            Dim c As Char = linea(i)
            If entreComillas Then
                If c = """"c Then
                    If i + 1 < linea.Length AndAlso linea(i + 1) = """"c Then
                        sb.Append(""""c)
                        i += 1
                    Else
                        entreComillas = False
                    End If
                Else
                    sb.Append(c)
                End If
            ElseIf c = """"c Then
                entreComillas = True
            ElseIf c = delim Then
                r.Add(sb.ToString())
                sb.Clear()
            Else
                sb.Append(c)
            End If
            i += 1
        End While
        r.Add(sb.ToString())
        Return r
    End Function

    Private Shared Function LeerCsv(ByVal ruta As String) As DataTable
        Dim lineas = System.IO.File.ReadAllLines(ruta, Encoding.UTF8).Where(Function(l) l.Trim() <> "").ToList()
        If lineas.Count = 0 Then Throw New Exception("El archivo esta vacio.")
        Dim delim As Char = If(lineas(0).Split(";"c).Length > lineas(0).Split(","c).Length, ";"c, ","c)
        Dim dt As New DataTable()
        Dim cab = PartirLineaCsv(lineas(0), delim)
        For i As Integer = 0 To cab.Count - 1
            Dim nombre As String = cab(i).Trim()
            If nombre = "" OrElse dt.Columns.Contains(nombre) Then nombre = "Col" & i.ToString()
            dt.Columns.Add(nombre, GetType(String))
        Next
        For k As Integer = 1 To lineas.Count - 1
            Dim celdas = PartirLineaCsv(lineas(k), delim)
            Dim fila = dt.NewRow()
            For i As Integer = 0 To Math.Min(celdas.Count, dt.Columns.Count) - 1
                fila(i) = celdas(i).Trim()
            Next
            dt.Rows.Add(fila)
        Next
        Return dt
    End Function

    Private Shared Function LeerExcel(ByVal ruta As String, ByVal extension As String, ByVal hoja As String) As DataTable
        Dim props As String = If(extension = ".xls", "Excel 8.0", "Excel 12.0 Xml") & ";HDR=YES;IMEX=1"
        Dim cs As String = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & ruta & ";Extended Properties='" & props & "'"
        Using cn As New OleDbConnection(cs)
            cn.Open()
            Dim nombre As String
            If hoja.Trim() <> "" Then
                nombre = New String(hoja.Where(Function(c) Char.IsLetterOrDigit(c) OrElse c = " "c OrElse c = "_"c).ToArray()).Trim() & "$"
            Else
                Dim hojas = cn.GetOleDbSchemaTable(OleDbSchemaGuid.Tables, Nothing)
                Dim primera = hojas.Rows.Cast(Of DataRow)().
                    Select(Function(r) Convert.ToString(r("TABLE_NAME")).Trim("'"c)).
                    FirstOrDefault(Function(n) n.EndsWith("$") AndAlso Not n.Contains("FilterDatabase"))
                If primera Is Nothing Then Throw New Exception("El libro no tiene hojas.")
                nombre = primera
            End If
            Dim dt As New DataTable()
            Using da As New OleDbDataAdapter("SELECT * FROM [" & nombre & "]", cn)
                da.Fill(dt)
            End Using
            Return dt
        End Using
    End Function

#End Region

    ' Busca la columna cuyo encabezado normalizado coincida con alguno de los alias
    Private Shared Function Col(ByVal dt As DataTable, ByVal ParamArray alias_() As String) As Integer
        For i As Integer = 0 To dt.Columns.Count - 1
            If alias_.Contains(Norm(dt.Columns(i).ColumnName)) Then Return i
        Next
        Return -1
    End Function

    Private Shared Function ResolverTipo(ByVal token As String, ByVal tipos As List(Of dtoIgTipoDocumento)) As String
        Dim n As String = Norm(token)
        Select Case n
            Case "dp", "dep", "depo", "deposito", "depositos" : Return "DP"
            Case "ck", "chk", "cheque", "cheques", "cheq" : Return "CK"
        End Select
        Dim t = tipos.FirstOrDefault(Function(x) Norm(x.IdTipDoc) = n OrElse Norm(x.Descripcion) = n)
        Return If(t Is Nothing, "", t.IdTipDoc.Trim())
    End Function

    Protected Sub btnProcesar_Click(sender As Object, e As EventArgs) Handles btnProcesar.Click
        If Not fuArchivo.HasFile Then
            lblMensaje.Text = "Seleccione el archivo a cargar."
            Return
        End If
        Dim extension As String = System.IO.Path.GetExtension(fuArchivo.FileName).ToLowerInvariant()
        If extension <> ".xlsx" AndAlso extension <> ".xls" AndAlso extension <> ".csv" Then
            lblMensaje.Text = "Formato no admitido. Use .xlsx, .xls o .csv."
            Return
        End If

        Dim carpeta As String = Server.MapPath("~/App_Data/CargasIG")
        System.IO.Directory.CreateDirectory(carpeta)
        Dim ruta As String = System.IO.Path.Combine(carpeta, Guid.NewGuid().ToString("N") & extension)
        Dim tabla As DataTable
        Try
            fuArchivo.SaveAs(ruta)
            tabla = If(extension = ".csv", LeerCsv(ruta), LeerExcel(ruta, extension, tbHoja.Text))
        Catch ex As Exception
            lblMensaje.Text = "No se pudo leer el archivo: " & ex.Message &
                If(extension <> ".csv", " (Para .xlsx/.xls se requiere Microsoft Access Database Engine en el servidor; tambien puede usar .csv.)", "")
            Return
        Finally
            Try
                If System.IO.File.Exists(ruta) Then System.IO.File.Delete(ruta)
            Catch
                ' el archivo temporal no es critico
            End Try
        End Try

        If tabla.Rows.Count > MAX_FILAS Then
            lblMensaje.Text = "El archivo tiene mas de " & MAX_FILAS.ToString() & " filas; divida la carga."
            Return
        End If

        Try
            Validar(tabla)
        Catch ex As Exception
            lblMensaje.Text = ex.Message
        End Try
    End Sub

    Private Sub Validar(ByVal tabla As DataTable)
        Dim cFecha = Col(tabla, "fecha")
        Dim cTipo = Col(tabla, "tipo", "tipodoc", "tipodocumento", "documento")
        Dim cNumero = Col(tabla, "numero", "num", "nro", "no", "numerodocumento", "ndoc")
        Dim cCuenta = Col(tabla, "cuenta", "nocuenta", "numcuenta", "numerocuenta", "cuentabancaria")
        Dim cConcepto = Col(tabla, "concepto", "descripcionconcepto", "descripcion")
        Dim cImporte = Col(tabla, "importe", "monto", "valor")
        Dim cBenef = Col(tabla, "beneficiario", "nombre")
        Dim cNota = Col(tabla, "nota", "comentario", "observacion", "detalle")

        Dim faltan As New List(Of String)
        If cFecha < 0 Then faltan.Add("Fecha")
        If cConcepto < 0 Then faltan.Add("Concepto")
        If cImporte < 0 Then faltan.Add("Importe")
        If TipoFijo = "" AndAlso cTipo < 0 Then faltan.Add("Tipo")
        If faltan.Count > 0 Then
            lblMensaje.Text = "Faltan columnas obligatorias en el encabezado: " & String.Join(", ", faltan) & "."
            Return
        End If

        Dim cuentaDefecto As Integer = CInt(ddlCuentaDefecto.SelectedValue)
        If cCuenta < 0 AndAlso cuentaDefecto = 0 Then
            lblMensaje.Text = "El archivo no tiene columna Cuenta: seleccione la cuenta por defecto."
            Return
        End If

        Dim permitidos = TiposPermitidos.Split(","c).Select(Function(x) x.Trim().ToUpperInvariant()).Where(Function(x) x <> "").ToList()
        Dim adm As New List(Of IgCargaFila)
        Dim rech As New List(Of IgCargaFila)

        Using db = DbConnectionFactory.CrearConexion()
            Dim tipos = db.Query(Of dtoIgTipoDocumento)("EXEC spIgTiposDocumentos_List").Where(Function(t) t.Estado = 1).ToList()
            Dim cuentas = db.Query(Of dtoIgCuentasList)("EXEC spIgCuentas_List @IdCompania", New With {.IdCompania = pCompania}).
                Where(Function(c) c.Estado.Trim() = "A").ToList()
            Dim conceptos = db.Query(Of dtoIgConceptoItem)("EXEC spIgConceptos_list @IdCompania, 0", New With {.IdCompania = pCompania}).
                Where(Function(c) c.Estado = 1).ToList()
            Dim existentes As New HashSet(Of String)(db.Query("SELECT CuentaId, IdTipoDocumento, Numero FROM IgOperaciones WHERE IdCompania = @IdCompania",
                New With {.IdCompania = pCompania}).Select(Function(r) String.Format("{0}|{1}|{2}", r.CuentaId, r.IdTipoDocumento, r.Numero)))

            Dim linea As Integer = 1
            For Each fila As DataRow In tabla.Rows
                linea += 1
                If fila.ItemArray.All(Function(x) Txt(x) = "") Then Continue For

                Dim f As New IgCargaFila With {.Linea = linea, .Motivo = Nothing}
                f.FechaTexto = Txt(fila(cFecha))
                f.NumeroTexto = If(cNumero >= 0, Txt(fila(cNumero)), "")
                f.NumCuenta = If(cCuenta >= 0, Txt(fila(cCuenta)), "")
                f.Concepto = Txt(fila(cConcepto))
                f.ImporteTexto = Txt(fila(cImporte))
                f.Beneficiario = If(cBenef >= 0, Txt(fila(cBenef)), "")
                f.Nota = If(cNota >= 0, Txt(fila(cNota)), "")
                f.TipDoc = If(cTipo >= 0, Txt(fila(cTipo)), TipoFijo)

                Dim motivo As String = Nothing

                ' Fecha
                Dim fecha As Date
                If Not ParseFecha(fila(cFecha), fecha) Then
                    motivo = "Fecha invalida (use dd/MM/yyyy o yyyy-MM-dd)"
                ElseIf fecha > Date.Today Then
                    motivo = "Fecha futura"
                Else
                    f.Fecha = fecha
                End If

                ' Tipo de documento
                If motivo Is Nothing Then
                    Dim codigo As String = If(TipoFijo <> "", TipoFijo, ResolverTipo(f.TipDoc, tipos))
                    If codigo = "" OrElse Not tipos.Any(Function(t) t.IdTipDoc.Trim() = codigo) Then
                        motivo = "Tipo de documento desconocido o inactivo: " & f.TipDoc
                    ElseIf permitidos.Count > 0 AndAlso Not permitidos.Contains(codigo) Then
                        motivo = "Tipo de documento no permitido en esta carga: " & codigo
                    Else
                        f.TipDoc = codigo
                    End If
                End If

                ' Importe
                If motivo Is Nothing Then
                    Dim monto As Decimal
                    If Not ParseImporte(fila(cImporte), monto) OrElse monto <= 0 Then
                        motivo = "Importe invalido (debe ser mayor que cero)"
                    Else
                        f.Importe = monto
                    End If
                End If

                ' Numero
                If motivo Is Nothing Then
                    If f.NumeroTexto = "" Then
                        f.Numero = 0
                    Else
                        Dim n As Decimal
                        If Decimal.TryParse(f.NumeroTexto, NumberStyles.Number, CultureInfo.InvariantCulture, n) AndAlso n > 0 AndAlso n = Math.Floor(n) AndAlso n < 2000000000D Then
                            f.Numero = CInt(n)
                        Else
                            motivo = "Numero invalido"
                        End If
                    End If
                End If

                ' Cuenta (por numero de cuenta; sin columna o vacia: la cuenta por defecto)
                If motivo Is Nothing Then
                    If f.NumCuenta = "" Then
                        Dim cd = cuentas.FirstOrDefault(Function(c) c.IdCuenta = cuentaDefecto)
                        If cd Is Nothing Then
                            motivo = "Sin cuenta: indique la columna Cuenta o la cuenta por defecto"
                        Else
                            f.IdCuenta = cd.IdCuenta
                            f.NumCuenta = cd.NumCuenta
                        End If
                    Else
                        Dim coinc = cuentas.Where(Function(c) Norm(c.NumCuenta) = Norm(f.NumCuenta)).ToList()
                        If coinc.Count = 0 Then
                            motivo = "La cuenta no existe o esta inactiva: " & f.NumCuenta
                        ElseIf coinc.Count > 1 Then
                            motivo = "Numero de cuenta repetido en varios bancos: " & f.NumCuenta
                        Else
                            f.IdCuenta = coinc(0).IdCuenta
                        End If
                    End If
                End If

                ' Concepto (por descripcion; debe corresponder al origen del tipo de documento)
                If motivo Is Nothing Then
                    Dim origenEsperado As Integer = If(f.TipDoc = "DP", 1, If(f.TipDoc = "CK", 2, 0))
                    Dim coinc = conceptos.Where(Function(c) Norm(c.Descripcion) = Norm(f.Concepto) AndAlso (origenEsperado = 0 OrElse c.Origen = origenEsperado)).ToList()
                    If coinc.Count = 0 Then
                        motivo = "Concepto no encontrado" & If(origenEsperado = 1, " entre los de Ingresos", If(origenEsperado = 2, " entre los de Gastos", "")) & ": " & f.Concepto
                    ElseIf coinc.Count > 1 Then
                        motivo = "Concepto ambiguo (existe en varios grupos): " & f.Concepto
                    Else
                        f.IdConcepto = coinc(0).IdConcepto
                    End If
                End If

                ' Beneficiario de cheques
                If motivo Is Nothing AndAlso f.TipDoc = "CK" AndAlso f.Beneficiario = "" Then motivo = "El beneficiario del cheque es obligatorio"

                ' Duplicados (contra la BD y dentro del mismo archivo)
                If motivo Is Nothing AndAlso f.Numero > 0 Then
                    Dim idTipo As Integer = tipos.First(Function(t) t.IdTipDoc.Trim() = f.TipDoc).Id
                    Dim clave As String = String.Format("{0}|{1}|{2}", f.IdCuenta, idTipo, f.Numero)
                    If existentes.Contains(clave) Then
                        motivo = "Ya existe esa operacion (mismo numero, cuenta y tipo)"
                    Else
                        existentes.Add(clave)
                    End If
                End If

                f.Motivo = motivo
                If motivo Is Nothing Then adm.Add(f) Else rech.Add(f)
            Next
        End Using

        Admitidas = adm
        Rechazadas = rech
        MostrarResultado(adm.Count + rech.Count)
        If adm.Count = 0 AndAlso rech.Count = 0 Then lblMensaje.Text = "El archivo no tiene filas de datos."
    End Sub

    Private Sub MostrarResultado(ByVal total As Integer)
        rptAdmitidas.DataSource = Admitidas
        rptAdmitidas.DataBind()
        rptRechazadas.DataSource = Rechazadas
        rptRechazadas.DataBind()
        lblTotal.Text = total.ToString("N0")
        lblAdmitidas.Text = Admitidas.Count.ToString("N0")
        lblRechazadas.Text = Rechazadas.Count.ToString("N0")
        btnGuardar.Visible = Admitidas.Count > 0
        divResultado.Visible = True
    End Sub

    Protected Sub btnGuardar_Click(sender As Object, e As EventArgs) Handles btnGuardar.Click
        Dim lista = Admitidas
        Dim guardadas As Integer = 0
        Dim fallidas As New List(Of IgCargaFila)(Rechazadas)

        For Each f In lista
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    db.ExecuteScalar(Of Integer)(
                        "EXEC spIgOperaciones_Mant 0, @IdCompania, @UsuarioId, @Numero, @Fecha, @IdTipDoc, @IdConcepto, @IdCuenta, @Importe, @Beneficiario, @Nota",
                        New With {.IdCompania = pCompania, .UsuarioId = Class_Seccion.IdUsuario, .Numero = f.Numero, .Fecha = f.Fecha,
                                  .IdTipDoc = f.TipDoc, .IdConcepto = f.IdConcepto, .IdCuenta = f.IdCuenta, .Importe = f.Importe,
                                  .Beneficiario = f.Beneficiario, .Nota = f.Nota})
                End Using
                guardadas += 1
            Catch ex As Exception
                f.Motivo = ex.Message
                fallidas.Add(f)
            End Try
        Next

        Admitidas = New List(Of IgCargaFila)
        Rechazadas = fallidas
        MostrarResultado(guardadas + fallidas.Count)
        lblAdmitidas.Text = guardadas.ToString("N0") & " guardadas"
        lblMensaje.Text = "Carga terminada: " & guardadas.ToString("N0") & " operaciones guardadas" &
                          If(fallidas.Count > 0, " y " & fallidas.Count.ToString("N0") & " rechazadas.", ".")
    End Sub

    Protected Sub btnPlantilla_Click(sender As Object, e As EventArgs) Handles btnPlantilla.Click
        Dim tipo As String = If(TipoFijo = "", "DP", TipoFijo)
        Dim cab As String() = If(TipoFijo = "", {"Fecha", "Tipo", "Numero", "Cuenta", "Concepto", "Importe", "Beneficiario", "Nota"},
                                 {"Fecha", "Numero", "Cuenta", "Concepto", "Importe", "Beneficiario", "Nota"})
        Dim filas As New List(Of String())
        Dim hoy As String = Date.Today.ToString("dd/MM/yyyy")
        If TipoFijo = "" Then
            filas.Add({hoy, "DP", "", "(numero de cuenta)", "(concepto de ingreso)", "1000.00", "", ""})
            filas.Add({hoy, "CK", "", "(numero de cuenta)", "(concepto de gasto)", "500.00", "(beneficiario)", ""})
        ElseIf tipo = "CK" Then
            filas.Add({hoy, "", "(numero de cuenta)", "(concepto de gasto)", "500.00", "(beneficiario)", ""})
        Else
            filas.Add({hoy, "", "(numero de cuenta)", "(concepto de ingreso)", "1000.00", "", ""})
        End If
        IgCsv.Enviar(Response, "plantilla_operaciones.csv", cab, filas)
    End Sub

    Protected Sub btnSalir_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSalir.Click
        Response.Redirect("~/base_IngGastos.aspx")
    End Sub

End Class
