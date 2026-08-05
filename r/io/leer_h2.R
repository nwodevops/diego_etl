# =============================================================================
# io/leer_h2.R
# ENTRADA generica del arquetipo: H2 mem:csep -> Acciones / Documentos / AdminUF
# (migrado de load_csep_from_h2.R)
#
# Requisito: options(java.parameters=...) ANTES de library(RJDBC)/rJava
# Uso:
#   source(file.path(root, "r", "io", "leer_h2.R"))
#   datos <- leer_h2(root)
#   datos$Acciones / datos$Documentos / datos$AdminUF
# =============================================================================

leer_h2 <- function(root) {
  h2_jars <- list.files(file.path(root, "h2", "lib"), pattern = "^h2-[0-9].*\\.jar$", full.names = TRUE)
  h2_jar <- if (length(h2_jars) > 0) h2_jars[1] else file.path(root, "h2", "lib", "h2.jar")
  if (!file.exists(h2_jar)) stop("No se encuentra: ", h2_jar)

  if (!requireNamespace("RJDBC", quietly = TRUE)) {
    stop("Paquete RJDBC no disponible")
  }

  drv <- RJDBC::JDBC("org.h2.Driver", h2_jar)
  con <- DBI::dbConnect(
    drv,
    "jdbc:h2:tcp://localhost:9092/mem:csep;DB_CLOSE_DELAY=-1;MODE=Oracle;DATABASE_TO_UPPER=TRUE;DEFAULT_NULL_ORDERING=HIGH;AUTO_RECONNECT=TRUE",
    "sa",
    "csep"
  )
  on.exit(try(DBI::dbDisconnect(con), silent = TRUE), add = TRUE)

  Acciones <- DBI::dbGetQuery(con, paste(
    "SELECT TXMES, TXCUC, TXESTADO, IDADMINISTRADO, TXADMINISTRADO_ADM,",
    "TXSUBSECTOR_UND, TXSUBUNIDAD, TXUBIGEO_INAF, TXUBIGEO_INEI,",
    "TXDEPARTAMENTO, TXPROVINCIA, TXDISTRITO, TXCOORDINACION, TXTIPSUP,",
    "TXFUENTE, TXACCION, FEFIN, FGSUPUPD_2DOTIEMPO, FGSUP_ORIENTATIVA, IDUF_SIG",
    "FROM SISUD.CSEP_ACCIONES_VIEW"
  ))
  Documentos <- DBI::dbGetQuery(con, paste(
    "SELECT TXCUC, TXTIPO_DOC, FEFIN",
    "FROM SISUD.CSEP_DOCUMENTOS_VIEW"
  ))
  AdminUF <- DBI::dbGetQuery(con, paste(
    "SELECT UF_SIG_ID, UF_TXESTADO, UF_UBIGEO_INAF, TXUBIGEO_INEI,",
    "UF_DPTO, UF_PROV, UF_DIST",
    "FROM SISUD.CSEP_ADMINUF_VIEW"
  ))

  DBI::dbDisconnect(con)
  on.exit(NULL)

  Acciones$FEFIN   <- as.Date(Acciones$FEFIN)
  Documentos$FEFIN <- as.Date(Documentos$FEFIN)

  if ("FGSUPUPD_2DOTIEMPO" %in% names(Acciones)) {
    Acciones$FGSUPUPD_2DOTIEMPO <- as.character(Acciones$FGSUPUPD_2DOTIEMPO)
  }
  if ("FGSUP_ORIENTATIVA" %in% names(Acciones)) {
    Acciones$FGSUP_ORIENTATIVA <- as.character(Acciones$FGSUP_ORIENTATIVA)
  }

  message("Acciones   : ", nrow(Acciones),   " x ", ncol(Acciones))
  message("Documentos : ", nrow(Documentos), " x ", ncol(Documentos))
  message("AdminUF    : ", nrow(AdminUF),    " x ", ncol(AdminUF))

  list(Acciones = Acciones, Documentos = Documentos, AdminUF = AdminUF)
}
