Imports System.Configuration
Imports System.Drawing
Imports System.Drawing.Printing
Imports System.IO
Imports System.Runtime.InteropServices
Imports System.Text
Imports System.String
Imports System.Web
Imports System.Web.Caching
Imports System.Web.UI

Public Class Class_POSPrint

    Private Shared ReadOnly W As Integer = 42

    ' Las fechas llegan desde la base de datos como cadena en formato invariante
    ' (MM/dd/yyyy). El sitio corre con culture="es-DO" (dd/MM/yyyy), por lo que
    ' un CDate/Format directo interpreta mal el dia y el mes y falla o da un
    ' valor incorrecto. Se parsea siempre con CultureInfo.InvariantCulture.
    Private Shared Function ParseFecha(s As String) As Date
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

    Private Shared Function Centrar(txt As String, Optional truncar As Boolean = True) As String
        If txt Is Nothing Then Return ""
        If truncar AndAlso txt.Length >= W Then Return txt.Substring(0, W)
        If txt.Length >= W Then Return txt
        Dim pad As Integer = (W - txt.Length) \ 2
        Return txt.PadLeft(pad + txt.Length).PadRight(W)
    End Function

    Private Shared Function Linea(Optional ch As Char = "="c) As String
        Return New String(ch, W)
    End Function

    Private Const BOLD_TAG As String = "[B]"
    Private Const BOLD_LG_TAG As String = "[BL]"

    ' Logo de la empresa que se imprime centrado al inicio de cada ticket/recibo.
    Private Shared ReadOnly LogoRutaDisco As String = "C:\Users\Laptop\Desktop\Imagenes\Empresa de Transporte Asodumiha.png"
    Private Const LogoRutaWeb As String = "~/Imagenes/Empresa de Transporte Asodumiha.png"
    Private Const LogoAnchoEscPos As Integer = 200 ' px, multiplo de 8

    ' Convierte el logo a comandos ESC/POS (GS v 0, raster bitmap) listos para
    ' anteponer al ticket. Devuelve Nothing si el archivo no existe o falla la
    ' conversion, para que la impresion continue sin logo en vez de fallar.
    Private Shared Function ObtenerLogoEscPos() As Byte()
        Try
            If Not File.Exists(LogoRutaDisco) Then Return Nothing
            Using bmp As New Bitmap(LogoRutaDisco)
                Return BitmapAEscPosRaster(bmp, LogoAnchoEscPos)
            End Using
        Catch
            Return Nothing
        End Try
    End Function

    Private Shared Function BitmapAEscPosRaster(bmp As Bitmap, anchoDeseado As Integer) As Byte()
        Dim ancho As Integer = anchoDeseado - (anchoDeseado Mod 8)
        Dim alto As Integer = CInt(bmp.Height * (ancho / CDbl(bmp.Width)))
        If alto <= 0 Then alto = 1

        Using resized As New Bitmap(bmp, New Drawing.Size(ancho, alto))
            Dim bytesPorLinea As Integer = ancho \ 8
            Dim datos(bytesPorLinea * alto - 1) As Byte

            For y As Integer = 0 To alto - 1
                For x As Integer = 0 To ancho - 1
                    Dim px = resized.GetPixel(x, y)
                    Dim brillo As Double = px.R * 0.3 + px.G * 0.59 + px.B * 0.11
                    Dim esNegro As Boolean = px.A > 32 AndAlso brillo < 128
                    If esNegro Then
                        Dim idx = y * bytesPorLinea + (x \ 8)
                        datos(idx) = datos(idx) Or CByte(&H80 >> (x Mod 8))
                    End If
                Next
            Next

            Using ms As New MemoryStream()
                ms.Write({&H1D, &H76, &H30, &H0}, 0, 4)
                ms.WriteByte(CByte(bytesPorLinea And &HFF))
                ms.WriteByte(CByte((bytesPorLinea >> 8) And &HFF))
                ms.WriteByte(CByte(alto And &HFF))
                ms.WriteByte(CByte((alto >> 8) And &HFF))
                ms.Write(datos, 0, datos.Length)
                Return ms.ToArray()
            End Using
        End Using
    End Function

    ' Lee el logo del disco y lo devuelve como Base64 para incrustarlo directo
    ' en el HTML (data URI), sin depender de que la ruta web este disponible
    ' en el servidor donde se genera el ticket.
    Private Shared Function LogoBase64() As String
        Try
            Dim ruta As String = Nothing
            If HttpContext.Current IsNot Nothing Then
                ruta = HttpContext.Current.Server.MapPath(LogoRutaWeb)
            End If
            If String.IsNullOrEmpty(ruta) OrElse Not File.Exists(ruta) Then
                ruta = LogoRutaDisco
            End If
            If Not File.Exists(ruta) Then Return Nothing
            Dim fecha As Date = File.GetLastWriteTimeUtc(ruta)
            If _logoCache IsNot Nothing AndAlso _logoCacheRuta = ruta AndAlso _logoCacheFecha = fecha Then Return _logoCache
            Dim b64 As String = Convert.ToBase64String(RecortarMargenes(File.ReadAllBytes(ruta)))
            _logoCache = b64 : _logoCacheRuta = ruta : _logoCacheFecha = fecha
            Return b64
        Catch
            Return Nothing
        End Try
    End Function

    Private Shared _logoCache As String
    Private Shared _logoCacheRuta As String
    Private Shared _logoCacheFecha As Date
    Private Shared _logoRelacion As Double = 1.0   ' alto / ancho del logo ya recortado

    ' El PNG del logo trae ~20% de margen transparente arriba y ~27% abajo; eso se imprimia como
    ' espacio en blanco antes y despues del logo. Se recorta al contenido visible (una sola vez, en cache).
    Private Shared Function RecortarMargenes(ByVal bytes As Byte()) As Byte()
        Try
            Using ms As New MemoryStream(bytes)
                Using src As New Bitmap(ms)
                    Dim minX As Integer = src.Width, minY As Integer = src.Height, maxX As Integer = -1, maxY As Integer = -1
                    For y As Integer = 0 To src.Height - 1 Step 2
                        For x As Integer = 0 To src.Width - 1 Step 2
                            Dim p As Color = src.GetPixel(x, y)
                            ' contenido = pixel visible que no sea blanco
                            If p.A > 20 AndAlso Not (p.R > 245 AndAlso p.G > 245 AndAlso p.B > 245) Then
                                If x < minX Then minX = x
                                If x > maxX Then maxX = x
                                If y < minY Then minY = y
                                If y > maxY Then maxY = y
                            End If
                        Next
                    Next
                    If maxX < minX OrElse maxY < minY Then Return bytes
                    Dim r As New Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1)
                    Using recorte As Bitmap = src.Clone(r, src.PixelFormat)
                        Using salida As New MemoryStream()
                            recorte.Save(salida, Imaging.ImageFormat.Png)
                            _logoRelacion = r.Height / CDbl(r.Width)
                            Return salida.ToArray()
                        End Using
                    End Using
                End Using
            End Using
        Catch
            _logoRelacion = 1.0
            Return bytes
        End Try
    End Function

    Private Shared Function LogoHtml() As String
        Dim b64 As String = LogoBase64()
        If String.IsNullOrEmpty(b64) Then Return ""
        ' display:block elimina el hueco de linea bajo la imagen; sin margen superior ni inferior
        Return "<div style='text-align:center;margin:0;padding:0;line-height:0;'><img src='data:image/png;base64," & b64 & "' style='display:block;margin:0 auto 2px auto;width:105px;height:" & Math.Round(105 * _logoRelacion).ToString(System.Globalization.CultureInfo.InvariantCulture) & "px;' /></div>"
    End Function

    ' Plantilla de ticket de 80mm identica a la de GenerarFacturaHtml / GenerarReciboHtml (logo,
    ' cabecera, firmas, pie con marca Original/Copia y window.print() al cargar). El llamador
    ' aporta solo el cuerpo (desde la fecha hasta el total), para que otros modulos (lavado)
    ' impriman igual sin duplicar el estilo.
    Public Shared Function PlantillaTicketHtml(titulo As String, cuerpo As String, letra As String,
                                               Optional conFirmas As Boolean = True) As String
        Dim sb As New StringBuilder()
        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & System.Web.HttpUtility.HtmlEncode(titulo) & "</title>")
        sb.AppendLine("<style>")
        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")
        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")
        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")
        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 16mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")
        sb.AppendLine("table { width: 100%; border-collapse: collapse; font-size: 10px; margin-top: 2px; }")
        sb.AppendLine("table thead { background: #f0f0f0; }")
        sb.AppendLine("table th { font-weight: 700; font-size: 9px; text-transform: uppercase; text-align: left; padding: 3px 2px; border-bottom: 1px solid #222; color: #333; }")
        sb.AppendLine("table td { padding: 2px 2px; vertical-align: top; border-bottom: 1px dotted #ccc; }")
        sb.AppendLine("table tbody tr:last-child td { border-bottom: none; }")
        sb.AppendLine(".text-right { text-align: right; }")
        sb.AppendLine(".text-center { text-align: center; }")
        sb.AppendLine(".descripcion { font-weight: 600; }")
        sb.AppendLine(".total-box { margin-top: 4px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")
        sb.AppendLine(".nota { font-size: 9px; font-style: italic; color: #555; margin-top: 5px; padding: 3px; background: #fafafa; border-left: 2px solid #999; padding-left: 6px; }")
        sb.AppendLine(".firmas { margin-top: 14mm; display: flex; justify-content: space-between; font-size: 9px; text-transform: uppercase; letter-spacing: 0.5px; }")
        sb.AppendLine(".firmas .casilla { width: 46%; text-align: center; }")
        sb.AppendLine(".firmas .linea-firma { border-top: 1px solid #222; margin-bottom: 3px; }")
        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")
        sb.AppendLine("@media print {")
        sb.AppendLine("  html, body { width: 80mm; }")
        sb.AppendLine("  .no-print { display: none !important; }")
        sb.AppendLine("  table, .total-box, .firmas { page-break-inside: avoid; }")
        sb.AppendLine("}")
        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("}")
        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")
        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")
        sb.Append(LogoHtml())
        sb.AppendLine(cuerpo)
        If conFirmas Then
            sb.AppendLine("<div class='firmas'>")
            sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Despachado</div>")
            sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Recibido</div>")
            sb.AppendLine("</div>")
        End If
        sb.AppendLine("<div class='pie'>")
        If conFirmas Then sb.AppendLine("  &#161;Gracias por su preferencia!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & System.Web.HttpUtility.HtmlEncode(letra) & "</div>")
            sb.AppendLine("  <br/><br/>")
        End If
        sb.AppendLine("</div>")
        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() { setTimeout(function() { window.print(); }, 200); });")
        sb.AppendLine("</script>")
        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    Private Shared Sub ImprimirLineas(lineas As List(Of String))
        Dim printer As String = ConfigurationManager.AppSettings("printer_recibo")
        If String.IsNullOrEmpty(printer) Then
            printer = New PrintDocument().PrinterSettings.PrinterName
        End If

        Dim ms As New MemoryStream()

        ' ESC @ = Inicializar impresora
        ms.Write({&H1B, &H40}, 0, 2)

        Dim logo As Byte() = ObtenerLogoEscPos()
        If logo IsNot Nothing Then
            ms.Write({&H1B, &H61, &H1}, 0, 3) ' ESC a 1 = alineacion centrada
            ms.Write(logo, 0, logo.Length)
            Dim salto = Encoding.GetEncoding(858).GetBytes(vbLf)
            ms.Write(salto, 0, salto.Length)
            ms.Write({&H1B, &H61, &H0}, 0, 3) ' ESC a 0 = alineacion izquierda
        End If

        For Each texto In lineas
            If texto.StartsWith(BOLD_LG_TAG) Then
                texto = texto.Substring(BOLD_LG_TAG.Length)
                ' ESC E 1 = Bold ON, GS ! &H11 = Doble ancho + doble alto
                ms.Write({&H1B, &H45, &H1, &H1D, &H21, &H11}, 0, 6)
                Dim bytes = Encoding.GetEncoding(858).GetBytes(texto & vbLf)
                ms.Write(bytes, 0, bytes.Length)
                ' GS ! 0 = Tamaño normal, ESC E 0 = Bold OFF
                ms.Write({&H1D, &H21, &H0, &H1B, &H45, &H0}, 0, 6)

            ElseIf texto.StartsWith(BOLD_TAG) Then
                texto = texto.Substring(BOLD_TAG.Length)
                ' ESC E 1 = Bold ON
                ms.Write({&H1B, &H45, &H1}, 0, 3)
                Dim bytes = Encoding.GetEncoding(858).GetBytes(texto & vbLf)
                ms.Write(bytes, 0, bytes.Length)
                ' ESC E 0 = Bold OFF
                ms.Write({&H1B, &H45, &H0}, 0, 3)

            Else
                Dim bytes = Encoding.GetEncoding(858).GetBytes(texto & vbLf)
                ms.Write(bytes, 0, bytes.Length)

            End If
        Next

        ' Avance de papel y corte parcial: GS V 66 3
        ms.Write({&H1D, &H56, &H42, &H3}, 0, 4)

        RawPrinterHelper.SendBytesToPrinter(printer, ms.ToArray())
    End Sub

    Private Class RawPrinterHelper
        <StructLayout(LayoutKind.Sequential, CharSet:=CharSet.Ansi)>
        Private Structure DOCINFOA
            <MarshalAs(UnmanagedType.LPStr)> Public pDocName As String
            <MarshalAs(UnmanagedType.LPStr)> Public pOutputFile As String
            <MarshalAs(UnmanagedType.LPStr)> Public pDataType As String
        End Structure

        <DllImport("winspool.Drv", EntryPoint:="OpenPrinterA", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function OpenPrinter(<MarshalAs(UnmanagedType.LPStr)> szPrinter As String, ByRef hPrinter As IntPtr, pDefault As IntPtr) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="ClosePrinter", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function ClosePrinter(hPrinter As IntPtr) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="StartDocPrinterA", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function StartDocPrinter(hPrinter As IntPtr, level As Int32, ByRef di As DOCINFOA) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="EndDocPrinter", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function EndDocPrinter(hPrinter As IntPtr) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="StartPagePrinter", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function StartPagePrinter(hPrinter As IntPtr) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="EndPagePrinter", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function EndPagePrinter(hPrinter As IntPtr) As Boolean
        End Function

        <DllImport("winspool.Drv", EntryPoint:="WritePrinter", SetLastError:=True, CharSet:=CharSet.Ansi, ExactSpelling:=True, CallingConvention:=CallingConvention.StdCall)>
        Private Shared Function WritePrinter(hPrinter As IntPtr, pBytes As IntPtr, dwCount As Int32, ByRef dwWritten As Int32) As Boolean
        End Function

        Public Shared Sub SendBytesToPrinter(szPrinterName As String, data() As Byte)
            Dim hPrinter As IntPtr
            Dim di As New DOCINFOA()
            di.pDocName = "Recibo POS"
            di.pDataType = "RAW"

            If OpenPrinter(szPrinterName.Normalize(), hPrinter, IntPtr.Zero) Then
                If StartDocPrinter(hPrinter, 1, di) Then
                    If StartPagePrinter(hPrinter) Then
                        Dim pUnmanagedBytes As IntPtr = Marshal.AllocCoTaskMem(data.Length)
                        Marshal.Copy(data, 0, pUnmanagedBytes, data.Length)
                        Dim dwWritten As Int32
                        WritePrinter(hPrinter, pUnmanagedBytes, data.Length, dwWritten)
                        Marshal.FreeCoTaskMem(pUnmanagedBytes)
                        EndPagePrinter(hPrinter)
                    End If
                    EndDocPrinter(hPrinter)
                End If
                ClosePrinter(hPrinter)
            End If
        End Sub
    End Class

    Public Shared Sub PrintRecibo(compania As dtoCompaniasEdit,
                                  recibo As dtoRecibosEdit,
                                  socio As dtoFichasSocioEdit,
                                  detalle As IEnumerable(Of dtoRecibosDetalleEdit),
                                  letrero As String,
                                  letra As String)

        Dim l As New List(Of String)

        Dim Fecha As String = ParseFecha(recibo.FecRecibo).ToString("dd/MM/yyyy")

        ' El nombre de la empresa no se imprime: el logo ya lo trae
        l.Add(Centrar(compania.Direccion & ", " & compania.Municipio))
        l.Add(Centrar("TEL.: " & compania.Telefono))
        l.Add(Centrar("RNC: " & compania.Rnc))
        l.Add("")
        l.Add(Centrar(Fecha))
        l.Add(Linea())
        l.Add(BOLD_TAG & Centrar(letrero))
        l.Add(BOLD_TAG & Centrar("Recibo: " & CStr(recibo.IdRecibo).PadRight(12)))
        l.Add("")
        l.Add("Ficha : " & recibo.IdFicha)
        l.Add("Socio : " & If(socio IsNot Nothing, socio.nombre, ""))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & " SEQ  FACTURA      FECHA          COBRADO")
        l.Add(Linea("-"c))
        Dim total As Decimal = 0
        For Each d In detalle
            Dim fec As String = ""
            If d.FecFactura.HasValue Then fec = d.FecFactura.Value.ToString("dd/MM/yyyy")
            l.Add(d.Seq.ToString().PadLeft(3) & " " &
                  d.IdFactura.ToString("D6") & "   " &
                  fec.PadRight(10) & "    " &
                  d.Cobrado.ToString("N2").PadLeft(10))
            total += d.Cobrado
        Next

        l.Add(Linea())
        l.Add(BOLD_TAG & "TOTAL : " & recibo.Importe.ToString("N2").PadLeft(W - 10))
        If Not String.IsNullOrEmpty(recibo.Comentario) Then
            l.Add("Nota: " & recibo.Comentario)
        End If
        l.Add("")
        l.Add("")
        l.Add("")
        l.Add(Centrar("__________________   __________________"))
        l.Add(Centrar("    DESPACHADO            RECIBIDO     "))
        l.Add("")
        l.Add(Linea("-"c))
        l.Add(Centrar("Gracias por su preferencia!"))
        l.Add(Centrar(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))
        l.Add("")
        l.Add(letra)
        l.Add("")

        ImprimirLineas(l)
    End Sub

    Public Shared Sub PrintReciboFromList(compania As dtoCompaniasEdit,
                                          recibo As dtoRecibosEdit,
                                          socio As dtoFichasSocioEdit,
                                          detalle As IEnumerable(Of dtoRecibosDetalleList),
                                          letrero As String,
                                          letra As String)
        Dim l As New List(Of String)

        Dim Fecha As String = ParseFecha(recibo.FecRecibo).ToString("dd/MM/yyyy")

        ' El nombre de la empresa no se imprime: el logo ya lo trae
        l.Add(Centrar(compania.Direccion & ", " & compania.Municipio))
        l.Add(Centrar("TEL.: " & compania.Telefono))
        l.Add(Centrar("RNC: " & compania.Rnc))
        l.Add("")
        l.Add(Centrar(Fecha))
        l.Add(Linea())
        l.Add(BOLD_TAG & Centrar(letrero))
        l.Add(BOLD_TAG & Centrar("Recibo: " & CStr(recibo.IdRecibo).PadRight(12)))
        l.Add(Linea())
        l.Add("Ficha : " & recibo.IdFicha)
        l.Add("Socio : " & If(socio IsNot Nothing, socio.nombre, ""))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & " SEQ   FACTURA     FECHA         COBRADO")
        l.Add(Linea("-"c))
        l.Add(Linea("-"c))
        For Each d In detalle
            Dim fec As String = ""
            If d.FecFactura.HasValue Then fec = d.FecFactura.Value.ToString("dd/MM/yyyy")
            l.Add(d.Seq.ToString().PadLeft(3) & "   " &
                  d.IdFactura.ToString("D6") & "   " &
                  fec.PadRight(10) & "    " &
                  d.Cobrado.ToString("N2").PadLeft(10))
        Next
        l.Add(Linea())
        l.Add("TOTAL:" & recibo.Importe.ToString("N2").PadLeft(W - 10))
        If Not String.IsNullOrEmpty(recibo.Comentario) Then
            l.Add("Nota: " & recibo.Comentario)
        End If
        l.Add(Linea())
        l.Add("")
        l.Add("")
        l.Add("")
        l.Add(Centrar("__________________   __________________"))
        l.Add(Centrar("    DESPACHADO            RECIBIDO     "))
        l.Add("")
        l.Add(Linea("-"c))
        l.Add(Centrar("Gracias por su preferencia!"))
        l.Add(Centrar(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))
        l.Add("")
        l.Add(letra)
        l.Add("")

        ImprimirLineas(l)
    End Sub

    Public Shared Sub PrintFactura(factura As dtoFacturasEdit,
                                    socio As dtoFichasSocioEdit,
                                    detalle As IEnumerable(Of dtoFacturasDetalleList),
                                    letrero As String,
                                    letra As String,
                                    Optional compania As dtoCompaniasEdit = Nothing)

        Dim l As New List(Of String)
        Dim DescCondicion As String

        Dim Fecha As String = ParseFecha(factura.FecFactura).ToString("dd/MM/yyyy")

        If (factura.Condicion = 1) Then
            DescCondicion = "EFECTIVO"
        Else
            DescCondicion = "CREDITO"
        End If
        If compania IsNot Nothing Then
            l.Add("")
            'El nombre de la empresa no se imprime: el logo ya lo trae
            l.Add(Centrar(compania.Direccion & ", " & compania.Municipio))
            l.Add(Centrar("Tel: " & If(compania.Telefono, "")))
            l.Add(Centrar("RNC: " & If(compania.Rnc, "")))
        End If
        l.Add("")
        l.Add(Centrar(Fecha))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & Centrar(letrero))
        l.Add(BOLD_TAG & Centrar("No. " & CStr(factura.IdFactura)))
        l.Add(Linea("-"c))
        l.Add("  Ficha : " & If(factura.IdFicha, ""))
        l.Add("  Chofer: " & If(factura.Chofer, ""))
        l.Add("  Socio : " & If(socio IsNot Nothing, socio.nombre, ""))
        l.Add("  Condicion : " & DescCondicion)
        If factura.Condicion <> 1 Then
            l.Add(BOLD_TAG & "  Autoriza : " & If(factura.Autorizador, ""))
        End If
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & " DESCRIPCION       PRECIO  CANT      TOTAL")
        l.Add(Linea("-"c))

        Dim total As Decimal = 0
        For Each d In detalle
            Dim desc As String = If(d.Descripcion, "")
            If desc.Length > 15 Then desc = desc.Substring(0, 15)
            l.Add(" " & desc.PadRight(16) &
                  d.Precio.ToString("N2").PadLeft(8) &
                  d.Cantidad.ToString().PadLeft(5) &
                  d.Importe.ToString("N2").PadLeft(12))
            total += d.Importe
        Next

        l.Add(Linea("="c))
        l.Add(BOLD_TAG & "TOTAL RD$" & factura.Importe.ToString("N2").PadLeft(W - 10))
        If Not String.IsNullOrEmpty(factura.Comentario) Then
            l.Add("Nota: " & factura.Comentario)
        End If
        l.Add(Linea("="c))
        l.Add("")
        l.Add("")
        l.Add("")
        l.Add(Centrar("__________________   __________________"))
        l.Add(Centrar("    DESPACHADO            RECIBIDO     "))
        l.Add("")
        l.Add(Linea("-"c))
        l.Add(Centrar("Gracias por su preferencia!"))
        l.Add(Centrar(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))
        l.Add("")
        l.Add(letra)
        l.Add("")

        ImprimirLineas(l)
    End Sub

    ' Recibo de envio (en_EnviosFac.aspx). Mismo formato de ticket que PrintFactura,
    ' pero con los datos de quien envia/recibe en vez de un detalle de renglones:
    ' el envio es un solo "paquete" (Importe = monto del paquete).
    Public Shared Sub PrintEnvio(envio As DtoEnvioFacList,
                                  letrero As String,
                                  letra As String,
                                  Optional compania As dtoCompaniasEdit = Nothing,
                                  Optional usuario As String = Nothing)

        Dim l As New List(Of String)
        Dim Fecha As String = If(envio.FecFactura.HasValue, envio.FecFactura.Value.ToString("dd/MM/yyyy"), "")
        Dim Importe As Decimal = envio.Importe.GetValueOrDefault()

        If compania IsNot Nothing Then
            l.Add("")
            'J.ROA l.Add(BOLD_TAG & Centrar(compania.NombreComp).ToUpper())
            l.Add(Centrar(compania.Direccion & ", " & compania.Municipio))
            l.Add(Centrar("Tel: " & If(compania.Telefono, "")))
            l.Add(Centrar("RNC: " & If(compania.Rnc, "")))
        End If
        l.Add("")
        l.Add(Centrar(Fecha))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & Centrar(letrero))
        l.Add(BOLD_TAG & Centrar("No.: " & CStr(envio.NumFactura)))
        l.Add(Linea("-"c))
        l.Add("Fecha   : " & Fecha)
        l.Add("Hora    : " & DateTime.Now.ToString("hh:mm tt"))
        If Not String.IsNullOrEmpty(usuario) Then l.Add("Usuario : " & usuario)
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & "ENVIA  : " & If(envio.QuienEnvia, ""))
        l.Add("Tel    : " & If(envio.TelEnvia, ""))
        l.Add("Ced.   : " & ClsFunciones.EditarCedula(envio.Cedula))
        l.Add("Origen : " & If(envio.DescParada, ""))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & "RECIBE : " & If(envio.QuienRecibe, ""))
        l.Add("Tel    : " & If(envio.TelRecibe, ""))
        l.Add("Ced.   : " & ClsFunciones.EditarCedula(envio.CedulaRecibe))
        l.Add("Destino: " & If(envio.DescParadaDestino, ""))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & " DESCRIPCION       CANT      MONTO")
        l.Add(Linea("-"c))
        l.Add(" " & "PAQUETE".PadRight(16) & "1".PadLeft(9) & Importe.ToString("N2").PadLeft(16))
        If Not String.IsNullOrEmpty(envio.Comentario) Then
            l.Add("Nota: " & envio.Comentario)
        End If
        l.Add(Linea("="c))
        l.Add(BOLD_TAG & "TOTAL RD$" & Importe.ToString("N2").PadLeft(W - 10))
        l.Add(BOLD_TAG & Centrar(If(envio.Pagado, "*** PAGADO ***", "*** PENDIENTE DE PAGO ***")))
        l.Add("Cantidad de paquetes: 1.00")
        l.Add(Linea("="c))
        l.Add("")
        l.Add(Centrar("No somos responsables de paquetes"))
        l.Add(Centrar("no declarados en el Recibo."))
        l.Add("")
        l.Add(Linea("-"c))
        l.Add(Centrar("¡¡GRACIAS POR PREFERIR"))
        l.Add(Centrar("NUESTROS SERVICIOS!!"))
        l.Add(Centrar(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))
        l.Add("")
        l.Add(letra)
        l.Add("")

        ImprimirLineas(l)
    End Sub

    ' Recibo de TRASLADO (env_envios.aspx): agrupa varios envios (facturas de
    ' envFacturas) que viajan juntos en una ficha/chofer desde la agencia
    ' origen. Cada linea del detalle marca "Pend." si ese envio individual
    ' aun no fue pagado por quien envia (envFacturas.Pagado = 0).
    Public Shared Sub PrintEnvioLote(cabecera As DtoEnvEnviosEdit,
                                      detalle As IEnumerable(Of DtoEnvEnviosDetalleEdit),
                                      letrero As String,
                                      letra As String,
                                      Optional compania As dtoCompaniasEdit = Nothing)

        Dim l As New List(Of String)
        Dim Fecha As String = If(cabecera.Fecha.HasValue, cabecera.Fecha.Value.ToString("dd/MM/yyyy"), "")

        If compania IsNot Nothing Then
            l.Add("")
            'J.ROA l.Add(BOLD_TAG & Centrar(compania.NombreComp).ToUpper())
            l.Add(Centrar(compania.Direccion & ", " & compania.Municipio))
            l.Add(Centrar("Tel: " & If(compania.Telefono, "")))
            l.Add(Centrar("RNC: " & If(compania.Rnc, "")))
        End If
        l.Add("")
        l.Add(Centrar(Fecha))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & Centrar(letrero))
        l.Add(BOLD_TAG & Centrar("Recibo: " & CStr(cabecera.NumEnvio)))
        l.Add(Linea("-"c))
        l.Add("Origen : " & If(cabecera.DescAgencia, ""))
        l.Add("Destino: " & DestinosEnvioLote(detalle))
        l.Add("Ficha  : " & If(cabecera.IdFicha, ""))
        l.Add("Chofer : " & If(cabecera.Apodo, ""))
        l.Add(Linea("-"c))
        l.Add(BOLD_TAG & " FACTURA   RECIBE               IMPORTE  ")
        l.Add(Linea("-"c))

        Dim total As Decimal = 0
        For Each d In detalle
            Dim recibe As String = If(d.QuienRecibe, "")
            If recibe.Length > 18 Then recibe = recibe.Substring(0, 18)
            l.Add(" " & d.NumFactura.ToString().PadRight(9) &
                  recibe.PadRight(19) &
                  d.Importe.GetValueOrDefault().ToString("N2").PadLeft(9) &
                  If(d.Pagado, "", " *"))
            total += d.Importe.GetValueOrDefault()
        Next
        l.Add(Centrar("* = pendiente de pago"))

        l.Add(Linea("="c))
        l.Add(BOLD_TAG & "TOTAL RD$" & total.ToString("N2").PadLeft(W - 10))
        l.Add("Pago chofer: " & cabecera.PagoChofer.GetValueOrDefault().ToString("N2"))
        l.Add(Linea("="c))
        l.Add("")
        l.Add("")
        l.Add("")
        l.Add(Centrar("__________________   __________________"))
        l.Add(Centrar("      ENTREGA               RECIBE       "))
        l.Add("")
        l.Add(Linea("-"c))
        l.Add(Centrar("Gracias por su preferencia!"))
        l.Add(Centrar(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))
        l.Add("")
        l.Add(letra)
        l.Add("")

        ImprimirLineas(l)
    End Sub

    Public Shared Sub PrintCompra(compra As dtoComprasEdit,
                                   socio As dtoFichasSocioEdit,
                                   detalle As IEnumerable(Of dtoComprasDetList),
                                   letrero As String)
        Dim l As New List(Of String)
        l.Add(Linea())
        l.Add(Centrar(letrero))
        l.Add(Linea())
        l.Add("Compra: " & CStr(compra.IdCompra).PadRight(12) & "Fecha: " & compra.FecCompra)
        l.Add("Ficha : " & compra.IdFicha)
        l.Add("Socio : " & If(socio IsNot Nothing, socio.nombre, ""))
        l.Add(Linea("-"c))
        l.Add("PARTE  DESCRIPCION   CANT  PREC  IMPORTE")
        l.Add(Linea("-"c))

        Dim total As Decimal = 0
        For Each d In detalle
            Dim desc As String = If(d.Descripcion, "")
            If desc.Length > 13 Then desc = desc.Substring(0, 13)
            l.Add(CStr(d.IdParte).PadRight(6) & " " &
                  desc.PadRight(13) & " " &
                  d.Cantidad.ToString("N0").PadLeft(4) & " " &
                  d.Precio.ToString("N0").PadLeft(4) & " " &
                  d.Importe.ToString("N2").PadLeft(7))
            total += d.Importe
        Next

        l.Add(Linea())
        l.Add("TOTAL:" & total.ToString("N2").PadLeft(W - 6))
        If Not String.IsNullOrEmpty(compra.Comentario) Then
            l.Add("Nota: " & compra.Comentario)
        End If
        l.Add(Linea())
        l.Add("")
        l.Add("")
        l.Add("")

        ImprimirLineas(l)
    End Sub

    Public Class ReciboDetLine
        Public Property Seq As Integer
        Public Property IdFactura As Integer
        Public Property FecFactura As String
        ' Tipo de factura (Rodaje / Lavado); vacio si el recibo no lo identifica
        Public Property Tipo As String
        Public Property Cobrado As Decimal
    End Class

    Private Shared Function DescTipoFactura(tip As Integer) As String
        If tip = 4 Then Return "Rodaje"
        If tip = 8 Then Return "Lavado"
        Return ""
    End Function

    Public Shared Sub PrintReciboGeneric(compania As String, direccion As String,
                                          telefono As String, rnc As String,
                                          idRecibo As Integer, fecha As String,
                                          ficha As String, socio As String,
                                          importe As Decimal, comentario As String,
                                          detalle As List(Of ReciboDetLine),
                                          letrero As String, letra As String)
        Dim l As New List(Of String)
        'El nombre de la empresa no se imprime: el logo ya lo trae
        l.Add(Centrar(direccion))
        l.Add(Centrar("TEL.: " & telefono))
        l.Add(Centrar("RNC: " & rnc))
        l.Add(Linea())
        l.Add(Centrar(letrero))
        l.Add(Centrar("(" & letra & ")"))
        l.Add(Linea())
        l.Add("Recibo: " & CStr(idRecibo).PadRight(12) & "Fecha: " & fecha)
        l.Add("Ficha : " & ficha)
        l.Add("Socio : " & If(socio, ""))
        l.Add(Linea("-"c))
        l.Add("SEQ FACTURA  FECHA       COBRADO")
        l.Add(Linea("-"c))

        For Each d In detalle
            l.Add(d.Seq.ToString().PadLeft(3) & " " &
                  d.IdFactura.ToString("D6") & "  " &
                  If(d.FecFactura, "").PadRight(10) &
                  d.Cobrado.ToString("N2").PadLeft(10))
        Next

        l.Add(Linea())
        l.Add("TOTAL:" & importe.ToString("N2").PadLeft(W - 6))
        If Not String.IsNullOrEmpty(comentario) Then
            l.Add("Nota: " & comentario)
        End If
        l.Add(Linea())
        l.Add("")
        l.Add("")
        l.Add("")

        ImprimirLineas(l)
    End Sub

    Public Shared Function GenerarReciboHtml(compania As String, direccion As String,
                                             telefono As String, rnc As String,
                                             idRecibo As Integer, fecha As String,
                                             ficha As String, socio As String,
                                             importe As Decimal, comentario As String,
                                             detalle As List(Of ReciboDetLine),
                                             letrero As String,
                                             Optional letra As String = Nothing) As String
        Dim sb As New StringBuilder()

        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & compania & " - Recibo " & idRecibo & "</title>")
        sb.AppendLine("<style>")

        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")

        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")

        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")
        sb.AppendLine(".sep-double { border: none; border-top: 3px double #222; margin: 5px 0; }")

        sb.AppendLine(".doc-title { text-align: center; font-size: 13px; font-weight: 700; letter-spacing: 1px; padding: 4px 0; background: #222; color: #fff; margin: 4px 0; }")

        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 16mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")

        sb.AppendLine("table { width: 100%; border-collapse: collapse; font-size: 10px; margin-top: 2px; }")
        sb.AppendLine("table thead { background: #f0f0f0; }")
        sb.AppendLine("table th { font-weight: 700; font-size: 9px; text-transform: uppercase; text-align: left; padding: 3px 2px; border-bottom: 1px solid #222; color: #333; }")
        sb.AppendLine("table td { padding: 2px 2px; vertical-align: top; border-bottom: 1px dotted #ccc; }")
        sb.AppendLine("table tbody tr:last-child td { border-bottom: none; }")
        sb.AppendLine(".text-right { text-align: right; }")
        sb.AppendLine(".text-center { text-align: center; }")

        sb.AppendLine(".col-seq     { width: 10%; }")
        sb.AppendLine(".col-factura { width: 24%; }")
        sb.AppendLine(".col-fecha   { width: 30%; }")
        sb.AppendLine(".col-cobrado { width: 36%; }")
        sb.AppendLine(".col-tipo    { width: 16%; }")

        sb.AppendLine(".total-box { margin-top: 6px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")

        sb.AppendLine(".nota { font-size: 9px; font-style: italic; color: #555; margin-top: 5px; padding: 3px; background: #fafafa; border-left: 2px solid #999; padding-left: 6px; }")

        sb.AppendLine(".firmas { margin-top: 14mm; display: flex; justify-content: space-between; font-size: 9px; text-transform: uppercase; letter-spacing: 0.5px; }")
        sb.AppendLine(".firmas .casilla { width: 46%; text-align: center; }")
        sb.AppendLine(".firmas .linea-firma { border-top: 1px solid #222; margin-bottom: 3px; }")

        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")

        sb.AppendLine("@media print {")
        sb.AppendLine("  html, body { width: 80mm; }")
        sb.AppendLine("  .no-print { display: none !important; }")
        sb.AppendLine("  table, .total-box, .firmas { page-break-inside: avoid; }")
        sb.AppendLine("}")

        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("  .toolbar button:hover { background: #f0f0f0; }")
        sb.AppendLine("}")

        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")

        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")

        sb.Append(LogoHtml())

        ' El nombre de la empresa no se imprime: el logo ya lo trae
        sb.AppendLine("<div class='header'>")
        sb.AppendLine("  <div class='sub'>" & direccion & "<br/>Tel: " & telefono & "</div>")
        sb.AppendLine("</div>")
        sb.AppendLine("<div class='text-center'><b> RNC: " & rnc & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>" & fecha & "</b></div>")
        sb.AppendLine("<div class='sep'></div>")
        sb.AppendLine("<div class='text-center'><b>" & letrero & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>" & "No. " & idRecibo & "</b></div>")

        'sb.AppendLine("<div class='sep'></div>")

        'Dim tituloDoc As String = If(String.IsNullOrWhiteSpace(letrero), "RECIBO", letrero.Trim())
        'sb.AppendLine("<div class='doc-title'>" & tituloDoc & " #" & idRecibo & "</div>")

        sb.AppendLine("<div class='datos'>")
        'sb.AppendLine("  <div class='row'><span class='lbl'>Fecha:</span><span class='val'>" & fecha & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Ficha:</span><span class='val'>" & ficha & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Socio:</span><span class='val'>" & socio & "</span></div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        ' La columna Tipo (entre Fecha y Cobrado) solo aparece si alguna linea la trae
        Dim conTipo As Boolean = detalle.Any(Function(x) Not String.IsNullOrEmpty(x.Tipo))
        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr>")
        sb.AppendLine("    <th class='col-seq text-center'>#</th>")
        sb.AppendLine("    <th class='col-factura'>Factura</th>")
        sb.AppendLine("    <th class='col-fecha'>Fecha</th>")
        If conTipo Then sb.AppendLine("    <th class='col-tipo'>Tipo</th>")
        sb.AppendLine("    <th class='col-cobrado text-right'>Cobrado</th>")
        sb.AppendLine("  </tr></thead>")
        sb.AppendLine("  <tbody>")
        For Each d In detalle
            sb.AppendLine("    <tr><td class='text-center'>" & d.Seq & "</td><td>" & d.IdFactura.ToString("D6") & "</td><td>" & d.FecFactura & "</td>" & If(conTipo, "<td>" & d.Tipo & "</td>", "") & "<td class='text-right'>" & d.Cobrado.ToString("N2") & "</td></tr>")
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")

        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>TOTAL RD$</span>")
        sb.AppendLine("  <span class='total-val'>" & importe.ToString("N2") & "</span>")
        sb.AppendLine("</div>")

        If Not String.IsNullOrEmpty(comentario) Then
            sb.AppendLine("<div class='nota'>Nota: " & comentario & "</div>")
        End If

        sb.AppendLine("<div class='firmas'>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Despachado</div>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Recibido</div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='pie'>")
        sb.AppendLine("  &#161;Gracias por su preferencia!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & letra & "</div>")
            ' Dos lineas en blanco antes del corte de papel, igual que en el ticket ESC/POS.
            sb.AppendLine("  <br/><br/>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() {")
        sb.AppendLine("    setTimeout(function() { window.print(); }, 200);")
        sb.AppendLine("  });")
        sb.AppendLine("</script>")

        sb.AppendLine("</body></html>")

        Return sb.ToString()
    End Function

    ' Ticket de 80mm con las facturas pendientes de cobro a una fecha de corte (rodajes, controles).
    ' Usa la misma plantilla que facturas y recibos, sin casillas de firma ni agradecimiento.
    Public Shared Function GenerarNoCobradoHtml(compania As String, direccion As String,
                                                telefono As String, rnc As String,
                                                fechaCorte As Date, letrero As String,
                                                facturas As IEnumerable(Of dtoRptRodajesNoCobrado)) As String
        Dim enc = Function(s As String) System.Web.HttpUtility.HtmlEncode(If(s, ""))
        Dim sb As New StringBuilder()

        sb.AppendLine("<div class='header'>")
        sb.AppendLine("  <div class='sub'>" & direccion & "<br/>Tel: " & telefono & "</div>")
        sb.AppendLine("</div>")
        sb.AppendLine("<div class='text-center'><b> RNC: " & rnc & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>Al " & fechaCorte.ToString("dd/MM/yyyy") & "</b></div>")
        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='text-center'><b>" & enc(letrero) & "</b></div>")
        sb.AppendLine("<div class='sep'></div>")

        Dim total As Decimal = 0D
        Dim cantidad As Integer = 0
        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr>")
        sb.AppendLine("    <th>Ficha</th>")
        sb.AppendLine("    <th>Factura</th>")
        sb.AppendLine("    <th>Fecha</th>")
        Dim conTipo As Boolean = facturas.Any(Function(x) x.TipFactura <> 0)
        If conTipo Then sb.AppendLine("    <th>Tipo</th>")
        sb.AppendLine("    <th class='text-right'>Importe</th>")
        sb.AppendLine("  </tr></thead>")
        sb.AppendLine("  <tbody>")
        For Each f In facturas
            sb.AppendLine("    <tr><td>" & enc(f.IdFicha) & "</td><td>" & f.IdFactura.ToString("D6") & "</td><td>" &
                          If(f.FecFactura.HasValue, f.FecFactura.Value.ToString("dd/MM/yyyy"), "") & "</td>" &
                          If(conTipo, "<td>" & DescTipoFactura(f.TipFactura) & "</td>", "") & "<td class='text-right'>" &
                          f.Importe.ToString("N2") & "</td></tr>")
            total += f.Importe
            cantidad += 1
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")

        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>TOTAL RD$ (" & cantidad & ")</span>")
        sb.AppendLine("  <span class='total-val'>" & total.ToString("N2") & "</span>")
        sb.AppendLine("</div>")

        Return PlantillaTicketHtml(compania & " - " & letrero, sb.ToString(), Nothing, conFirmas:=False)
    End Function

    Public Shared Function GenerarReciboHtmlDto(compania As dtoCompaniasEdit,
                                                  recibo As dtoRecibosEdit,
                                                  socio As dtoFichasSocioEdit,
                                                  detalle As IEnumerable(Of dtoRecibosDetalleEdit),
                                                  letrero As String,
                                                  Optional letra As String = Nothing) As String
        Dim det As New List(Of ReciboDetLine)
        For Each d In detalle
            Dim dl As New ReciboDetLine()
            dl.Seq = d.Seq
            dl.IdFactura = d.IdFactura
            dl.FecFactura = If(d.FecFactura.HasValue, d.FecFactura.Value.ToString("dd/MM/yyyy"), "")
            dl.Tipo = DescTipoFactura(d.TipFactura)
            dl.Cobrado = d.Cobrado
            det.Add(dl)
        Next
        Return GenerarReciboHtml(CStr(compania.NombreComp), CStr(compania.Direccion),
                                  CStr(compania.Telefono), CStr(compania.Rnc),
                                  recibo.IdRecibo, CStr(recibo.FecRecibo),
                                  CStr(recibo.IdFicha), If(socio IsNot Nothing, socio.nombre, ""),
                                  recibo.Importe, CStr(recibo.Comentario), det, letrero, letra)
    End Function

    Public Shared Function GenerarReciboHtmlFromListDto(compania As dtoCompaniasEdit,
                                                         recibo As dtoRecibosEdit,
                                                         socio As dtoFichasSocioEdit,
                                                         detalle As IEnumerable(Of dtoRecibosDetalleList),
                                                         letrero As String,
                                                         Optional letra As String = Nothing) As String
        Dim det As New List(Of ReciboDetLine)
        For Each d In detalle
            Dim dl As New ReciboDetLine()
            dl.Seq = d.Seq
            dl.IdFactura = d.IdFactura
            dl.FecFactura = If(d.FecFactura.HasValue, d.FecFactura.Value.ToString("dd/MM/yyyy"), "")
            dl.Tipo = DescTipoFactura(d.TipFactura)
            dl.Cobrado = d.Cobrado
            det.Add(dl)
        Next
        Return GenerarReciboHtml(CStr(compania.NombreComp), CStr(compania.Direccion),
                                  CStr(compania.Telefono), CStr(compania.Rnc),
                                  recibo.IdRecibo, CStr(recibo.FecRecibo),
                                  CStr(recibo.IdFicha), If(socio IsNot Nothing, socio.nombre, ""),
                                  recibo.Importe, CStr(recibo.Comentario), det, letrero, letra)
    End Function

    Private Shared Function HtmlCabecera() As String
        Dim sb As New StringBuilder()
        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html><head><meta charset='utf-8'/>")
        sb.AppendLine("<style>")
        sb.AppendLine("  body { font-family: Calibri, Arial, sans-serif; color: #333; max-width: 600px; margin: 0 auto; padding: 20px; }")
        sb.AppendLine("  .header { text-align: center; border-bottom: 2px solid #2c3e50; padding-bottom: 10px; margin-bottom: 15px; }")
        sb.AppendLine("  .header h2 { margin: 0; color: #2c3e50; }")
        sb.AppendLine("  .header p { margin: 2px 0; font-size: 13px; color: #555; }")
        sb.AppendLine("  .letrero { text-align: center; background: #2c3e50; color: #fff; padding: 8px; font-size: 16px; font-weight: bold; margin: 10px 0; }")
        sb.AppendLine("  .info { margin: 10px 0; }")
        sb.AppendLine("  .info td { padding: 3px 10px 3px 0; }")
        sb.AppendLine("  .info td.lbl { font-weight: bold; color: #2c3e50; white-space: nowrap; }")
        sb.AppendLine("  table.detalle { width: 100%; border-collapse: collapse; margin: 10px 0; }")
        sb.AppendLine("  table.detalle th { background: #34495e; color: #fff; padding: 6px 8px; text-align: left; font-size: 13px; }")
        sb.AppendLine("  table.detalle td { padding: 5px 8px; border-bottom: 1px solid #ddd; font-size: 13px; }")
        sb.AppendLine("  table.detalle tr:nth-child(even) { background: #f9f9f9; }")
        sb.AppendLine("  .total { text-align: right; font-size: 18px; font-weight: bold; color: #2c3e50; margin: 10px 0; padding: 8px; border-top: 2px solid #2c3e50; }")
        sb.AppendLine("  .nota { font-style: italic; color: #666; margin: 8px 0; }")
        sb.AppendLine("  .pie { text-align: center; font-size: 11px; color: #999; margin-top: 20px; border-top: 1px solid #ddd; padding-top: 8px; }")
        sb.AppendLine("</style></head><body>")
        sb.Append(LogoHtml())
        Return sb.ToString()
    End Function

    Public Shared Function GenerarFacturaHtml(factura As dtoFacturasEdit,
                                               socio As dtoFichasSocioEdit,
                                               detalle As IEnumerable(Of dtoFacturasDetalleList),
                                               letrero As String,
                                               Optional letra As String = Nothing,
                                               Optional compania As dtoCompaniasEdit = Nothing) As String
        Dim sb As New StringBuilder()
        Dim DescCondicion As String = If(factura.Condicion = 1, "EFECTIVO", "CREDITO")

        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & If(compania IsNot Nothing, compania.NombreComp, "") & " - Factura " & factura.IdFactura & "</title>")
        sb.AppendLine("<style>")

        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")

        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")

        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")

        sb.AppendLine(".doc-title { text-align: center; font-size: 13px; font-weight: 700; letter-spacing: 1px; padding: 4px 0; background: #222; color: #fff; margin: 4px 0; }")

        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 16mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")

        sb.AppendLine("table { width: 100%; border-collapse: collapse; font-size: 10px; margin-top: 2px; }")
        sb.AppendLine("table thead { background: #f0f0f0; }")
        sb.AppendLine("table th { font-weight: 700; font-size: 9px; text-transform: uppercase; text-align: left; padding: 3px 2px; border-bottom: 1px solid #222; color: #333; }")
        sb.AppendLine("table td { padding: 2px 2px; vertical-align: top; border-bottom: 1px dotted #ccc; }")
        sb.AppendLine("table tbody tr:last-child td { border-bottom: none; }")
        sb.AppendLine(".text-right { text-align: right; }")
        sb.AppendLine(".text-center { text-align: center; }")
        sb.AppendLine(".descripcion { font-weight: 600; }")

        sb.AppendLine(".col-desc   { width: 38%; }")
        sb.AppendLine(".col-precio { width: 22%; }")
        sb.AppendLine(".col-cant   { width: 12%; }")
        sb.AppendLine(".col-total  { width: 28%; }")

        sb.AppendLine(".totales { margin-top: 6px; font-size: 11px; }")
        sb.AppendLine(".totales .fila { display: flex; justify-content: flex-end; padding: 2px 0; }")
        sb.AppendLine(".totales .etq { width: 28mm; text-align: right; padding-right: 4px; color: #444; }")
        sb.AppendLine(".totales .val { width: 26mm; text-align: right; font-weight: 600; }")
        sb.AppendLine(".total-box { margin-top: 4px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")

        sb.AppendLine(".firmas { margin-top: 14mm; display: flex; justify-content: space-between; font-size: 9px; text-transform: uppercase; letter-spacing: 0.5px; }")
        sb.AppendLine(".firmas .casilla { width: 46%; text-align: center; }")
        sb.AppendLine(".firmas .linea-firma { border-top: 1px solid #222; margin-bottom: 3px; }")

        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")

        sb.AppendLine("@media print {")
        sb.AppendLine("  html, body { width: 80mm; }")
        sb.AppendLine("  .no-print { display: none !important; }")
        sb.AppendLine("  table, .total-box, .firmas { page-break-inside: avoid; }")
        sb.AppendLine("}")

        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("  .toolbar button:hover { background: #f0f0f0; }")
        sb.AppendLine("}")

        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")

        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")

        sb.Append(LogoHtml())

        If compania IsNot Nothing Then
            sb.AppendLine("<div class='header'>")
            'J.ROA sb.AppendLine("  <div class='logo'>" & If(compania.NombreComp, "") & "</div>")
            sb.AppendLine("  <div class='sub'>" & If(compania.Direccion, "") & "<br/>Tel: " & If(compania.Telefono, "") & "</div>")
            sb.AppendLine("</div>")
        End If
        sb.AppendLine("<div class='text-center'><b>" & " &bull; RNC: " & If(compania.Rnc, "") & "</div>")
        sb.AppendLine("<div class='text-center'><b>" & ParseFecha(factura.FecFactura).ToString("dd/MM/yyyy") & "</b></div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='text-center'><b>" & letrero & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>" & "No. " & factura.IdFactura & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Ficha:</span><span class='val'>" & If(factura.IdFicha, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Chofer:</span><span class='val'>" & If(factura.Chofer, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Socio:</span><span class='val'>" & If(socio IsNot Nothing, socio.nombre, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Condicion:</span><span class='val'>" & DescCondicion & "</span></div>")
        If factura.Condicion <> 1 Then
            sb.AppendLine("  <div class='row'><span class='lbl'>Autoriza:</span><span class='val'>" & If(factura.Autorizador, "") & "</span></div>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr>")
        sb.AppendLine("    <th class='col-desc'>Descripcion</th>")
        sb.AppendLine("    <th class='col-precio text-right'>Precio</th>")
        sb.AppendLine("    <th class='col-cant text-center'>Cant</th>")
        sb.AppendLine("    <th class='col-total text-right'>Total</th>")
        sb.AppendLine("  </tr></thead>")
        sb.AppendLine("  <tbody>")
        Dim subtotal As Decimal = 0
        For Each d In detalle
            sb.AppendLine("    <tr><td class='descripcion'>" & If(d.Descripcion, "") & "</td><td class='text-right'>" & d.Precio.ToString("N2") & "</td><td class='text-center'>" & d.Cantidad & "</td><td class='text-right'>" & d.Importe.ToString("N2") & "</td></tr>")
            subtotal += d.Importe
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")

        sb.AppendLine("<div class='sep-bold'></div>")

        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>TOTAL RD$</span>")
        sb.AppendLine("  <span class='total-val'>" & subtotal.ToString("N2") & "</span>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='firmas'>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Despachado</div>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Recibido</div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='pie'>")
        sb.AppendLine("  &#161;Gracias por su preferencia!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & letra & "</div>")
            ' Dos lineas en blanco antes del corte de papel, igual que en el ticket ESC/POS.
            sb.AppendLine("  <br/>")
            sb.AppendLine("  <br/>")
            sb.AppendLine(".")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() {")
        sb.AppendLine("    setTimeout(function() { window.print(); }, 200);")
        sb.AppendLine("  });")
        sb.AppendLine("</script>")

        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    ' Recibo de envio (en_EnviosFac.aspx), version HTML para impresion en el
    ' navegador (ver comentario de AbrirParaImprimir). Mismo estilo/plantilla
    ' que GenerarFacturaHtml, pero con las secciones ENVIA/RECIBE del ticket
    ' fisico en vez de un detalle de renglones (el envio es un solo "paquete").
    Public Shared Function GenerarEnvioHtml(envio As DtoEnvioFacList,
                                             letrero As String,
                                             Optional letra As String = Nothing,
                                             Optional compania As dtoCompaniasEdit = Nothing,
                                             Optional usuario As String = Nothing) As String
        Dim sb As New StringBuilder()
        Dim Fecha As String = If(envio.FecFactura.HasValue, envio.FecFactura.Value.ToString("dd/MM/yyyy"), "")
        Dim Importe As Decimal = envio.Importe.GetValueOrDefault()

        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & If(compania IsNot Nothing, compania.NombreComp, "") & " - Envio " & envio.NumFactura & "</title>")
        sb.AppendLine("<style>")

        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")

        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")

        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")

        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 18mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")
        sb.AppendLine(".seccion-titulo { font-weight: 700; font-size: 10px; text-transform: uppercase; margin-top: 4px; }")

        sb.AppendLine("table { width: 100%; border-collapse: collapse; font-size: 10px; margin-top: 2px; }")
        sb.AppendLine("table thead { background: #f0f0f0; }")
        sb.AppendLine("table th { font-weight: 700; font-size: 9px; text-transform: uppercase; text-align: left; padding: 3px 2px; border-bottom: 1px solid #222; color: #333; }")
        sb.AppendLine("table td { padding: 2px 2px; vertical-align: top; border-bottom: 1px dotted #ccc; }")
        sb.AppendLine("table tbody tr:last-child td { border-bottom: none; }")
        sb.AppendLine(".text-right { text-align: right; }")
        sb.AppendLine(".text-center { text-align: center; }")
        sb.AppendLine(".descripcion { font-weight: 600; }")

        sb.AppendLine(".col-desc { width: 46%; }")
        sb.AppendLine(".col-cant { width: 20%; }")
        sb.AppendLine(".col-monto { width: 34%; }")

        sb.AppendLine(".total-box { margin-top: 4px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")
        sb.AppendLine(".estado-pago { text-align: center; font-size: 11px; font-weight: 800; letter-spacing: 1px; text-transform: uppercase; padding: 3px; margin-top: 3px; }")
        sb.AppendLine(".estado-pago.pagado { color: #1a7a1a; }")
        sb.AppendLine(".estado-pago.pendiente { color: #b30000; }")
        sb.AppendLine(".cant-paquetes { text-align: right; font-size: 9px; color: #444; margin-top: 3px; }")

        sb.AppendLine(".nota { font-size: 9px; font-style: italic; color: #555; margin-top: 5px; padding: 3px; background: #fafafa; border-left: 2px solid #999; padding-left: 6px; }")

        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")

        sb.AppendLine("@media print {")
        sb.AppendLine("  html, body { width: 80mm; }")
        sb.AppendLine("  .no-print { display: none !important; }")
        sb.AppendLine("  table, .total-box { page-break-inside: avoid; }")
        sb.AppendLine("}")

        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("  .toolbar button:hover { background: #f0f0f0; }")
        sb.AppendLine("}")

        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")

        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")

        sb.Append(LogoHtml())

        If compania IsNot Nothing Then
            sb.AppendLine("<div class='header'>")
            'J.ROA sb.AppendLine("  <div class='logo'>" & If(compania.NombreComp, "") & "</div>")
            sb.AppendLine("  <div class='sub'>" & If(compania.Direccion, "") & "<br/>Tel: " & If(compania.Telefono, "") & " &bull; RNC: " & If(compania.Rnc, "") & "</div>")
            sb.AppendLine("</div>")
        End If

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='text-center'><b>" & letrero & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>No.: " & envio.NumFactura & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Fecha:</span><span class='val'>" & Fecha & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Hora:</span><span class='val'>" & DateTime.Now.ToString("hh:mm tt") & "</span></div>")
        If Not String.IsNullOrEmpty(usuario) Then
            sb.AppendLine("  <div class='row'><span class='lbl'>Usuario:</span><span class='val'>" & usuario & "</span></div>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='seccion-titulo'>Envia: " & If(envio.QuienEnvia, "") & "</div>")
        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Tel:</span><span class='val'>" & If(envio.TelEnvia, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Cedula:</span><span class='val'>" & ClsFunciones.EditarCedula(envio.Cedula) & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Origen:</span><span class='val'>" & If(envio.DescParada, "") & "</span></div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='seccion-titulo'>Recibe: " & If(envio.QuienRecibe, "") & "</div>")
        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Tel:</span><span class='val'>" & If(envio.TelRecibe, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Cedula:</span><span class='val'>" & ClsFunciones.EditarCedula(envio.CedulaRecibe) & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Destino:</span><span class='val'>" & If(envio.DescParadaDestino, "") & "</span></div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr>")
        sb.AppendLine("    <th class='col-desc'>Descripcion</th>")
        sb.AppendLine("    <th class='col-cant text-center'>Cant</th>")
        sb.AppendLine("    <th class='col-monto text-right'>Monto</th>")
        sb.AppendLine("  </tr></thead>")
        sb.AppendLine("  <tbody>")
        sb.AppendLine("    <tr><td class='descripcion'>PAQUETE</td><td class='text-center'>1</td><td class='text-right'>" & Importe.ToString("N2") & "</td></tr>")
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")

        If Not String.IsNullOrEmpty(envio.Comentario) Then
            sb.AppendLine("<div class='nota'>Nota: " & envio.Comentario & "</div>")
        End If

        sb.AppendLine("<div class='sep-bold'></div>")

        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>TOTAL RD$</span>")
        sb.AppendLine("  <span class='total-val'>" & Importe.ToString("N2") & "</span>")
        sb.AppendLine("</div>")
        If envio.Pagado Then
            sb.AppendLine("<div class='estado-pago pagado'>*** Pagado ***</div>")
        Else
            sb.AppendLine("<div class='estado-pago pendiente'>*** Pendiente de pago ***</div>")
        End If
        sb.AppendLine("<div class='cant-paquetes'>Cantidad de paquetes: 1.00</div>")

        sb.AppendLine("<div class='nota'>No somos responsables de paquetes no declarados en el Recibo.</div>")

        sb.AppendLine("<div class='pie'>")
        sb.AppendLine("  &#161;&#161;GRACIAS POR PREFERIR NUESTROS SERVICIOS!!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & letra & "</div>")
            sb.AppendLine("  <br/>")
            sb.AppendLine("  <br/>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() {")
        sb.AppendLine("    setTimeout(function() { window.print(); }, 200);")
        sb.AppendLine("  });")
        sb.AppendLine("</script>")

        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    ' Recibo de ENTREGA de un envio (en_EnviosRec.aspx), version HTML igual
    ' que los demas tickets. Si el envio no estaba pagado se muestra lo
    ' cobrado a la entrega.
    Public Shared Function GenerarEntregaHtml(envio As DtoEnvioFacList,
                                               numRecibo As Integer,
                                               fecha As Date,
                                               hora As String,
                                               recibe As String,
                                               cedula As String,
                                               despacha As String,
                                               cobrado As Decimal,
                                               letrero As String,
                                               Optional letra As String = Nothing,
                                               Optional compania As dtoCompaniasEdit = Nothing) As String
        Dim sb As New StringBuilder()

        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & If(compania IsNot Nothing, compania.NombreComp, "") & " - Entrega " & numRecibo & "</title>")
        sb.AppendLine("<style>")
        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")
        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")
        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")
        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 18mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")
        sb.AppendLine(".text-center { text-align: center; }")
        sb.AppendLine(".total-box { margin-top: 4px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")
        sb.AppendLine(".estado-pago { text-align: center; font-size: 11px; font-weight: 800; letter-spacing: 1px; text-transform: uppercase; padding: 3px; margin-top: 3px; color: #1a7a1a; }")
        sb.AppendLine(".firmas { margin-top: 14mm; display: flex; justify-content: space-between; font-size: 9px; text-transform: uppercase; letter-spacing: 0.5px; }")
        sb.AppendLine(".firmas .casilla { width: 46%; text-align: center; }")
        sb.AppendLine(".firmas .linea-firma { border-top: 1px solid #222; margin-bottom: 3px; }")
        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")
        sb.AppendLine("@media print { html, body { width: 80mm; } .no-print { display: none !important; } .total-box, .firmas { page-break-inside: avoid; } }")
        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("}")
        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")

        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")

        sb.Append(LogoHtml())

        If compania IsNot Nothing Then
            sb.AppendLine("<div class='header'>")
            'J.ROA sb.AppendLine("  <div class='logo'>" & If(compania.NombreComp, "") & "</div>")
            sb.AppendLine("  <div class='sub'>" & If(compania.Direccion, "") & "<br/>Tel: " & If(compania.Telefono, "") & " &bull; RNC: " & If(compania.Rnc, "") & "</div>")
            sb.AppendLine("</div>")
        End If

        sb.AppendLine("<div class='sep'></div>")
        sb.AppendLine("<div class='text-center'><b>" & letrero & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>Recibo: " & numRecibo & " &bull; No.: " & envio.NumFactura & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Fecha:</span><span class='val'>" & fecha.ToString("dd/MM/yyyy") & " " & hora & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Envia:</span><span class='val'>" & If(envio.QuienEnvia, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Origen:</span><span class='val'>" & If(envio.DescParada, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Destino:</span><span class='val'>" & If(envio.DescParadaDestino, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Recibe:</span><span class='val'>" & If(recibe, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Cedula:</span><span class='val'>" & ClsFunciones.EditarCedula(cedula) & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Despacha:</span><span class='val'>" & If(despacha, "") & "</span></div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep-bold'></div>")
        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>COBRADO RD$</span>")
        sb.AppendLine("  <span class='total-val'>" & cobrado.ToString("N2") & "</span>")
        sb.AppendLine("</div>")
        If cobrado > 0 Then
            sb.AppendLine("<div class='estado-pago'>*** Pagado a la entrega ***</div>")
        Else
            sb.AppendLine("<div class='estado-pago'>*** Envio pagado ***</div>")
        End If

        sb.AppendLine("<div class='firmas'>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Despacha</div>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Recibe</div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='pie'>")
        sb.AppendLine("  &#161;&#161;GRACIAS POR PREFERIR NUESTROS SERVICIOS!!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & letra & "</div>")
            sb.AppendLine("  <br/>")
            sb.AppendLine("  <br/>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() { setTimeout(function() { window.print(); }, 200); });")
        sb.AppendLine("</script>")

        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    ' Agencias destino distintas de las facturas del traslado, separadas por
    ' coma (el destino se guarda por factura, un traslado puede tener varios).
    Private Shared Function DestinosEnvioLote(detalle As IEnumerable(Of DtoEnvEnviosDetalleEdit)) As String
        Return String.Join(", ", detalle.Where(Function(d) Not String.IsNullOrWhiteSpace(d.DescAgenciaDestino)) _
                                        .Select(Function(d) d.DescAgenciaDestino).Distinct())
    End Function

    ' Version HTML del recibo de TRASLADO (env_envios.aspx), mismo estilo
    ' que GenerarEnvioHtml. Cada linea del detalle marca "Pend." en la
    ' ultima columna si ese envio individual aun no fue pagado por quien
    ' envia (envFacturas.Pagado = 0); si ya esta pagado, queda en blanco.
    Public Shared Function GenerarEnvioLoteHtml(cabecera As DtoEnvEnviosEdit,
                                                 detalle As IEnumerable(Of DtoEnvEnviosDetalleEdit),
                                                 letrero As String,
                                                 Optional letra As String = Nothing,
                                                 Optional compania As dtoCompaniasEdit = Nothing) As String
        Dim sb As New StringBuilder()
        Dim Fecha As String = If(cabecera.Fecha.HasValue, cabecera.Fecha.Value.ToString("dd/MM/yyyy"), "")

        sb.AppendLine("<!DOCTYPE html>")
        sb.AppendLine("<html lang='es'>")
        sb.AppendLine("<head>")
        sb.AppendLine("<meta charset='UTF-8' />")
        sb.AppendLine("<meta http-equiv='X-UA-Compatible' content='IE=edge' />")
        sb.AppendLine("<title>" & If(compania IsNot Nothing, compania.NombreComp, "") & " - Recibo Traslado " & cabecera.NumEnvio & "</title>")
        sb.AppendLine("<style>")

        sb.AppendLine("@page { size: 80mm auto; margin: 0; }")
        sb.AppendLine("* { box-sizing: border-box; margin: 0; padding: 0; }")
        sb.AppendLine("html, body { width: 80mm; font-family: 'Segoe UI','Arial',sans-serif; font-size: 11px; color: #222; background: #fff; line-height: 1.35; }")
        sb.AppendLine("body { padding: 0 4mm 8mm 4mm; }")

        sb.AppendLine(".header { text-align: center; padding-bottom: 5px; }")
        sb.AppendLine(".header .logo { font-size: 16px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #1a1a1a; margin-bottom: 2px; }")
        sb.AppendLine(".header .sub { font-size: 9px; color: #555; line-height: 1.4; }")

        sb.AppendLine(".sep { border: none; border-top: 1px dashed #999; margin: 5px 0; }")
        sb.AppendLine(".sep-bold { border: none; border-top: 2px solid #222; margin: 5px 0; }")

        sb.AppendLine(".datos { font-size: 10px; padding: 3px 0; }")
        sb.AppendLine(".datos .row { display: flex; margin: 2px 0; }")
        sb.AppendLine(".datos .lbl { font-weight: 700; width: 18mm; flex-shrink: 0; color: #333; font-size: 9px; text-transform: uppercase; }")
        sb.AppendLine(".datos .val { flex: 1; }")

        sb.AppendLine("table { width: 100%; border-collapse: collapse; font-size: 10px; margin-top: 2px; }")
        sb.AppendLine("table thead { background: #f0f0f0; }")
        sb.AppendLine("table th { font-weight: 700; font-size: 9px; text-transform: uppercase; text-align: left; padding: 3px 2px; border-bottom: 1px solid #222; color: #333; }")
        sb.AppendLine("table td { padding: 2px 2px; vertical-align: top; border-bottom: 1px dotted #ccc; }")
        sb.AppendLine("table tbody tr:last-child td { border-bottom: none; }")
        sb.AppendLine(".text-right { text-align: right; }")
        sb.AppendLine(".text-center { text-align: center; }")

        sb.AppendLine(".col-factura { width: 18%; }")
        sb.AppendLine(".col-recibe  { width: 44%; }")
        sb.AppendLine(".col-importe { width: 22%; }")
        sb.AppendLine(".col-pend    { width: 16%; }")
        sb.AppendLine(".pend { color: #b30000; font-weight: 800; }")

        sb.AppendLine(".total-box { margin-top: 4px; padding: 5px 4px; border-top: 2px solid #222; border-bottom: 2px solid #222; display: flex; justify-content: space-between; align-items: center; }")
        sb.AppendLine(".total-box .total-lbl { font-size: 12px; font-weight: 700; color: #222; }")
        sb.AppendLine(".total-box .total-val { font-size: 14px; font-weight: 800; color: #000; }")
        sb.AppendLine(".pago-chofer { text-align: right; font-size: 10px; color: #333; margin-top: 3px; }")

        sb.AppendLine(".firmas { margin-top: 14mm; display: flex; justify-content: space-between; font-size: 9px; text-transform: uppercase; letter-spacing: 0.5px; }")
        sb.AppendLine(".firmas .casilla { width: 46%; text-align: center; }")
        sb.AppendLine(".firmas .linea-firma { border-top: 1px solid #222; margin-bottom: 3px; }")

        sb.AppendLine(".pie { text-align: center; margin-top: 6mm; font-size: 9px; color: #777; }")
        sb.AppendLine(".pie .fecha-gen { font-size: 8px; color: #aaa; margin-top: 2px; }")
        sb.AppendLine(".pie .copia-marca { font-size: 10px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: #444; margin-top: 4px; }")

        sb.AppendLine("@media print {")
        sb.AppendLine("  html, body { width: 80mm; }")
        sb.AppendLine("  .no-print { display: none !important; }")
        sb.AppendLine("  table, .total-box, .firmas { page-break-inside: avoid; }")
        sb.AppendLine("}")

        sb.AppendLine("@media screen {")
        sb.AppendLine("  body { width: 80mm; margin: 30px auto; box-shadow: 0 2px 16px rgba(0,0,0,0.15); border-radius: 2px; }")
        sb.AppendLine("  html { background: #e8e8e8; }")
        sb.AppendLine("  .toolbar { position: fixed; top: 12px; right: 12px; background: #222; color: #fff; padding: 10px 16px; border-radius: 6px; font-family: 'Segoe UI',Arial,sans-serif; font-size: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }")
        sb.AppendLine("  .toolbar button { padding: 8px 16px; cursor: pointer; font-size: 12px; background: #fff; color: #222; border: none; border-radius: 4px; font-weight: 600; }")
        sb.AppendLine("  .toolbar button:hover { background: #f0f0f0; }")
        sb.AppendLine("}")

        sb.AppendLine("</style>")
        sb.AppendLine("</head>")
        sb.AppendLine("<body>")

        sb.AppendLine("<div class='toolbar no-print'>")
        sb.AppendLine("  <button onclick='window.print()'>&#128424; Imprimir</button>")
        sb.AppendLine("</div>")

        sb.Append(LogoHtml())

        If compania IsNot Nothing Then
            sb.AppendLine("<div class='header'>")
            'J.ROA sb.AppendLine("  <div class='logo'>" & If(compania.NombreComp, "") & "</div>")
            sb.AppendLine("  <div class='sub'>" & If(compania.Direccion, "") & "<br/>Tel: " & If(compania.Telefono, "") & " &bull; RNC: " & If(compania.Rnc, "") & "</div>")
            sb.AppendLine("</div>")
        End If
        sb.AppendLine("<div class='text-center'><b>" & Fecha & "</b></div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<div class='text-center'><b>" & letrero & "</b></div>")
        sb.AppendLine("<div class='text-center'><b>Recibo: " & cabecera.NumEnvio & "</b></div>")

        sb.AppendLine("<div class='datos'>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Origen:</span><span class='val'>" & If(cabecera.DescAgencia, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Destino:</span><span class='val'>" & DestinosEnvioLote(detalle) & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Ficha:</span><span class='val'>" & If(cabecera.IdFicha, "") & "</span></div>")
        sb.AppendLine("  <div class='row'><span class='lbl'>Chofer:</span><span class='val'>" & If(cabecera.Apodo, "") & "</span></div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='sep'></div>")

        sb.AppendLine("<table>")
        sb.AppendLine("  <thead><tr>")
        sb.AppendLine("    <th class='col-factura'>Factura</th>")
        sb.AppendLine("    <th class='col-recibe'>Recibe</th>")
        sb.AppendLine("    <th class='col-importe text-right'>Importe</th>")
        sb.AppendLine("    <th class='col-pend text-center'>Estado</th>")
        sb.AppendLine("  </tr></thead>")
        sb.AppendLine("  <tbody>")
        Dim total As Decimal = 0
        For Each d In detalle
            sb.AppendLine("    <tr><td>" & d.NumFactura.ToString("D6") & "</td><td>" & If(d.QuienRecibe, "") & "</td><td class='text-right'>" & d.Importe.GetValueOrDefault().ToString("N2") & "</td><td class='text-center'>" & If(d.Pagado, "", "<span class='pend'>Pend.</span>") & "</td></tr>")
            total += d.Importe.GetValueOrDefault()
        Next
        sb.AppendLine("  </tbody>")
        sb.AppendLine("</table>")

        sb.AppendLine("<div class='sep-bold'></div>")

        sb.AppendLine("<div class='total-box'>")
        sb.AppendLine("  <span class='total-lbl'>TOTAL RD$</span>")
        sb.AppendLine("  <span class='total-val'>" & total.ToString("N2") & "</span>")
        sb.AppendLine("</div>")
        sb.AppendLine("<div class='pago-chofer'>Pago chofer: RD$ " & cabecera.PagoChofer.GetValueOrDefault().ToString("N2") & "</div>")

        sb.AppendLine("<div class='firmas'>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Entrega</div>")
        sb.AppendLine("  <div class='casilla'><div class='linea-firma'></div>Recibe</div>")
        sb.AppendLine("</div>")

        sb.AppendLine("<div class='pie'>")
        sb.AppendLine("  &#161;Gracias por su preferencia!")
        sb.AppendLine("  <div class='fecha-gen'>" & DateTime.Now.ToString("dd/MM/yyyy HH:mm") & "</div>")
        If Not String.IsNullOrWhiteSpace(letra) Then
            sb.AppendLine("  <div class='copia-marca'>" & letra & "</div>")
            sb.AppendLine("  <br/>")
            sb.AppendLine("  <br/>")
        End If
        sb.AppendLine("</div>")

        sb.AppendLine("<script>")
        sb.AppendLine("  window.addEventListener('load', function() {")
        sb.AppendLine("    setTimeout(function() { window.print(); }, 200);")
        sb.AppendLine("  });")
        sb.AppendLine("</script>")

        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    Public Shared Function GenerarCompraHtml(compra As dtoComprasEdit,
                                              socio As dtoFichasSocioEdit,
                                              detalle As IEnumerable(Of dtoComprasDetList),
                                              letrero As String) As String
        Dim sb As New StringBuilder()
        sb.Append(HtmlCabecera())

        sb.AppendLine("<div class='letrero'>" & letrero & "</div>")

        sb.AppendLine("<table class='info'>")
        sb.AppendLine("  <tr><td class='lbl'>Compra:</td><td>" & compra.IdCompra & "</td><td class='lbl'>Fecha:</td><td>" & compra.FecCompra & "</td></tr>")
        sb.AppendLine("  <tr><td class='lbl'>Ficha:</td><td>" & compra.IdFicha & "</td><td class='lbl'>Socio:</td><td>" & If(socio IsNot Nothing, socio.nombre, "") & "</td></tr>")
        sb.AppendLine("</table>")

        sb.AppendLine("<table class='detalle'>")
        sb.AppendLine("  <tr><th>Parte</th><th>Descripcion</th><th style='text-align:right'>Cant</th><th style='text-align:right'>Precio</th><th style='text-align:right'>Importe</th></tr>")
        Dim total As Decimal = 0
        For Each d In detalle
            sb.AppendLine("  <tr><td>" & d.IdParte & "</td><td>" & d.Descripcion & "</td><td style='text-align:right'>" & d.Cantidad & "</td><td style='text-align:right'>RD$ " & d.Precio.ToString("N2") & "</td><td style='text-align:right'>RD$ " & d.Importe.ToString("N2") & "</td></tr>")
            total += d.Importe
        Next
        sb.AppendLine("</table>")

        sb.AppendLine("<div class='total'>TOTAL: RD$ " & total.ToString("N2") & "</div>")

        If Not String.IsNullOrEmpty(compra.Comentario) Then
            sb.AppendLine("<p class='nota'>Nota: " & compra.Comentario & "</p>")
        End If

        sb.AppendLine("<div class='pie'>Documento generado el " & DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss") & "</div>")
        sb.AppendLine("</body></html>")
        Return sb.ToString()
    End Function

    Public Shared Function HtmlToBytes(html As String) As Byte()
        Return Encoding.UTF8.GetBytes(html)
    End Function

    ' === Entrega del ticket al navegador del usuario ===
    ' La app corre en Azure App Service: no tiene acceso a la impresora POS
    ' conectada a la laptop de cada usuario, asi que la impresion ESC/POS
    ' directa (ImprimirLineas/RawPrinterHelper) nunca llega a imprimir nada.
    ' En su lugar, el HTML ya generado (Generar*Html, con el mismo contenido
    ' que el ticket ESC/POS) se guarda unos minutos y se carga en un iframe
    ' oculto dentro de la misma pagina; ese iframe dispara su propio
    ' window.print() al cargar, imprimiendo en la impresora que Windows
    ' tenga configurada en esa maquina -- sin abrir ninguna pestana ni
    ' ventana nueva, para que el bloqueador de ventanas emergentes del
    ' navegador nunca lo detenga (window.open() despues de un postback no
    ' cuenta como un gesto directo del usuario y Chrome lo bloquea en
    ' silencio; insertar un iframe no dispara ese bloqueo). Funciona igual
    ' sin importar la ciudad o cuantos usuarios impriman al mismo tiempo,
    ' porque cada quien imprime desde su propio navegador.
    Private Shared ReadOnly TicketVigencia As TimeSpan = TimeSpan.FromMinutes(5)

    Public Shared Function GuardarTicket(html As String) As String
        Dim clave As String = Guid.NewGuid().ToString("N")
        HttpRuntime.Cache.Insert("ticketPOS_" & clave, html, Nothing,
                                  DateTime.UtcNow.Add(TicketVigencia), Cache.NoSlidingExpiration)
        Return clave
    End Function

    Public Shared Function TomarTicket(clave As String) As String
        If String.IsNullOrEmpty(clave) Then Return Nothing
        Dim cacheKey As String = "ticketPOS_" & clave
        Dim html As String = TryCast(HttpRuntime.Cache.Get(cacheKey), String)
        If html IsNot Nothing Then HttpRuntime.Cache.Remove(cacheKey)
        Return html
    End Function

    Public Shared Sub AbrirParaImprimir(pagina As Page, html As String)
        If pagina Is Nothing OrElse String.IsNullOrEmpty(html) Then Return
        Dim clave As String = GuardarTicket(html)
        Dim url As String = pagina.ResolveUrl("~/Print/Ticket.ashx?k=" & clave)
        Dim script As String =
            "(function(){" &
            "var f=document.createElement('iframe');" &
            "f.style.position='fixed';f.style.right='0';f.style.bottom='0';f.style.width='0';f.style.height='0';f.style.border='0';" &
            "f.src='" & url & "';" &
            "document.body.appendChild(f);" &
            "})();"
        pagina.ClientScript.RegisterStartupScript(pagina.GetType(), "abrirTicket_" & clave, script, True)
    End Sub

End Class
