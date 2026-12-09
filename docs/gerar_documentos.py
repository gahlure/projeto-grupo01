"""Gera docs/resumo_executivo.pdf (1 página) e docs/pitch_slides.pdf (10 slides).

Usa as figuras que o notebook 03 salva em figuras/. Rode depois do notebook 03:

    python docs/gerar_documentos.py

Os textos ficam nas constantes abaixo, para o grupo revisar e ajustar sem mexer no layout.
"""
from pathlib import Path
import textwrap

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.image as mpimg
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import FancyBboxPatch

ROOT = Path(__file__).resolve().parent.parent
FIG, DOCS = ROOT / "figuras", ROOT / "docs"

AZUL, AZUL_FUNDO, TEXTO, TEXTO2, CINZA = "#257de0", "#eaf3fd", "#191919", "#666666", "#9c9c9c"
plt.rcParams["font.family"] = "DejaVu Sans"

# ------------------------------------------------------------------ textos ---
TITULO = "Dengue em Anápolis: a chuva avisa, e dá tempo de agir"
GRUPO = "Grupo 1 · Data Science · Engenharia de Software · UniEVANGÉLICA · dezembro de 2026"
INTEGRANTES = "Letícia de Fatima Barcelos Porto · Carlos Eduardo Silva Costa · Sofia Silva Vieira D'abadia"

PUBLICO = ("Secretaria Municipal de Saúde de Anápolis (Vigilância em Saúde e Controle de Endemias). "
           "Decisão: quando concentrar o combate ao mosquito e a preparação da rede de atendimento.")

BIG_IDEA = ("A chuva de outubro a dezembro anuncia, com cerca de 2 meses de antecedência, a subida de casos que "
            "chega ao pico entre março e maio. O combate ao mosquito precisa acontecer antes da epidemia, não durante.")

ACHADOS = [
    "Em 2024, Anápolis teve 50.221 casos de dengue, cerca de 1 em cada 8 moradores, a 2ª maior incidência "
    "entre os 16 maiores municípios de Goiás.",
    "75% dos casos de 2023 a 2025 ocorreram entre janeiro e maio; fevereiro a abril somam 54%.",
    "A chuva acumulada se relaciona com os casos cerca de 8 semanas depois (r = 0,51 em Anápolis; "
    "atraso mediano de 7,5 semanas nos 16 municípios). Na mesma semana, a relação é fraca (r = 0,25).",
    "Temperatura da semana (ρ = −0,04) e cobertura de esgoto (r = 0,05 entre municípios) não explicaram "
    "quando nem onde a dengue foi maior.",
]

RECOMENDACOES = [
    ("Antecipar o calendário.",
     "Concentrar os mutirões de eliminação de criadouros e as visitas dos agentes de endemias entre outubro e "
     "dezembro, quando as chuvas começam, e não em fevereiro, quando os casos já subiram. "
     "Responsável: Controle de Endemias. Resultado esperado: um pico menor em março e abril."),
    ("Criar um gatilho de alerta pela chuva.",
     "Acompanhar toda semana a chuva acumulada (dado gratuito do Open-Meteo). Quando passar de 40 mm em 4 "
     "semanas, acionar o plano de contingência e preparar a rede (hidratação e leitos) para 8 a 10 semanas "
     "depois. Responsável: Vigilância Epidemiológica."),
    ("Escolher bairros pelo mosquito, não pelo esgoto.",
     "A cobertura de esgoto não explicou as diferenças entre cidades. Para priorizar áreas, usar o índice "
     "de infestação por bairro (LIRAa) e os pontos de armazenamento de água e lixo."),
]

LIMITACOES = ("16 municípios e 3 anos (2023–2025), com a epidemia excepcional de 2024 dominando as médias; "
              "casos notificados (há subnotificação e atraso); clima medido em um ponto por município; "
              "saneamento do Censo 2022 mede esgoto, não água armazenada. Correlação não prova causa: "
              "a chuva antecipa os casos, mas sorotipo e imunidade também pesam.")

FONTES = ("Fontes: InfoDengue (Fiocruz/FGV), Open-Meteo Historical Weather, IBGE/SIDRA Censo 2022 (tabela 6805). "
          "Análise completa: notebooks 01 a 03 do repositório do grupo.")


def quebra(texto, largura):
    return "\n".join(textwrap.wrap(texto, largura))


def imagem(fig, caminho, ret):
    ax = fig.add_axes(ret)
    ax.imshow(mpimg.imread(caminho))
    ax.axis("off")
    return ax


# ------------------------------------------------------- resumo executivo ---
def resumo_executivo():
    fig = plt.figure(figsize=(8.27, 11.69))          # A4 retrato
    y = 0.965
    fig.text(0.06, y, TITULO, fontsize=17, fontweight="bold", color=TEXTO, va="top")
    fig.text(0.06, y - 0.032, "Resumo executivo · " + GRUPO, fontsize=7.5, color=TEXTO2, va="top")

    fig.text(0.06, 0.905, "PARA QUEM", fontsize=7.5, fontweight="bold", color=AZUL, va="top")
    fig.text(0.06, 0.89, quebra(PUBLICO, 118), fontsize=8.5, color=TEXTO, va="top", linespacing=1.4)

    caixa = FancyBboxPatch((0.06, 0.772), 0.88, 0.083, boxstyle="round,pad=0.006", transform=fig.transFigure,
                           facecolor=AZUL_FUNDO, edgecolor="none")
    fig.patches.append(caixa)
    fig.text(0.08, 0.845, "BIG IDEA", fontsize=7.5, fontweight="bold", color=AZUL, va="top")
    fig.text(0.08, 0.83, quebra(BIG_IDEA, 80), fontsize=10.5, fontweight="bold", color=TEXTO, va="top",
             linespacing=1.4)

    # Gráfico principal (largo) + dois menores
    imagem(fig, FIG / "g07_linha_anapolis_chuva.png", (0.06, 0.590, 0.88, 0.175))
    imagem(fig, FIG / "painel_p1_meses.png", (0.05, 0.445, 0.44, 0.14))
    imagem(fig, FIG / "painel_p2_atraso.png", (0.51, 0.445, 0.44, 0.14))

    fig.text(0.06, 0.437, "O QUE OS DADOS MOSTRAM", fontsize=7.5, fontweight="bold", color=AZUL, va="top")
    yy = 0.419
    for a in ACHADOS:
        t = quebra(a, 128)
        fig.text(0.07, yy, "•", fontsize=8.5, color=AZUL, va="top")
        fig.text(0.085, yy, t, fontsize=8, color=TEXTO, va="top", linespacing=1.35)
        yy -= 0.014 * (t.count("\n") + 1) + 0.004

    fig.text(0.06, yy - 0.006, "RECOMENDAÇÕES", fontsize=7.5, fontweight="bold", color=AZUL, va="top")
    yy -= 0.024
    for i, (titulo, corpo) in enumerate(RECOMENDACOES, 1):
        t = quebra(corpo, 118)
        fig.text(0.07, yy, f"{i}", fontsize=10, fontweight="bold", color=AZUL, va="top")
        fig.text(0.09, yy, titulo, fontsize=8.3, color=TEXTO, va="top", fontweight="bold")
        fig.text(0.09, yy - 0.0145, t, fontsize=7.8, color=TEXTO, va="top", linespacing=1.35)
        yy -= 0.0145 * (t.count("\n") + 2) + 0.007

    fig.text(0.06, yy - 0.004, "LIMITAÇÕES", fontsize=7.5, fontweight="bold", color=AZUL, va="top")
    fig.text(0.06, yy - 0.019, quebra(LIMITACOES, 140), fontsize=7.1, color=TEXTO2, va="top", linespacing=1.35)
    fig.text(0.06, 0.012, FONTES, fontsize=6.3, color=TEXTO2, va="bottom")
    saida = DOCS / "resumo_executivo.pdf"
    fig.savefig(saida)
    plt.close(fig)
    return saida


# ------------------------------------------------------------------ slides ---
W, H = 13.33, 7.5


def slide_base(numero, titulo=None, kicker=None):
    fig = plt.figure(figsize=(W, H))
    if kicker:
        fig.text(0.05, 0.92, kicker.upper(), fontsize=11, fontweight="bold", color=AZUL)
    if titulo:
        fig.text(0.05, 0.86, titulo, fontsize=24, fontweight="bold", color=TEXTO, va="top")
    fig.text(0.95, 0.03, f"{numero}", fontsize=10, color=CINZA, ha="right")
    fig.text(0.05, 0.03, "Grupo 1 · Dengue em Goiás", fontsize=9, color=CINZA)
    return fig


def slide_grafico(numero, kicker, titulo, png, nota=None):
    fig = slide_base(numero, titulo, kicker)
    img = mpimg.imread(png)
    h_max, w_max = 0.66, 0.9
    proporcao = (img.shape[1] / img.shape[0]) * (H / W)
    w = min(w_max, h_max * proporcao)
    h = w / proporcao
    imagem(fig, png, ((1 - w) / 2, 0.1 + (h_max - h) / 2, w, h))
    if nota:
        fig.text(0.5, 0.075, nota, fontsize=12, color=TEXTO2, ha="center")
    return fig


def pitch_slides():
    saida = DOCS / "pitch_slides.pdf"
    with PdfPages(saida) as pdf:
        # 1 · Gancho
        fig = slide_base(1)
        fig.text(0.05, 0.70, "Em 2024, Anápolis registrou", fontsize=26, color=TEXTO2)
        fig.text(0.05, 0.50, "50.221 casos de dengue", fontsize=60, fontweight="bold", color=AZUL)
        fig.text(0.05, 0.40, "cerca de 1 em cada 8 moradores. E a chuva tinha avisado meses antes.",
                 fontsize=22, color=TEXTO)
        fig.text(0.05, 0.16, TITULO, fontsize=14, fontweight="bold", color=TEXTO)
        fig.text(0.05, 0.12, INTEGRANTES, fontsize=11, color=TEXTO2)
        pdf.savefig(fig); plt.close(fig)

        # 2 · Contexto
        fig = slide_base(2, "Uma decisão de calendário", "Contexto")
        fig.text(0.05, 0.66, quebra("Para quem: Secretaria Municipal de Saúde de Anápolis: Vigilância em Saúde "
                                    "e Controle de Endemias.", 80), fontsize=19, color=TEXTO, va="top", linespacing=1.5)
        fig.text(0.05, 0.47, quebra("Decisão: quando concentrar os agentes de endemias, os mutirões e a "
                                    "preparação da rede de atendimento.", 80), fontsize=19, color=TEXTO, va="top",
                 linespacing=1.5)
        fig.text(0.05, 0.28, quebra("Por que agora: as chuvas de outubro a dezembro estão começando, e "
                                    "é nelas que a próxima temporada de dengue nasce.", 80),
                 fontsize=19, color=AZUL, va="top", linespacing=1.5)
        pdf.savefig(fig); plt.close(fig)

        # 3 · Conflito + Big Idea
        fig = slide_base(3, "Quando os casos aparecem, já é tarde", "Conflito")
        fig.text(0.05, 0.66, quebra("As ações costumam começar quando os casos sobem, em fevereiro. "
                                    "Mas o mosquito que causa o pico de março e abril se reproduz com a chuva "
                                    "de outubro a dezembro.", 85), fontsize=18, color=TEXTO, va="top", linespacing=1.5)
        caixa = FancyBboxPatch((0.05, 0.14), 0.9, 0.24, boxstyle="round,pad=0.01", transform=fig.transFigure,
                               facecolor=AZUL_FUNDO, edgecolor="none")
        fig.patches.append(caixa)
        fig.text(0.07, 0.345, "BIG IDEA", fontsize=11, fontweight="bold", color=AZUL, va="top")
        fig.text(0.07, 0.30, quebra(BIG_IDEA, 76), fontsize=17, fontweight="bold", color=TEXTO, va="top",
                 linespacing=1.45)
        pdf.savefig(fig); plt.close(fig)

        # 4 a 7 · Evidência (um gráfico por slide)
        slides = [
            ("Evidência 1 · Quando", "Fevereiro a abril concentram 54% dos casos do ano",
             FIG / "painel_p1_meses.png", "16 maiores municípios de Goiás, 2023–2025: 75% dos casos entre janeiro e maio"),
            ("Evidência 2 · Anápolis", "Chuvas em outubro, pico de casos entre março e maio",
             FIG / "g07_linha_anapolis_chuva.png", None),
            ("Evidência 3 · Por quê", "A chuva pesa nos casos cerca de 8 semanas depois de cair",
             FIG / "painel_p2_atraso.png", "Em Anápolis, a ligação chuva → casos chega ao máximo com 8 semanas (r = 0,51)"),
            ("Evidência 4 · O que não explica", "Mais esgoto adequado não garantiu menos dengue",
             FIG / "painel_p4_saneamento.png", "Correlação entre esgoto adequado e incidência nos 16 municípios: r = 0,05"),
        ]
        for i, (k, t, p, n) in enumerate(slides, start=4):
            fig = slide_grafico(i, k, t, p, n)
            pdf.savefig(fig); plt.close(fig)

        # 8 · Recomendações
        fig = slide_base(8, "Três ações para a próxima temporada", "Recomendação")
        yy = 0.70
        for i, (titulo, corpo) in enumerate(RECOMENDACOES, 1):
            fig.text(0.05, yy, str(i), fontsize=34, fontweight="bold", color=AZUL, va="top")
            fig.text(0.10, yy - 0.005, titulo, fontsize=17, fontweight="bold", color=TEXTO, va="top")
            fig.text(0.10, yy - 0.06, quebra(corpo, 115), fontsize=12, color=TEXTO2, va="top", linespacing=1.4)
            yy -= 0.205
        pdf.savefig(fig); plt.close(fig)

        # 9 · Como chegamos aqui
        fig = slide_grafico(9, "Como chegamos aqui", "3 fontes públicas, 16 municípios, 156 semanas",
                            DOCS / "diagrama_fluxo.png",
                            "Casos (InfoDengue) + clima (Open-Meteo) + saneamento (IBGE), unidos por município e semana")
        pdf.savefig(fig); plt.close(fig)

        # 10 · Limitações e fechamento
        fig = slide_base(10, "A chuva avisa. Dá tempo de agir.", "Fechamento")
        fig.text(0.05, 0.70, "Limitações", fontsize=14, fontweight="bold", color=TEXTO2, va="top")
        fig.text(0.05, 0.65, quebra(LIMITACOES, 130), fontsize=12, color=TEXTO2, va="top", linespacing=1.45)
        caixa = FancyBboxPatch((0.05, 0.12), 0.9, 0.26, boxstyle="round,pad=0.01", transform=fig.transFigure,
                               facecolor=AZUL_FUNDO, edgecolor="none")
        fig.patches.append(caixa)
        fig.text(0.07, 0.34, quebra("Começar o combate ao mosquito em outubro, com o alerta de chuva, "
                                    "é agir 2 meses antes da dengue, e não 2 meses depois.", 70),
                 fontsize=21, fontweight="bold", color=AZUL, va="top", linespacing=1.4)
        pdf.savefig(fig); plt.close(fig)
    return saida


if __name__ == "__main__":
    print(resumo_executivo())
    print(pitch_slides())
