Imports Microsoft.VisualBasic

Public Class Class_Seccion

    Public Shared Property Compania() As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Compania"), 1)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Compania") = value
            End If
        End Set
    End Property

    Public Shared Property Compania_Nombre As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Compania_Nombre"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Compania_Nombre") = value
            End If
        End Set
    End Property

    Public Shared Property Compania_Direccion As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Compania_Direccion"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Compania_Direccion") = value
            End If
        End Set
    End Property

    Public Shared Property Compania_Telefono As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Compania_Telefono"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Compania_Telefono") = value
            End If
        End Set
    End Property

    ' Porcentaje de ITBIS por defecto de la compania (Companias.PorcITBIS). Se guarda en sesion por compania.
    ' Si no se puede leer de la BD, usa 18.
    Public Shared ReadOnly Property PorcITBIS As Decimal
        Get
            Dim ctx = HttpContext.Current
            Dim clave As String = "PorcITBIS_" & Compania.ToString
            If ctx IsNot Nothing AndAlso ctx.Session IsNot Nothing AndAlso ctx.Session(clave) IsNot Nothing Then
                Return CDec(ctx.Session(clave))
            End If

            Dim valor As Decimal = 18D
            Try
                Using db = DbConnectionFactory.CrearConexion()
                    Dim r = Dapper.SqlMapper.ExecuteScalar(db,
                        "SELECT PorcITBIS FROM Companias WHERE IdCompania = @IdCompania",
                        New With {.IdCompania = Compania})
                    If r IsNot Nothing AndAlso Not IsDBNull(r) Then valor = CDec(r)
                End Using
            Catch ex As Exception
                valor = 18D
            End Try

            If ctx IsNot Nothing AndAlso ctx.Session IsNot Nothing Then ctx.Session(clave) = valor
            Return valor
        End Get
    End Property

    Public Shared Property Compania_RNC As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Compania_RNC"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Compania_RNC") = value
            End If
        End Set
    End Property

    Public Shared Property Estado As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Estado"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Estado") = value
            End If
        End Set
    End Property

    Public Shared Property Codigo As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Codigo"), 0)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Codigo") = value
            End If
        End Set
    End Property

    Public Shared Property Grupo As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Grupo"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Grupo") = value
            End If
        End Set
    End Property

    Public Shared Property Parametro As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Parametro"), 0)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Parametro") = value
            End If
        End Set
    End Property

    Public Shared Property IdUsuario As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("IdUsuario"), 0)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("IdUsuario") = value
            End If
        End Set
    End Property

    Public Shared Property Usuario As String
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Usuario"), String.Empty)
            End If
            Return String.Empty
        End Get
        Set(ByVal value As String)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Usuario") = value
            End If
        End Set
    End Property

    Public Shared Property IdAgencia As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("IdAgencia"), 0)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("IdAgencia") = value
            End If
        End Set
    End Property

    ''' <summary>Alias de IdAgencia para compatibilidad con código legacy.</summary>
    Public Shared Property Agencia As Integer
        Get
            Return IdAgencia
        End Get
        Set(ByVal value As Integer)
            IdAgencia = value
        End Set
    End Property

    Public Shared Property IdRecibo As Integer
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("IdRecibo"), 0)
            End If
            Return 0
        End Get
        Set(ByVal value As Integer)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("IdRecibo") = value
            End If
        End Set
    End Property

    Public Shared Property FecRecibo As Date
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("FecRecibo"), Date.Now)
            End If
            Return Date.Now
        End Get
        Set(ByVal value As Date)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("FecRecibo") = value
            End If
        End Set
    End Property

    Public Shared Property Validar As Boolean
        Get
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                Return If(HttpContext.Current.Session("Validar"), False)
            End If
            Return False
        End Get
        Set(ByVal value As Boolean)
            If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
                HttpContext.Current.Session("Validar") = value
            End If
        End Set
    End Property

    'Public Shared Property Oficina As String
    '    Get
    '        If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
    '            Return If(HttpContext.Current.Session("Oficina"), String.Empty)
    '        End If
    '        Return String.Empty
    '    End Get
    '    Set(ByVal value As String)
    '        If HttpContext.Current IsNot Nothing AndAlso HttpContext.Current.Session IsNot Nothing Then
    '            HttpContext.Current.Session("Oficina") = value
    '        End If
    '    End Set
    'End Property

End Class
