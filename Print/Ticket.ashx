0<%@ WebHandler Language="VB" Class="Ticket" %>

Imports System
Imports System.Web

''' <summary>
''' Entrega el ticket (factura/recibo/compra) generado por Class_POSPrint al
''' navegador de quien lo pidio. Se abre en una pestana nueva (window.open)
''' justo despues de guardar el documento, y el HTML ya trae su propio
''' window.print() automatico, asi que imprime en la impresora que esa
''' maquina tenga configurada -- sin depender de que el servidor de Azure
''' tenga acceso a ninguna impresora fisica.
'''
''' El HTML se guarda unos minutos en cache bajo una clave de un solo uso
''' (Class_POSPrint.GuardarTicket/TomarTicket) para no tener que regenerarlo
''' ni volver a consultar la base de datos aqui.
''' </summary>
Public Class Ticket
    Implements IHttpHandler 

    Public ReadOnly Property IsReusable As Boolean Implements IHttpHandler.IsReusable
        Get
            Return False
        End Get
    End Property

    Public Sub ProcessRequest(context As HttpContext) Implements IHttpHandler.ProcessRequest
        Dim clave As String = context.Request.QueryString("k")
        Dim html As String = Class_POSPrint.TomarTicket(clave)

        context.Response.ContentType = "text/html; charset=utf-8"
        context.Response.Cache.SetCacheability(HttpCacheability.NoCache)

        If html Is Nothing Then
            context.Response.Write(
                "<html><body style='font-family:sans-serif;padding:40px;text-align:center;color:#888'>" &
                "Este documento ya fue mostrado o el enlace expiro.<br/>" &
                "Cierra esta pestana e imprime de nuevo desde la pagina original." &
                "</body></html>")
        Else
            context.Response.Write(html)
        End If
    End Sub

End Class
