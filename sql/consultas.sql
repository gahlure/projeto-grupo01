-- =============================================================================
-- Projeto Final 3ª VA · Grupo 1 — Dengue em Goiás
-- Consultas SQL sobre dados/projeto.db (SQLite >= 3.25, por causa das funções de janela)
--
-- Cada consulta começa com uma linha "-- @consulta <nome>", que o notebook
-- 02_etl_sql.ipynb usa para separar e rodar uma por vez.
-- Incidência = casos por 100 mil habitantes.
-- =============================================================================


-- @consulta q01_qualidade
-- [Qualidade de dados] O banco está íntegro antes de analisarmos?
-- Conta nulos nas colunas essenciais, chaves duplicadas e chaves sem par entre
-- as tabelas (LEFT JOIN ... WHERE direita IS NULL). O esperado é zero em tudo.
SELECT 'fato_dengue: casos nulos' AS checagem,
       COUNT(*) - COUNT(casos) AS ocorrencias
FROM fato_dengue_semana
UNION ALL
SELECT 'fato_dengue: população nula', COUNT(*) - COUNT(pop)
FROM fato_dengue_semana
UNION ALL
SELECT 'fato_dengue: (município, semana) duplicado', COUNT(*)
FROM (SELECT codigo_ibge, data_ini_se
      FROM fato_dengue_semana
      GROUP BY codigo_ibge, data_ini_se
      HAVING COUNT(*) > 1)
UNION ALL
SELECT 'fato_dengue: município sem par na dim_municipio', COUNT(*)
FROM fato_dengue_semana f
LEFT JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
WHERE m.codigo_ibge IS NULL
UNION ALL
SELECT 'fato_dengue: semana sem clima', COUNT(*)
FROM fato_dengue_semana f
LEFT JOIN fato_clima_semana c
       ON c.codigo_ibge = f.codigo_ibge AND c.data_ini_se = f.data_ini_se
WHERE c.codigo_ibge IS NULL
UNION ALL
SELECT 'fato_clima: semana com menos de 7 dias', COUNT(*)
FROM fato_clima_semana
WHERE n_dias < 7
UNION ALL
SELECT 'fato_clima: chuva nula', COUNT(*) - COUNT(chuva_mm)
FROM fato_clima_semana
UNION ALL
SELECT 'dim_municipio: município do estudo sem saneamento', COUNT(*)
FROM dim_municipio
WHERE em_estudo = 1 AND pct_adequado IS NULL;


-- @consulta q02_join_casos_chuva_ano
-- [JOIN entre 4 tabelas] Quantos casos, qual incidência e quanta chuva cada
-- município teve em cada ano? Junta a fato de dengue com a de clima e com as
-- dimensões de município e de semana.
SELECT m.municipio,
       s.ano,
       SUM(f.casos)                                   AS casos,
       ROUND(SUM(f.casos) * 100000.0 / AVG(f.pop), 1) AS incidencia_anual,
       ROUND(SUM(c.chuva_mm), 0)                      AS chuva_total_mm,
       ROUND(AVG(c.temp_media), 1)                    AS temp_media_c
FROM fato_dengue_semana f
JOIN dim_municipio m      ON m.codigo_ibge = f.codigo_ibge
JOIN dim_semana s         ON s.data_ini_se = f.data_ini_se
LEFT JOIN fato_clima_semana c
       ON c.codigo_ibge = f.codigo_ibge AND c.data_ini_se = f.data_ini_se
GROUP BY m.municipio, s.ano
ORDER BY s.ano, incidencia_anual DESC;


-- @consulta q03_having_alta_incidencia
-- [GROUP BY + HAVING] Em quais anos cada município passou da faixa de alta
-- incidência (300 ou mais casos por 100 mil habitantes no ano, critério usado
-- pelo Ministério da Saúde)? O HAVING filtra os grupos depois de somar.
SELECT m.municipio,
       s.ano,
       SUM(f.casos)                                   AS casos,
       ROUND(SUM(f.casos) * 100000.0 / AVG(f.pop), 1) AS incidencia_anual
FROM fato_dengue_semana f
JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
JOIN dim_semana s    ON s.data_ini_se = f.data_ini_se
GROUP BY m.municipio, s.ano
HAVING SUM(f.casos) * 100000.0 / AVG(f.pop) >= 300
ORDER BY s.ano, incidencia_anual DESC;


-- @consulta q04_case_faixa_chuva
-- [CASE WHEN] Semanas mais chuvosas têm mais dengue? Classifica cada semana em
-- uma faixa de chuva (critério do grupo: seca < 5 mm, moderada de 5 a 30 mm,
-- chuvosa > 30 mm) e compara a incidência semanal média de cada faixa.
SELECT CASE
           WHEN c.chuva_mm IS NULL THEN 'sem dado'
           WHEN c.chuva_mm < 5     THEN '1. seca (< 5 mm)'
           WHEN c.chuva_mm <= 30   THEN '2. moderada (5 a 30 mm)'
           ELSE                         '3. chuvosa (> 30 mm)'
       END                                              AS faixa_chuva,
       COUNT(*)                                         AS semanas,
       ROUND(AVG(f.casos * 100000.0 / f.pop), 1)        AS incidencia_media_semanal
FROM fato_dengue_semana f
LEFT JOIN fato_clima_semana c
       ON c.codigo_ibge = f.codigo_ibge AND c.data_ini_se = f.data_ini_se
GROUP BY faixa_chuva
ORDER BY faixa_chuva;


-- @consulta q05_cte_anapolis_vs_grupo
-- [CTE] Anápolis ficou acima ou abaixo dos outros municípios em cada ano?
-- A CTE "anual" calcula a incidência por município e ano; a consulta final
-- compara Anápolis com a média dos outros 15 municípios.
WITH anual AS (
    SELECT f.codigo_ibge,
           m.municipio_chave,
           s.ano,
           SUM(f.casos) * 100000.0 / AVG(f.pop) AS incidencia
    FROM fato_dengue_semana f
    JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
    JOIN dim_semana s    ON s.data_ini_se = f.data_ini_se
    GROUP BY f.codigo_ibge, m.municipio_chave, s.ano
),
comparacao AS (
    SELECT ano,
           MAX(CASE WHEN municipio_chave = 'ANAPOLIS' THEN incidencia END) AS anapolis,
           AVG(CASE WHEN municipio_chave <> 'ANAPOLIS' THEN incidencia END) AS media_demais
    FROM anual
    GROUP BY ano
)
SELECT ano,
       ROUND(anapolis, 1)                AS incidencia_anapolis,
       ROUND(media_demais, 1)            AS incidencia_media_demais,
       ROUND(anapolis / media_demais, 2) AS razao_anapolis_demais
FROM comparacao
ORDER BY ano;


-- @consulta q06_janela_ranking_anual
-- [Funções de janela] Qual a posição de cada município no ranking de incidência
-- de cada ano (RANK) e quanto a incidência mudou em relação ao ano anterior (LAG)?
WITH anual AS (
    SELECT m.municipio,
           s.ano,
           SUM(f.casos) * 100000.0 / AVG(f.pop) AS incidencia
    FROM fato_dengue_semana f
    JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
    JOIN dim_semana s    ON s.data_ini_se = f.data_ini_se
    GROUP BY m.municipio, s.ano
)
SELECT municipio,
       ano,
       ROUND(incidencia, 1)                                               AS incidencia,
       RANK() OVER (PARTITION BY ano ORDER BY incidencia DESC)            AS posicao_no_ano,
       ROUND(incidencia - LAG(incidencia) OVER (PARTITION BY municipio
                                                ORDER BY ano), 1)        AS variacao_vs_ano_anterior
FROM anual
ORDER BY ano, posicao_no_ano;


-- @consulta q07_data_perfil_mensal
-- [Funções de data] Em que meses a dengue se concentra? Usa strftime para tirar
-- o mês da data (gravada como AAAA-MM-DD) e soma os casos de todos os
-- municípios. Serve para checar o padrão "fevereiro a maio" visto em Anápolis.
-- O ano vem da dim_semana (ano epidemiológico), e não de strftime('%Y'), porque
-- a SE 202401 começa em 31/12/2023 e seria contada no ano errado.
SELECT strftime('%m', f.data_ini_se)                          AS mes,
       SUM(CASE WHEN s.ano = 2023 THEN f.casos END)           AS casos_2023,
       SUM(CASE WHEN s.ano = 2024 THEN f.casos END)           AS casos_2024,
       SUM(CASE WHEN s.ano = 2025 THEN f.casos END)           AS casos_2025,
       ROUND(SUM(f.casos) * 100.0 /
             (SELECT SUM(casos) FROM fato_dengue_semana), 1)  AS pct_do_total
FROM fato_dengue_semana f
JOIN dim_semana s ON s.data_ini_se = f.data_ini_se
GROUP BY mes
ORDER BY mes;


-- @consulta q08_texto_conferencia_nomes
-- [Funções de texto] O nome que vem do InfoDengue bate com o nome oficial?
-- UPPER, TRIM e REPLACE padronizam os dois lados. Atenção: o UPPER do SQLite
-- só converte letras sem acento ('Anápolis' vira 'ANáPOLIS'), por isso o
-- notebook 01 já grava a coluna municipio_chave sem acentos.
SELECT DISTINCT
       m.codigo_ibge,
       m.municipio,
       f.municipio_infodengue,
       UPPER(TRIM(REPLACE(m.municipio, '-', ' ')))            AS upper_sqlite,
       m.municipio_chave,
       CASE WHEN UPPER(TRIM(f.municipio_infodengue)) = UPPER(TRIM(m.municipio))
            THEN 'igual' ELSE 'diferente' END                 AS confere
FROM fato_dengue_semana f
JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
ORDER BY m.municipio;


-- @consulta q09_view_painel_semana
-- [VIEW final] Tabela pronta para a EDA e os gráficos: uma linha por município
-- e semana, com incidência, clima da semana, chuva acumulada nas 4 semanas
-- anteriores (soma com OVER ... ROWS BETWEEN) e saneamento do município.
DROP VIEW IF EXISTS vw_painel_semana;
CREATE VIEW vw_painel_semana AS
SELECT f.codigo_ibge,
       m.municipio,
       m.municipio_chave,
       f.data_ini_se,
       s.ano,
       s.mes,
       s.semana_epi,
       f.casos,
       f.pop,
       ROUND(f.casos * 100000.0 / f.pop, 2)                     AS incidencia_100k,
       f.rt,
       f.nivel,
       c.chuva_mm,
       c.dias_chuva,
       c.temp_media,
       c.temp_max,
       c.umid_media,
       SUM(c.chuva_mm) OVER (PARTITION BY f.codigo_ibge ORDER BY f.data_ini_se
                             ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING) AS chuva_4sem_ant,
       AVG(c.temp_media) OVER (PARTITION BY f.codigo_ibge ORDER BY f.data_ini_se
                               ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING) AS temp_4sem_ant,
       SUM(f.casos) OVER (PARTITION BY f.codigo_ibge, s.ano ORDER BY f.data_ini_se
                          ROWS UNBOUNDED PRECEDING)             AS casos_acumulados_ano,
       CASE
           WHEN c.chuva_mm IS NULL THEN NULL
           WHEN c.chuva_mm < 5     THEN 'seca'
           WHEN c.chuva_mm <= 30   THEN 'moderada'
           ELSE                         'chuvosa'
       END                                                      AS faixa_chuva,
       m.pct_rede,
       m.pct_adequado,
       m.pct_precario
FROM fato_dengue_semana f
JOIN dim_municipio m ON m.codigo_ibge = f.codigo_ibge
JOIN dim_semana s    ON s.data_ini_se = f.data_ini_se
LEFT JOIN fato_clima_semana c
       ON c.codigo_ibge = f.codigo_ibge AND c.data_ini_se = f.data_ini_se;


-- @consulta q10_conferencia_total_ano
-- [Conferência com Pandas] Total de casos por ano, calculado no SQL. O notebook
-- faz o mesmo cálculo em Pandas sobre dengue_integrado.csv e compara.
SELECT s.ano,
       SUM(f.casos) AS casos
FROM fato_dengue_semana f
JOIN dim_semana s ON s.data_ini_se = f.data_ini_se
GROUP BY s.ano
ORDER BY s.ano;
