ne er soll flexibel reagieren

folgende reihenfolge:

1. alle sql dateien in staging durchsuchen
2. jeden alias speichern kurz
3. nochmal durch alle dateieen gehen und abgleichen ob jedes alias korrekt ist


beispiel:

order_id as store_order_id
order_store_id as store_order_id
id (ohne alias)

oder 

timestamp as purchase_date
event_time as purchase_date
timestamp as purchase_date

er soll alle zeiten durchgucken und dir anzeigen was ggf nicht als alias ist und dann checkt man ob das relevant ist



er soll ausgeben pro dem was laut ihm fehlt:

datei absatz in id alias potentially missing

link zur datei zum oeffnen


-------------
scraping alle 3 tage in GitHub repository 
1. dateilink und Name im repository
2. Verzeichnis ASC nach dem alias was alles alias hat unter den alias kommen die ohne alias

import os
import re
from collections import defaultdict

MODELS_DIR = "models/staging"

# Regex für: spalte as alias (ignoriert Groß-/Kleinschreibung)
ALIAS_PATTERN = re.compile(r"\b([a-zA-Z_][a-zA-Z0-9_]*)\s+as\s+([a-zA-Z_][a-zA-Z0-9_]*)\b", re.IGNORECASE)

# SQL-Keywords, die wir beim zweiten Durchgang nicht als "fehlende Spalte" werten wollen
SQL_KEYWORDS = {
    "select", "from", "where", "with", "as", "and", "or", "not", "null", "is",
    "in", "case", "when", "then", "else", "end", "cast", "coalesce", "group",
    "by", "order", "having", "limit", "join", "left", "right", "inner", "outer",
    "on", "union", "all", "distinct", "true", "false"
}

def get_sql_files(base_dir):
    sql_files = []
    for root, _, files in os.walk(base_dir):
        for file in files:
            if file.endswith(".sql"):
                sql_files.append(os.path.join(root, file))
    return sql_files

def main():
    files = get_sql_files(MODELS_DIR)
    if not files:
        print(f"Keine .sql-Dateien in '{MODELS_DIR}' gefunden.")
        return

    # ---------------------------------------------------------
    # SCHRITT 1 & 2: Alle Dateien durchsuchen & Aliase lernen
    # ---------------------------------------------------------
    # Speichert: ursprungs_spalte -> {alias_1, alias_2, ...}
    learned_aliases = defaultdict(set)
    # Speichert alle bekannten Ziel-Aliase (z. B. store_order_id, purchase_date)
    all_target_aliases = set()

    for filepath in files:
        with open(filepath, "r", encoding="utf-8") as f:
            for line in f:
                clean = line.split("--")[0]
                for orig_col, alias_col in ALIAS_PATTERN.findall(clean):
                    # CTE-Definitionen ("with xy as") rausfiltern
                    if re.search(rf"\bwith\s+{orig_col}\s+as\b", clean, re.IGNORECASE):
                        continue
                    learned_aliases[orig_col.lower()].add(alias_col.lower())
                    all_target_aliases.add(alias_col.lower())

    print(f"{len(files)} Dateien gescannt, {len(learned_aliases)} Quellspalten mit Alias gefunden.\n")

    # ---------------------------------------------------------
    # SCHRITT 3: Nochmal durchgehen & Abweichungen melden
    # ---------------------------------------------------------
    issues = 0

    for filepath in files:
        abs_path = os.path.abspath(filepath).replace("\\", "/")
        with open(filepath, "r", encoding="utf-8") as f:
            lines = f.readlines()

        in_select_block = False

        for line_num, line in enumerate(lines, start=1):
            clean = line.split("--")[0].strip()
            if not clean:
                continue

            lower_clean = clean.lower()

            # Grobe Erkennung, ob wir in einem SELECT-Block sind (nicht im FROM/WHERE)
            if lower_clean.startswith("select"):
                in_select_block = True
                # Falls Spalte direkt hinter "select " steht, prüfen wir den Rest der Zeile
                clean_check = re.sub(r"^select\s+(distinct\s+)?", "", clean, flags=re.IGNORECASE).strip()
            elif lower_clean.startswith("from") or lower_clean.startswith("where") or lower_clean.startswith(")"):
                in_select_block = False
                continue
            else:
                clean_check = clean

            if not in_select_block or not clean_check or clean_check == "*":
                continue

            # Komma am Ende entfernen und einzelne Ausdrücke trennen
            expr = clean_check.rstrip(",").strip()

            # Fall A: Zeile hat bereits ein "as ..." -> prüfen, ob inkonsistent mit anderen Dateien
            match = ALIAS_PATTERN.search(expr)
            if match:
                orig_col = match.group(1).lower()
                used_alias = match.group(2).lower()
                known = learned_aliases.get(orig_col, set())
                if len(known) > 1:
                    other_aliases = ", ".join(sorted(known - {used_alias}))
                    print(f"[{os.path.basename(filepath)} | Zeile {line_num}] inkonsistentes alias: '{orig_col} as {used_alias}' (woanders auch: {other_aliases})")
                    print(f"  -> file:///{abs_path}#L{line_num}\n")
                    issues += 1
                continue

            # Fall B: Zeile hat KEIN "as ..." -> prüfen, ob sie in einer anderen Datei umbenannt wurde
            # (z. B. einfach nur "order_id" oder "timestamp")
            col_name = expr.split(".")[-1].lower()
            if col_name in SQL_KEYWORDS or not re.match(r"^[a-z_][a-z0-9_]*$", col_name):
                continue

            if col_name in learned_aliases:
                expected = ", ".join(sorted(learned_aliases[col_name]))
                print(f"[{os.path.basename(filepath)} | Zeile {line_num}] in '{col_name}' alias potentially missing (woanders als: {expected})")
                print(f"  -> file:///{abs_path}#L{line_num}\n")
                issues += 1

    if issues == 0:
        print("OK: Alle erkannten Spalten sind konsistent.")
    else:
        print(f"Fertig: {issues} Stellen gefunden.")

if __name__ == "__main__":
    main()



