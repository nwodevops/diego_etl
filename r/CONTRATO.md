# CONTRATO — arquetipo ETL `etl_diego` (R)

Este proyecto es un **arquetipo**: el I/O es genérico y reutilizable; solo se cambia
la **lógica de negocio** (`r/logica/`). Cualquier lógica nueva (R o Python en el
futuro) debe respetar este contrato de entrada y salida.

```
r/main.R            orquesta: SETUP → io/leer_h2.R → logica/ → io/escribir_oracle.R
r/io/leer_h2.R      ENTRADA genérica  : H2 mem:csep → Acciones/Documentos/AdminUF
r/logica/           LOGICA de negocio  : entrada en entorno, salida en entorno
r/io/escribir_oracle.R  SALIDA genérica: data.frame → tabla Oracle (TRUNCATE+INSERT)
```

## Entrada (la deja `r/io/leer_h2.R`)

La lógica recibe **tres data.frames** en el entorno (nombre exacto):

### `Acciones` — 20 columnas (fuente: `SISUD.CSEP_ACCIONES_VIEW`)
| Columna | Tipo (tras coerción) |
|---|---|
| TXMES | character |
| TXCUC | character |
| TXESTADO | character |
| IDADMINISTRADO | character |
| TXADMINISTRADO_ADM | character |
| TXSUBSECTOR_UND | character |
| TXSUBUNIDAD | character |
| TXUBIGEO_INAF | character |
| TXUBIGEO_INEI | character |
| TXDEPARTAMENTO | character |
| TXPROVINCIA | character |
| TXDISTRITO | character |
| TXCOORDINACION | character |
| TXTIPSUP | character |
| TXFUENTE | character |
| TXACCION | character |
| FEFIN | Date |
| FGSUPUPD_2DOTIEMPO | character ("1"/"0") |
| FGSUP_ORIENTATIVA | character |
| IDUF_SIG | character |

### `Documentos` — 3 columnas (fuente: `SISUD.CSEP_DOCUMENTOS_VIEW`)
| Columna | Tipo |
|---|---|
| TXCUC | character |
| TXTIPO_DOC | character |
| FEFIN | Date |

### `AdminUF` — 7 columnas (fuente: `SISUD.CSEP_ADMINUF_VIEW`)
| Columna | Tipo |
|---|---|
| UF_SIG_ID | character |
| UF_TXESTADO | character |
| UF_UBIGEO_INAF | character |
| TXUBIGEO_INEI | character |
| UF_DPTO | character |
| UF_PROV | character |
| UF_DIST | character |

## Salida (la consume `r/io/escribir_oracle.R`)

La lógica debe dejar en el entorno un data.frame **`Acciones_Ubigeo`** con 15 columnas
(mapea a `REPOCSEP.RPT_ACCIONES_UBIGEO`; DDL en `docs/rpt_acciones_ubigeo.sql`):

| Columna | Tipo Oracle |
|---|---|
| TXCOORDINACION | VARCHAR2(4000) |
| SUBSECTOR | VARCHAR2(4000) |
| TXCUC | VARCHAR2(4000) |
| FEFIN | DATE |
| IDADMINISTRADO | VARCHAR2(4000) |
| IDUF_SIG | VARCHAR2(4000) |
| TXTIPSUP | VARCHAR2(4000) |
| TXFUENTE | VARCHAR2(4000) |
| TXACCION | VARCHAR2(4000) |
| FGSUP_ORIENTATIVA | VARCHAR2(4000) |
| TXUBIGEO_INEI | VARCHAR2(4000) |
| TXUBIGEO_INAF | VARCHAR2(4000) |
| TXDEPARTAMENTO | VARCHAR2(4000) |
| TXPROVINCIA | VARCHAR2(4000) |
| TXDISTRITO | VARCHAR2(4000) |

El escritor normaliza antes de insertar (factores→character, Date→ISO string) y hace
`ALTER SESSION NLS_DATE_FORMAT` + `TRUNCATE` + `INSERT` + `COUNT`, así que la lógica
no debe preocuparse por formatos de escritura.

## Cómo crear otro ETL en este arquetipo

1. Copiar `r/logica/acciones_pin.R` → `r/logica/<tu_logica>.R`.
2. Escribir tu transformación **usando las mismas entradas** (`Acciones`, `Documentos`,
   `AdminUF` o las que definas) y dejar **la misma salida** (`Acciones_Ubigeo`), o
   cambiar la tabla destino en la llamada a `escribir_oracle()`.
3. En `r/main.R`, apuntar el `source()` al nuevo archivo de lógica.
4. Reutilizar `r/io/` sin tocarlo. Para portar a Python, replicar este contrato con
   el mismo nombre de tablas/columnas (el I/O en R sigue siendo la puerta de entrada).

## Reglas

- **No modificar** el bloque marcado como lógica del developer (pristine) en
  `r/logica/acciones_pin.R` (origen: `docs/new_version/Acciones_actualizado (2).R`).
  Solo reemplazar en migraciones explícitas de nueva versión del script de negocio.
- `options(java.parameters=...)` debe ejecutarse **antes** de `library(RJDBC)`/`rJava`
  (ver `r/main.R` L34; no mover esa línea).
- Documentos de conexión reales (hosts/passwords) NO deben ir al repositorio.
