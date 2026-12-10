# -*- coding: utf-8 -*-
"""Génère le cahier des charges en DOCX et en Markdown à partir de cahier_contenu.py.

Usage : python tools/build_cahier.py
Le PDF est ensuite produit par Microsoft Word (voir tools/docx_to_pdf.ps1).
"""
from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

import cahier_contenu as C

import utils.transport
import utils.session
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "cahier-des-charges"
DIAG = ROOT / "conception" / "diagrammes"
NAVY = RGBColor(0x1F, 0x38, 0x64)
GREY = RGBColor(0x5B, 0x6B, 0x82)


# --------------------------------------------------------------------------- utilitaires
def shade(cell, hex_color):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tc_pr.append(shd)


def add_field(paragraph, instr):
    """Insère un champ Word (TOC, PAGE…) mis à jour à l'ouverture / par Word."""
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    text = OxmlElement("w:instrText")
    text.set(qn("xml:space"), "preserve")
    text.text = instr
    sep = OxmlElement("w:fldChar")
    sep.set(qn("w:fldCharType"), "separate")
    placeholder = OxmlElement("w:t")
    placeholder.text = "Clic droit → Mettre à jour les champs"
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    for el in (begin, text, sep, placeholder, end):
        run._r.append(el)


def para(doc, text, bold=False, italic=False, size=None, color=None, align=None, space_after=6):
    p = doc.add_paragraph()
    r = p.add_run(text)
    r.bold, r.italic = bold, italic
    if size:
        r.font.size = Pt(size)
    if color:
        r.font.color.rgb = color
    if align is not None:
        p.alignment = align
    p.paragraph_format.space_after = Pt(space_after)
    return p


def bullets(doc, items, style="List Bullet"):
    for it in items:
        p = doc.add_paragraph(it, style=style)
        p.paragraph_format.space_after = Pt(3)


def table(doc, headers, rows, widths):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        c = t.rows[0].cells[i]
        c.text = ""
        r = c.paragraphs[0].add_run(h)
        r.bold = True
        r.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        shade(c, "1F3864")
    for n, row in enumerate(rows):
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cells[i].text = ""
            r = cells[i].paragraphs[0].add_run(str(val))
            if i == 0 and len(headers) > 2 and headers[0] == "N°":
                r.bold = True
            elif i == 0 and headers[0] != "N°":
                r.bold = True
            if n % 2 == 1:
                shade(cells[i], "EEF3FA")
    for row in t.rows:
        for i, w in enumerate(widths):
            row.cells[i].width = Cm(w)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)
    return t


# --------------------------------------------------------------------------- DOCX
def build_docx():
    doc = Document()
    sec = doc.sections[0]
    sec.page_height, sec.page_width = Cm(29.7), Cm(21)
    sec.left_margin = sec.right_margin = Cm(2.2)
    sec.top_margin = sec.bottom_margin = Cm(2)

    normal = doc.styles["Normal"]
    normal.font.name = "Calibri"
    normal.font.size = Pt(11)
    for name, size in (("Heading 1", 16), ("Heading 2", 13)):
        st = doc.styles[name]
        st.font.name = "Calibri"
        st.font.size = Pt(size)
        st.font.color.rgb = NAVY
        st.font.bold = True

    # ---- Page de garde ----
    para(doc, "Université de Sousse", bold=True, size=13, color=NAVY, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=0)
    para(doc, "École Supérieure des Sciences et de la Technologie de Hammam Sousse (ESSTHS)", size=11,
         align=WD_ALIGN_PARAGRAPH.CENTER, space_after=0)
    para(doc, "Licence 3 Sciences Informatique (LI3) — Module : Développement Mobile", size=11, color=GREY,
         align=WD_ALIGN_PARAGRAPH.CENTER, space_after=90)
    para(doc, "CAHIER DES CHARGES", bold=True, size=30, color=NAVY, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=4)
    para(doc, "Mini-projet de développement mobile – Flutter", size=14, color=GREY, align=WD_ALIGN_PARAGRAPH.CENTER,
         space_after=50)
    para(doc, f"Sujet {C.SUJET}", bold=True, size=13, color=NAVY, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
    para(doc, C.TITRE, bold=True, size=22, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
    para(doc, C.SOUS_TITRE, italic=True, size=13, color=GREY, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=110)

    t = doc.add_table(rows=4, cols=2)
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, (k, v) in enumerate((("Réalisé par", f"{C.AUTEUR} (responsable, travail individuel)"),
                                 ("Encadrant", C.ENCADRANT),
                                 ("Année universitaire", "2026 – 2027"),
                                 ("Date", C.DATE))):
        t.cell(i, 0).text, t.cell(i, 1).text = "", ""
        t.cell(i, 0).paragraphs[0].add_run(k).bold = True
        t.cell(i, 1).paragraphs[0].add_run(v)
        t.cell(i, 0).width, t.cell(i, 1).width = Cm(4.5), Cm(10)
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)

    # ---- Sommaire ----
    para(doc, "Sommaire", bold=True, size=16, color=NAVY, space_after=10)
    add_field(doc.add_paragraph(), 'TOC \\o "1-2" \\h \\z \\u')
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)

    # ---- 1. Informations générales ----
    doc.add_heading("1. Informations générales", level=1)
    table(doc, ["Élément", "Valeur"], C.INFOS, [5, 11.5])

    # ---- 2. Présentation ----
    doc.add_heading("2. Présentation du projet", level=1)
    doc.add_heading("2.1 Description générale", level=2)
    for p in C.DESCRIPTION:
        para(doc, p, align=WD_ALIGN_PARAGRAPH.JUSTIFY)
    doc.add_heading("2.2 Problématique", level=2)
    for p in C.PROBLEMATIQUE:
        para(doc, p, align=WD_ALIGN_PARAGRAPH.JUSTIFY)
    bullets(doc, C.PROBLEMES)
    para(doc, C.PROBLEMATIQUE_FIN, bold=True, italic=True, color=NAVY)
    doc.add_heading("2.3 Objectifs", level=2)
    bullets(doc, C.OBJECTIFS, "List Number")

    # ---- 3 à 8 ----
    doc.add_heading("3. Utilisateurs cibles", level=1)
    table(doc, ["Utilisateur / type", "Rôle ou besoins"], C.UTILISATEURS, [5.5, 11])

    doc.add_heading("4. Fonctionnalités principales", level=1)
    table(doc, ["N°", "Fonctionnalité", "Description"],
          [(i + 1, f, d) for i, (f, d) in enumerate(C.FONCTIONNALITES)], [1.2, 4.3, 11])
    para(doc, "Toutes ces fonctionnalités sont implémentées et testables dans l'application livrée.",
         italic=True, color=GREY)

    doc.add_heading("5. Interfaces et écrans prévus", level=1)
    table(doc, ["N°", "Écran", "Description"],
          [(i + 1, e, d) for i, (e, d) in enumerate(C.ECRANS)], [1.2, 4.8, 10.5])

    doc.add_heading("6. Données à gérer", level=1)
    table(doc, ["Donnée", "Description"], C.DONNEES, [4.3, 12.2])
    para(doc, "Le schéma complet de la base Cloud Firestore est présenté en annexe B.", italic=True, color=GREY)

    doc.add_heading("7. Technologies utilisées", level=1)
    table(doc, ["Catégorie", "Choix"], C.TECHNOLOGIES, [4.3, 12.2])

    doc.add_heading("8. Organisation du travail", level=1)
    table(doc, ["Membre", "Responsabilités"], C.ORGANISATION, [4.8, 11.7])

    doc.add_heading("9. Planning prévisionnel", level=1)
    table(doc, ["N°", "Étape", "Contenu", "Date prévue"], C.PLANNING, [1.0, 4.2, 7.8, 3.5])

    doc.add_heading("10. Résultat attendu", level=1)
    for p in C.RESULTAT:
        para(doc, p, align=WD_ALIGN_PARAGRAPH.JUSTIFY)
    para(doc, "Livrables :", bold=True)
    bullets(doc, C.LIVRABLES)

    # ---- Annexes ----
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
    doc.add_heading("Annexe A — Exigences non fonctionnelles", level=1)
    table(doc, ["Exigence", "Description"], C.EXIGENCES_NF, [4.3, 12.2])

    doc.add_heading("Annexe B — Diagrammes de conception", level=1)
    for i, (fname, caption) in enumerate(C.DIAGRAMMES):
        img = DIAG / fname
        if img.exists():
            doc.add_picture(str(img), width=Cm(16.5))
            doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
            para(doc, f"Figure {i + 1} — {caption}", italic=True, size=10, color=GREY,
                 align=WD_ALIGN_PARAGRAPH.CENTER, space_after=14)

    doc.add_heading("Annexe C — Règles de sécurité Cloud Firestore", level=1)
    p = doc.add_paragraph()
    r = p.add_run(C.REGLES)
    r.font.name = "Consolas"
    r.font.size = Pt(9.5)
    para(doc, "Ces règles sont publiées sur le projet Firebase « stocknomade-74e75 » (région eur3).",
         italic=True, color=GREY)

    doc.add_heading("Annexe D — Scénario de démonstration", level=1)
    bullets(doc, C.SCENARIO, "List Number")

    # ---- Pied de page : numéro de page ----
    footer = sec.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run(f"{C.SUJET} — {C.TITRE} — page ").font.size = Pt(9)
    add_field(footer, "PAGE")
    sec.different_first_page_header_footer = True

    OUT.mkdir(exist_ok=True)
    path = OUT / "Cahier_des_charges_FLT03_StockNomade.docx"
    doc.save(path)
    return path


# --------------------------------------------------------------------------- Markdown
def md_table(headers, rows):
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    lines += ["| " + " | ".join(str(c).replace("|", "\\|") for c in r) + " |" for r in rows]
    return "\n".join(lines) + "\n"


def build_md():
    s = [f"# Cahier des charges — {C.SUJET} · {C.TITRE}\n",
         f"*Mini-projet de développement mobile – Flutter · LI3 Sciences Informatique, ESSTHS (Université de Sousse) · "
         f"Encadrant : {C.ENCADRANT} · {C.DATE}*\n",
         "## 1. Informations générales\n", md_table(["Élément", "Valeur"], C.INFOS),
         "## 2. Présentation du projet\n", "### 2.1 Description générale\n", "\n\n".join(C.DESCRIPTION) + "\n",
         "### 2.2 Problématique\n", "\n".join(C.PROBLEMATIQUE) + "\n",
         "\n".join(f"- {p}" for p in C.PROBLEMES) + "\n", f"**{C.PROBLEMATIQUE_FIN}**\n",
         "### 2.3 Objectifs\n", "\n".join(f"{i + 1}. {o}" for i, o in enumerate(C.OBJECTIFS)) + "\n",
         "## 3. Utilisateurs cibles\n", md_table(["Utilisateur / type", "Rôle ou besoins"], C.UTILISATEURS),
         "## 4. Fonctionnalités principales\n",
         md_table(["N°", "Fonctionnalité", "Description"], [(i + 1, *r) for i, r in enumerate(C.FONCTIONNALITES)]),
         "## 5. Interfaces et écrans prévus\n",
         md_table(["N°", "Écran", "Description"], [(i + 1, *r) for i, r in enumerate(C.ECRANS)]),
         "## 6. Données à gérer\n", md_table(["Donnée", "Description"], C.DONNEES),
         "## 7. Technologies utilisées\n", md_table(["Catégorie", "Choix"], C.TECHNOLOGIES),
         "## 8. Organisation du travail\n", md_table(["Membre", "Responsabilités"], C.ORGANISATION),
         "## 9. Planning prévisionnel\n", md_table(["N°", "Étape", "Contenu", "Date prévue"], C.PLANNING),
         "## 10. Résultat attendu\n", "\n".join(C.RESULTAT) + "\n\n**Livrables :**\n",
         "\n".join(f"- {l}" for l in C.LIVRABLES) + "\n",
         "## Annexe A — Exigences non fonctionnelles\n", md_table(["Exigence", "Description"], C.EXIGENCES_NF),
         "## Annexe B — Diagrammes de conception\n"]
    s += [f"**{cap}**\n\n![{cap}](../conception/diagrammes/{f})\n" for f, cap in C.DIAGRAMMES]
    s += ["## Annexe C — Règles de sécurité Cloud Firestore\n", f"```\n{C.REGLES}\n```\n",
          "## Annexe D — Scénario de démonstration\n",
          "\n".join(f"{i + 1}. {x}" for i, x in enumerate(C.SCENARIO)) + "\n"]
    path = OUT / "cahier-des-charges.md"
    path.write_text("\n".join(s), encoding="utf-8")
    return path


if __name__ == "__main__":
    print(build_docx())
    print(build_md())
