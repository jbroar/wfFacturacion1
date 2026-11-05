/* Lista de fichas ordenada F-01 ... F-53 (primero las F-nn, luego el resto por IdFicha).
   sp_Fichas_list (pantalla fc_Fichas) y spUC_FichasAll (combos) no tenian ORDER BY. */
USE AsodumihaPro;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Fichas_list]
(
    @IdCompania int
)
AS
BEGIN
   SELECT t.Usuario, t.Programa, t.FechaUdt, t.IdCompania, t.IdFicha, t.IdSocio,
          t.Placa, t.Marca, t.Modelo, t.Ano, t.LimiteCredito, t.Estado, t.TipFicha,
          t.Rodaje, t.Lavado, e.DescEstado
     FROM dbo.Fichas t INNER JOIN viE_Estados e ON t.estado = e.IdEstado
    WHERE IdCompania = @IdCompania
    ORDER BY CASE WHEN t.IdFicha LIKE 'F-%' THEN 0 ELSE 1 END, t.IdFicha
END
GO

CREATE OR ALTER PROCEDURE [dbo].[spUC_FichasAll]
(
    @IdCompania INT
)
AS
BEGIN
    SELECT
           a.IdFicha,
           a.IdFicha + '      ( SOCIO: ' + b.Nombre + ' )' AS aFicha
      FROM Fichas a
      JOIN Socios b ON a.IdSocio = b.IdSocio
                 AND a.IdCompania = b.IdCompania
     WHERE a.IdCompania = @IdCompania
     ORDER BY CASE WHEN a.IdFicha LIKE 'F-%' THEN 0 ELSE 1 END, a.IdFicha
END
GO
