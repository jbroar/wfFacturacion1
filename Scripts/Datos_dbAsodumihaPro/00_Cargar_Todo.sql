-- Carga de datos de dbAsodumihaPro (generado 2026-10-11). Ejecutar en modo SQLCMD (SSMS: Query > SQLCMD Mode)
-- desde esta carpeta como directorio actual. Orden: tablas padre antes que las que las referencian (FK).
-- No incluye: Facturas, FacturasDetalle, Recibos, RecibosDetalle (muy grandes) ni Clientes, Usuarios, AspNetUsers, AspNetUserRoles (credenciales).
:r dbo.Companias.sql
:r dbo.Paradas.sql
:r dbo.Agencias.sql
:r dbo.Autorizadores.sql
:r dbo.Bombas.sql
:r dbo.IgBancos.sql
:r dbo.IgGrupos.sql
:r dbo.IgTiposEstados.sql
:r dbo.IgTiposOperaciones.sql
:r dbo.IgTiposCuentas.sql
:r dbo.igTiposDocumentos.sql
:r dbo.Controles.sql
:r dbo.FacturaSecuenciasMensuales.sql
:r posversion.AspNetRoles.sql
:r dbo.Aplicaciones.sql
:r dbo.Partes.sql
:r dbo.UsuariosApp.sql
:r dbo.MEstados.sql
:r dbo.MCodigos.sql
:r dbo.Choferes.sql
:r dbo.Socios.sql
:r dbo.Fichas.sql
:r dbo.Estados.sql
:r dbo.Codigos.sql
:r dbo.FacturasTransf.sql
:r dbo.FacturasTransfDetalle.sql
:r dbo.ChoferesHist.sql
