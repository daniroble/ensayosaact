#' Tipos de intervención por patología
#'
#' Consulta AACT y devuelve el número de ensayos clínicos
#' asociados a cada tipo de intervención para una patología.
#'
#' @param patologia Nombre de la patología que se desea buscar.
#' @return Un data.frame con los tipos de intervención y
#'   el número de ensayos clínicos asociados.
#' @export

intervenciones_ensayos_aact <- function(patologia = "Melanoma") {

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

  # Desconectar automáticamente al terminar
  on.exit(DBI::dbDisconnect(conexion), add = TRUE)

  # Consulta SQL
  consulta <- "
    SELECT
      COALESCE(i.intervention_type, 'No especificado') AS tipo_intervencion,
      COUNT(DISTINCT s.nct_id) AS numero_ensayos
    FROM ctgov.studies AS s
    INNER JOIN ctgov.conditions AS c
      ON s.nct_id = c.nct_id
    INNER JOIN ctgov.interventions AS i
      ON s.nct_id = i.nct_id
    WHERE c.name ILIKE '%' || $1 || '%'
    GROUP BY COALESCE(i.intervention_type, 'No especificado')
    ORDER BY numero_ensayos DESC;
  "

  # Ejecutar la consulta
  resultado <- DBI::dbGetQuery(
    conexion,
    consulta,
    params = list(patologia)
  )

  return(resultado)
}
