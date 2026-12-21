"""Outils communs aux scripts de contenu : une matière = un script.

Chaque script crée un `Kit`, déclare fiches et exercices, puis appelle
`write()`, qui remplace dans content/pack.json tout ce qui concerne la matière.
"""
import datetime
import difflib
import json
import os
import sqlite3
import unicodedata

from distracteurs import DISTRACTEURS

# Part maximale de QCM dont la bonne réponse est nettement la plus longue :
# au-delà, on devine sans savoir (biais mesuré le 19/12/2026).
MAX_LONGEST_SHARE = 0.15


def _slug(text, size=12):
    ascii_text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    return "".join(c for c in ascii_text.lower() if c.isalnum())[:size]


def _next_version(current):
    """Date du jour, suivie de .N si le pack a déjà changé aujourd'hui."""
    today = datetime.date.today().isoformat()
    if not current.startswith(today):
        return today
    revision = int(current.split(".")[1]) if "." in current else 1
    return f"{today}.{revision + 1}"


# Emoji de chaque matière, affiché sur ses cartes dans l'appli.
ICONS = {
    "R3.01": "🕸️", "R3.02": "☕", "R3.03": "🔍", "R3.04": "🧹", "R3.06": "🌐",
    "R3.07": "🗄️", "R3.08": "🎲", "R3.09": "🔐", "R3.10": "📊", "R3.12": "🇬🇧",
    "R3.13": "🗣️", "R3.14": "🧭", "SAE S3.01": "🛠️", "Droit": "⚖️",
}


def sec(heading, text="", code=None, diagram=None):
    s = {"heading": heading, "text": text}
    if code:
        s["code"] = code
    if diagram:
        s["diagram"] = diagram
    return s


class Kit:
    def __init__(self, subject_id, name, color):
        self.subject = {"id": subject_id, "name": name, "color": color}
        if subject_id in ICONS:
            self.subject["icon"] = ICONS[subject_id]
        self.prefix = _slug(subject_id, 8)
        self.lessons, self.exercises, self.cases, self._count = [], [], [], {}
        self.databases = {}

    def lesson(self, lid, title, sections, notion=None):
        """Déclare une fiche ; `notion` sert à la relier à des exercices existants."""
        notion = notion or f"{self.subject['id']} · {title}"
        self.lessons.append({"id": lid, "subject": self.subject["id"], "title": title,
                             "notion": notion, "sections": sections})
        return notion

    def _base(self, notion, kind, explanation, code, diagram):
        # « R3.07 · Triggers » → « Triggers » ; anciennes notions : « Scrum – rôles (Agilité) ».
        key = notion.split("· ", 1)[1] if "· " in notion else notion.split(" (")[0]
        self._count[key] = self._count.get(key, 0) + 1
        e = {"id": f"{self.prefix}-{_slug(key)}-{self._count[key]}", "type": kind,
             "subject": self.subject["id"], "notion": notion, "explanation": explanation}
        if code:
            e["code"] = code
        if diagram:
            e["diagram"] = diagram
        return e

    def mcq(self, n, question, choices, answer, explanation, code=None, diagram=None):
        e = self._base(n, "mcq", explanation, code, diagram)
        e.update(question=question, choices=choices, answer=answer)
        self.exercises.append(e)
        return e["id"]

    def tf(self, n, statement, answer, explanation, code=None, diagram=None):
        e = self._base(n, "true_false", explanation, code, diagram)
        e.update(statement=statement, answer=answer)
        self.exercises.append(e)
        return e["id"]

    def order(self, n, prompt, lines, explanation, diagram=None):
        e = self._base(n, "order", explanation, None, diagram)
        e.update(prompt=prompt, lines=lines)
        self.exercises.append(e)
        return e["id"]

    def fill(self, n, prompt, template, answers, explanation, distractors=(), code=None):
        """Texte à trous : chaque ___ de `template` reçoit une réponse, dans l'ordre."""
        assert template.count("___") == len(answers), prompt
        e = self._base(n, "fill_blank", explanation, code, None)
        e.update(prompt=prompt, template=template, answers=list(answers))
        if distractors:
            e["distractors"] = list(distractors)
        self.exercises.append(e)
        return e["id"]

    def bug(self, n, prompt, lines, bug, explanation):
        """Trouver la ligne fautive (`bug` = son indice, à partir de 0)."""
        assert 0 <= bug < len(lines), prompt
        e = self._base(n, "find_bug", explanation, None, None)
        e.update(prompt=prompt, lines=lines, bug=bug)
        self.exercises.append(e)
        return e["id"]

    def short(self, n, question, answers, explanation, code=None, tolerance=None):
        """Réponse tapée (valeur, mot-clé, sortie d'un code) ; la 1re réponse est affichée."""
        e = self._base(n, "short_answer", explanation, code, None)
        e.update(question=question, answers=list(answers))
        if tolerance is not None:
            e["tolerance"] = tolerance
        self.exercises.append(e)
        return e["id"]

    def match(self, n, prompt, pairs, explanation):
        """Associer des paires (3 à 6)."""
        assert 3 <= len(pairs) <= 6, prompt
        e = self._base(n, "match", explanation, None, None)
        e.update(prompt=prompt, pairs=[list(p) for p in pairs])
        self.exercises.append(e)
        return e["id"]

    def produce(self, n, prompt, model, criteria, explanation, code=None):
        """À rédiger soi-même, puis auto-correction avec une grille (2 à 6 critères)."""
        assert 2 <= len(criteria) <= 6, prompt
        e = self._base(n, "self_check", explanation, code, None)
        e.update(prompt=prompt, model=model, criteria=list(criteria))
        self.exercises.append(e)
        return e["id"]

    def database(self, did, title, sql):
        """Base d'entraînement (création + données) pour les exercices SQL."""
        db = sqlite3.connect(":memory:")
        db.executescript(sql)  # refuse un script invalide dès la génération
        db.close()
        self.databases[did] = {"id": did, "subject": self.subject["id"], "title": title,
                               "sql": sql}

    def sql(self, n, question, database, expected, explanation, ordered=False):
        """Requête à écrire : juste si elle renvoie les mêmes lignes que `expected`.

        `expected` est exécutée ici : une correction qui plante ou ne renvoie
        rien ne peut pas entrer dans le pack.
        """
        assert database in self.databases, database
        assert expected.lstrip().upper().startswith(("SELECT", "WITH")), expected
        db = sqlite3.connect(":memory:")
        db.executescript(self.databases[database]["sql"])
        rows = db.execute(expected).fetchall()
        db.close()
        assert rows, f"{question} : la correction ne renvoie aucune ligne"
        assert not ordered or "ORDER BY" in expected.upper(), question
        e = self._base(n, "sql_query", explanation, None, None)
        e.update(question=question, database=database, expected=expected)
        if ordered:
            e["ordered"] = True
        self.exercises.append(e)
        return e["id"]

    def legacy(self):
        """Reprend les tout premiers exercices de la matière (anciens.json).

        Écrits avant les scripts, ils gardent leur id : la progression des
        utilisateurs y est attachée.
        """
        with open(os.path.join(os.path.dirname(__file__), "anciens.json"), encoding="utf-8") as f:
            self.exercises += [e for e in json.load(f) if e["subject"] == self.subject["id"]]

    def case(self, cid, title, context, steps):
        """Cas pratique : une situation, puis des étapes (récit, id d'exercice).

        Les exercices sont créés avec les autres helpers, qui renvoient leur id ;
        ils doivent rester compréhensibles seuls, car ils servent aussi en session.
        """
        assert 3 <= len(steps) <= 12, cid
        known = {e["id"] for e in self.exercises}
        for _, eid in steps:
            assert eid in known, (cid, eid)
        self.cases.append({"id": cid, "subject": self.subject["id"], "title": title,
                           "context": context,
                           "steps": [{"brief": b, "exercise": eid} for b, eid in steps]})

    @staticmethod
    def _rebalance(exercise):
        """Remplace les distracteurs d'un QCM listé dans distracteurs.py."""
        new = DISTRACTEURS.get(exercise["id"])
        if new is None:
            return
        assert exercise["type"] == "mcq", f"{exercise['id']} : distracteurs sans QCM"
        answer = exercise["answer"]
        assert len(new) == len(exercise["choices"]) - 1, exercise["id"]
        new = list(new)
        exercise["choices"] = [c if i == answer else new.pop(0)
                               for i, c in enumerate(exercise["choices"])]

    @staticmethod
    def _gives_away(exercise):
        """Vrai si la bonne réponse se repère à sa longueur."""
        sizes = [len(c) for c in exercise["choices"]]
        right = sizes.pop(exercise["answer"])
        return right >= 1.3 * max(sizes) and right - max(sizes) >= 12

    def _check_bias(self, exercises):
        mcq = [e for e in exercises if e["type"] == "mcq"]
        biased = [e["id"] for e in mcq if self._gives_away(e)]
        share = len(biased) / len(mcq) if mcq else 0
        assert share <= MAX_LONGEST_SHARE, (
            f"{self.subject['id']} : {len(biased)} QCM sur {len(mcq)} ont une "
            f"bonne réponse nettement plus longue : {biased[:10]}")

    def _check_stable(self, old):
        """Refuse qu'un id change de question : la mémoire (FSRS), le carnet
        d'erreurs et les distracteurs sont rangés par id.

        Un nouvel exercice s'ajoute donc toujours APRÈS les autres de sa notion.
        Reformuler reste permis ; CHANGE_IDS=1 force le passage.
        """
        def text(e):
            return e.get("question") or e.get("statement") or e.get("prompt")

        before = {e["id"]: e for e in old}
        now = {e["id"]: e for e in self.exercises}
        assert len(now) == len(self.exercises), f"{self.subject['id']} : id en double"
        moved = [i for i, e in before.items() if i not in now or now[i]["type"] != e["type"]
                 or difflib.SequenceMatcher(None, text(now[i]), text(e)).ratio() < 0.5]
        assert not moved or os.environ.get("CHANGE_IDS"), (
            f"{self.subject['id']} : ces id ne désignent plus la même question : {moved}")

    def write(self, path="content/pack.json", version=None):
        """Remplace la matière dans le pack."""
        sid = self.subject["id"]
        with open(path, encoding="utf-8") as f:
            pack = json.load(f)

        self._check_stable([e for e in pack["exercises"] if e["subject"] == sid])
        sheets = {l["notion"] for l in self.lessons}
        for e in self.exercises:
            assert e["notion"] in sheets, f"{e['id']} : aucune fiche pour « {e['notion']} »"
            self._rebalance(e)
        self._check_bias(self.exercises)
        pack["subjects"] = [s for s in pack["subjects"] if s["id"] != sid] + [self.subject]
        pack["exercises"] = [e for e in pack["exercises"] if e["subject"] != sid] + self.exercises
        pack["lessons"] = [l for l in pack.get("lessons", []) if l["subject"] != sid] + self.lessons
        pack["cases"] = [c for c in pack.get("cases", []) if c["subject"] != sid] + self.cases
        pack["databases"] = [d for d in pack.get("databases", []) if d["subject"] != sid] \
            + list(self.databases.values())
        # La version (date du jour) doit croître : l'appli refuse un pack
        # distant qui n'est pas plus récent que le sien.
        pack["version"] = version or _next_version(pack.get("version", ""))
        with open(path, "w", encoding="utf-8") as f:
            json.dump(pack, f, ensure_ascii=False, indent=1)
        print(f"{sid} : {len(self.lessons)} fiches, {len(self.exercises)} exercices, "
              f"{len(self.cases)} cas pratiques")
