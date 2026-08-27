# =============================================================================
# main.R  --  ENTRY POINT del arquetipo (orquestacion delgada, sin logica)
#
# Flujo:
#   1. SETUP      : heap JVM + librerias + root
#   2. ENTRADA    : io/leer_h2.R        -> Acciones / Documentos / AdminUF
#   3. LOGICA     : logica/acciones_pin.R -> Acciones_Ubigeo  (bloque pristine)
#   4. SALIDA     : io/escribir_oracle.R  -> REPOCSEP.RPT_ACCIONES_UBIGEO
#
# Para crear otro ETL con este arquetipo solo cambia r/logica/<tu_logica>.R
# (respetando r/CONTRATO.md); el I/O es reutilizable.
#
# Requisito:
#   - H2 TCP up (h2\scripts\reset_and_create.bat + pipelines Hop)
#   - Oracle REPOCSEP up + tabla creada (docs/rpt_acciones_ubigeo.sql)
#   - lib/ojdbc11.jar
# Uso: Rscript r/main.R
# =============================================================================

# Heap JVM antes de cargar rJava (Documentos ~724k filas)
options(java.parameters = c("-Xmx6g", "-Xms512m"))

suppressPackageStartupMessages({
  .libPaths(c(path.expand("~/R/library"), .libPaths()))
  library(RJDBC)
  library(dplyr)
  library(stringr)
  library(tidyr)
  library(lubridate)
})

args_cmd <- commandArgs(trailingOnly = FALSE)
file_arg <- grep("^--file=", args_cmd, value = TRUE)
script_path <- if (length(file_arg)) {
  normalizePath(sub("^--file=", "", file_arg), mustWork = TRUE)
} else {
  normalizePath("r/main.R")
}
root <- normalizePath(file.path(dirname(script_path), ".."), mustWork = TRUE)

ojdbc_jar <- file.path(root, "lib", "ojdbc11.jar")
if (!file.exists(ojdbc_jar)) stop("No se encuentra: ", ojdbc_jar)

# =============================================================================
# 2. ENTRADA (H2 -> data.frames)
# =============================================================================
source(file.path(root, "r", "io", "leer_h2.R"))
datos <- leer_h2(root)
Acciones   <- datos$Acciones
Documentos <- datos$Documentos
AdminUF    <- datos$AdminUF

# =============================================================================
# 3. LOGICA DE NEGOCIO (pristine, no modificar)
#    Entrada en entorno: Acciones, Documentos, AdminUF
#    Salida en entorno:  Acciones_Ubigeo
# =============================================================================
source(file.path(root, "r", "logica", "acciones_pin.R"))

# =============================================================================
# 4. SALIDA (data.frame -> Oracle DB_ORA_OUT_* de project-config)
# =============================================================================
source(file.path(root, "r", "io", "escribir_oracle.R"))
escribir_oracle(Acciones_Ubigeo, ojdbc_jar = ojdbc_jar, root = root)
