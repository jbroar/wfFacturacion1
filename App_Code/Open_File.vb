Imports Microsoft.VisualBasic

Namespace Rutinas

    Public Class Open_File

        Sub New()

        End Sub

        Function In_Explorer(ByVal File As String, Optional ByVal File_Type As String = "PDF") As String

            Dim ContentType As String = "application/pdf"

            If File_Type = "PDF" Then
                ContentType = "application/pdf"
            End If

            If File_Type = "EXCEL" Then
                ContentType = "application/vnd.ms-excel"
            End If

            If File_Type = "TEXT" Then
                ContentType = "application/.txt"
            End If

            Try
                HttpContext.Current.Response.ClearContent()
                HttpContext.Current.Response.ClearHeaders()
                HttpContext.Current.Response.ContentType = ContentType
                HttpContext.Current.Response.WriteFile(File)
                HttpContext.Current.Response.Flush()
                HttpContext.Current.Response.Close()
                System.IO.File.Delete(File)
                Return Nothing

            Catch ex As Exception

                Return ex.Message
            End Try

        End Function

        Function In_Explorer(ByVal http1 As HttpContext, ByVal File As String, Optional ByVal File_Type As String = "PDF") As String

            Dim ContentType As String = "application/pdf"

            If File_Type = "PDF" Then
                ContentType = "application/pdf"
            End If

            If File_Type = "EXCEL" Then
                ContentType = "application/vnd.ms-excel"
            End If

            If File_Type = "TEXT" Then
                ContentType = "application/.txt"
            End If

            Try
                HttpContext.Current.Response.ClearContent()
                HttpContext.Current.Response.ClearHeaders()
                HttpContext.Current.Response.ContentType = ContentType
                HttpContext.Current.Response.WriteFile(File)
                HttpContext.Current.Response.Flush()
                HttpContext.Current.Response.Close()
                System.IO.File.Delete(File)
                Return Nothing

            Catch ex As Exception

                Return ex.Message
            End Try

        End Function

    End Class

End Namespace
