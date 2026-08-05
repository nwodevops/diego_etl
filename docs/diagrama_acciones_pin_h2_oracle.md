# Diagrama — ETL Acciones PIN (Apache Hop + R)

```mermaid
flowchart TD
    subgraph HOP["Apache Hop — wf_acciones_pin"]
        RST["Reset H2 database Memory <br/>(reset_and_create.bat)"]
        LOAD["Carga Oracle → H2<br/>(3 pipelines: Acciones, AdminUF, Documentos)"]
        RUN["Run Acciones_PIN<br/>(Rscript r/Acciones_PIN_h2_oracle.R)"]
    end

    subgraph INFRA["H2 mem:csep"]
        H2A["Vistas SISUD<br/>CSEP_ACCIONES / ADMINUF / DOCUMENTOS"]
    end

    ORC["Oracle 3 Views"] --> RST --> LOAD
    LOAD --> H2A
    H2A --> RUN
    RUN --> REP["Oracle REPOSEP<br/>REPOSEP.ACCIONES_UBIGEO"]
```
