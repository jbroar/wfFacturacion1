/*
  Porcentaje de ITBIS por defecto por compania.
  Antes estaba fijo ("18.00") en el codigo de las paginas cm_*. Ahora se lee de Companias.PorcITBIS
  mediante Class_Seccion.PorcITBIS. Valor inicial: 18.00.
  Uso: sqlcmd -S DESKTOP-UVDLFBO -d AsodumihaPro -I -i db_Companias_PorcITBIS.sql
*/
IF COL_LENGTH('dbo.Companias', 'PorcITBIS') IS NULL
    ALTER TABLE dbo.Companias ADD PorcITBIS DECIMAL(5,2) NOT NULL CONSTRAINT DF_Companias_PorcITBIS DEFAULT (18.00);
GO
SELECT IdCompania, NombreComp, PorcITBIS FROM dbo.Companias;
GO
