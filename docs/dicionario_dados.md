# Dicionário de dados

Tabela final: `dados/tratados/dengue_integrado.csv` — uma linha por **município × semana epidemiológica**.

Recorte: 16 municípios de Goiás, semanas epidemiológicas 202301 a 202552.

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| `codigo_ibge` | inteiro | InfoDengue / IBGE | Código IBGE do município (7 dígitos). Chave de todas as junções |
| `municipio` | texto | kelvins (GitHub) | Nome oficial do município, com acentos |
| `municipio_chave` | texto | calculada | Nome padronizado: maiúsculas, sem acentos e sem espaços extras |
| `data_ini_se` | data | InfoDengue | Domingo em que começa a semana epidemiológica (AAAA-MM-DD) |
| `se` | inteiro | InfoDengue | Semana epidemiológica no formato AAAASS (ex.: 202414) |
| `ano` | inteiro | calculada | Ano epidemiológico (se // 100); a SE 202401, por exemplo, começa em 31/12/2023 |
| `mes` | inteiro | calculada | Mês de data_ini_se (1 a 12) |
| `semana_epi` | inteiro | calculada | Número da semana epidemiológica no ano (1 a 52) |
| `casos` | inteiro | InfoDengue | Casos de dengue notificados na semana |
| `casos_est` | decimal | InfoDengue | Casos estimados pelo modelo do InfoDengue (corrige o atraso de notificação) |
| `pop` | inteiro | InfoDengue | População do município usada pelo InfoDengue |
| `incidencia_100k` | decimal | calculada | casos / pop × 100.000: casos por 100 mil habitantes na semana |
| `p_inc100k` | decimal | InfoDengue | Incidência por 100 mil habitantes calculada pelo InfoDengue |
| `rt` | decimal | InfoDengue | Número de reprodução efetivo estimado (Rt > 1: transmissão crescendo) |
| `nivel` | inteiro | InfoDengue | Nível de alerta do InfoDengue (1 verde, 2 amarelo, 3 laranja, 4 vermelho) |
| `receptivo` | inteiro | InfoDengue | Indicador de clima favorável ao mosquito na semana |
| `transmissao` | inteiro | InfoDengue | Indicador de transmissão sustentada na semana |
| `chuva_mm` | decimal | Open-Meteo | Chuva total na semana (mm), soma dos 7 dias |
| `dias_chuva` | inteiro | Open-Meteo | Dias da semana com pelo menos 1 mm de chuva |
| `temp_media` | decimal | Open-Meteo | Temperatura média da semana (°C) |
| `temp_max` | decimal | Open-Meteo | Maior temperatura máxima diária da semana (°C) |
| `temp_min` | decimal | Open-Meteo | Menor temperatura mínima diária da semana (°C) |
| `umid_media` | decimal | Open-Meteo | Umidade relativa média da semana (%) |
| `n_dias` | inteiro | calculada | Dias de clima agregados na semana (esperado: 7) |
| `tempmed` | decimal | InfoDengue | Temperatura média da semana segundo o InfoDengue (°C) |
| `umidmed` | decimal | InfoDengue | Umidade média da semana segundo o InfoDengue (%) |
| `pct_rede` | decimal | IBGE/SIDRA 6805 | % de domicílios com esgoto na rede geral, rede pluvial ou fossa ligada à rede |
| `pct_fossa_septica` | decimal | IBGE/SIDRA 6805 | % de domicílios com fossa séptica ou fossa filtro não ligada à rede |
| `pct_adequado` | decimal | calculada (SIDRA) | pct_rede + pct_fossa_septica: esgotamento adequado segundo o PLANSAB |
| `pct_precario` | decimal | calculada (SIDRA) | % com fossa rudimentar, vala, rio/lago, outra forma ou sem banheiro |
| `latitude` | decimal | kelvins (GitHub) | Latitude da sede do município (usada na consulta de clima) |
| `longitude` | decimal | kelvins (GitHub) | Longitude da sede do município (usada na consulta de clima) |
| `municipio_infodengue` | texto | InfoDengue | Nome do município como vem do InfoDengue (mantido para conferência) |

## Fluxo do pipeline

![Diagrama do fluxo](diagrama_fluxo.png)

Gerado automaticamente por `notebooks/01_extracao_integracao.ipynb`.