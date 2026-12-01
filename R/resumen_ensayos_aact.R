#' Resumen de ensayos clínicos por patología y fase
#'
#' Consulta AACT y devuelve el número de ensayos clínicos y la
#' media del tamaño de muestra por fase para una patología.
#'
#' @param patologia Nombre de la patología que se desea buscar.
#' @return Un data.frame con la fase, el número de ensayos y
#'   la media del tamaño de muestra.
#' @export

resumen_ensayos_aact <- function(patologia = "Melanoma") {

  # Comprobar que existen las credenciales
  usuario <- Sys.getenv("AACT_USER")
  password <- Sys.getenv("AACT_PASSWORD")

  if (!nzchar(usuario) || !nzchar(password)) {
    stop("No se encuentran las credenciales AACT en .Renviron.")
  }

  # Conectar con AACT
  conexion <- DBI::dbConnect(
    RPostgres::Postgres(),
    dbname = "aact",
    host = "aact-db.ctti-clinicaltrials.org",
    port = 5432,
    user = usuario,
    password = password,
    sslmode = "require"
  )

  # Desconectar automáticamente al terminar, incluso si hay un error
  on.exit(DBI::dbDisconnect(conexion), add = TRUE)

  # Consulta SQL
  consulta <- "
    SELECT
      COALESCE(s.phase, 'No especificada') AS fase,
      COUNT(DISTINCT s.nct_id) AS numero_ensayos,
      AVG(s.enrollment) AS media_participantes
    FROM ctgov.studies AS s
    INNER JOIN ctgov.conditions AS c
      ON s.nct_id = c.nct_id
    WHERE c.name ILIKE '%' || $1 || '%'
    GROUP BY COALESCE(s.phase, 'No especificada')
    ORDER BY fase;
  "

  # Ejecutar la consulta
  resultado <- DBI::dbGetQuery(
    conexion,
    consulta,
    params = list(patologia)
  )

  return(resultado)
}
