Imports Microsoft.VisualBasic
Imports Dapper
Imports System.Data

' ============================================================
' Consultas por ID - equivalente al Partial Class de LINQ
' Todas las funciones son Shared y usan Dapper
' ============================================================

Public Class Class_Consultas

	Public Shared Function Busca_CompaniasID(ByVal pCompania As Integer) As Compania
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Compania)(
				"SELECT * FROM Companias WHERE IdCompania = @IdCompania",
				New With {.IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_Usuario(ByVal pUsuario As Integer) As Usuario
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Usuario)(
				"SELECT * FROM Usuarios WHERE IdUsuario = @IdUsuario",
				New With {.IdUsuario = pUsuario})
		End Using
	End Function

	Public Shared Function Busca_Agencia(ByVal pAgencia As Integer) As Agencia
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Agencia)(
				"SELECT * FROM Agencias WHERE IdAgencia = @IdAgencia",
				New With {.IdAgencia = pAgencia})
		End Using
	End Function

	Public Shared Function Busca_MCodigosId(ByVal pIdMCodigo As Integer) As MCodigo
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of MCodigo)(
				"SELECT * FROM MCodigos WHERE IdMCodigo = @IdMCodigo",
				New With {.IdMCodigo = pIdMCodigo})
		End Using
	End Function

	Public Shared Function Busca_CodigosId(ByVal pMCodigo As Integer, ByVal pCodigo As Integer) As Codigo
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Codigo)(
				"SELECT * FROM Codigos WHERE IdMCodigo = @IdMCodigo AND IdCodigo = @IdCodigo",
				New With {.IdMCodigo = pMCodigo, .IdCodigo = pCodigo})
		End Using
	End Function

	Public Shared Function Busca_TipoFacturaId(ByVal pCodigo As Integer) As viTipoFactura
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of viTipoFactura)(
				"SELECT * FROM viTipoFacturas WHERE IdCodigo = @IdCodigo",
				New With {.IdCodigo = pCodigo})
		End Using
	End Function

	Public Shared Function Busca_MedidaTanque(ByVal pMCodigo As String, ByVal pTanque As String) As Codigo
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Codigo)(
				"SELECT * FROM Codigos WHERE IdMCodigo = @IdMCodigo AND IdCodigo = @IdCodigo",
				New With {.IdMCodigo = pMCodigo, .IdCodigo = pTanque})
		End Using
	End Function

	Public Shared Function Busca_SociosId(ByVal pCompania As Integer, ByVal pIdSocio As Integer) As Socio
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Socio)(
				"SELECT * FROM Socios WHERE IdSocio = @IdSocio AND IdCompania = @IdCompania",
				New With {.IdSocio = pIdSocio, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_ComprasId(ByVal pCompania As Integer, ByVal pIdCompra As Integer) As Compra
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Compra)(
				"SELECT * FROM Compras WHERE IdCompra = @IdCompra AND IdCompania = @IdCompania",
				New With {.IdCompra = pIdCompra, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_MedidasId(ByVal pCompania As Integer, ByVal pIdMedida As Integer) As Medida
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Medida)(
				"SELECT * FROM Medidas WHERE IdMedida = @IdMedida AND IdCompania = @IdCompania",
				New With {.IdMedida = pIdMedida, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_MedidasFec(ByVal pCompania As Integer, ByVal pFecha As Date) As Medida
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Medida)(
				"SELECT * FROM Medidas WHERE FecMedida = @FecMedida AND IdCompania = @IdCompania",
				New With {.FecMedida = pFecha, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_FichasId(ByVal pCompania As Integer, ByVal pIdFicha As String) As Ficha
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Ficha)(
				"SELECT * FROM Fichas WHERE IdFicha = @IdFicha AND IdCompania = @IdCompania",
				New With {.IdFicha = pIdFicha, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_PartesId(ByVal pCompania As Integer, ByVal pIdParte As String) As Parte
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Parte)(
				"SELECT * FROM Partes WHERE IdParte = @IdParte AND IdCompania = @IdCompania",
				New With {.IdParte = pIdParte, .IdCompania = pCompania})
		End Using
	End Function

	'Public Shared Function Busca_FacturasId(ByVal pCompania As Integer, ByVal IdFactura As Integer,
	'                                        ByVal pFecFactura As Date, ByVal pFicha As String) As Factura
	'    Using db = DbConnectionFactory.CrearConexion()
	'        Return db.QueryFirstOrDefault(Of Factura)(
	'            "SELECT * FROM Facturas WHERE IdFicha = @IdFicha AND FecFactura = @FecFactura
	'              AND IdFactura = @IdFactura AND IdCompania = @IdCompania",
	'            New With {.IdFicha = pFicha, .FecFactura = pFecFactura,
	'                      .IdFactura = IdFactura, .IdCompania = pCompania})
	'    End Using
	'End Function

	'Public Shared Function Busca_FacturasId2(ByVal pCompania As Integer, ByVal IdFactura As Integer,
	'                                         ByVal pFecha As Date) As Factura
	'    Using db = DbConnectionFactory.CrearConexion()
	'        Return db.QueryFirstOrDefault(Of Factura)(
	'            "SELECT * FROM Facturas WHERE IdFactura = @IdFactura AND FecFactura = @FecFactura AND IdCompania = @IdCompania",
	'            New With {.IdFactura = IdFactura, .FecFactura = pFecha, .IdCompania = pCompania})
	'    End Using
	'End Function

	Private Class dtoCierreConcepto
		Public Property IdConcepto As Integer
		Public Property Origen As Integer
	End Class

	' Cierre del dia: inserta o actualiza el ingreso del dia en IgOperaciones.
	' Se identifica con UsuarioId + Fecha + IdConcepto (+ compania), asi que el cierre se puede
	' ejecutar varias veces para la misma fecha: si ya existe solo se actualiza el importe.
	' pTipFactura define el concepto (IgConceptos.IdTipFactura): 3 = Controles, 4 = Rodaje, 5 = Envios, 8 = Lavado.
	' Devuelve un mensaje para el usuario.
	Public Shared Function ActualizarCierreDia(ByVal db As IDbConnection, ByVal pCompania As Integer,
											   ByVal pTipFactura As Integer, ByVal pFecha As Date,
											   ByVal pImporte As Decimal) As String
		Const CUENTA_ID As Integer = 3
		Const CATEGORIA_ID As Integer = 1
		Const ESTADO_ACTIVO As Integer = 1

		' Su Origen es el tipo de operacion (ingreso) de IgTiposOperaciones.
		Dim concepto = db.QueryFirstOrDefault(Of dtoCierreConcepto)(
			"SELECT TOP 1 IdConcepto, Origen FROM IgConceptos WHERE IdTipFactura = @TipFactura AND Origen = 1 AND Estado = 1 ORDER BY IdConcepto",
			New With {.TipFactura = pTipFactura})
		If concepto Is Nothing Then
			Return "Cierre no registrado: no hay concepto en IgConceptos para el tipo de factura " & pTipFactura & "."
		End If

		' Tipo de documento Deposito ("DP")
		Dim idTipoDoc As Integer = db.ExecuteScalar(Of Integer)(
			"SELECT ISNULL(MAX(Id), 0) FROM IgTiposDocumentos WHERE IdTipDoc = 'DP'")
		If idTipoDoc = 0 Then
			Return "Cierre no registrado: no existe el tipo de documento DP en IgTiposDocumentos."
		End If

		Dim existente As Integer = db.ExecuteScalar(Of Integer)(
			"SELECT ISNULL(MAX(IdOperacion), 0) FROM IgOperaciones " &
			"WHERE UsuarioId = @UsuarioId AND Fecha = @Fecha AND IdConcepto = @IdConcepto AND IdCompania = @IdCompania",
			New With {.UsuarioId = Class_Seccion.IdUsuario, .Fecha = pFecha.Date,
					  .IdConcepto = concepto.IdConcepto, .IdCompania = pCompania})

		' La tabla exige Importe > 0
		If pImporte <= 0 Then
			Return If(existente > 0,
					  "El cierre del dia ya estaba registrado y el nuevo importe es 0; no se actualizo IgOperaciones.",
					  "Sin cobros para el dia: no se registro el cierre en IgOperaciones.")
		End If

		If existente > 0 Then
			db.Execute("UPDATE IgOperaciones SET Importe = @Importe WHERE IdOperacion = @IdOperacion",
					   New With {.Importe = pImporte, .IdOperacion = existente})
			Return "Cierre del dia actualizado en IgOperaciones (importe " & pImporte.ToString("N2") & ")."
		End If

		Dim numero As Integer = Secuencia(pCompania, "CIERRE", pFecha, Class_Seccion.Usuario)
		db.Execute(
			"INSERT INTO IgOperaciones (UsuarioId, Numero, Fecha, Importe, IdTipoDocumento, Origen, IdConcepto, Nota, " &
			"                           CuentaId, CategoriaId, Estado, IdCompania, Beneficiario, FechaRegistro, EsAutomatica) " &
			"VALUES (@UsuarioId, @Numero, @Fecha, @Importe, @IdTipoDocumento, @Origen, @IdConcepto, NULL, " &
			"        @CuentaId, @CategoriaId, @Estado, @IdCompania, NULL, SYSDATETIME(), 1)",
			New With {.UsuarioId = Class_Seccion.IdUsuario, .Numero = numero, .Fecha = pFecha.Date,
					  .Importe = pImporte, .IdTipoDocumento = idTipoDoc, .Origen = concepto.Origen,
					  .IdConcepto = concepto.IdConcepto, .CuentaId = CUENTA_ID, .CategoriaId = CATEGORIA_ID,
					  .Estado = ESTADO_ACTIVO, .IdCompania = pCompania})
		Return "Cierre del dia registrado en IgOperaciones (No. " & numero & ", importe " & pImporte.ToString("N2") & ")."
	End Function

	Public Shared Function Secuencia(ByVal pCompania As Integer, ByVal Modulo As String, ByVal pFecha As Date, ByVal Usuario As String) As Integer
		Dim Numero As Integer = 0
		Using db = DbConnectionFactory.CrearConexion()
			Numero = db.ExecuteScalar(Of Integer)(
				"EXEC sp_FacturaSecuenciaMensual_next @IdCompania, @Modulo, @FechaFactura, @Usuario",
				New With {.IdCompania = pCompania, .Modulo = Modulo, .FechaFactura = pFecha, .Usuario = Usuario})

		End Using
		Return Numero
	End Function

	' Sobrecarga: usa la conexion y transaccion del llamador para que el numero
	' se revierta si falla el resto del guardado (evita saltos en la secuencia).
	Public Shared Function Secuencia(ByVal db As IDbConnection, ByVal tran As IDbTransaction, ByVal pCompania As Integer, ByVal Modulo As String, ByVal pFecha As Date, ByVal Usuario As String) As Integer
		Return db.ExecuteScalar(Of Integer)(
			"EXEC sp_FacturaSecuenciaMensual_next @IdCompania, @Modulo, @FechaFactura, @Usuario",
			New With {.IdCompania = pCompania, .Modulo = Modulo, .FechaFactura = pFecha, .Usuario = Usuario}, tran)
	End Function

	' Proximo numero tentativo sin consumirlo.
	Public Shared Function SecuenciaPeek(ByVal pCompania As Integer, ByVal Modulo As String, ByVal pFecha As Date) As Integer
		Using db = DbConnectionFactory.CrearConexion()
			Return db.ExecuteScalar(Of Integer)(
				"EXEC sp_FacturaSecuenciaMensual_peek @IdCompania, @Modulo, @FechaFactura",
				New With {.IdCompania = pCompania, .Modulo = Modulo, .FechaFactura = pFecha})
		End Using
	End Function



	'Public Shared Function Busca_FacturasDetalleId(ByVal pCompania As Integer, ByVal IdFactura As Integer,
	'                                               ByVal pFecha As Date, ByVal pFicha As String) As FacturasDetalle
	'    Using db = DbConnectionFactory.CrearConexion()
	'        Return db.QueryFirstOrDefault(Of dtoFacturasDetalle)(
	'            "SELECT * FROM FacturasDetalle WHERE IdFactura = @IdFactura AND FecFactura = @FecFactura
	'              AND IdFicha = @IdFicha AND IdCompania = @IdCompania",
	'            New With {.IdFactura = IdFactura, .FecFactura = pFecha,
	'                      .IdFicha = pFicha, .IdCompania = pCompania})

	'    End Using
	'End Function

	Public Shared Function Busca_RecibosId(ByVal pCompania As Integer, ByVal IdRecibo As Integer,
										   ByVal pFecha As Date) As Recibo
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Recibo)(
				"SELECT * FROM Recibos WHERE IdRecibo = @IdRecibo AND IdCompania = @IdCompania",
				New With {.IdRecibo = IdRecibo, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_RecibosAnular(ByVal pCompania As Integer, ByVal IdRecibo As Integer,
											   ByVal pFecha As Date) As Recibo
		Using db = DbConnectionFactory.CrearConexion()
			Return db.QueryFirstOrDefault(Of Recibo)(
				"SELECT * FROM Recibos WHERE IdRecibo = @IdRecibo AND FecRecibo = @FecRecibo AND IdCompania = @IdCompania",
				New With {.IdRecibo = IdRecibo, .FecRecibo = pFecha, .IdCompania = pCompania})
		End Using
	End Function

	Public Shared Function Busca_DeudaPendiente(ByVal pCompania As Integer, ByVal pFicha As String) As Decimal
		Using db = DbConnectionFactory.CrearConexion()
			Dim result = db.ExecuteScalar(Of Decimal?)(
				"SELECT SUM(Importe - Cobrado) FROM Facturas " &
				"WHERE IdCompania = @IdCompania AND IdFicha = @IdFicha " &
				"AND Estado <> 'T' AND Estado <> 'I' AND Importe > Cobrado",
				New With {.IdCompania = pCompania, .IdFicha = pFicha})
			Return If(result, 0D)
		End Using
	End Function

End Class
