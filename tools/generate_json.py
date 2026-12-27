#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
EcoBuild DZ - يولّد ملفين للتطبيق من ملف Excel:
    assets/profils_rues.json   ملف لكل شارع (تربة، خطر، طوابق، مساحات...)
    assets/regles.json         قواعد التوصيات (IF / THEN) بالعربية والفرنسية

الاستعمال:
    python generate_json.py  dataset_parcelles_beausejour_corrige.xlsx  ../assets

لتعديل التوصيات: غيّر قائمة RULES في أسفل هذا الملف ثم أعد التشغيل.
السكريبت يتحقق تلقائياً أن كل قاعدة تستعمل حقولاً موجودة فعلاً.
"""
import collections
import datetime
import json
import os
import re
import statistics
import sys
import unicodedata

import openpyxl

MIN_PARCELLES_RUE = 3  # أقل من هذا العدد لا نعتمد على الشارع، نرجع لبيانات الحي

# ----------------------------------------------------------------------------
# 1) تطبيع أسماء الشوارع (نفس الدالة موجودة في Dart: EcoEngine.norm)
# ----------------------------------------------------------------------------
STOP = {"rue", "bd", "boulevard", "av", "avenue", "de", "du", "des", "la", "le", "l", "d"}


def norm(s):
    s = unicodedata.normalize("NFKD", str(s)).replace("œ", "oe").replace("Œ", "oe")
    s = "".join(c for c in s if not unicodedata.combining(c)).lower()
    s = re.sub(r"[^a-z0-9]+", " ", s)
    return " ".join(t for t in s.split() if t not in STOP and len(t) > 1)


# أسماء بديلة قد يرجعها geocoder (مفتاح = cle المطبّعة)
ALIASES = {
    "ernesto che guevara": ["che guevara"],
    "1er novembre 1954": ["1er novembre", "1 novembre 1954", "premier novembre"],
    "ben boulaid mustapha": ["ben boulaid", "mostefa ben boulaid"],
    "saouli abdelkader": ["saouli"],
}

# ----------------------------------------------------------------------------
# 2) قراءة Excel
# ----------------------------------------------------------------------------


def find_col(header, name):
    for i, h in enumerate(header):
        if h and str(h).strip().lower().startswith(name.lower()):
            return i
    raise KeyError("العمود غير موجود: " + name)


def load_rows(path):
    wb = openpyxl.load_workbook(path, data_only=True)
    ws = wb["Parcelles"]
    header = list(next(ws.iter_rows(min_row=3, max_row=3, values_only=True)))
    parcels = [r for r in ws.iter_rows(min_row=4, values_only=True) if r[0] is not None]

    # ورقة Geo_Geotech مرتبطة بـ Parcelles بترتيب الأسطر (نفس رقم السطر)
    wg = wb["Geo_Geotech"]
    gh = list(next(wg.iter_rows(min_row=3, max_row=3, values_only=True)))
    geo = [r for r in wg.iter_rows(min_row=4, max_row=3 + len(parcels), values_only=True)]
    c_sol = find_col(gh, "nature_sol")
    c_risk = find_col(gh, "risques")
    c_cons = find_col(gh, "constructib")

    ix = {k: find_col(header, k) for k in [
        "surface_m2", "voie_principale_nom", "voie_principale_largeur_m",
        "occupation_actuelle", "nb_niveaux_existants", "orientation_facade_principale",
    ]}

    rows = []
    for p, g in zip(parcels, geo):
        rows.append({
            "rue": (p[ix["voie_principale_nom"]] or "").strip(),
            "surface": p[ix["surface_m2"]],
            "largeur_voie": p[ix["voie_principale_largeur_m"]],
            "occupation": norm_occ(p[ix["occupation_actuelle"]]),
            "niveaux": niveaux_num(p[ix["nb_niveaux_existants"]]),
            "facade": p[ix["orientation_facade_principale"]],
            "sol": norm_sol(g[c_sol]),
            "risque": risk_kind(g[c_risk]),
            "cons": cons_kind(g[c_cons]),
        })
    return rows


def norm_occ(v):
    s = unicodedata.normalize("NFKD", str(v or "")).lower()
    s = "".join(c for c in s if not unicodedata.combining(c))
    if "bati" in s:
        return "batie"
    if "vide" in s:
        return "vide"
    if "constr" in s:
        return "en_construction"
    if "agri" in s:
        return "agricole"
    return "autre"


def norm_sol(v):
    s = str(v or "").strip().lower()
    for k, lab in (("alluv", "Alluvions"), ("schist", "Schiste"), ("gneiss", "Gneiss")):
        if k in s:
            return lab
    return "Inconnu"


def risk_kind(v):
    s = str(v or "").lower()
    if "inond" in s:
        return "inondation"
    if "tassement" in s or "liquef" in s:
        return "tassement"
    if "pas de risque" in s:
        return "aucun"
    return "inconnu"


def cons_kind(v):
    s = str(v or "").lower()
    if "defav" in s or "défav" in s:
        return "defavorable"
    if "condition" in s:
        return "conditionnelle"
    if "favorable" in s:
        return "favorable"
    return "inconnu"


def niveaux_num(v):
    """عدد الطوابق: RDC=1, R+1=2, R+2=3 ... (0 أو فارغ = غير معروف)"""
    s = str(v or "").strip().upper().replace(" ", "")
    if s == "RDC":
        return 1, "RDC"
    m = re.match(r"R\+(\d+)$", s)
    if m:
        n = int(m.group(1))
        return n + 1, "R+%d" % n
    return None, None


# ----------------------------------------------------------------------------
# 3) بناء ملف الشارع
# ----------------------------------------------------------------------------


def share(rows, pred):
    return sum(1 for r in rows if pred(r)) / len(rows) if rows else 0.0


def pct(x):
    return int(round(x * 100))


def median_int(vals):
    vals = [v for v in vals if isinstance(v, (int, float))]
    return int(round(statistics.median(vals))) if vals else None


def build_profile(rows, nom):
    n = len(rows)
    sols = collections.Counter(r["sol"] for r in rows)
    sol_dom, sol_cnt = sols.most_common(1)[0]
    p = {
        "nom": nom,
        "n": n,
        "sol_dominant": sol_dom,
        "sol_part": round(sol_cnt / n, 3),
        "part_alluvions": round(share(rows, lambda r: r["sol"] == "Alluvions"), 3),
        "part_schiste": round(share(rows, lambda r: r["sol"] == "Schiste"), 3),
        "part_gneiss": round(share(rows, lambda r: r["sol"] == "Gneiss"), 3),
        "part_inondation": round(share(rows, lambda r: r["risque"] == "inondation"), 3),
        "part_tassement": round(share(rows, lambda r: r["risque"] == "tassement"), 3),
        "part_sans_risque": round(share(rows, lambda r: r["risque"] == "aucun"), 3),
        "part_defavorable": round(share(rows, lambda r: r["cons"] == "defavorable"), 3),
        "part_favorable": round(share(rows, lambda r: r["cons"] == "favorable"), 3),
        "part_batie": round(share(rows, lambda r: r["occupation"] == "batie"), 3),
        "part_vide": round(share(rows, lambda r: r["occupation"] == "vide"), 3),
    }
    p["part_roche"] = round(p["part_schiste"] + p["part_gneiss"], 3)
    p["part_risque"] = round(p["part_inondation"] + p["part_tassement"], 3)
    for k in ["alluvions", "roche", "inondation", "tassement", "risque", "sans_risque", "defavorable"]:
        p["pct_" + k] = pct(p["part_" + k])
    p["pct_sol_dominant"] = pct(p["sol_part"])

    # الطوابق: نحسب فقط القطع المبنية ذات الطوابق المعروفة
    built = [r["niveaux"] for r in rows if r["occupation"] == "batie" and r["niveaux"][0]]
    if built:
        cnt = collections.Counter(lab for num, lab in built)
        lab, c = cnt.most_common(1)[0]
        p["niveau_dominant"] = lab
        p["niveau_dominant_pct"] = pct(c / len(built))
        p["niveau_dominant_num"] = [num for num, l in built if l == lab][0]
    else:
        p["niveau_dominant"] = None
        p["niveau_dominant_pct"] = None
        p["niveau_dominant_num"] = None

    surf = [r["surface"] for r in rows if isinstance(r["surface"], (int, float))]
    p["surface_mediane"] = median_int(surf)
    p["surface_min"] = int(min(surf)) if surf else None
    p["surface_max"] = int(max(surf)) if surf else None
    p["largeur_voie_mediane"] = median_int([r["largeur_voie"] for r in rows])

    # درجة الثقة حسب عدد القطع وتجانس التربة والخطر
    homogene = p["sol_part"] >= 0.8 and (p["part_risque"] in (0, 1) or p["part_risque"] >= 0.8 or p["part_risque"] <= 0.2)
    if n >= 8 and homogene:
        p["confiance"] = "haute"
    elif n >= MIN_PARCELLES_RUE:
        p["confiance"] = "moyenne"
    else:
        p["confiance"] = "faible"
    return p


def build_profils(rows):
    named = [r for r in rows if r["rue"] and r["rue"].lower() not in ("non renseignée", "non renseignee")]
    unnamed = len(rows) - len(named)

    by_key = collections.OrderedDict()
    for r in named:
        by_key.setdefault(norm(r["rue"]), []).append(r)

    rues = []
    for cle, rs in by_key.items():
        names = collections.Counter(r["rue"] for r in rs).most_common()
        nom = names[0][0] if len(names) == 1 else " / ".join(n for n, _ in names)
        entry = build_profile(rs, nom)
        entry["cle"] = cle
        entry["alias"] = ALIASES.get(cle, [])
        rues.append(entry)
    rues.sort(key=lambda e: -e["n"])

    quartier = build_profile(rows, "Beauséjour")
    quartier["n_rues"] = len(rues)
    quartier["n_sans_rue"] = unnamed
    quartier["confiance"] = "faible"
    return quartier, rues


# ----------------------------------------------------------------------------
# 4) القواعد (IF / THEN)
# ----------------------------------------------------------------------------
# شكل الشرط: {"champ": "rue.part_tassement", "op": ">=", "val": 0.5}
# العمليات: == != >= <= > < in not_in exists missing
# "quand" = كل الشروط يجب أن تتحقق، "ou" = يكفي شرط واحد منها.
# في النصوص يمكن استعمال {chemin.du.champ} مثل {rue.nom} أو {rue.pct_risque}.
# الأولويات: عالية جداً / عالية / متوسطة / منخفضة

CLIMAT = {
    "source": "Annaba: normales 1991-2020 + EPW TMYx (قيم إقليمية، ليست قياساً في القطعة)",
    "precip_mm": 650,
    "rayonnement_kwh": 1860,
    "hr_hiver": 76,
    "soleil_midi_ete_deg": 76.5,
    "soleil_midi_hiver_deg": 29.6,
    "zone_sismique": "IIa",
}

ROUGE = "عالية جداً"
HAUT = "عالية"
MOY = "متوسطة"
BAS = "منخفضة"

RULES = [
    # ------------------------------------------------------------- جيوتقني
    {
        "id": "GEO-00", "categorie": "جيوتقني 🏗️", "priorite": ROUGE, "quand": [],
        "titre": "دراسة جيوتقنية إلزامية وتصميم مقاوم للزلازل",
        "description": "المنطقة مصنفة zone IIa (زلزالية متوسطة) حسب RPA 99 نسخة 2003، وتأكد من النسخة الأحدث. نوع تربة قطعتك لا يُعرف إلا بدراسة جيوتقنية، والتطبيق لا يحدده من الصورة. اطلب دراسة تربة من مكتب دراسات معتمد قبل التصميم.",
        "titre_fr": "Étude géotechnique obligatoire et conception parasismique",
        "description_fr": "Zone sismique IIa (RPA 99 version 2003, à vérifier avec la version la plus récente). La nature réelle du sol de votre parcelle ne se connaît que par une étude géotechnique ; l'application ne la déduit pas de la photo.",
    },
    {
        "id": "GEO-01", "categorie": "جيوتقني 🏗️", "priorite": ROUGE,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.part_tassement", "op": ">=", "val": 0.5}],
        "titre": "خطر انضغاط وتميّع التربة في هذا الشارع",
        "description": "في بيانات المسح، {rue.pct_tassement}% من قطع {rue.nom} ({rue.n} قطعة) مصنفة «خطر tassement وliquéfaction» وتربتها غالباً غرينية (alluvions). نوع الأساسات (قد تكون عميقة أو مع تحسين التربة) يقرره مكتب الدراسات بعد دراسة التربة.",
        "titre_fr": "Risque de tassement et de liquéfaction dans cette rue",
        "description_fr": "Dans les relevés, {rue.pct_tassement}% des parcelles de {rue.nom} ({rue.n} parcelles) sont classées à risque de tassement/liquéfaction. Le type de fondations doit être défini par le bureau d'études.",
    },
    {
        "id": "GEO-02", "categorie": "جيوتقني 🏗️", "priorite": ROUGE,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.part_inondation", "op": ">=", "val": 0.5}],
        "titre": "خطر فيضان مسجل في هذا الشارع",
        "description": "{rue.pct_inondation}% من قطع {rue.nom} ({rue.n} قطعة) مصنفة «منطقة خطر فيضان». ارفع منسوب الطابق الأرضي عن مستوى الطريق، وأمّن تصريف مياه الأمطار بعيداً عن الأساسات، وتجنب القبو (sous-sol) إلا بعد دراسة.",
        "titre_fr": "Risque d'inondation relevé dans cette rue",
        "description_fr": "{rue.pct_inondation}% des parcelles de {rue.nom} ({rue.n} parcelles) sont en zone inondable. Surélever le plancher, évacuer les eaux de pluie loin des fondations, éviter le sous-sol sans étude.",
    },
    {
        "id": "GEO-03", "categorie": "جيوتقني 🏗️", "priorite": HAUT,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.part_risque", "op": ">", "val": 0},
                  {"champ": "rue.part_risque", "op": "<", "val": 0.5}],
        "titre": "بعض قطع الشارع فيها خطر مسجل",
        "description": "{rue.pct_risque}% من قطع {rue.nom} ({rue.n} قطعة) فيها خطر فيضان أو تميّع. لا نعرف إن كانت قطعتك منها، لذلك لا يمكن استبعاد الخطر قبل دراسة التربة.",
        "titre_fr": "Certaines parcelles de la rue présentent un risque",
        "description_fr": "{rue.pct_risque}% des parcelles de {rue.nom} ont un risque relevé (inondation ou liquéfaction). Impossible d'exclure le risque pour votre parcelle sans étude de sol.",
    },
    {
        "id": "GEO-04", "categorie": "جيوتقني 🏗️", "priorite": MOY,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.part_alluvions", "op": ">=", "val": 0.7},
                  {"champ": "rue.part_risque", "op": "==", "val": 0}],
        "titre": "تربة غرينية سائدة (alluvions)",
        "description": "{rue.pct_alluvions}% من قطع {rue.nom} تربتها غرينية بلا خطر مسجل. هذه التربة قد تكون قابلة للانضغاط وتتأثر بمستوى المياه الجوفية، والدراسة هي التي تحسم.",
        "titre_fr": "Sol alluvionnaire dominant",
        "description_fr": "{rue.pct_alluvions}% des parcelles de {rue.nom} sont sur alluvions, sans risque relevé. Ces sols peuvent être compressibles et sensibles à la nappe : l'étude tranche.",
    },
    {
        "id": "GEO-05", "categorie": "جيوتقني 🏗️", "priorite": BAS,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.part_roche", "op": ">=", "val": 0.7},
                  {"champ": "rue.part_risque", "op": "==", "val": 0}],
        "titre": "تربة صخرية في أغلب الشارع (مؤشر إيجابي)",
        "description": "{rue.pct_roche}% من قطع {rue.nom} تربتها schiste أو gneiss بلا خطر مسجل. هذا مؤشر إيجابي لكنه لا يغني عن الدراسة الجيوتقنية.",
        "titre_fr": "Sol rocheux dans la majorité de la rue (indice favorable)",
        "description_fr": "{rue.pct_roche}% des parcelles de {rue.nom} sont sur schiste/gneiss sans risque relevé. Indice favorable, qui ne remplace pas l'étude géotechnique.",
    },
    {
        "id": "GEO-06", "categorie": "جيوتقني 🏗️", "priorite": HAUT,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "rue"}, {"champ": "rue.sol_part", "op": "<", "val": 0.7}],
        "titre": "تربة متغيرة في هذا الشارع",
        "description": "تربة {rue.nom} غير متجانسة (أكبر نوع {rue.sol_dominant} بنسبة {rue.pct_sol_dominant}% فقط). لا يمكن التخمين لقطعتك، والدراسة الجيوتقنية ضرورية.",
        "titre_fr": "Sol hétérogène dans cette rue",
        "description_fr": "Le sol de {rue.nom} n'est pas homogène (type principal {rue.sol_dominant}, {rue.pct_sol_dominant}% seulement). Étude géotechnique indispensable.",
    },
    {
        "id": "GEO-07", "categorie": "جيوتقني 🏗️", "priorite": HAUT,
        "quand": [{"champ": "niveau_donnee", "op": "==", "val": "quartier"}],
        "titre": "شارعك غير موجود في بيانات المسح",
        "description": "لا نملك بيانات كافية عن هذا الشارع، فاستعملنا إحصاءات حي {rue.nom} ({rue.n} قطعة مسجلة): {rue.pct_alluvions}% تربتها غرينية و{rue.pct_risque}% فيها خطر فيضان أو تميّع. لا يمكن استبعاد الخطر لقطعتك.",
        "titre_fr": "Votre rue n'est pas dans les relevés",
        "description_fr": "Pas assez de données pour cette rue : statistiques du quartier {rue.nom} ({rue.n} parcelles) : {rue.pct_alluvions}% sur alluvions, {rue.pct_risque}% avec risque d'inondation/liquéfaction.",
    },
    {
        "id": "GEO-08", "categorie": "جيوتقني 🏗️", "priorite": MOY,
        "quand": [{"champ": "parcelle.elevation_m", "op": "exists"}, {"champ": "parcelle.elevation_m", "op": "<", "val": 10}],
        "titre": "أرض منخفضة (ارتفاعها {parcelle.elevation_m} م)",
        "description": "الأرض قرب مستوى البحر: انتبه لمستوى المياه الجوفية وتصريف مياه الأمطار، واحمِ الجدران الملامسة للتربة من الرطوبة (soubassement).",
        "titre_fr": "Terrain bas (altitude {parcelle.elevation_m} m)",
        "description_fr": "Proche du niveau de la mer : attention à la nappe et à l'évacuation des eaux pluviales ; protéger les murs en contact avec le sol.",
    },
    {
        "id": "GEO-09", "categorie": "جيوتقني 🏗️", "priorite": HAUT,
        "quand": [{"champ": "photo.ok", "op": "==", "val": True}, {"champ": "photo.relief", "op": "==", "val": "pente_forte"}],
        "titre": "أرض منحدرة حسب الصورة",
        "description": "الصورة تُظهر انحداراً واضحاً. يلزم levé topographique وتصميم تدرجات (terrassement) وتصريف مياه مدروس.",
        "titre_fr": "Terrain en pente d'après la photo",
        "description_fr": "La photo montre une pente marquée : levé topographique, terrassement et drainage à étudier.",
    },
    # ------------------------------------------------------------- عمراني
    {
        "id": "URB-01", "categorie": "عمراني 📏", "priorite": HAUT, "quand": [],
        "titre": "قوانين البناء (POS) غير معروفة لقطعتك",
        "description": "لا تتوفر لدينا قواعد الارتفاع ومعاملات CES وCOS والتراجعات (retraits) الخاصة بقطعتك، ولذلك لا نعرض أرقاماً غير مؤكدة. اطلب certificat d'urbanisme من بلدية عنابة أو DUAC قبل أي تصميم.",
        "titre_fr": "Règles du POS inconnues pour votre parcelle",
        "description_fr": "Nous ne disposons pas de la hauteur, du CES/COS ni des retraits applicables ; aucun chiffre non confirmé n'est affiché. Demandez un certificat d'urbanisme à la commune/DUAC d'Annaba.",
    },
    {
        "id": "URB-02", "categorie": "عمراني 📏", "priorite": MOY,
        "quand": [{"champ": "rue.niveau_dominant", "op": "exists"}],
        "titre": "الاندماج مع ارتفاع الجيران",
        "description": "الطوابق السائدة في {rue.nom} هي {rue.niveau_dominant} ({rue.niveau_dominant_pct}% من المباني المسجلة). حاول الاندماج مع هذا الارتفاع إلا إذا سمح POS بغيره.",
        "titre_fr": "S'insérer dans la hauteur du voisinage",
        "description_fr": "Hauteur dominante à {rue.nom} : {rue.niveau_dominant} ({rue.niveau_dominant_pct}% des bâtiments relevés). À respecter sauf disposition contraire du POS.",
    },
    {
        "id": "URB-03", "categorie": "عمراني 📏", "priorite": HAUT,
        "quand": [{"champ": "projet.goal", "op": "==", "val": "immeuble"}, {"champ": "rue.niveau_dominant_num", "op": "exists"},
                  {"champ": "rue.niveau_dominant_num", "op": "<=", "val": 2}],
        "titre": "مشروعك أعلى من الجيران",
        "description": "اخترت عمارة (R+3 فأكثر) بينما الطوابق السائدة حولك {rue.niveau_dominant}. تحقق من الارتفاع المسموح في POS ومن تأثير الظل على الجيران.",
        "titre_fr": "Votre projet dépasse la hauteur du voisinage",
        "description_fr": "Vous visez un immeuble (R+3 et plus) alors que la hauteur dominante est {rue.niveau_dominant}. Vérifier le POS et l'impact d'ombre.",
    },
    {
        "id": "URB-04", "categorie": "عمراني 📏", "priorite": MOY,
        "quand": [{"champ": "parcelle.ratio_surface", "op": "exists"}, {"champ": "parcelle.ratio_surface", "op": "<", "val": 0.6}],
        "titre": "أرضك أصغر من المعتاد",
        "description": "مساحتك {parcelle.area_m2} م² أقل بكثير من الوسيط في {rue.nom} ({rue.surface_mediane} م²). المساحة القابلة للبناء بعد التراجعات ستكون أصغر مما تتوقع.",
        "titre_fr": "Terrain plus petit que la médiane",
        "description_fr": "Votre surface ({parcelle.area_m2} m²) est bien inférieure à la médiane de {rue.nom} ({rue.surface_mediane} m²) : l'emprise constructible après retraits sera réduite.",
    },
    {
        "id": "URB-05", "categorie": "عمراني 📏", "priorite": BAS,
        "quand": [{"champ": "parcelle.nb_points", "op": "==", "val": 3}],
        "titre": "رسمت 3 نقاط فقط (مثلث)",
        "description": "تأكد أن هذا الشكل يطابق حدود أرضك، وأضف نقاطاً إن لزم، لأن المساحة القابلة للبناء تتأثر بالشكل.",
        "titre_fr": "Seulement 3 points tracés (triangle)",
        "description_fr": "Vérifiez que cette forme correspond à votre terrain ; ajoutez des points si nécessaire, la surface constructible en dépend.",
    },
    {
        "id": "URB-06", "categorie": "عمراني 📏", "priorite": HAUT,
        "quand": [{"champ": "photo.ok", "op": "==", "val": True}, {"champ": "photo.occupation", "op": "==", "val": "batie"}],
        "titre": "الأرض عليها بناء حسب الصورة",
        "description": "إذا كان مشروعك بناءً جديداً فتحقق من وضع المبنى القائم (هدم، ترخيص). وإذا كان توسعة فيلزم تقييم هيكل المبنى أولاً.",
        "titre_fr": "Construction existante d'après la photo",
        "description_fr": "Pour une construction neuve, vérifier le statut du bâti existant (démolition, autorisation). Pour une extension, évaluer d'abord sa structure.",
    },
    {
        "id": "URB-07", "categorie": "عمراني 📏", "priorite": MOY,
        "quand": [{"champ": "projet.goal", "op": "in", "val": ["maison_saharienne", "maison_rurale", "hangar"]}],
        "titre": "نوع المشروع غير مألوف في هذا الحي",
        "description": "Beauséjour حي سكني حضري (cité-jardin). نوع المشروع المختار قد لا يتوافق مع الاستعمالات المسموحة في POS، فتأكد منها.",
        "titre_fr": "Type de projet inhabituel pour ce quartier",
        "description_fr": "Beauséjour est un quartier résidentiel urbain (cité-jardin). Ce type de projet peut ne pas être compatible avec le POS.",
    },
    # ------------------------------------------------------------- بيومناخي
    {
        "id": "BIO-01S", "categorie": "بيومناخي ☀️", "priorite": HAUT,
        "quand": [{"champ": "parcelle.orientation", "op": "==", "val": "S"}],
        "titre": "حماية الواجهة الجنوبية من شمس الصيف",
        "description": "عند الظهر ترتفع الشمس إلى ≈{climat.soleil_midi_ete_deg}° صيفاً و≈{climat.soleil_midi_hiver_deg}° شتاءً. ركّب casquette أفقية فوق النوافذ (حوالي 0.6 إلى 0.8 م لنافذة ارتفاعها 2.2 م) تظلل النافذة صيفاً وتترك شمس الشتاء تدخل. المهندس يضبط العمق حسب ارتفاع النافذة.",
        "titre_fr": "Protéger la façade sud du soleil d'été",
        "description_fr": "Hauteur du soleil à midi : ≈{climat.soleil_midi_ete_deg}° en été, ≈{climat.soleil_midi_hiver_deg}° en hiver. Un auvent horizontal (≈0,6 à 0,8 m pour une baie de 2,2 m) ombrage l'été et laisse entrer le soleil d'hiver.",
    },
    {
        "id": "BIO-01EO", "categorie": "بيومناخي ☀️", "priorite": HAUT,
        "quand": [{"champ": "parcelle.orientation", "op": "in", "val": ["SE", "SO", "E", "O", "NE", "NO"]}],
        "titre": "حماية الواجهة من الشمس المنخفضة",
        "description": "الواجهات الشرقية والغربية تتعرض لشمس منخفضة لا تحجبها الـ casquette الأفقية. استعمل مصاريع أو شرائح عمودية قابلة للتعديل، وقلل مساحة النوافذ في الغرب لأنه الأسخن بعد الظهر.",
        "titre_fr": "Protéger la façade du soleil bas",
        "description_fr": "Les façades est/ouest reçoivent un soleil bas que les auvents horizontaux n'arrêtent pas : volets ou lames verticales orientables, peu de baies à l'ouest.",
    },
    {
        "id": "BIO-01N", "categorie": "بيومناخي ☀️", "priorite": MOY,
        "quand": [{"champ": "parcelle.orientation", "op": "==", "val": "N"}],
        "titre": "واجهة الشارع شمالية",
        "description": "الواجهة الشمالية قليلة الشمس. حاول جعل الغرف الرئيسية (الجلوس والنوم) في الجهة الجنوبية أو الخلفية، وضع الخدمات (مطبخ، سلالم) في الشمال.",
        "titre_fr": "Façade sur rue orientée nord",
        "description_fr": "Peu de soleil au nord : placer séjour et chambres côté sud/jardin, services et circulations côté rue.",
    },
    {
        "id": "BIO-01U", "categorie": "بيومناخي ☀️", "priorite": BAS,
        "quand": [{"champ": "parcelle.orientation_connue", "op": "==", "val": False}],
        "titre": "حدّد اتجاه واجهة الشارع لتوصيات أدق",
        "description": "لم تحدد جهة الشارع، فلا نستطيع تخصيص توصيات الحماية الشمسية. القاعدة العامة: الغرف الرئيسية جنوباً، وأقل فتحات ممكنة غرباً.",
        "titre_fr": "Indiquez l'orientation de la façade pour affiner",
        "description_fr": "Orientation non précisée : règle générale, pièces principales au sud et peu d'ouvertures à l'ouest.",
    },
    {
        "id": "BIO-02", "categorie": "بيومناخي 🌿", "priorite": MOY, "quand": [],
        "titre": "العزل: السقف أولاً ثم الجدران",
        "description": "السقف هو أكثر عنصر معرض للشمس صيفاً، فابدأ بعزله ثم الجدران الأكثر تعرضاً. عالج الجسور الحرارية واختر نوافذ تناسب المناخ الساحلي (صيف حار، شتاء معتدل ورطب).",
        "titre_fr": "Isolation : toiture d'abord, puis murs",
        "description_fr": "La toiture est la plus exposée en été : isoler en priorité, puis les murs exposés ; traiter les ponts thermiques ; menuiseries adaptées au climat côtier.",
    },
    {
        "id": "BIO-03", "categorie": "بيومناخي 🌿", "priorite": HAUT,
        "quand": [{"champ": "photo.mur_aveugle", "op": "==", "val": False}],
        "titre": "تهوية طبيعية متقاطعة",
        "description": "اجعل فتحات في واجهتين متقابلتين (أمامية وخلفية أو عبر patio)، وافتح الشبابيك ليلاً في الصيف لتبريد البيت.",
        "titre_fr": "Ventilation naturelle traversante",
        "description_fr": "Ouvertures sur deux façades opposées (ou patio) et ventilation nocturne en été.",
    },
    {
        "id": "BIO-03B", "categorie": "بيومناخي 🌿", "priorite": HAUT,
        "quand": [{"champ": "photo.mur_aveugle", "op": "==", "val": True}],
        "titre": "حائط أعمى مجاور: التهوية من الأمام للخلف",
        "description": "الصورة تُظهر حائطاً أعمى (مجاوراً) على جنب الأرض، فلا تعتمد على الفتحات الجانبية. صمّم التهوية بين الواجهة الأمامية والخلفية أو عبر patio داخلي، وافتح الشبابيك ليلاً في الصيف.",
        "titre_fr": "Mur aveugle mitoyen : ventiler d'avant en arrière",
        "description_fr": "La photo montre un mur aveugle sur un côté : ne pas compter sur les ouvertures latérales ; ventilation avant/arrière ou par patio.",
    },
    {
        "id": "BIO-04", "categorie": "بيومناخي 🌿", "priorite": MOY,
        "ou": [{"champ": "parcelle.elevation_m", "op": "<", "val": 10}, {"champ": "rue.part_inondation", "op": ">=", "val": 0.3},
               {"champ": "rue.part_alluvions", "op": ">=", "val": 0.7}],
        "quand": [],
        "titre": "حماية من الرطوبة الأرضية",
        "description": "الرطوبة النسبية شتاءً مرتفعة (≈{climat.hr_hiver}%). احمِ soubassement الجدران، وأمّن تصريف المياه حول المبنى وتهوية صحية لتفادي التكاثف.",
        "titre_fr": "Protection contre l'humidité du sol",
        "description_fr": "Humidité relative hivernale élevée (≈{climat.hr_hiver}%) : protéger les soubassements, drainer autour du bâtiment, ventiler pour éviter la condensation.",
    },
    {
        "id": "BIO-05A", "categorie": "بيومناخي 🌿", "priorite": HAUT,
        "quand": [{"champ": "photo.arbres", "op": "==", "val": True}],
        "titre": "احمِ الأشجار الموجودة",
        "description": "الصورة تُظهر أشجاراً. حافظ عليها قبل وأثناء الأشغال، فهي تعطي ظلاً طبيعياً وتحافظ على طابع cité-jardin في بوسيجور.",
        "titre_fr": "Protéger les arbres existants",
        "description_fr": "La photo montre des arbres : les préserver avant et pendant le chantier (ombrage naturel, caractère cité-jardin).",
    },
    {
        "id": "BIO-05B", "categorie": "بيومناخي 🌿", "priorite": MOY,
        "quand": [{"champ": "photo.arbres", "op": "==", "val": False}],
        "titre": "ازرع أشجاراً مناسبة وخلّ أرضاً نفاذة",
        "description": "ازرع أشجاراً تسقط أوراقها في الجنوب والغرب (ظل صيفاً وشمس شتاءً)، وخصص جزءاً من الأرض غير مبلط لجنينة.",
        "titre_fr": "Planter des arbres adaptés et garder un sol perméable",
        "description_fr": "Arbres à feuilles caduques au sud et à l'ouest (ombre l'été, soleil l'hiver) et une partie du terrain non revêtue.",
    },
    {
        "id": "BIO-06", "categorie": "مياه 💧", "priorite": MOY, "quand": [],
        "titre": "اجمع مياه الأمطار",
        "description": "الأمطار ≈{climat.precip_mm} مم سنوياً. سطح مساحته 100 م² يجمع تقريباً 52 م³ في السنة (بمعامل 0.8). استعملها للسقي وغير الشرب، وخلّ جزءاً من الأرض نفاذاً لتقليل الجريان.",
        "titre_fr": "Récupérer l'eau de pluie",
        "description_fr": "≈{climat.precip_mm} mm/an. Une toiture de 100 m² récolte ≈52 m³/an (coefficient 0,8) : arrosage, usages non potables.",
    },
    {
        "id": "BIO-07", "categorie": "بيومناخي ☀️", "priorite": MOY,
        "quand": [{"champ": "photo.voisins_hauts", "op": "==", "val": True}],
        "titre": "جيران أعلى منك: تحقق من الظل",
        "description": "الصورة تُظهر مباني مجاورة عالية (3 طوابق أو أكثر). تحقق من ظلها على واجهاتك، خصوصاً الجنوبية، قبل تحديد أماكن النوافذ والألواح الشمسية.",
        "titre_fr": "Voisins plus hauts : vérifier l'ombre portée",
        "description_fr": "Bâtiments voisins de 3 niveaux ou plus : vérifier l'ombre sur vos façades (surtout sud) avant de placer baies et panneaux solaires.",
    },
    {
        "id": "ENE-01", "categorie": "طاقة ⚡", "priorite": BAS, "quand": [],
        "titre": "سخان شمسي وألواح كهروضوئية",
        "description": "الإشعاع السنوي ≈{climat.rayonnement_kwh} kWh/م² (قيمة إقليمية). السخان الشمسي للماء هو الأولوية، وخصص سطحاً جنوبياً غير مظلل للألواح. الإنتاج الفعلي يُحسب بأداة PVGIS.",
        "titre_fr": "Chauffe-eau solaire et photovoltaïque",
        "description_fr": "Rayonnement ≈{climat.rayonnement_kwh} kWh/m²/an (valeur régionale). Priorité au chauffe-eau solaire ; réserver un pan sud non ombragé pour le PV ; production réelle à calculer avec PVGIS.",
    },
    {
        "id": "ENV-01", "categorie": "موقع 📍", "priorite": BAS,
        "quand": [{"champ": "photo.ok", "op": "==", "val": True}, {"champ": "photo.ruines", "op": "==", "val": True}],
        "titre": "بقايا حيطان أو ركام على الأرض",
        "description": "ينبغي فحصها وإزالتها قبل الأشغال، وتحقق إن كانت تدل على حدود قديمة للقطعة.",
        "titre_fr": "Restes de murs ou gravats sur le terrain",
        "description_fr": "À examiner et évacuer avant travaux ; vérifier s'ils matérialisent d'anciennes limites.",
    },
]

# الحقول التي يملؤها Dart (للتحقق فقط)
CTX_FIELDS = {
    "niveau_donnee",
    "parcelle.area_m2", "parcelle.perimetre_m", "parcelle.elevation_m", "parcelle.orientation",
    "parcelle.orientation_connue", "parcelle.ratio_surface", "parcelle.nb_points",
    "photo.ok", "photo.occupation", "photo.vegetation", "photo.arbres", "photo.mur_aveugle",
    "photo.voisins_hauts", "photo.relief", "photo.ruines",
    "projet.goal",
}


def validate_rules(rules, profile_fields):
    valid = set(CTX_FIELDS) | {"rue." + f for f in profile_fields} | {"climat." + k for k in CLIMAT}
    ids = set()
    errors = []
    for r in rules:
        if r["id"] in ids:
            errors.append("id مكرر: " + r["id"])
        ids.add(r["id"])
        for key in ("quand", "ou"):
            for c in r.get(key, []):
                if c["champ"] not in valid:
                    errors.append("%s: حقل غير معروف في الشرط: %s" % (r["id"], c["champ"]))
                if c["op"] not in ("==", "!=", ">=", "<=", ">", "<", "in", "not_in", "exists", "missing"):
                    errors.append("%s: عملية غير معروفة: %s" % (r["id"], c["op"]))
        for txt in (r["titre"], r["description"], r.get("titre_fr", ""), r.get("description_fr", "")):
            for ph in re.findall(r"\{([^}]+)\}", txt):
                if ph not in valid:
                    errors.append("%s: placeholder غير معروف: {%s}" % (r["id"], ph))
    return errors


# ----------------------------------------------------------------------------
# 5) التشغيل
# ----------------------------------------------------------------------------


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    xlsx = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else "."
    os.makedirs(out, exist_ok=True)

    rows = load_rows(xlsx)
    quartier, rues = build_profils(rows)

    errors = validate_rules(RULES, quartier.keys())
    if errors:
        print("أخطاء في القواعد:")
        for e in errors:
            print("  -", e)
        sys.exit(2)

    now = datetime.date.today().isoformat()
    profils = {
        "meta": {
            "version": now,
            "source": os.path.basename(xlsx),
            "n_parcelles": len(rows),
            "n_rues": len(rues),
            "min_parcelles_rue": MIN_PARCELLES_RUE,
            "avertissement": "بيانات مسح غير رسمية (relevé)، لا تُغني عن دراسة التربة ولا عن certificat d'urbanisme.",
        },
        "quartier": quartier,
        "rues": rues,
    }
    regles = {"meta": {"version": now, "n_regles": len(RULES)}, "climat": CLIMAT, "regles": RULES}

    with open(os.path.join(out, "profils_rues.json"), "w", encoding="utf-8") as f:
        json.dump(profils, f, ensure_ascii=False, indent=2)
    with open(os.path.join(out, "regles.json"), "w", encoding="utf-8") as f:
        json.dump(regles, f, ensure_ascii=False, indent=2)

    usable = [r for r in rues if r["n"] >= MIN_PARCELLES_RUE]
    print("تم: %d قطعة، %d شارع (%d فيها %d قطع أو أكثر)، %d قاعدة" % (
        len(rows), len(rues), len(usable), MIN_PARCELLES_RUE, len(RULES)))
    print("قطع بدون اسم شارع:", quartier["n_sans_rue"])
    print("الحي: %d%% alluvions، %d%% فيها خطر مسجل" % (quartier["pct_alluvions"], quartier["pct_risque"]))
    print("-> " + os.path.join(out, "profils_rues.json"))
    print("-> " + os.path.join(out, "regles.json"))


if __name__ == "__main__":
    main()
