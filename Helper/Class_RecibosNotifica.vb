Imports Dapper
Imports System.Configuration
Imports System.IO
Imports System.Net
Imports System.Net.Http
Imports System.Net.Http.Headers
Imports System.Net.Mail
Imports System.Net.Sockets
Imports System.Text
Imports Microsoft.Reporting.WebForms
Imports Newtonsoft.Json

Public Class Class_RecibosNotifica

    ' === 1. Render del RDLC a PDF (en memoria) ===
    Public Shared Function RenderPDF(ByVal rpt As LocalReport) As Byte()
        Dim mimeType As String = ""
        Dim encoding As String = ""
        Dim ext As String = ""
        Dim streams As String() = Nothing
        Dim warnings As Warning() = Nothing

        ' Tamaño ticket 80mm (3.15") - ajusta ancho/largo a tu RDLC
        Dim deviceInfo As String =
            "<DeviceInfo>" &
            "  <OutputFormat>PDF</OutputFormat>" &
            "  <PageWidth>3.15in</PageWidth>" &
            "  <PageHeight>11in</PageHeight>" &
            "  <MarginTop>0.05in</MarginTop>" &
            "  <MarginLeft>0.05in</MarginLeft>" &
            "  <MarginRight>0.05in</MarginRight>" &
            "  <MarginBottom>0.05in</MarginBottom>" &
            "</DeviceInfo>"

        Return rpt.Render("PDF", deviceInfo, mimeType, encoding, ext, streams, warnings)
    End Function

    ' === 2. Impresion directa al POS (igual a la que ya usas) ===
    Public Shared Sub ImprimirDirecto(ByVal rpt As LocalReport)
        Dim d As New Class_Print_Direct_Rdlc()
        d.printerName = ConfigurationManager.AppSettings("printer_recibo")
        d.Run(rpt)
    End Sub

    ' === 3. Envio de correo con archivo adjunto (PDF o HTML) ===
    Public Shared Function EnviarCorreo(ByVal pTo As String,
                                        ByVal pAsunto As String,
                                        ByVal pCuerpoHtml As String,
                                        ByVal pAdjunto As Byte(),
                                        ByVal pNombreArchivo As String) As String
        Try
            If String.IsNullOrWhiteSpace(pTo) Then Return "Sin destinatario"
            If ConfigurationManager.AppSettings("enviarCorreo") <> "1" Then Return ""

            Dim smtpUser As String = ConfigurationManager.AppSettings("smtpUser")
            Dim smtpPwd As String = ConfigurationManager.AppSettings("smtpPassword")
            Dim smtpHost As String = ConfigurationManager.AppSettings("smtpHost")
            Dim smtpPort As Integer = CInt(ConfigurationManager.AppSettings("smtpPort"))

            Using msg As New MailMessage()
                msg.From = New MailAddress(smtpUser, "ASODUMIHA")
                For Each addr In pTo.Split({","c, ";"c}, StringSplitOptions.RemoveEmptyEntries)
                    msg.To.Add(addr.Trim())
                Next
                msg.Subject = pAsunto
                msg.Body = pCuerpoHtml
                msg.IsBodyHtml = True
                msg.BodyEncoding = Encoding.UTF8
                msg.SubjectEncoding = Encoding.UTF8

                If pAdjunto IsNot Nothing AndAlso pAdjunto.Length > 0 Then
                    Dim ms As New MemoryStream(pAdjunto)
                    Dim mimeType As String = ObtenerMimeType(pNombreArchivo)
                    Dim att As New Attachment(ms, pNombreArchivo, mimeType)
                    msg.Attachments.Add(att)
                End If

                Using cli As New SmtpClient(smtpHost, smtpPort)
                    cli.EnableSsl = True
                    cli.Credentials = New NetworkCredential(smtpUser, smtpPwd)
                    cli.Send(msg)
                End Using
            End Using
            Return ""
        Catch ex As Exception
            Return "EnviarCorreo: " & ex.Message
        End Try
    End Function

    ' === 4. Envio por WhatsApp Cloud API (Meta) ===
    Public Shared Function EnviarWhatsApp(ByVal pTelefono As String,
                                          ByVal pMensaje As String,
                                          ByVal pAdjunto As Byte(),
                                          ByVal pNombreArchivo As String) As String
        Try
            If String.IsNullOrWhiteSpace(pTelefono) Then Return "Sin telefono"
            If ConfigurationManager.AppSettings("enviarWhatsApp") <> "1" Then Return ""

            Dim token As String = ConfigurationManager.AppSettings("wpToken")
            Dim phone As String = ConfigurationManager.AppSettings("wpPhoneId")
            Dim ver As String = ConfigurationManager.AppSettings("wpApiVersion")
            Dim baseUrl As String = "https://graph.facebook.com/" & ver & "/" & phone

            pTelefono = NormalizarTelefonoRD(pTelefono)

            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12

            Using http As New HttpClient()
                http.DefaultRequestHeaders.Authorization =
                    New AuthenticationHeaderValue("Bearer", token)

                Dim mediaId As String = ""
                If pAdjunto IsNot Nothing AndAlso pAdjunto.Length > 0 Then
                    Dim mimeType As String = ObtenerMimeType(pNombreArchivo)
                    Dim form As New MultipartFormDataContent()
                    form.Add(New StringContent("whatsapp"), "messaging_product")
                    form.Add(New StringContent(mimeType), "type")
                    Dim fileContent As New ByteArrayContent(pAdjunto)
                    fileContent.Headers.ContentType = New MediaTypeHeaderValue(mimeType)
                    form.Add(fileContent, "file", pNombreArchivo)

                    Dim r1 = http.PostAsync(baseUrl & "/media", form).Result
                    Dim s1 = r1.Content.ReadAsStringAsync().Result
                    If Not r1.IsSuccessStatusCode Then Return "WP/media: " & s1

                    Dim resp = JsonConvert.DeserializeAnonymousType(s1, New With {.id = ""})
                    mediaId = resp.id
                End If

                Dim payload As Object
                If mediaId <> "" Then
                    payload = New With {
                        .messaging_product = "whatsapp",
                        .recipient_type = "individual",
                        .[to] = pTelefono,
                        .type = "document",
                        .document = New With {
                            .id = mediaId,
                            .filename = pNombreArchivo,
                            .caption = pMensaje
                        }
                    }
                Else
                    payload = New With {
                        .messaging_product = "whatsapp",
                        .[to] = pTelefono,
                        .type = "text",
                        .text = New With {.preview_url = False, .body = pMensaje}
                    }
                End If

                Dim json = JsonConvert.SerializeObject(payload)
                Dim body As New StringContent(json, Encoding.UTF8, "application/json")
                Dim r2 = http.PostAsync(baseUrl & "/messages", body).Result
                Dim s2 = r2.Content.ReadAsStringAsync().Result
                If Not r2.IsSuccessStatusCode Then Return "WP/messages: " & s2
            End Using
            Return ""
        Catch ex As Exception
            Return "EnviarWhatsApp: " & ex.Message
        End Try
    End Function

    Public Shared Function Notificar(pCompania As Integer, pFicha As String,
                                     pTipoDoc As String, pNumero As Integer,
                                     pFecha As Date, pSocioNombre As String,
                                     pImporte As Decimal, pHtmlBytes As Byte()) As String
        Dim errores As New List(Of String)
        Try
            If pHtmlBytes Is Nothing OrElse pHtmlBytes.Length = 0 Then Return ""

            Using db = DbConnectionFactory.CrearConexion()
                Dim tFicha = db.QueryFirstOrDefault(Of Object)(
                    "EXEC sp_FichasSocio_edit @IdCompania, @IdFicha",
                    New With {.IdCompania = pCompania, .IdFicha = pFicha})
                If tFicha Is Nothing Then Return ""

                Dim idSocio As Integer = CInt(tFicha.IdSocio)
                Dim tSocio = db.QueryFirstOrDefault(Of Object)(
                    "EXEC sp_Socios_edit @IdCompania, @IdSocio",
                    New With {.IdCompania = pCompania, .IdSocio = idSocio})
                Dim contacto = tSocio

                Dim pNombreArchivo As String = pTipoDoc & "_" & pNumero & "_" & Format(pFecha, "yyyyMMdd") & ".html"
                Dim asunto As String = pTipoDoc & " Nro. " & pNumero & " - ASODUMIHA"
                Dim cuerpoHtml As String = Encoding.UTF8.GetString(pHtmlBytes)

                Dim msgWhatsApp As String =
                "*ASODUMIHA - " & pTipoDoc & " " & pNumero & "*" & vbCrLf &
                "Sr(a). " & pSocioNombre & vbCrLf &
                "Fecha: " & Format(pFecha, "dd/MM/yyyy") & vbCrLf &
                "Ficha: " & pFicha & vbCrLf &
                "Importe: RD$ " & pImporte.ToString("N2") & vbCrLf & vbCrLf &
                "Adjuntamos el documento. Gracias."

                If contacto IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(contacto.Correo1) Then
                    Dim destinatarios As String = contacto.Correo1.Trim()
                    If Not String.IsNullOrWhiteSpace(contacto.Correo2) Then
                        destinatarios &= ";" & contacto.Correo2.Trim()
                    End If
                    Dim r1 = EnviarCorreo(destinatarios, asunto, cuerpoHtml, pHtmlBytes, pNombreArchivo)
                    If r1 <> "" Then errores.Add(r1)
                End If

                Dim cel As String = ObtenerCelular(tSocio, tFicha, contacto)
                If Not String.IsNullOrWhiteSpace(cel) Then
                    Dim r2 = EnviarWhatsApp(cel, msgWhatsApp, pHtmlBytes, pNombreArchivo)
                    If r2 <> "" Then errores.Add(r2)
                End If
            End Using

        Catch ex As Exception
            errores.Add("Notificar: " & ex.Message)
        End Try

        Return String.Join(" | ", errores)
    End Function

    Private Shared Function ObtenerCelular(ByVal tSocio As Object,
                                           ByVal tFicha As Object,
                                           ByVal contacto As Object) As String
        Try
            If tSocio IsNot Nothing Then
                Dim p = tSocio.GetType().GetProperty("Celular")
                If p IsNot Nothing Then
                    Dim v = p.GetValue(tSocio, Nothing)
                    If v IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(v.ToString()) Then Return v.ToString()
                End If
                p = tSocio.GetType().GetProperty("Telefono")
                If p IsNot Nothing Then
                    Dim v = p.GetValue(tSocio, Nothing)
                    If v IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(v.ToString()) Then Return v.ToString()
                End If
            End If
            If contacto IsNot Nothing Then
                Dim p = contacto.GetType().GetProperty("Telefono")
                If p IsNot Nothing Then
                    Dim v = p.GetValue(contacto, Nothing)
                    If v IsNot Nothing AndAlso Not String.IsNullOrWhiteSpace(v.ToString()) Then Return v.ToString()
                End If
            End If
        Catch
        End Try
        Return ""
    End Function

    Private Shared Function ObtenerMimeType(ByVal nombre As String) As String
        If String.IsNullOrEmpty(nombre) Then Return "application/octet-stream"
        Dim ext As String = IO.Path.GetExtension(nombre).ToLower()
        Select Case ext
            Case ".pdf" : Return "application/pdf"
            Case ".html", ".htm" : Return "text/html"
            Case Else : Return "application/octet-stream"
        End Select
    End Function

    Private Shared Function NormalizarTelefonoRD(ByVal t As String) As String
        If String.IsNullOrEmpty(t) Then Return t
        Dim limpio = New String(t.Where(AddressOf Char.IsDigit).ToArray())
        ' RD: 10 digitos -> anteponer 1
        If limpio.Length = 10 AndAlso (limpio.StartsWith("809") OrElse
                                       limpio.StartsWith("829") OrElse
                                       limpio.StartsWith("849")) Then
            limpio = "1" & limpio
        End If
        Return limpio
    End Function

End Class
