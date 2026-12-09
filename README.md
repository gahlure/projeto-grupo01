# Projeto Final 3ª VA — Pipeline de Dados: Dengue em Goiás

**Disciplina:** Data Science · **Curso:** Engenharia de Software — UniEVANGÉLICA · **Grupo 1**

## Tema e pergunta-guia

**Tema:** dengue em Goiás, a partir do dataset do InfoDengue usado no trabalho de limpeza de dados (Anápolis, 2023–2025).

**Pergunta-guia:** *chuva, calor e saneamento ajudam a explicar onde e quando a dengue explode em Anápolis e nos maiores municípios de Goiás?*

No trabalho de limpeza usamos só Anápolis. Neste projeto ampliamos o recorte para **16 municípios de Goiás**, com Anápolis como foco, para conseguir comparar cidades com saneamento diferente:

Anápolis, Goiânia, Aparecida de Goiânia, Rio Verde, Águas Lindas de Goiás, Luziânia, Valparaíso de Goiás, Trindade, Formosa, Senador Canedo, Novo Gama, Catalão, Itumbiara, Jataí, Planaltina e Caldas Novas.

**Período:** semanas epidemiológicas 202301 a 202552 (01/01/2023 a 27/12/2025).

## Integrantes

| Nome | Matrícula |
|---|---|
| Letícia de Fatima Barcelos Porto | 2311089 |
| Carlos Eduardo Silva Costa | 2311250 |
| Sofia Silva Vieira D'abadia | 2311087 |

## Fontes de dados

| Fonte | Papel | Publicador | Link | Formato | Data da coleta |
|---|---|---|---|---|---|
| InfoDengue — `alertcity` | **principal** (casos semanais de dengue) | Fiocruz / FGV | [info.dengue.mat.br/api/alertcity](https://info.dengue.mat.br/services/api) · exemplo: [Anápolis](https://info.dengue.mat.br/api/alertcity?geocode=5201108&disease=dengue&format=csv&ew_start=1&ew_end=52&ey_start=2023&ey_end=2025) | API → CSV (16 arquivos) | 06/12/2026 |
| IBGE/SIDRA — Censo 2022, tabela 6805 | **nova 1** (esgotamento sanitário por município) | IBGE | [apisidra.ibge.gov.br/values/t/6805/…](https://apisidra.ibge.gov.br/values/t/6805/n6/in%20n3%2052/v/1000381/p/2022/c11558/all) · [tabela no SIDRA](https://sidra.ibge.gov.br/tabela/6805) | API → JSON | 06/12/2026 |
| Open-Meteo — Historical Weather API | **nova 2** (chuva, temperatura e umidade diárias) | Open-Meteo | [archive-api.open-meteo.com/v1/archive](https://open-meteo.com/en/docs/historical-weather-api) | API → JSON (16 arquivos) | 06/12/2026 |
| Municípios brasileiros | apoio (latitude e longitude para o clima) | kelvins (GitHub) | [github.com/kelvins/municipios-brasileiros](https://github.com/kelvins/municipios-brasileiros) | CSV | 06/12/2026 |

As fontes novas (IBGE e Open-Meteo) são de publicadores diferentes da fonte principal. A URL exata de cada arquivo baixado e a hora da coleta ficam registradas em [`dados/brutos/fontes.csv`](dados/brutos/fontes.csv) e [`dados/brutos/_coleta.json`](dados/brutos/_coleta.json), gerados pelo notebook 01.

**Chave de junção:** código IBGE do município + semana epidemiológica (o clima diário é agregado de domingo a sábado, a mesma regra das semanas do InfoDengue).

## Estrutura do repositório

```
projeto-grupo01/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # respostas originais das APIs (gravadas pelo notebook 01)
│   ├── tratados/      # CSVs depois da limpeza e da integração
│   └── projeto.db     # banco SQLite (gerado pelo notebook 02)
├── notebooks/
│   ├── 00_limpeza_trabalho_anterior.ipynb   # ponto de partida (trabalho de limpeza)
│   ├── 01_extracao_integracao.ipynb
│   ├── 02_etl_sql.ipynb
│   └── 03_eda_visualizacao.ipynb            # perguntas, hipóteses, EDA, gráficos e painel final
├── sql/
│   ├── schema.sql     # criação das tabelas (nomes, tipos e chaves)
│   └── consultas.sql  # consultas comentadas
├── figuras/           # gráficos em PNG gerados pelo notebook 03 (painel_final.png = painel da história)
└── docs/
    ├── dicionario_dados.md
    ├── diagrama_fluxo.png
    ├── resumo_executivo.pdf   # 1 página para a Secretaria de Saúde
    ├── pitch_slides.pdf       # 10 slides do pitch
    └── gerar_documentos.py    # gera os dois PDFs a partir das figuras
```

## Como rodar

**No Google Colab (recomendado):**
1. Copie a pasta do repositório para o Google Drive em `MyDrive/projeto-grupo01`.
2. Abra `notebooks/01_extracao_integracao.ipynb` no Colab e rode tudo (*Ambiente de execução → Reiniciar e executar tudo*). Autorize o acesso ao Drive quando pedir.
3. Depois rode `notebooks/02_etl_sql.ipynb` e `notebooks/03_eda_visualizacao.ipynb` do mesmo jeito, nessa ordem.

No Colab, cada notebook roda numa máquina separada. Por isso os notebooks gravam e leem tudo da pasta do Drive.

**No computador (Jupyter ou VS Code):**
```bash
pip install -r requirements.txt
cd notebooks
jupyter notebook   # rodar 01, depois 02, depois 03
cd ..
python docs/gerar_documentos.py   # gera docs/resumo_executivo.pdf e docs/pitch_slides.pdf
```

Na primeira execução o notebook 01 baixa os dados das APIs e guarda as respostas em `dados/brutos/`. Nas seguintes, ele usa essas cópias e não depende das APIs.

## História e principais achados

**Público:** Secretaria Municipal de Saúde de Anápolis (Vigilância em Saúde e Controle de Endemias), que precisa decidir quando concentrar o combate ao mosquito e a preparação da rede de atendimento.

**Big Idea:** a chuva de outubro a dezembro anuncia, com cerca de 2 meses de antecedência, a subida de casos que chega ao pico entre março e maio. O combate ao mosquito precisa acontecer antes da epidemia, não durante.

* 75% dos casos de 2023–2025 nos 16 municípios ocorreram entre janeiro e maio.
* A chuva acumulada se relaciona com os casos cerca de 8 semanas depois (r = 0,51 em Anápolis).
* Temperatura da semana e cobertura de esgoto não explicaram quando nem onde a dengue foi maior.

Detalhes, hipóteses e limitações: [`notebooks/03_eda_visualizacao.ipynb`](notebooks/03_eda_visualizacao.ipynb) · [`docs/resumo_executivo.pdf`](docs/resumo_executivo.pdf).

## Pitch

Slides: [`docs/pitch_slides.pdf`](docs/pitch_slides.pdf)


Link do vídeo: *(a preencher na entrega final)*
