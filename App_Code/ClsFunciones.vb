Imports Microsoft.VisualBasic
Imports System.IO

Public Class ClsFunciones

    Public Const dSalHora As Double = 190.67
    Public Const dSalDia As Double = 23.83
    Public Const dCien As Double = 100.0
    Public Const fFecNula As String = "2999-12-31"
    Public Const fFecCambCesantia As String = "1992-06-17"

    ' Presenta al usuario el texto de un <input type=date> (yyyy-MM-dd) como dd/MM/yyyy.
    ' Acepta tambien dd/MM/yyyy. Si no es una fecha reconocible, devuelve el texto tal cual.
    Public Shared Function FechaDMA(s As String) As String
        If String.IsNullOrWhiteSpace(s) Then Return ""
        Dim d As Date
        Dim ci = System.Globalization.CultureInfo.InvariantCulture
        If Date.TryParseExact(s.Trim(), New String() {"yyyy-MM-dd", "dd/MM/yyyy"}, ci, System.Globalization.DateTimeStyles.None, d) Then
            Return d.ToString("dd/MM/yyyy", ci)
        End If
        Return s
    End Function

    ' El sitio corre con culture="es-DO" (dd/MM/yyyy), pero las fechas que
    ' llegan de la base de datos vienen como cadena en formato invariante
    ' (MM/dd/yyyy). Parsear esas cadenas con CDate/Format directo falla o
    ' interpreta mal el dia/mes. Esta funcion siempre las lee en formato
    ' invariante antes de usarlas.
    Public Shared Function ParseFecha(s As String) As Date
        If String.IsNullOrWhiteSpace(s) Then Return Date.MinValue
        Dim d As Date
        If Date.TryParse(s, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, d) Then
            Return d
        End If
        If Date.TryParse(s, d) Then
            Return d
        End If
        Return CDate(s)
    End Function

    Public Shared Function DiferenciaFechas(ByVal fecha1 As Date, ByVal fecha2 As Date, ByVal tipo As String) As Integer
        Dim ca As Long, cm As Long, cd As Long
        Dim Resultado As Integer
        Dim f1 As Object, f2 As Object

        If fecha1 < fecha2 Then
            f1 = fecha1 : f2 = fecha2
        Else
            f2 = fecha1 : f1 = fecha2
        End If

        If Month(f2) < Month(f1) Then
            ca = DateDiff("yyyy", f1, f2) - 1
        Else
            ca = DateDiff("yyyy", f1, f2)
        End If
        cm = DateDiff("m", f1, f2) - (ca * 12)
        cd = (Day(f2) - Day(f1))

        If cd < 0 Then
            cm = cm - 1
            cd = DateDiff("d", DateSerial(Year(f2), Month(f2) - 1, Day(f1)), f2)
        End If

        If cm < 0 Then
            ca = ca - 1
            cm = DateDiff("m", f1, DateSerial(Year(f2) - 1, Month(f2) - 1, Day(f1)))
        End If

        Select Case tipo
            Case "D"
                Resultado = cd
            Case "M"
                Resultado = cm
            Case "A"
                Resultado = ca
        End Select

        Return Resultado
    End Function

    Public Shared Function FechaMesProx(ByVal Fecha As Date, ByVal Seq As Integer) As Date
        Dim Ano As Integer = Year(Fecha)
        Dim Mes As Integer = Month(Fecha)
        Dim dia As Integer = Day(Fecha)
        Return DateSerial(Ano, Mes + Seq, dia)
    End Function

    Public Shared Function MaskTelefono(ByVal pNumero As String) As String
        Return "(" & Mid(pNumero, 1, 3) & ") " & Mid(pNumero, 4, 3) & "-" & Mid(pNumero, 7, 4)
    End Function

    Public Shared Function MaskRNC(ByVal pNumero As String) As String
        Return Mid(pNumero, 1, 1) & "-" &
               Mid(pNumero, 2, 2) & "-" &
               Mid(pNumero, 4, 1) & "-" &
               Mid(pNumero, 5, 5)
    End Function

    Public Shared Function MaskCedula(ByVal pNumero As String) As String
        Return Mid(pNumero, 1, 3) & "-" & Mid(pNumero, 4, 7) & "-" & Mid(pNumero, 11, 1)
    End Function

    ' Cedula / documento tal como se guarda: sin guiones, espacios ni otros caracteres especiales
    Public Shared Function LimpiarDocumento(ByVal pDocumento As String) As String
        Return System.Text.RegularExpressions.Regex.Replace(If(pDocumento, ""), "[^0-9A-Za-z]", "")
    End Function

    ' Para presentar: ___-_______-_ cuando son 11 digitos. Otro valor (RNC, pasaporte) se deja igual.
    Public Shared Function EditarCedula(ByVal pDocumento As String) As String
        Dim limpio As String = LimpiarDocumento(pDocumento)
        If System.Text.RegularExpressions.Regex.IsMatch(limpio, "^[0-9]{11}$") Then Return MaskCedula(limpio)
        Return If(pDocumento, "").Trim()
    End Function

    Public Shared Function CrearCarpeta(ByVal pCarpeta As String) As Integer
        Try
            If System.IO.Directory.Exists(pCarpeta) = False Then
                System.IO.Directory.CreateDirectory(pCarpeta)
                System.IO.Directory.CreateDirectory(pCarpeta & "_bck")
            Else
                Return 1
            End If
        Catch ex As Exception
            Return -1
        End Try
        Return 0
    End Function

    Public Shared Function ValidarCadena(ByVal pNumero As String) As String
        Return Replace(Replace(Replace(Replace(pNumero, " ", ""), "-", ""), "(", ""), ")", "")
    End Function

    Public Shared Function ValidarNumero(ByVal pNumero As String) As Double
        Return Replace(Replace(Replace(Replace(Replace(Replace(pNumero, "R", ""), "D", ""), "$", ""), " ", ""), ",", ""), "_", "")
    End Function

    Public Shared Function CrearArchivo(ByVal CarpetaArchivo As String,
                                        ByVal Text1 As String,
                                        ByVal Text2 As String,
                                        ByVal Text3 As String,
                                        ByVal Text4 As String,
                                        ByVal Text5 As String,
                                        ByVal Text6 As String,
                                        ByVal Text7 As String,
                                        ByVal Text8 As String,
                                        ByVal Text9 As String,
                                        ByVal Text10 As String) As String
        Try
            Dim sw As New System.IO.StreamWriter(CarpetaArchivo)
            sw.WriteLine(Text1)
            sw.WriteLine(Text2)
            sw.WriteLine(Text3)
            sw.WriteLine(Text4)
            sw.WriteLine(Text5)
            sw.WriteLine(Text6)
            sw.WriteLine(Text7)
            sw.WriteLine(Text8)
            sw.WriteLine(Text9)
            sw.WriteLine(Text10)
            sw.Close()
            Return "Archivo Creado"
        Catch ex As Exception
            Return "Error: (" & ex.Message & ")"
        End Try
    End Function

    Public Shared Function EnviarMensajeRecibo(ByVal pQuienRecibe As String,
                                               ByVal pAsunto As String,
                                               ByVal pmsgRecibo As String,
                                               ByVal pmsgFicha As String,
                                               ByVal pmsgTipo As String,
                                               ByVal pmsgImporte As String,
                                               ByVal pCopiado As String,
                                               ByVal pCopiaOcurta As String) As String
        Dim pQuienEnvia As String = "roar.juan@gmail.com"
        Dim pClave As String = "proximos"

        Try
            Dim correo As New System.Net.Mail.MailMessage()
            correo.From = New System.Net.Mail.MailAddress(pQuienEnvia)
            correo.To.Add(pQuienRecibe)

            If RTrim(pCopiado) <> Nothing And RTrim(pCopiado) <> " " Then
                correo.CC.Add(pCopiado)
            End If
            If RTrim(pCopiaOcurta) <> Nothing And RTrim(pCopiaOcurta) <> " " Then
                correo.Bcc.Add(pCopiaOcurta)
            End If

            correo.Subject = pAsunto

            Dim pHora As String = vbCrLf & vbCrLf &
                "Fecha y hora GMT: " &
                DateTime.Now.ToUniversalTime.ToString("dd/MM/yyyy HH:mm:ss")

            correo.Body = "<html><body><i><table><tr><td><b>" & pAsunto & "</b></td></tr>" &
                          "<tr><td>" & pmsgRecibo & "</td></tr>" &
                          "<tr><td>" & pmsgFicha & "</td></tr>" &
                          "<tr><td>" & pmsgTipo & "</td></tr>" &
                          "<tr><td>" & pmsgImporte & "</td></tr>" &
                          "<tr><td>" & pHora & "</td></tr></table></i></body></html>"
            correo.IsBodyHtml = True
            correo.Priority = System.Net.Mail.MailPriority.Normal

            Dim smtp As New System.Net.Mail.SmtpClient
            smtp.Port = 587
            smtp.Host = "smtp.gmail.com"
            smtp.Credentials = New System.Net.NetworkCredential(pQuienEnvia, pClave)
            smtp.EnableSsl = True
            smtp.Send(correo)

            Return "Mensaje enviado satisfactoriamente"
        Catch ex As System.Net.Mail.SmtpException
            Return "Error: (" & ex.Message & ")"
        End Try
    End Function

End Class
