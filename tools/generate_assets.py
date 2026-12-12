#!/usr/bin/env python3
"""Generate all ParaBloom media assets deterministically.

One command (from the repository root):

    python tools/generate_assets.py

Outputs original, brand-neutral SVG sources plus 800x800 PNG/WebP rasters in
``backend/media/``. No paid service, no external image download and no real
trademarks are used. Generated products, categories, banners and brand logos
are fictional. Re-running the script overwrites generated files with identical
deterministic output.

Optional SQL generation (used when the seed migration was created):

    python tools/generate_assets.py --write-sql

This writes ``backend/src/main/resources/db/migration/V4__seed_fictional_catalogue.sql``.
Existing migrations are never edited by this script.
"""
from __future__ import annotations

from pathlib import Path
import argparse
import html
import math
import random

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
MEDIA = ROOT / "backend" / "media"
MIGRATIONS = ROOT / "backend" / "src" / "main" / "resources" / "db" / "migration"

PALETTE = {
    "dark": "#3B1C4A",
    "violet": "#7B3FA0",
    "lavender": "#F4EDF9",
    "white": "#FFFFFF",
    "text": "#2A1633",
    "light": "#7A6A85",
    "sale": "#D64572",
    "soft": "#E8DDF1",
}

SIZES = {"small": (800, 800), "banner": (1200, 500), "logo": (480, 180)}

BRANDS = [
    ("aureliane", "Auréliane"),
    ("florea-botanics", "Floréa Botanics"),
    ("dermalys", "Dermalys"),
    ("neria-laboratoire", "Néria Laboratoire"),
    ("lumea-skin", "Luméa Skin"),
    ("puralis", "Puralis"),
    ("ambre-sauge", "Ambre & Sauge"),
    ("celeste-soin", "Céleste Soin"),
    ("meridis", "Méridis"),
    ("bebe-lune", "Bébé Lune"),
    ("vitalisane", "Vitalisane"),
    ("atelier-aura", "Atelier Aura"),
]

CATEGORIES = [
    ("visage", "Visage"),
    ("corps", "Corps"),
    ("cheveux", "Cheveux"),
    ("bebe", "Bébé"),
    ("complements", "Compléments"),
    ("bio", "Bio"),
    ("hygiene", "Hygiène"),
]

# (slug, name, brand slug, category slug, shape, base price, stock, sale,
#  rating, review_count, featured, is_new)
PRODUCTS: list[tuple] = [
    ("creme-hydratante-eclat", "Crème hydratante éclat 24 h", "aureliane", "visage", "tube", 24.90, 42, True, 4.6, 18, True, False),
    ("serum-niacinamide-lumiere", "Sérum niacinamide lumière", "lumea-skin", "visage", "dropper", 34.90, 26, False, 4.8, 24, True, True),
    ("lotion-equilibrante-douceur", "Lotion équilibrante douceur", "neria-laboratoire", "visage", "pump", 18.50, 60, False, 4.3, 9, False, False),
    ("creme-velours-peaux-seches", "Crème velours peaux sèches", "dermalys", "visage", "jar", 29.90, 0, True, 4.7, 21, True, False),
    ("masque-hydratant-reconfort", "Masque hydratant reconfort", "florea-botanics", "visage", "jar", 22.90, 31, False, 4.4, 12, False, False),
    ("gel-nettoyant-mousse-air", "Gel nettoyant mousse air", "puralis", "visage", "pump", 14.90, 74, False, 4.2, 8, False, False),
    ("serum-apaisant-rose-brume", "Sérum apaisant rose brume", "aureliane", "visage", "dropper", 39.90, 19, False, 4.9, 31, True, True),
    ("baume-contour-yeux-satin", "Baume contour yeux satin", "celeste-soin", "visage", "tube", 19.90, 37, False, 4.5, 14, False, False),
    ("creme-legere-matin", "Crème légère matin", "meridis", "visage", "tube", 21.50, 45, False, 4.1, 7, False, False),
    ("eau-micellaire-clarte", "Eau micellaire clarté", "neria-laboratoire", "visage", "pump", 12.90, 91, False, 4.3, 11, False, False),
    ("gommage-douceur-grain-fin", "Gommage douceur grain fin", "puralis", "visage", "tube", 16.90, 0, False, 4.0, 5, False, False),
    ("fluide-hydratant-anti-age", "Fluide hydratant anti-âge", "lumea-skin", "visage", "pump", 27.90, 28, True, 4.6, 16, False, True),
    ("lait-corps-velours", "Lait corps velours", "dermalys", "corps", "pump", 16.90, 82, False, 4.5, 13, True, False),
    ("huile-corps-satin-bio", "Huile corps satin bio", "ambre-sauge", "corps", "dropper", 24.90, 34, True, 4.8, 22, True, False),
    ("beurre-corporel-karite-doux", "Beurre corporel karité doux", "florea-botanics", "corps", "jar", 19.90, 51, False, 4.6, 17, False, False),
    ("creme-mains-soie", "Crème mains soie", "celeste-soin", "corps", "tube", 9.90, 120, False, 4.2, 10, False, False),
    ("gel-douche-ambre-doux", "Gel douche ambre doux", "puralis", "corps", "shampoo", 11.90, 96, True, 4.3, 12, False, False),
    ("baume-corps-reconfort", "Baume corps réconfort", "meridis", "corps", "jar", 25.90, 0, False, 4.7, 19, False, False),
    ("lotion-corps-fraicheur", "Lotion corps fraîcheur", "lumea-skin", "corps", "pump", 15.90, 66, False, 4.1, 6, False, True),
    ("gommage-corps-eclat", "Gommage corps éclat", "aureliane", "corps", "tube", 18.90, 39, False, 4.4, 11, False, False),
    ("deodorant-fleur-blanche", "Déodorant fleur blanche", "neria-laboratoire", "corps", "pump", 8.90, 108, False, 4.0, 8, False, False),
    ("creme-pieds-confort", "Crème pieds confort", "atelier-aura", "corps", "tube", 12.90, 57, False, 4.2, 7, False, False),
    ("shampooing-volume-air", "Shampooing volume air", "dermalys", "cheveux", "shampoo", 13.90, 71, True, 4.4, 15, True, False),
    ("apres-shampooing-soie", "Après-shampooing soie", "lumea-skin", "cheveux", "pump", 14.90, 54, False, 4.5, 12, False, False),
    ("masque-capillaire-reparation", "Masque capillaire réparation", "meridis", "cheveux", "jar", 22.50, 0, True, 4.7, 20, True, False),
    ("shampooing-douceur-cuir-chevelu", "Shampooing douceur cuir chevelu", "puralis", "cheveux", "shampoo", 12.90, 83, False, 4.1, 9, False, False),
    ("serum-cheveux-brume", "Sérum cheveux brume", "atelier-aura", "cheveux", "dropper", 17.90, 44, False, 4.6, 13, False, True),
    ("conditionneur-demelant-douceur", "Conditionneur démêlant douceur", "verdanya-placeholder", "cheveux", "pump", 15.50, 62, False, 4.3, 8, False, False),
    ("shampooing-eclat-botanique", "Shampooing éclat botanique", "aureliane", "cheveux", "shampoo", 14.50, 47, False, 4.2, 10, False, False),
    ("creme-coiffante-souple", "Crème coiffante souple", "celeste-soin", "cheveux", "tube", 11.90, 35, False, 4.0, 5, False, False),
    ("masque-nuit-cheveux", "Masque nuit cheveux", "neria-laboratoire", "cheveux", "jar", 24.90, 29, True, 4.5, 14, False, True),
    ("liniment-douceur-bebe", "Liniment douceur bébé", "bebe-lune", "bebe", "pump", 11.90, 75, False, 4.8, 26, True, False),
    ("gel-lavant-corps-cheveux", "Gel lavant corps & cheveux", "bebe-lune", "bebe", "baby", 10.90, 88, True, 4.6, 18, False, False),
    ("creme-change-protectrice", "Crème change protectrice", "bebe-lune", "bebe", "tube", 9.50, 104, False, 4.7, 22, True, False),
    ("lait-corporel-bebe-velours", "Lait corporel bébé velours", "celeste-soin", "bebe", "pump", 13.90, 63, False, 4.5, 12, False, False),
    ("eau-nettoyante-douceur", "Eau nettoyante douceur", "puralis", "bebe", "pump", 8.50, 0, False, 4.4, 9, False, False),
    ("baume-massage-bebe", "Baume massage bébé", "aureliane", "bebe", "jar", 16.90, 41, False, 4.9, 28, True, True),
    ("shampooing-bebe-bulles", "Shampooing bébé bulles", "bebe-lune", "bebe", "baby", 8.90, 92, False, 4.3, 11, False, False),
    ("magnesium-serinite", "Magnésium sérénité", "vitalisane", "complements", "tub", 14.90, 58, True, 4.5, 17, True, False),
    ("vitamine-c-eclat", "Vitamine C éclat", "vitalisane", "complements", "box", 12.90, 76, False, 4.4, 13, False, False),
    ("omega-vegetal", "Oméga végétal", "ambre-sauge", "complements", "box", 19.90, 37, False, 4.6, 15, False, False),
    ("vitamine-d3-gouttes", "Vitamine D3 gouttes", "vitalisane", "complements", "dropper", 10.90, 64, True, 4.7, 19, False, False),
    ("zinc-cuivre-equilibre", "Zinc & cuivre équilibre", "meridis", "complements", "tub", 11.90, 49, False, 4.2, 8, False, False),
    ("fibres-douces", "Fibres douces", "florea-botanics", "complements", "tub", 13.50, 52, False, 4.3, 9, False, True),
    ("multivitamines-journee", "Multivitamines journée", "vitalisane", "complements", "box", 17.90, 43, True, 4.4, 12, False, False),
    ("probiotiques-equilibre", "Probiotiques équilibre", "neria-laboratoire", "complements", "box", 21.90, 0, False, 4.8, 23, False, True),
    ("huile-visage-rose-musquee", "Huile visage rose musquée", "ambre-sauge", "bio", "dropper", 28.90, 33, True, 4.9, 29, True, False),
    ("baume-levres-bio", "Baume lèvres bio", "florea-botanics", "bio", "tube", 7.90, 115, False, 4.5, 14, False, False),
    ("creme-corps-avoine-bio", "Crème corps avoine bio", "puralis", "bio", "pump", 18.90, 47, False, 4.6, 16, False, False),
    ("gel-douche-lavande-bio", "Gel douche lavande bio", "ambre-sauge", "bio", "shampoo", 12.50, 69, True, 4.4, 10, False, False),
    ("serum-botanique-bio", "Sérum botanique bio", "florea-botanics", "bio", "dropper", 32.90, 25, False, 4.8, 27, True, True),
    ("creme-mains-calendula-bio", "Crème mains calendula bio", "puralis", "bio", "tube", 9.90, 86, False, 4.3, 8, False, False),
    ("masque-visage-argile-douce", "Masque visage argile douce", "ambre-sauge", "bio", "jar", 17.90, 38, False, 4.5, 13, False, False),
    ("savon-mains-creme", "Savon mains crème", "puralis", "hygiene", "pump", 7.50, 130, False, 4.1, 7, False, False),
    ("gel-douche-fraicheur", "Gel douche fraîcheur", "neria-laboratoire", "hygiene", "shampoo", 9.90, 102, True, 4.2, 9, False, False),
    ("dentifrice-menthe-douce", "Dentifrice menthe douce", "atelier-aura", "hygiene", "tube", 6.90, 140, False, 4.0, 6, False, False),
    ("bain-moussant-detente", "Bain moussant détente", "ambre-sauge", "hygiene", "baby", 13.90, 61, False, 4.4, 11, False, False),
    ("eau-micellaire-corps", "Eau micellaire corps", "celeste-soin", "hygiene", "pump", 11.50, 78, False, 4.1, 8, False, False),
    ("creme-rasage-confort", "Crème rasage confort", "meridis", "hygiene", "tube", 10.90, 55, False, 4.3, 10, False, False),
    ("lait-demaquillant-douceur", "Lait démaquillant douceur", "celeste-soin", "visage", "pump", 15.90, 68, False, 4.2, 8, False, False),
]

# Fix the accidental placeholder while keeping the catalogue deterministic.
PRODUCTS = [tuple("puralis" if value == "verdanya-placeholder" else value for value in row) for row in PRODUCTS]

VARIANTS = {
    "tube": [("50 ml", 1.00, 0.65), ("100 ml", 1.65, 0.35)],
    "jar": [("50 ml", 1.00, 0.60), ("100 ml", 1.70, 0.40)],
    "pump": [("200 ml", 1.00, 0.60), ("400 ml", 1.75, 0.40)],
    "dropper": [("30 ml", 1.00, 0.65), ("50 ml", 1.55, 0.35)],
    "shampoo": [("250 ml", 1.00, 0.60), ("400 ml", 1.55, 0.40)],
    "baby": [("250 ml", 1.00, 0.55), ("500 ml", 1.75, 0.45)],
    "tub": [("30 gélules", 1.00, 0.55), ("60 gélules", 1.75, 0.45)],
    "box": [("30 gélules", 1.00, 0.55), ("60 gélules", 1.80, 0.45)],
}

INGREDIENTS = {
    "visage": "Aqua, Glycerin, Caprylic/Capric Triglyceride, Squalane, Niacinamide, Sodium Hyaluronate, Panthenol, Tocopherol, Citric Acid.",
    "corps": "Aqua, Glycerin, Butyrospermum Parkii Butter, Helianthus Annuus Seed Oil, Squalane, Tocopherol, Sodium Benzoate, Citric Acid.",
    "cheveux": "Aqua, Sodium Cocoyl Isethionate, Cocamidopropyl Betaine, Glycerin, Panthenol, Hydrolysed Wheat Protein, Guar Hydroxypropyltrimonium Chloride, Citric Acid.",
    "bebe": "Aqua, Glycerin, Helianthus Annuus Seed Oil, Caprylic/Capric Triglyceride, Panthenol, Bisabolol, Sodium Benzoate, Citric Acid.",
    "complements": "Gélule végétale (hydroxypropyl méthylcellulose), magnésium citrate, vitamine B6 (pyridoxine HCl), anti-agglomérant (stéarate de magnésium).",
    "bio": "Aqua, Glycerin, Rosa Moschata Seed Oil, Calendula Officinalis Flower Extract, Aloe Barbadensis Leaf Juice, Tocopherol, Sodium Benzoate, Citric Acid.",
    "hygiene": "Aqua, Glycerin, Sodium Laureth Sulfate, Cocamidopropyl Betaine, Parfum, Sodium Chloride, Sodium Benzoate, Citric Acid.",
}

USAGE = {
    "visage": "Appliquer matin et soir sur une peau nettoyée, du centre du visage vers l'extérieur.",
    "corps": "Appliquer sur une peau propre et sèche, en massant doucement jusqu'à absorption.",
    "cheveux": "Répartir sur cheveux humides, masser puis rincer abondamment. Renouveler si besoin.",
    "bebe": "Utiliser lors de la toilette quotidienne, puis sécher délicatement la peau.",
    "complements": "Respecter la dose indiquée. À prendre au cours d'un repas, avec un verre d'eau.",
    "bio": "Appliquer une petite quantité sur la zone concernée, une à deux fois par jour.",
    "hygiene": "Mouiller la peau, appliquer une petite quantité, masser puis rincer.",
}

PRECAUTIONS = {
    "visage": "Usage externe uniquement. Éviter le contour des yeux. En cas de réaction, arrêter l'utilisation.",
    "corps": "Usage externe uniquement. Ne pas appliquer sur une peau irritée ou lésée.",
    "cheveux": "Éviter le contact avec les yeux. En cas de contact, rincer immédiatement.",
    "bebe": "Produit réservé à l'usage externe. Conserver hors de portée des enfants.",
    "complements": "Ce complément alimentaire ne remplace pas une alimentation variée. Ne pas dépasser la dose journalière recommandée. Tenir hors de portée des enfants.",
    "bio": "Usage externe uniquement. Test de tolérance recommandé avant première utilisation.",
    "hygiene": "Usage externe uniquement. Éviter le contact prolongé avec les muqueuses.",
}

DESCRIPTION_FR = {
    "visage": "Soin visage développé par {brand}, formulé pour accompagner la routine quotidienne des peaux exigeantes. Sa texture agréable laisse la peau souple et confortable.",
    "corps": "Soin corporel {brand} à la texture fondante, pensé pour hydrater et adoucir la peau au quotidien, sans fini gras.",
    "cheveux": "Formule capillaire {brand} conçue pour nettoyer et embellir les cheveux tout en respectant le cuir chevelu.",
    "bebe": "Soin doux {brand}, élaboré pour la toilette et le confort de la peau délicate des bébés.",
    "complements": "Complément alimentaire {brand} proposé dans une format pratique pour s'intégrer facilement à une routine quotidienne équilibrée.",
    "bio": "Soin {brand} issu d'une formulation inspirée des plantes, pour une routine simple et agréable.",
    "hygiene": "Produit d'hygiène {brand} au quotidien, avec une formule fraîche et une utilisation pratique.",
}

DESCRIPTION_EN = {
    "visage": "{brand} face care developed for a daily routine, with a comfortable texture that leaves skin feeling soft.",
    "corps": "{brand} body care with a comforting texture designed to leave skin feeling soft and smooth.",
    "cheveux": "{brand} hair care designed to cleanse and care for hair while respecting the scalp.",
    "bebe": "Gentle {brand} care created for the daily hygiene and comfort of delicate baby skin.",
    "complements": "{brand} food supplement in a practical format for an everyday wellbeing routine.",
    "bio": "{brand} plant-inspired care for a simple and pleasant daily routine.",
    "hygiene": "{brand} everyday hygiene product with a fresh formula and easy use.",
}

REVIEW_TEXTS = [
    "Très agréable à utiliser, j'ai retrouvé une routine simple et efficace.",
    "La texture est légère et le parfum discret. Je recommande.",
    "Bon rapport qualité-prix, je rachèterai sans hésiter.",
    "Produit conforme à la description, livraison rapide et emballage soigné.",
    "Ma peau semble plus confortable depuis que je l'utilise le matin.",
    "Un essentiel dans ma salle de bain, pratique au quotidien.",
    "J'aime beaucoup la contenance et la douceur de la formule.",
    "Livré rapidement, très bon produit pour une utilisation régulière.",
]


def font(size: int, bold: bool = False):
    candidates_bold = [
        "C:/Windows/Fonts/segoeuib.ttf",
        "C:/Windows/Fonts/arialbd.ttf",
        "C:/Windows/Fonts/DejaVuSans-Bold.ttf",
    ]
    candidates = [
        "C:/Windows/Fonts/segoeui.ttf",
        "C:/Windows/Fonts/arial.ttf",
        "C:/Windows/Fonts/DejaVuSans.ttf",
    ]
    for candidate in (candidates_bold if bold else candidates):
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default()


def wrap(draw, text: str, font_obj, max_width: int) -> list[str]:
    lines: list[str] = []
    current = ""
    for word in text.split():
        candidate = f"{current} {word}".strip()
        box = draw.textbbox((0, 0), candidate, font=font_obj)
        if box[2] - box[0] <= max_width or not current:
            current = candidate
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def ensure(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def svg_doc(width: int, height: int, body: str) -> str:
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">{body}</svg>'


def save_assets(base: Path, svg: str, image: Image.Image) -> None:
    ensure(base)
    base.with_suffix(".svg").write_text(svg, encoding="utf-8")
    image.save(base.with_suffix(".png"), "PNG")
    image.save(base.with_suffix(".webp"), "WEBP", quality=92, method=6)


def product_svg(kind: str, brand: str, name: str, variant: str, view: int) -> str:
    shape = {
        "tube": '<rect x="310" y="180" width="180" height="470" rx="44" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><polygon points="310,180 490,180 455,120 345,120" fill="#3B1C4A"/>',
        "jar": '<rect x="270" y="260" width="260" height="380" rx="38" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="252" y="220" width="296" height="60" rx="18" fill="#3B1C4A"/>',
        "pump": '<rect x="305" y="250" width="190" height="410" rx="30" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="380" y="170" width="40" height="80" fill="#3B1C4A"/><rect x="380" y="150" width="130" height="25" fill="#3B1C4A"/><rect x="495" y="155" width="25" height="35" fill="#7B3FA0"/>',
        "dropper": '<rect x="330" y="300" width="140" height="360" rx="26" fill="#FCFAFF" stroke="#3B1C4A" stroke-width="6"/><rect x="382" y="155" width="36" height="145" fill="#3B1C4A"/><ellipse cx="400" cy="155" rx="35" ry="35" fill="#7B3FA0"/>',
        "shampoo": '<rect x="300" y="190" width="200" height="480" rx="55" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="355" y="140" width="90" height="70" rx="20" fill="#7B3FA0"/>',
        "baby": '<rect x="290" y="260" width="220" height="400" rx="45" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="345" y="210" width="110" height="65" rx="20" fill="#9B5DC0"/>',
        "tub": '<rect x="270" y="280" width="260" height="370" rx="28" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="258" y="240" width="284" height="50" rx="18" fill="#7B3FA0"/>',
        "box": '<rect x="270" y="220" width="260" height="440" rx="18" fill="#fff" stroke="#3B1C4A" stroke-width="6"/><rect x="270" y="220" width="260" height="70" fill="#7B3FA0"/>',
    }[kind]
    bg = "#FFFFFF" if view == 1 else "#F4EDF9"
    extra = ""
    if view == 2:
        extra = '<ellipse cx="610" cy="620" rx="150" ry="90" fill="#E8DDF1"/><rect x="540" y="170" width="170" height="150" rx="18" fill="#fff" stroke="#F4EDF9" stroke-width="3"/><circle cx="625" cy="245" r="38" fill="#7B3FA0"/>'
    if view == 3:
        extra = '<rect x="50" y="50" width="700" height="700" rx="34" fill="#FAF7FC"/><ellipse cx="650" cy="650" rx="120" ry="120" fill="#E8DDF1"/><text x="90" y="110" font-family="Arial" font-size="30" fill="#3B1C4A">Routine ParaBloom</text>'
    if view == 4:
        extra = '<circle cx="620" cy="620" r="130" fill="#E8DDF1"/><circle cx="620" cy="620" r="70" fill="#7B3FA0" opacity="0.35"/>'
    label_y = 350 if kind != "dropper" else 420
    body = f'''<rect width="800" height="800" fill="{bg}"/>{extra}{shape}
<rect x="315" y="{label_y}" width="170" height="175" fill="#fff" stroke="#F4EDF9" stroke-width="3"/>
<text x="330" y="{label_y + 34}" font-family="Arial" font-size="21" fill="#3B1C4A">{html.escape(brand[:18])}</text>
<line x1="330" y1="{label_y + 45}" x2="470" y2="{label_y + 45}" stroke="#F4EDF9" stroke-width="2"/>
<text x="330" y="{label_y + 78}" font-family="Arial" font-size="17" fill="#2A1633">{html.escape(name[:24])}</text>
<text x="330" y="{label_y + 150}" font-family="Arial" font-size="16" fill="#7B3FA0">{html.escape(variant)}</text>'''
    return svg_doc(800, 800, body)


def product_image(kind: str, brand: str, name: str, variant: str, view: int) -> Image.Image:
    img = Image.new("RGB", (800, 800), "#FFFFFF" if view == 1 else "#F4EDF9")
    d = ImageDraw.Draw(img)
    if view == 2:
        d.ellipse([460, 530, 760, 760], fill=PALETTE["soft"])
        d.rounded_rectangle([540, 170, 710, 320], radius=18, fill="#FFFFFF", outline=PALETTE["lavender"], width=3)
        d.ellipse([585, 205, 665, 285], fill=PALETTE["violet"])
        d.text((568, 292), "Texture", fill=PALETTE["text"], font=font(18))
    if view == 3:
        d.rounded_rectangle([50, 50, 750, 750], radius=34, fill="#FAF7FC")
        d.ellipse([530, 530, 770, 770], fill=PALETTE["soft"])
        d.text((90, 90), "Routine ParaBloom", fill=PALETTE["dark"], font=font(30, True))
    if view == 4:
        d.ellipse([490, 490, 750, 750], fill=PALETTE["soft"])
        d.ellipse([550, 550, 690, 690], fill=PALETTE["violet"])

    cx = 400
    top, bottom = 130, 690
    accent = PALETTE["violet"]
    if kind == "tube":
        d.rounded_rectangle([cx - 90, 180, cx + 90, 650], radius=44, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.polygon([(cx - 90, 180), (cx + 90, 180), (cx + 55, 120), (cx - 55, 120)], fill=PALETTE["dark"])
        label = (cx - 85, 345, cx + 85, 530)
    elif kind == "jar":
        d.rounded_rectangle([cx - 130, 260, cx + 130, 640], radius=38, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rounded_rectangle([cx - 148, 220, cx + 148, 280], radius=18, fill=PALETTE["dark"])
        label = (cx - 105, 350, cx + 105, 525)
    elif kind == "pump":
        d.rounded_rectangle([cx - 95, 250, cx + 95, 660], radius=30, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rectangle([cx - 20, 170, cx + 20, 250], fill=PALETTE["dark"])
        d.rectangle([cx - 20, 150, cx + 110, 175], fill=PALETTE["dark"])
        d.rectangle([cx + 95, 155, cx + 120, 190], fill=accent)
        label = (cx - 80, 350, cx + 80, 530)
    elif kind == "dropper":
        d.rounded_rectangle([cx - 70, 300, cx + 70, 660], radius=26, fill="#FCFAFF", outline=PALETTE["dark"], width=6)
        d.rectangle([cx - 18, 155, cx + 18, 300], fill=PALETTE["dark"])
        d.ellipse([cx - 35, 120, cx + 35, 190], fill=accent)
        label = (cx - 60, 420, cx + 60, 595)
    elif kind == "shampoo":
        d.rounded_rectangle([cx - 100, 190, cx + 100, 670], radius=55, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rounded_rectangle([cx - 45, 140, cx + 45, 210], radius=20, fill=accent)
        label = (cx - 85, 345, cx + 85, 530)
    elif kind == "baby":
        d.rounded_rectangle([cx - 110, 260, cx + 110, 660], radius=45, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rounded_rectangle([cx - 55, 210, cx + 55, 275], radius=20, fill="#9B5DC0")
        label = (cx - 90, 355, cx + 90, 530)
    elif kind == "tub":
        d.rounded_rectangle([cx - 130, 280, cx + 130, 650], radius=28, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rounded_rectangle([cx - 142, 240, cx + 142, 290], radius=18, fill=accent)
        label = (cx - 105, 350, cx + 105, 530)
    else:
        d.rounded_rectangle([cx - 130, 220, cx + 130, 660], radius=18, fill="#FFFFFF", outline=PALETTE["dark"], width=6)
        d.rectangle([cx - 130, 220, cx + 130, 290], fill=accent)
        label = (cx - 105, 340, cx + 105, 560)

    x1, y1, x2, y2 = label
    d.rectangle([x1, y1, x2, y2], fill="#FFFFFF", outline=PALETTE["lavender"], width=3)
    y = y1 + 16
    for line in wrap(d, brand.upper(), font(24, True), x2 - x1 - 28)[:1]:
        d.text((x1 + 14, y), line, fill=PALETTE["dark"], font=font(24, True))
        y += 32
    d.line([(x1 + 14, y), (x2 - 14, y)], fill=PALETTE["lavender"], width=2)
    y += 10
    for line in wrap(d, name, font(19), x2 - x1 - 28)[:3]:
        d.text((x1 + 14, y), line, fill=PALETTE["text"], font=font(19))
        y += 26
    d.text((x1 + 14, y2 - 34), variant, fill=PALETTE["violet"], font=font(17))
    return img


def category_image(name: str) -> tuple[str, Image.Image]:
    img = Image.new("RGB", SIZES["small"], PALETTE["lavender"])
    d = ImageDraw.Draw(img)
    d.ellipse([430, 430, 780, 780], fill=PALETTE["soft"])
    d.ellipse([70, 80, 350, 360], fill="#FFFFFF")
    d.text((80, 600), name.upper(), fill=PALETTE["dark"], font=font(46, True))
    d.text((82, 660), "Routine ParaBloom", fill=PALETTE["light"], font=font(22))
    body = f'<rect width="800" height="800" fill="#F4EDF9"/><circle cx="210" cy="220" r="140" fill="#fff"/><circle cx="600" cy="600" r="175" fill="#E8DDF1"/><text x="80" y="640" font-family="Arial" font-size="46" fill="#3B1C4A">{html.escape(name.upper())}</text>'
    return svg_doc(800, 800, body), img


def banner_image(index: int, title: str, subtitle: str) -> tuple[str, Image.Image]:
    img = Image.new("RGB", SIZES["banner"], PALETTE["dark"] if index % 2 else PALETTE["violet"])
    d = ImageDraw.Draw(img)
    d.ellipse([840, -160, 1260, 260], fill=PALETTE["soft"])
    d.ellipse([925, 245, 1165, 485], fill=PALETTE["lavender"])
    d.text((70, 120), "PARABLOOM", fill=PALETTE["lavender"], font=font(28, True))
    d.text((70, 200), title, fill="#FFFFFF", font=font(56, True))
    for line in wrap(d, subtitle, font(28), 720)[:2]:
        d.text((72, 290), line, fill=PALETTE["lavender"], font=font(28))
        break
    d.rounded_rectangle([70, 380, 270, 438], radius=29, fill=PALETTE["lavender"])
    d.text((105, 396), "Découvrir", fill=PALETTE["dark"], font=font(24, True))
    body = f'<rect width="1200" height="500" fill="{PALETTE["dark"] if index % 2 else PALETTE["violet"]}"/><circle cx="1050" cy="50" r="210" fill="#E8DDF1"/><text x="70" y="220" font-family="Arial" font-size="56" fill="#fff">{html.escape(title)}</text><text x="70" y="310" font-family="Arial" font-size="28" fill="#F4EDF9">{html.escape(subtitle)}</text>'
    return svg_doc(1200, 500, body), img


def logo_image(name: str) -> tuple[str, Image.Image]:
    img = Image.new("RGB", SIZES["logo"], "#FFFFFF")
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([5, 5, 475, 175], radius=24, fill=PALETTE["lavender"])
    d.text((30, 58), name.upper(), fill=PALETTE["dark"], font=font(34, True))
    body = f'<rect width="480" height="180" rx="24" fill="#F4EDF9"/><text x="30" y="108" font-family="Arial" font-size="34" fill="#3B1C4A">{html.escape(name.upper())}</text>'
    return svg_doc(480, 180, body), img


def sql_text(value: str) -> str:
    return "'" + value.replace("'", "''") + "'"


def generate_media() -> None:
    for slug, name in BRANDS:
        base = MEDIA / "brands" / slug
        svg, img = logo_image(name)
        save_assets(base, svg, img)

    for slug, name in CATEGORIES:
        base = MEDIA / "categories" / slug
        svg, img = category_image(name)
        save_assets(base, svg, img)

    banners = [
        ("Une routine douce pour chaque peau", "Découvrez nos soins quotidiens et leurs formats economy."),
        ("Ventes flash", "Jusqu'à -20 % sur une sélection de produits jusqu'à dimanche."),
        ("Le rituel cheveux", "Shampooings, masques et sérums pour une routine complète."),
        ("Bébé Lune", "Une toilette douce pensée pour les peaux délicates."),
        ("Vitalisane", "Des compléments pratiques pour votre routine bien-être."),
    ]
    for index, (title, subtitle) in enumerate(banners, start=1):
        base = MEDIA / "banners" / f"banner-{index}"
        svg, img = banner_image(index, title, subtitle)
        save_assets(base, svg, img)

    brand_names = {slug: name for slug, name in BRANDS}
    for slug, name, brand_slug, category, kind, price, stock, sale, rating, reviews, featured, is_new in PRODUCTS:
        variants = VARIANTS[kind]
        for view in range(1, 5 if reviews >= 18 else 4):
            variant = variants[0][0]
            svg = product_svg(kind, brand_names[brand_slug], name, variant, view)
            img = product_image(kind, brand_names[brand_slug], name, variant, view)
            save_assets(MEDIA / "products" / slug / f"view-{view}", svg, img)


def generate_sql() -> str:
    brand_names = {slug: name for slug, name in BRANDS}
    category_names = {slug: name for slug, name in CATEGORIES}
    lines: list[str] = []
    lines.append("-- Fictional ParaBloom catalogue seed. Generated by tools/generate_assets.py --write-sql.")
    lines.append("-- V2 demo products (ids 1-10) are updated in place; user data is preserved.")
    lines.append("")
    lines.append("INSERT INTO brands (id, name, slug, logo_url, description) VALUES")
    rows = []
    for i, (slug, name) in enumerate(BRANDS, start=1):
        rows.append(f"({i}, {sql_text(name)}, {sql_text(slug)}, {sql_text('/media/brands/' + slug + '.webp')}, {sql_text('Maison fictive ParaBloom.')})")
    lines.append(",\n".join(rows) + "\nON CONFLICT (slug) DO NOTHING;")
    lines.append("SELECT setval(pg_get_serial_sequence('brands','id'), (SELECT MAX(id) FROM brands));")
    lines.append("")
    lines.append("INSERT INTO categories (id, name, slug, image_url, description) VALUES")
    rows = []
    for i, (slug, name) in enumerate(CATEGORIES, start=1):
        rows.append(f"({i}, {sql_text(name)}, {sql_text(slug)}, {sql_text('/media/categories/' + slug + '.webp')}, {sql_text('Catégorie ParaBloom.')})")
    lines.append(",\n".join(rows) + "\nON CONFLICT (slug) DO NOTHING;")
    lines.append("SELECT setval(pg_get_serial_sequence('categories','id'), (SELECT MAX(id) FROM categories));")
    lines.append("")

    # Remove only the V2 seed relations for the first ten products; never user data.
    lines.append("DELETE FROM product_needs WHERE product_id BETWEEN 1 AND 10;")
    lines.append("DELETE FROM product_images WHERE product_id BETWEEN 1 AND 60;")
    lines.append("DELETE FROM product_variants WHERE product_id BETWEEN 1 AND 60;")
    lines.append("DELETE FROM reviews WHERE id BETWEEN 1 AND 6;")
    lines.append("")

    lines.append("-- Update the ten V2 demo products to fictional catalogue data.")
    updates = []
    for index, row in enumerate(PRODUCTS[:10], start=1):
        slug, name, brand_slug, category, kind, price, stock, sale, rating, reviews, featured, is_new = row
        old_price = round(price * 1.15, 2) if sale else "NULL"
        old_sql = "NULL" if old_price == "NULL" else f"{old_price}"
        description = DESCRIPTION_FR[category].format(brand=brand_names[brand_slug])
        description_en = DESCRIPTION_EN[category].format(brand=brand_names[brand_slug])
        updates.append(
            f"UPDATE products SET name={sql_text(name)}, brand={sql_text(brand_names[brand_slug])}, "
            f"brand_id={BRANDS.index((brand_slug, brand_names[brand_slug])) + 1}, category={sql_text(category_names[category])}, "
            f"category_id={CATEGORIES.index((category, category_names[category])) + 1}, price={price}, old_price={old_sql}, "
            f"rating={rating}, review_count={reviews}, stock={stock}, description={sql_text(description)}, "
            f"description_en={sql_text(description_en)}, ingredients={sql_text(INGREDIENTS[category])}, "
            f"usage_advice={sql_text(USAGE[category])}, precautions={sql_text(PRECAUTIONS[category])}, "
            f"image_url={sql_text('/media/products/' + slug + '/view-1.webp')}, vat_rate=20.00, "
            f"loyalty_points={int(price)}, featured={'TRUE' if featured else 'FALSE'}, "
            f"is_new={'TRUE' if is_new else 'FALSE'}, slug={sql_text(slug)} WHERE id={index};"
        )
    lines.extend(updates)
    lines.append("")

    lines.append("INSERT INTO products (id, name, brand, brand_id, category, category_id, price, old_price, rating, review_count, stock, description, description_en, ingredients, usage_advice, precautions, image_url, vat_rate, loyalty_points, featured, is_new, slug) VALUES")
    rows = []
    for index, row in enumerate(PRODUCTS[10:], start=11):
        slug, name, brand_slug, category, kind, price, stock, sale, rating, reviews, featured, is_new = row
        old_price = f"{round(price * 1.15, 2)}" if sale else "NULL"
        description = DESCRIPTION_FR[category].format(brand=brand_names[brand_slug])
        description_en = DESCRIPTION_EN[category].format(brand=brand_names[brand_slug])
        brand_id = BRANDS.index((brand_slug, brand_names[brand_slug])) + 1
        category_id = CATEGORIES.index((category, category_names[category])) + 1
        rows.append(
            f"({index}, {sql_text(name)}, {sql_text(brand_names[brand_slug])}, {brand_id}, "
            f"{sql_text(category_names[category])}, {category_id}, {price}, {old_price}, {rating}, {reviews}, {stock}, "
            f"{sql_text(description)}, {sql_text(description_en)}, {sql_text(INGREDIENTS[category])}, "
            f"{sql_text(USAGE[category])}, {sql_text(PRECAUTIONS[category])}, "
            f"{sql_text('/media/products/' + slug + '/view-1.webp')}, 20.00, {int(price)}, "
            f"{'TRUE' if featured else 'FALSE'}, {'TRUE' if is_new else 'FALSE'}, {sql_text(slug)})"
        )
    lines.append(",\n".join(rows) + "\nON CONFLICT (id) DO NOTHING;")
    lines.append("SELECT setval(pg_get_serial_sequence('products','id'), (SELECT MAX(id) FROM products));")
    lines.append("")

    lines.append("INSERT INTO product_images (product_id, url, alt, position, kind) VALUES")
    rows = []
    for index, row in enumerate(PRODUCTS, start=1):
        slug, name = row[0], row[1]
        views = 4 if row[9] >= 18 else 3
        for view in range(1, views + 1):
            url = f"/media/products/{slug}/view-{view}.webp"
            kind = ["front", "texture", "lifestyle", "detail"][view - 1]
            rows.append(f"({index}, {sql_text(url)}, {sql_text(name + ' - vue ' + str(view))}, {view}, {sql_text(kind)})")
    lines.append(",\n".join(rows) + ";")
    lines.append("")

    lines.append("INSERT INTO product_variants (product_id, label, price, old_price, stock, sku) VALUES")
    rows = []
    for index, row in enumerate(PRODUCTS, start=1):
        slug, name, brand_slug, category, kind, price, stock, sale, rating, reviews, featured, is_new = row
        base_old = round(price * 1.15, 2) if sale else None
        for position, (label, multiplier, share) in enumerate(VARIANTS[kind], start=1):
            variant_price = round(price * multiplier, 2)
            variant_old = round(base_old * multiplier, 2) if base_old else "NULL"
            variant_stock = 0 if stock == 0 else max(1, int(stock * share))
            sku = f"PB-{index:03d}-{position}"
            rows.append(f"({index}, {sql_text(label)}, {variant_price}, {variant_old if variant_old == 'NULL' else str(variant_old)}, {variant_stock}, {sql_text(sku)})")
    lines.append(",\n".join(rows) + ";")
    lines.append("SELECT setval(pg_get_serial_sequence('product_variants','id'), (SELECT MAX(id) FROM product_variants));")
    lines.append("")

    needs_by_category = {
        "visage": ["Hydratation", "Sans parabène"],
        "corps": ["Hydratation", "Peau sèche"],
        "cheveux": ["Volume", "Sans parabène"],
        "bebe": ["Peau sensible", "Sans parabène"],
        "complements": ["Bien-être", "Végétal"],
        "bio": ["Bio", "Sans parabène"],
        "hygiene": ["Quotidien", "Douceur"],
    }
    lines.append("INSERT INTO product_needs (product_id, need) VALUES")
    rows = []
    for index, row in enumerate(PRODUCTS, start=1):
        category = row[3]
        for need in needs_by_category[category]:
            rows.append(f"({index}, {sql_text(need)})")
    lines.append(",\n".join(rows) + "\nON CONFLICT DO NOTHING;")
    lines.append("")

    lines.append("INSERT INTO promo_codes (code, discount_percent, active) VALUES ('BLOOM10', 10, TRUE), ('PARA20', 20, TRUE)\nON CONFLICT (code) DO UPDATE SET discount_percent=EXCLUDED.discount_percent, active=TRUE;")
    lines.append("")

    lines.append("INSERT INTO reviews (id, product_id, author_name, stars, content, verified, created_at) VALUES")
    rows = []
    review_id = 100
    for index, row in enumerate(PRODUCTS[:30], start=1):
        count = min(8, max(3, int(row[8])))
        for n in range(count):
            review_id += 1
            stars = 5 if n % 3 == 0 else 4
            author = f"Client {chr(65 + (n % 26))}."
            text = REVIEW_TEXTS[(index + n) % len(REVIEW_TEXTS)]
            days = 2 + ((index * 3 + n) % 60)
            rows.append(f"({review_id}, {index}, {sql_text(author)}, {stars}, {sql_text(text)}, {'TRUE' if n % 2 == 0 else 'FALSE'}, NOW() - INTERVAL '{days} days')")
    lines.append(",\n".join(rows) + "\nON CONFLICT (id) DO NOTHING;")
    lines.append("SELECT setval(pg_get_serial_sequence('reviews','id'), (SELECT MAX(id) FROM reviews));")
    lines.append("")

    lines.append("INSERT INTO banners (id, title, subtitle, image_url, link_type, link_value, position, active) VALUES")
    rows = []
    banner_links = [
        ("none", None), ("search", "sale"), ("category", "Cheveux"), ("brand", "Bébé Lune"), ("brand", "Vitalisane"),
    ]
    titles = [
        ("Une routine douce pour chaque peau", "Découvrez nos soins quotidiens et leurs formats economy."),
        ("Ventes flash", "Jusqu'à -20 % sur une sélection de produits jusqu'à dimanche."),
        ("Le rituel cheveux", "Shampooings, masques et sérums pour une routine complète."),
        ("Bébé Lune", "Une toilette douce pensée pour les peaux délicates."),
        ("Vitalisane", "Des compléments pratiques pour votre routine bien-être."),
    ]
    for i, ((title, subtitle), (link_type, link_value)) in enumerate(zip(titles, banner_links), start=1):
        value = "NULL" if link_value is None else sql_text(link_value)
        rows.append(f"({i}, {sql_text(title)}, {sql_text(subtitle)}, {sql_text('/media/banners/banner-' + str(i) + '.webp')}, {sql_text(link_type)}, {value}, {i}, TRUE)")
    lines.append(",\n".join(rows) + "\nON CONFLICT (id) DO NOTHING;")
    lines.append("SELECT setval(pg_get_serial_sequence('banners','id'), (SELECT MAX(id) FROM banners));")
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write-sql", action="store_true", help="write the V4 seed migration (one-time setup)")
    args = parser.parse_args()
    generate_media()
    print(f"Generated media assets in {MEDIA}")
    if args.write_sql:
        ensure(MIGRATIONS)
        target = MIGRATIONS / "V4__seed_fictional_catalogue.sql"
        target.write_text(generate_sql(), encoding="utf-8")
        print(f"Wrote {target}")


if __name__ == "__main__":
    main()
