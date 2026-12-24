import os
import re
from collections import defaultdict

MODELS_DIR = "models/staging"

ALIAS_PATTERN = re.compile(r"\b([a-zA-Z_][a-zA-Z0-9_]*)\s+as\s+([a-zA-Z_][a-zA-Z0-9_]*)\b", re.IGNORECASE)

SQL_KEYWORDS = {
    "select", "from", "where", "with", "as", "and", "or", "not", "null", "is",
    "in", "case", "when", "then", "else", "end", "cast", "coalesce", "group",
    "by", "order", "having", "limit", "join", "left", "right", "inner", "outer",
    "on", "union", "all", "distinct", "true", "false",
}


def get_sql_files(base_dir):
    sql_files = []
    for root, _, files in os.walk(base_dir):
        for file in files:
            if file.endswith(".sql"):
                sql_files.append(os.path.join(root, file))
    return sorted(sql_files)


def extract_select_entries(filepath):
    aliases = []
    no_aliases = []

    with open(filepath, "r", encoding="utf-8") as f:
        lines = f.readlines()

    in_select_block = False

    for line_num, line in enumerate(lines, start=1):
        clean = line.split("--")[0].strip()
        if not clean:
            continue

        lower_clean = clean.lower()

        if lower_clean.startswith("select"):
            in_select_block = True
            clean_check = re.sub(r"^select\s+(distinct\s+)?", "", clean, flags=re.IGNORECASE).strip()
        elif lower_clean.startswith("from") or lower_clean.startswith("where") or lower_clean.startswith(")"):
            in_select_block = False
            continue
        else:
            clean_check = clean

        if not in_select_block or not clean_check or clean_check == "*":
            continue

        if re.search(r"\bwith\s+[a-zA-Z_][a-zA-Z0-9_]*\s+as\b", clean_check, re.IGNORECASE):
            continue

        expr = clean_check.rstrip(",").strip()

        match = ALIAS_PATTERN.search(expr)
        if match:
            orig_col = match.group(1).lower()
            alias_col = match.group(2).lower()
            aliases.append((alias_col, orig_col, line_num))
            continue

        col_name = expr.split(".")[-1].lower()
        if col_name in SQL_KEYWORDS or not re.match(r"^[a-z_][a-z0-9_]*$", col_name):
            continue

        no_aliases.append((col_name, line_num))

    aliases.sort(key=lambda item: (item[0], item[1], item[2]))
    no_aliases.sort(key=lambda item: (item[0], item[1]))

    return aliases, no_aliases


def main():
    os.system("")

    files = get_sql_files(MODELS_DIR)
    if not files:
        print(f"No .sql files found in '{MODELS_DIR}'.")
        return

    print(f"{len(files)} files scanned.\n")

    for filepath in files:
        filename = os.path.basename(filepath)
        abs_path = os.path.abspath(filepath).replace("\\", "/")
        aliases, no_aliases = extract_select_entries(filepath)

        print(filename)
        print(f"  ({abs_path})")

        if aliases:
            for alias_col, orig_col, line_num in aliases:
                print(f"  {orig_col} as {alias_col}   [L.{line_num}]")
        else:
            print("  (no aliases)")

        if no_aliases:
            print("  --- without alias ---")
            for col_name, line_num in no_aliases:
                print(f"  {col_name}   [L.{line_num}]")

        print()

    GREEN = "\033[92m"
    BLUE = "\033[94m"
    RESET = "\033[0m"

    grouped_aliases = defaultdict(list)
    grouped_no_alias = defaultdict(list)

    for filepath in files:
        filename = os.path.basename(filepath)
        aliases, no_aliases = extract_select_entries(filepath)

        for alias_col, orig_col, line_num in aliases:
            grouped_aliases[(orig_col, alias_col)].append((filename, line_num))

        for col_name, line_num in no_aliases:
            grouped_no_alias[col_name].append((filename, line_num))

    print(f"{GREEN}---alias matching---{RESET}")
    sorted_alias_groups = sorted(
        grouped_aliases.items(),
        key=lambda item: (-len(item[1]), f"{item[0][0]} as {item[0][1]}"),
    )
    for (orig_col, alias_col), occurrences in sorted_alias_groups:
        for filename, line_num in sorted(occurrences, reverse=True):
            print(f"{GREEN}  {orig_col} as {alias_col}   |   {filename} (L.{line_num}){RESET}")

    print(f"\n{BLUE}---select items with no alias matching---{RESET}")
    sorted_no_alias_groups = sorted(
        grouped_no_alias.items(),
        key=lambda item: (-len(item[1]), item[0]),
    )
    for col_name, occurrences in sorted_no_alias_groups:
        for filename, line_num in sorted(occurrences):
            print(f"{BLUE}  {col_name}   |   {filename} (L.{line_num}){RESET}")


if __name__ == "__main__":
    main()
