-- RESPALDO de los procedimientos originales de IgConceptos (antes del cambio de Grupos).
-- Para revertir: ejecutar este archivo (restaura los 5 SP) y luego, si se desea, quitar IdGrupo/IgGrupos.
USE dbAsodumiha3;
GO
-- ======== spIgConceptos_list
IF OBJECT_ID('dbo.spIgConceptos_list','P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_list;
GO

CREATE PROCEDURE [dbo].[spIgConceptos_list]

(

        @IdCompania int

)

AS

 

   SELECT [IdCompania], [IdConcepto], [Descripcion], [Origen], [DescOrigen], [Estado],

          DescEstado = viE_estados.DescEstado

     FROM [dbo].[igconceptos] inner join viE_estados  on igconceptos.Estado = vie_estados.IdEstado

	                          inner join viC_Origenes on igconceptos.Origen = viC_Origenes.IdOrigen	                           

    WHERE idCompania = @IdCompania 

	order by origen, IdConcepto
GO
-- ======== spIgConceptos_Edit
IF OBJECT_ID('dbo.spIgConceptos_Edit','P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_Edit;
GO

CREATE PROCEDURE [dbo].[spIgConceptos_Edit]

(

        @IdCompania int,

        @IdConcepto int

)

AS

 

   SELECT [IdCompania], [IdConcepto], [Descripcion], [Origen], [DescOrigen], [Estado],

          DescEstado = viE_estados.DescEstado

     FROM [dbo].[igconceptos] inner join viE_estados  on igconceptos.Estado = vie_estados.IdEstado

	                          inner join viC_Origenes on igconceptos.Origen = viC_Origenes.IdOrigen	                           

    WHERE idCompania = @IdCompania and [IdConcepto] = @IdConcepto 

	order by origen, IdConcepto

 
GO
-- ======== spIgConceptos_Insert
IF OBJECT_ID('dbo.spIgConceptos_Insert','P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_Insert;
GO

CREATE PROCEDURE [dbo].[spIgConceptos_Insert]

( 

      @IdConcepto      int,

      @IdCompania      int,

      @Descripcion     nvarchar(40),

      @Origen          int,

      @Estado          nchar(1)

)

AS

BEGIN

  BEGIN TRY

        INSERT INTO [dbo].[igconceptos] 

               ([IdCompania], [Descripcion], [Origen], [Estado]) 

        VALUES (@IdCompania, @Descripcion, @Origen, @Estado)

   END TRY

   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]

           values (USER, GETDATE(), '[spIgConceptos_Insert]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 

                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

 

   END CATCH

 

   RETURN 0 

END
GO
-- ======== spIgConceptos_Update
IF OBJECT_ID('dbo.spIgConceptos_Update','P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_Update;
GO

CREATE PROCEDURE [dbo].[spIgConceptos_Update]

( 

      @IdConcepto      int,

      @IdCompania      int,

      @Descripcion     nvarchar(40),

      @Origen          int,

      @Estado          nchar(1)

)

AS

BEGIN

  BEGIN TRY

        UPDATE [dbo].[igconceptos]

            SET [Descripcion] = @Descripcion

              , [Origen] = @Origen

			  , [Estado] = @Estado

          where IdConcepto = @IdConcepto 

 

   END TRY

   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]

           values (USER, GETDATE(), '[spIgConceptos_Update]', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 

                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

 

   END CATCH

 

   RETURN 0 

END
GO
-- ======== spIgConceptos_est
IF OBJECT_ID('dbo.spIgConceptos_est','P') IS NOT NULL DROP PROCEDURE dbo.spIgConceptos_est;
GO

CREATE PROCEDURE [dbo].[spIgConceptos_est]

(

        @IdConcepto int,

        @Estado nvarchar(1)

)

AS

 

BEGIN

  BEGIN TRY

 

        UPDATE [dbo].[igConceptos] 

           SET [Estado] = @Estado 

         WHERE [IdConcepto] = @IdConcepto

 

   END TRY

   BEGIN CATCH

        INSERT INTO [dbo].[Mensajes]

           values (USER, GETDATE(), 'spIgConceptos_est', ERROR_PROCEDURE(), ERROR_PROCEDURE(), ERROR_NUMBER(), 

                   ERROR_SEVERITY(), ERROR_STATE(), ERROR_LINE(), ERROR_MESSAGE(), 'A')

	    RETURN @@ERROR 

 

   END CATCH

 

   RETURN 0 

 

END
GO
