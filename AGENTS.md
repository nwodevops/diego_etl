# AGENTS.md — diego_etl

Guía para agentes de código que trabajen en este repo.

## Qué es

ETL **Acciones PIN**: Apache Hop carga 3 vistas Oracle → H2 in-memory (`mem:csep`) → R aplica lógica PIN → escribe Oracle destino `REPOCSEP.RPT_ACCIONES_UBIGEO`.

Arquetipo: I/O R genérico; lógica solo en `r/logica/` (ver `r/CONTRATO.md`).

## Mapa rápido

| Path | Rol |
|------|-----|
| `workflows/wf_acciones_pin.hwf` | Orquestación Hop |
| `pipelines/pl_ora_to_h2_*.hpl` | Oracle input → H2 |
| `h2/scripts/` | `reset_and_create` / `start_h2` / `stop_h2` (`.sh` + `.bat`) |
| `h2/sql/` | DDL H2 (`00_reset.sql`, `01_schema.sql`) |
| `r/main.R` | Entry R: leer H2 → lógica → escribir Oracle |
| `r/run_main.{sh,bat}` | Wrappers R para Hop |
| `r/io/` | I/O genérico (no tocar al cambiar lógica) |
| `r/logica/` | Lógica de negocio |
| `r/CONTRATO.md` | Contrato entrada/salida R |
| `environments/` | `local.json` / `remote.json` |
| `project-config.json` | Variables activas Hop (espejo del entorno elegido) |
| `metadata/rdbms/` | `oracle_csep` (input), `h2_csep` (staging) |
| `docs/conexion-local.txt` | Fuente de verdad credenciales **local** |
| `docs/conexion-remote.txt` | Fuente de verdad credenciales **remote** |
| `docs/rpt_acciones_ubigeo.sql` | DDL tabla destino |
| `lib/ojdbc11.jar` | JDBC Oracle para R |
| `switch-env.ps1` | Copia `environments/<env>.json` → `project-config.json` |

## Entornos

| | local | remote |
|---|-------|--------|
| OS | **Linux** | **Windows** |
| `SCRIPT_EXT` | `sh` | `bat` |
| Input `DB_ORA_*` | desde `docs/conexion-local.txt` `#INPUT` | desde `docs/conexion-remote.txt` `#input` |
| Output `DB_ORA_OUT_*` | desde `docs/conexion-local.txt` `#output` | desde `docs/conexion-remote.txt` `#output` |
| H2 `DB_H2_*` | igual en ambos: `localhost:9092` / `mem:csep` / `sa`/`csep` | igual |

- Actualizar credenciales: primero `docs/conexion-*.txt`, luego `environments/*` y `project-config.json` si es el activo.
- Linux: sincronizar `project-config.json` a mano desde `environments/local.json` (o adaptar `switch-env.ps1`).
- No inventar hosts, puertos, users ni passwords.

## Cómo ejecutar

1. Entorno correcto en `project-config.json` (`SCRIPT_EXT` + DBs).
2. En Hop: correr `workflows/wf_acciones_pin.hwf`.

Orden del workflow:

1. `h2/scripts/reset_and_create.${SCRIPT_EXT}` — stop → start H2 → DDL
2. Pipelines: Acciones → AdminUF → Documentos
3. `r/run_main.${SCRIPT_EXT}` → `Rscript r/main.R`
4. Success

Manual:

```bash
# Linux
bash h2/scripts/reset_and_create.sh
Rscript r/main.R   # o bash r/run_main.sh
```

## Reglas para agentes

1. **Responder en español** (términos técnicos en inglés OK).
2. **No inventar** conexiones, tablas, columnas ni flujos.
3. Credenciales: fuente de verdad = `docs/conexion-*.txt`.
4. Respetar `r/CONTRATO.md` (data.frames `Acciones` / `Documentos` / `AdminUF` → `Acciones_Ubigeo`).
5. **No modificar** el bloque pristine de `r/logica/acciones_pin.R` salvo pedido explícito de migrar nueva versión.
6. Nueva lógica: solo `r/logica/` + `source()` en `main.R`; no tocar `r/io/` salvo bug de I/O.
7. Mantener **pares** `.sh` / `.bat` en sync cuando cambien scripts.
8. `options(java.parameters=...)` **antes** de cargar RJDBC/rJava.
9. No crear markdown/docs no pedidos.
10. No commitear salvo que el usuario lo pida.

## Gotchas

- **H2 in-memory** (`mem:csep`): parar el server borra la BD. Cada corrida hace reset+DDL.
- Hop solo tiene metadata RDBMS de **input** (`oracle_csep`) y **staging** (`h2_csep`). La salida Oracle la hace **R**, no un pipeline Hop.
- R salida lee `DB_ORA_OUT_*` (+ `DB_ORA_OUT_SCHEMA`) desde `project-config.json` vía `r/io/leer_config.R`. Local schema=`APP`; remote=`REPOCSEP`. Tabla destino debe existir (DDL en `docs/rpt_acciones_ubigeo.sql`, ajustar schema).
- `r/run_main.bat` apunta a `C:\Program Files\R\R-4.3.3\bin\Rscript.exe`.
- Tabla destino real: `REPOCSEP.RPT_ACCIONES_UBIGEO` (diagramas viejos pueden decir otro nombre).
- Schema H2 preferido: `SISUD` (`MODE=Oracle`, `DATABASE_TO_UPPER=TRUE`).
