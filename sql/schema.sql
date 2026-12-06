-- =============================================================================
-- Projeto Final 3ª VA · Grupo 1 — Dengue em Goiás
-- Esquema do banco dados/projeto.db (modelo fato e dimensão)
--   dim_municipio       1 linha por município de Goiás (246), com saneamento
--   dim_semana          1 linha por semana epidemiológica (156)
--   fato_dengue_semana  casos por município × semana (InfoDengue)
--   fato_clima_semana   clima por município × semana (Open-Meteo)
-- Datas gravadas como TEXT no formato AAAA-MM-DD, para o strftime funcionar.
-- =============================================================================

DROP VIEW  IF EXISTS vw_painel_semana;
DROP TABLE IF EXISTS fato_dengue_semana;
DROP TABLE IF EXISTS fato_clima_semana;
DROP TABLE IF EXISTS dim_semana;
DROP TABLE IF EXISTS dim_municipio;

CREATE TABLE dim_municipio (
    codigo_ibge          INTEGER PRIMARY KEY,   -- código IBGE com 7 dígitos
    municipio            TEXT    NOT NULL,      -- nome oficial, com acentos
    municipio_chave      TEXT    NOT NULL,      -- nome em maiúsculas e sem acentos
    latitude             REAL,
    longitude            REAL,
    pct_rede             REAL,                  -- % domicílios com rede geral/pluvial ou fossa ligada à rede
    pct_fossa_septica    REAL,                  -- % fossa séptica ou filtro não ligada à rede
    pct_fossa_rudimentar REAL,
    pct_vala             REAL,
    pct_rio_lago         REAL,
    pct_outra            REAL,
    pct_sem_banheiro     REAL,
    pct_adequado         REAL,                  -- pct_rede + pct_fossa_septica (PLANSAB)
    pct_precario         REAL,
    em_estudo            INTEGER NOT NULL       -- 1 = está entre os 16 municípios do estudo
);

CREATE TABLE dim_semana (
    data_ini_se TEXT    PRIMARY KEY,            -- domingo que inicia a semana (AAAA-MM-DD)
    se          INTEGER NOT NULL UNIQUE,        -- AAAASS
    ano         INTEGER NOT NULL,
    semana_epi  INTEGER NOT NULL,               -- 1 a 52
    mes         INTEGER NOT NULL                -- mês do domingo inicial
);

CREATE TABLE fato_dengue_semana (
    codigo_ibge          INTEGER NOT NULL REFERENCES dim_municipio (codigo_ibge),
    data_ini_se          TEXT    NOT NULL REFERENCES dim_semana (data_ini_se),
    se                   INTEGER NOT NULL,
    municipio_infodengue TEXT,
    casos                INTEGER NOT NULL,      -- casos notificados (nunca preenchidos com zero)
    casos_est            REAL,
    p_inc100k            REAL,
    rt                   REAL,
    nivel                INTEGER,
    pop                  INTEGER NOT NULL,
    receptivo            INTEGER,
    transmissao          INTEGER,
    tempmed              REAL,
    umidmed              REAL,
    PRIMARY KEY (codigo_ibge, data_ini_se)
);

CREATE TABLE fato_clima_semana (
    codigo_ibge INTEGER NOT NULL REFERENCES dim_municipio (codigo_ibge),
    data_ini_se TEXT    NOT NULL REFERENCES dim_semana (data_ini_se),
    chuva_mm    REAL,                           -- soma da semana (mm)
    dias_chuva  INTEGER,                        -- dias com chuva >= 1 mm
    temp_media  REAL,                           -- °C
    temp_max    REAL,
    temp_min    REAL,
    umid_media  REAL,                           -- %
    n_dias      INTEGER,                        -- dias agregados (esperado 7)
    PRIMARY KEY (codigo_ibge, data_ini_se)
);
