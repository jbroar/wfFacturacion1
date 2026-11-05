<%@ WebHandler Language="VB" Class="fc_rpt_Resumen_Cobros_Pdf" %>

Imports System
Imports System.Collections.Generic
Imports System.Web
Imports System.Web.SessionState
Imports Dapper
Imports Microsoft.Reporting.WebForms

''' <summary>
''' Genera el mismo reporte que fc_rpt_Resumen_Cobros.aspx pero como PDF y lo
''' sirve directamente (Content-Disposition: inline) para que el navegador lo
''' abra en la pestaña donde se solicito (normalmente una pestaña nueva via
''' target="_blank").
''' </summary>
Public Class fc_rpt_Resumen_Cobros_Pdf
    Implements IHttpHandler, IRequiresSessionState

    Public ReadOnly Property IsReusable As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        Dim pCompania As Integer = Class_Seccion.Compania
        If pCompania <= 0 OrElse pCompania >= 9999 Then
            context.Response.StatusCode = 401
            context.Response.ContentType = "text/plain"
            context.Response.Write("Sesion no valida. Inicie sesion nuevamente.")
            Return
        End If

        Dim pFecha As DateTime
        Dim pCondicion As Integer

        If Not DateTime.TryParse(context.Request.QueryString("fecha"), pFecha) OrElse
           Not Integer.TryParse(context.Request.QueryString("condicion"), pCondicion) Then
            context.Response.StatusCode = 400
            context.Response.ContentType = "text/plain"
            context.Response.Write("Parametros invalidos.")
            Return
        End If

        Dim diaSemana As String
        Select Case CInt(pFecha.DayOfWeek)
            Case 1 : diaSemana = "LUNES"
            Case 2 : diaSemana = "MARTES"
            Case 3 : diaSemana = "MIERCOLES"
            Case 4 : diaSemana = "JUEVES"
            Case 5 : diaSemana = "VIERNES"
            Case 6 : diaSemana = "SABADO"
            Case 0 : diaSemana = "DOMINGO"
            Case Else : diaSemana = ""
        End Select
        Dim pDiaNum As String = pFecha.Day.ToString()

        Using db = DbConnectionFactory.CrearConexion()
            Dim emp = db.QueryFirstOrDefault(Of dtoCompaniaEdit)("EXEC sp_Companias_edit @IdCompania",
                                             New With {.IdCompania = pCompania})
            Dim pNombreComp As String = If(emp IsNot Nothing, emp.NombreComp, "")
            Dim pDireccion As String = If(emp IsNot Nothing, emp.Direccion, "")
            Dim pTelefono As String = If(emp IsNot Nothing, emp.Telefono, "")
            Dim pRNC As String = If(emp IsNot Nothing, emp.RNC, "")

            Dim q = db.Query(Of dtoRptCuadreCombustibles)("EXEC spRpt_CuadreCombustibles @IdCompania, @Condicion, @FecCorte",
                             New With {.IdCompania = pCompania,
                                       .Condicion = pCondicion,
                                       .FecCorte = pFecha}).ToList()

            Dim rpt As New LocalReport()
            rpt.ReportPath = context.Server.MapPath("~/Reports_rdlc/FC/ResumenCobro.rdlc")
            rpt.DataSources.Clear()
            rpt.DataSources.Add(New ReportDataSource("DataSet1", q))

            Dim reportParams As New List(Of ReportParameter)
            reportParams.Add(New ReportParameter("compania", pNombreComp))
            reportParams.Add(New ReportParameter("direccion", pDireccion))
            reportParams.Add(New ReportParameter("telefono", pTelefono))
            reportParams.Add(New ReportParameter("rnc", pRNC))
            reportParams.Add(New ReportParameter("letrero", pNombreComp))
            reportParams.Add(New ReportParameter("corte", pFecha.ToString("dd/MM/yyyy")))
            reportParams.Add(New ReportParameter("diasemana", diaSemana))
            reportParams.Add(New ReportParameter("dia", pDiaNum))
            rpt.SetParameters(reportParams)
            rpt.Refresh()

            Dim mimeType As String = ""
            Dim encoding As String = ""
            Dim ext As String = ""
            Dim streams As String() = Nothing
            Dim warnings As Warning() = Nothing

            Dim pdfBytes As Byte() = rpt.Render("PDF", Nothing, mimeType, encoding, ext, streams, warnings)

            ' Se guarda el PDF en un archivo temporal en disco y se entrega
            ' al navegador con Open_File.In_Explorer, que hace el streaming
            ' de la respuesta y borra el archivo temporal al terminar.
            Dim tempFile As String = System.IO.Path.Combine(System.IO.Path.GetTempPath(),
                "ResumenCobros_" & pFecha.ToString("yyyyMMdd") & "_" & Guid.NewGuid().ToString("N") & ".pdf")
            System.IO.File.WriteAllBytes(tempFile, pdfBytes)

            Dim archivo As New Rutinas.Open_File()
            Dim errorArchivo As String = archivo.In_Explorer(context, tempFile, "PDF")
            If Not String.IsNullOrEmpty(errorArchivo) Then
                Throw New Exception(errorArchivo)
            End If
        End Using
    End Sub

End Class
