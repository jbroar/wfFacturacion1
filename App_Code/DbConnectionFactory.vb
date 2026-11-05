Imports System.Data
Imports System.Data.SqlClient
Imports System.Configuration

Public Class DbConnectionFactory

    Public Shared ReadOnly Property ConnectionString As String
        Get
            Return ConfigurationManager.ConnectionStrings("dbConnectionString").ConnectionString
        End Get
    End Property
    ''' <summary>
    ''' Retorna una conexion abierta a la base de datos.
    ''' Usar dentro de un bloque Using para cierre automatico.
    ''' </summary>
    Public Shared Function CrearConexion() As IDbConnection
        Dim conn As New SqlConnection(ConnectionString)
        conn.Open()
        Return conn
    End Function

End Class
