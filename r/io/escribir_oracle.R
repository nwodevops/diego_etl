# =============================================================================
# io/escribir_oracle.R
# SALIDA generica del arquetipo: data.frame -> tabla Oracle (TRUNCATE + INSERT)
#
# Normaliza generosamente antes de escribir:
#   - factores -> character
#   - columnas Date -> string ISO "%Y-%m-%d %H:%M:%S" (combina con ALTER SESSION
#     NLS_DATE_FORMAT para evitar ORA-01861)
#   - ALTER SESSION NLS_DATE_FORMAT + TRUNCATE + dbWriteTable(append) + COUNT
#
# Uso:
#   source(file.path(root, "r", "io", "escribir_oracle.R"))
#   escribir_oracle(df, ojdbc_jar = ojdbc_jar)   # usa defaults del destino PIN
# =============================================================================

escribir_oracle <- function(df,
                            tabla = "RPT_ACCIONES_UBIGEO",
                            esquema = "REPOCSEP",
                            url = "jdbc:oracle:thin:@//10.6.0.15:1532/dvoefacore",
                            user = "REPOCSEP",
                            password = "desarrollo24",
                            ojdbc_jar) {
  if (missing(ojdbc_jar) || !file.exists(ojdbc_jar)) {
    stop("No se encuentra ojdbc_jar: ", ojdbc_jar)
  }

  out <- df
  out[] <- lapply(out, function(x) if (is.factor(x)) as.character(x) else x)
  for (nm in names(out)) {
    if (inherits(out[[nm]], "Date")) {
      out[[nm]] <- format(out[[nm]], "%Y-%m-%d %H:%M:%S")
    }
  }
  out <- as.data.frame(out, stringsAsFactors = FALSE)

  drv_ora <- RJDBC::JDBC("oracle.jdbc.OracleDriver", ojdbc_jar)
  con <- DBI::dbConnect(drv_ora, url, user, password)
  on.exit(try(DBI::dbDisconnect(con), silent = TRUE), add = TRUE)

  RJDBC::dbSendUpdate(con, "ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI:SS'")
  RJDBC::dbSendUpdate(con, paste("TRUNCATE TABLE ", esquema, ".", tabla, sep = ""))
  DBI::dbWriteTable(con, tabla, out, overwrite = FALSE, append = TRUE, row.names = FALSE)

  n_out <- DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS N FROM ", esquema, ".", tabla, sep = ""))$N
  DBI::dbDisconnect(con)
  on.exit(NULL)

  message(tabla, ": ", nrow(out), " filas -> ", esquema, ".", tabla, " (", n_out, " en BD)")
  message("Listo (H2 -> Oracle REPOCSEP).")
  invisible(n_out)
}
