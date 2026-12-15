"""Outils communs aux scripts de contenu : une matière = un script.

Chaque script crée un `Kit`, déclare fiches et exercices, puis appelle
`write()`, qui remplace dans content/pack.json tout ce qui concerne la matière.
"""
import json
import unicodedata


def _slug(text, size=12):
    ascii_text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    return "".join(c for c in ascii_text.lower() if c.isalnum())[:size]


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
        self.prefix = _slug(subject_id, 8)
        self.lessons, self.exercises, self._count = [], [], {}

    def lesson(self, lid, title, sections, notion=None):
        """Déclare une fiche ; `notion` sert à la relier à des exercices existants."""
        notion = notion or f"{self.subject['id']} · {title}"
        self.lessons.append({"id": lid, "subject": self.subject["id"], "title": title,
                             "notion": notion, "sections": sections})
        return notion

    def _base(self, notion, kind, explanation, code, diagram):
        key = notion.split("· ", 1)[1]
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

    def tf(self, n, statement, answer, explanation, code=None, diagram=None):
        e = self._base(n, "true_false", explanation, code, diagram)
        e.update(statement=statement, answer=answer)
        self.exercises.append(e)

    def order(self, n, prompt, lines, explanation, diagram=None):
        e = self._base(n, "order", explanation, None, diagram)
        e.update(prompt=prompt, lines=lines)
        self.exercises.append(e)

    def write(self, path="content/pack.json", version=None, keep_legacy=False):
        """Remplace la matière dans le pack.

        keep_legacy garde les exercices écrits avant les scripts (notion sans
        le préfixe « <matière> · »), pour ne pas perdre leur historique de révision.
        """
        sid = self.subject["id"]
        with open(path, encoding="utf-8") as f:
            pack = json.load(f)

        def kept(e):
            if e["subject"] != sid:
                return True
            return keep_legacy and not e["notion"].startswith(f"{sid} · ")

        pack["subjects"] = [s for s in pack["subjects"] if s["id"] != sid] + [self.subject]
        pack["exercises"] = [e for e in pack["exercises"] if kept(e)] + self.exercises
        pack["lessons"] = [l for l in pack.get("lessons", []) if l["subject"] != sid] + self.lessons
        if version:
            pack["version"] = version
        with open(path, "w", encoding="utf-8") as f:
            json.dump(pack, f, ensure_ascii=False, indent=1)
        print(f"{sid} : {len(self.lessons)} fiches, {len(self.exercises)} exercices")
