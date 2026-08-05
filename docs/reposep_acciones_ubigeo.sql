-- =============================================================================
-- REPOSEP — tabla destino Acciones_Ubigeo (PIN)
-- Instancia: oracle-xe-reposep @ localhost:1522 / REPOSEP
-- Usuario  : REPOSEP / reposep
-- JDBC     : jdbc:oracle:thin:@//localhost:1522/REPOSEP
--
-- Crear manualmente en el esquema REPOSEP. El script R
-- r/Acciones_PIN_h2_oracle.R hace TRUNCATE + INSERT (no CREATE).
-- =============================================================================

-- Conectar como REPOSEP, luego:

CREATE TABLE REPOSEP.ACCIONES_UBIGEO (
    TXCOORDINACION      VARCHAR2(4000),
    SUBSECTOR           VARCHAR2(4000),
    TXCUC               VARCHAR2(4000),
    FEFIN               DATE,
    IDADMINISTRADO      VARCHAR2(4000),
    IDUF_SIG            VARCHAR2(4000),
    TXTIPSUP            VARCHAR2(4000),
    TXFUENTE            VARCHAR2(4000),
    TXACCION            VARCHAR2(4000),
    FGSUP_ORIENTATIVA   VARCHAR2(4000),
    TXUBIGEO_INEI       VARCHAR2(4000),
    TXUBIGEO_INAF       VARCHAR2(4000),
    TXDEPARTAMENTO      VARCHAR2(4000),
    TXPROVINCIA         VARCHAR2(4000),
    TXDISTRITO          VARCHAR2(4000)
);

CREATE INDEX IDX_ACC_UBI_CUC ON REPOSEP.ACCIONES_UBIGEO (TXCUC);
CREATE INDEX IDX_ACC_UBI_FEFIN ON REPOSEP.ACCIONES_UBIGEO (FEFIN);
CREATE INDEX IDX_ACC_UBI_IDUF ON REPOSEP.ACCIONES_UBIGEO (IDUF_SIG);

-- Verificación rápida:
-- SELECT COUNT(*) FROM REPOSEP.ACCIONES_UBIGEO;
