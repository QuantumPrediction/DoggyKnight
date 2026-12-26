"""Check localized App Store copy. Optionally export plain text and the contact page."""
import argparse
from html import escape
import os
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
if __name__ == "__main__":
    sys.path.insert(0, str(HERE.parent))

from export.localize_ios import project_names

# Godot code -> App Store locale, policy suffix, and headings from the shared listing.
LOCALES = {
    "en": ("en-US", "en", "Promotional Text", "Keywords", "Full Description"),
    "ja": ("ja", "ja", "プロモーションテキスト", "キーワード", "詳しい説明"),
    "zh_TW": ("zh-Hant", "zh-Hant", "宣傳文字", "關鍵字", "完整說明"),
}
LIMITS = {"name": 30, "subtitle": 30, "promotional_text": 170, "keywords": 100, "description": 4000}


def listing(text: str, code: str) -> dict[str, str]:
    """Read only the copy, excluding the editorial notes and Google Play text."""
    _, _, promo, keys, body = LOCALES[code]
    fields = {}
    for label, value in re.findall(r"^\| ([^|]+?) \| ([^|]+?) \|", text, re.M):
        if label in ("名稱", "アプリ名", "App Name"):
            fields["name"] = value.strip("`")
        elif label in ("App Store 副標題", "App Store サブタイトル", "App Store Subtitle"):
            fields["subtitle"] = value.strip("`")
    for section in re.split(r"^## ", text, flags=re.M)[1:]:
        heading, _, content = section.partition("\n")
        for key, marker in (("promotional_text", promo), ("keywords", keys), ("description", body)):
            if marker in heading:
                value = "\n".join(row[1:].lstrip() for row in content.splitlines() if row.startswith(">"))
                fields[key] = value.replace("**", "").strip()
    return fields


def check_fields(fields: dict[str, str], expected_name: str) -> list[str]:
    errors = []
    for key, limit in LIMITS.items():
        value = fields.get(key, "").strip()
        length = len(value.encode("utf-8")) if key == "keywords" else len(value)
        if not 0 < length <= limit:
            errors.append(f"{key} length {length} outside 1–{limit}")
    if fields.get("name") != expected_name or len(expected_name) < 2:
        errors.append("name must match the localized game name and have at least two characters")
    keywords = [item.strip().casefold() for item in fields.get("keywords", "").split(",")]
    if any(len(item) < 3 for item in keywords) or len(set(keywords)) != len(keywords):
        errors.append("use distinct keywords with at least three characters each")
    return errors


def read_listing(code: str) -> dict[str, str]:
    return listing((HERE / f"listing_{LOCALES[code][1]}.md").read_text(encoding="utf-8"), code)


def check_listings() -> list[str]:
    errors = []
    for code, expected in project_names().items():
        try:
            errors.extend(f"{code}: {err}" for err in check_fields(read_listing(code), expected))
        except (OSError, UnicodeError) as exc:
            errors.append(f"{code}: {exc}")
    return errors


def contact_page(email: str) -> str:
    # Only an approved public support mailbox belongs on this page. Never infer
    # it from a commit, signing identity or the private App Review contact.
    if not re.fullmatch(r"[a-zA-Z0-9_+.-]+@(?:[a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}", email):
        raise ValueError("A public support mailbox is required")
    local, domain = email.lower().split("@")
    if local.startswith(".") or local.endswith(".") or ".." in local or any(
        label.startswith("-") or label.endswith("-") for label in domain.split(".")
    ):
        raise ValueError("Invalid public support mailbox")
    if domain.rsplit(".", 1)[1] in {"invalid", "example", "test", "localhost"} or ".".join(domain.split(".")[-2:]) in {
        "example.com", "example.net", "example.org"
    }:
        raise ValueError("Replace the example mailbox with an approved public support address")
    return (HERE / "support.template.html").read_text(encoding="utf-8").replace("{{email}}", escape(email))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, help="New directory outside this repository")
    parser.add_argument("--support", action="store_true",
                        help="Include the support and privacy pages using STORE_SUPPORT_EMAIL")
    args = parser.parse_args()
    errors = check_listings()
    if errors:
        parser.error("\n".join(errors))
    for code in LOCALES:
        fields = read_listing(code)
        print(code, "keywords", len(fields["keywords"].encode("utf-8")), "bytes, description",
              len(fields["description"]), "characters")
    if not args.out:
        if args.support:
            parser.error("--support requires --out")
        return
    out = args.out.resolve()
    if out.is_relative_to(HERE.parent) or out.exists():
        parser.error("Choose a new directory outside this repository")
    if args.support:
        try:
            html = contact_page(os.environ.get("STORE_SUPPORT_EMAIL", ""))
        except ValueError as exc:
            parser.error(str(exc))
        directory = out / "web"
        directory.mkdir(parents=True)
        (directory / "support.html").write_text(html, encoding="utf-8")
        (directory / "index.html").write_bytes((HERE / "privacy/index.html").read_bytes())
    for code, (locale, *_) in LOCALES.items():
        destination = out / "metadata" / locale
        destination.mkdir(parents=True)
        for key, value in read_listing(code).items():
            (destination / f"{key}.txt").write_text(value, encoding="utf-8")


if __name__ == "__main__":
    main()
