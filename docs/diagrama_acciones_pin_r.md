# Diagrama — ETL Acciones_PIN.R (general)

```mermaid
flowchart TD
    DB1[(Oracle: Vista Acciones)]
    DB2[(Oracle: Vista Documentos)]
    DB3[(Oracle: Vista AdminUF)]

    ETL["ETL: Acciones_PIN.R<br/>- Autenticacion Google<br/>- Carga de datos (.Rdata)<br/>- Transformacion y limpieza<br/>- Calculo de indicadores<br/>- Union y ordenamiento"]

    OUT[(Google Sheets<br/>Hoja 'Acciones')]

    DB1 --> ETL
    DB2 --> ETL
    DB3 --> ETL
    ETL --> OUT
```

**Flujo:** 3 fuentes (Oracle: Acciones, Documentos, AdminUF) → proceso ETL en R (transformación, limpieza e indicadores) → publicación en Google Sheets.
