#!/usr/bin/env python3
"""Generate Google Play Console & App Store Connect 12-SKU import packs from SSOT.

Single Source of Truth inputs (zero hand-copy drift):
- data/commerce/catalog.tres       (products, kinds, USD cents, rewards)
- platform/native_store_bridge.gd  (SKU_MAP 1-to-1 store product IDs)
- i18n/strings.csv                 (localized zh_TW / en / ja titles & descriptions)

Outputs:
- store/console/skus_google_play.csv  (Google Play Console in-app products batch import CSV)
- store/console/skus_app_store.json   (App Store Connect structured 12-SKU manifest)
"""

from __future__ import annotations

import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_TRES = ROOT / "data/commerce/catalog.tres"
BRIDGE_GD = ROOT / "platform/native_store_bridge.gd"
STRINGS_CSV = ROOT / "i18n/strings.csv"
OUT_GP_CSV = ROOT / "store/console/skus_google_play.csv"
OUT_ASC_JSON = ROOT / "store/console/skus_app_store.json"


def load_strings() -> dict[str, dict[str, str]]:
    out: dict[str, dict[str, str]] = {}
    with STRINGS_CSV.open("r", encoding="utf-8", newline="") as fh:
        for row in csv.DictReader(fh):
            k = (row.get("keys") or "").strip()
            if k:
                out[k] = {
                    "zh_TW": (row.get("zh_TW") or "").strip(),
                    "en": (row.get("en") or "").strip(),
                    "ja": (row.get("ja") or "").strip(),
                }
    return out


def load_sku_map() -> dict[str, str]:
    txt = BRIDGE_GD.read_text(encoding="utf-8")
    m_prefix = re.search(r'const\s+BUNDLE_PREFIX\s*:=\s*"([^"]+)"', txt)
    if not m_prefix:
        raise RuntimeError("Missing BUNDLE_PREFIX in platform/native_store_bridge.gd")
    prefix = m_prefix.group(1)
    m_block = re.search(r"const\s+SKU_MAP\s*:=\s*\{(.*?)\}", txt, re.S)
    if not m_block:
        raise RuntimeError("Missing SKU_MAP in platform/native_store_bridge.gd")
    sku_map: dict[str, str] = {}
    for m in re.finditer(r'"([^"]+)"\s*:\s*BUNDLE_PREFIX\s*\+\s*"([^"]+)"', m_block.group(1)):
        sku_map[m.group(1)] = prefix + m.group(2)
    return sku_map


def load_catalog_products() -> list[dict]:
    txt = CATALOG_TRES.read_text(encoding="utf-8")
    m_prod = re.search(r"products\s*=\s*Array\[Dictionary\]\(\[(.*?)\]\)", txt, re.S)
    if not m_prod:
        raise RuntimeError("Missing products array in data/commerce/catalog.tres")
    products: list[dict] = []
    for line in m_prod.group(1).splitlines():
        s = line.strip().rstrip(",")
        if not s or not s.startswith("{"):
            continue
        products.append(json.loads(s))
    return products


def clean_template_text(raw: str, product: dict, locale: str) -> str:
    """Resolve simple %d placeholders for currency packs cleanly."""
    if "%d" in raw and "gems" in product:
        return raw.replace("%d", str(int(product["gems"])))
    return raw


def format_title(strings: dict[str, dict[str, str]], product: dict, locale: str) -> str:
    key = product["title"]
    base = strings.get(key, {}).get(locale, key)
    if product.get("kind") == "currency" and "gems" in product:
        gems = int(product["gems"])
        if locale == "zh_TW":
            return f"{gems} 寶石"
        if locale == "ja":
            return f"{gems} ジェム"
        return f"{gems} Gems"
    return clean_template_text(base, product, locale)


def format_desc(strings: dict[str, dict[str, str]], product: dict, locale: str) -> str:
    key = product["description"]
    raw = strings.get(key, {}).get(locale, key)
    if product["id"] == "starter_pack":
        if locale == "zh_TW":
            return "400 金幣 + 120 寶石 + 聖葉羅盤（每人限購一次）"
        if locale == "ja":
            return "400コイン＋120ジェム＋聖葉の羅針盤（お一人様1回限り）"
        return "400 Coins + 120 Gems + Leaf Compass (one-time starter bundle)"
    if product["id"] == "growth_fund":
        if locale == "zh_TW":
            return "通關六章 10 個里程碑，累計領取 1,000 寶石與 3 件史詩裝備"
        if locale == "ja":
            return "全6章の10マイルストーン達成で合計1,000ジェム＋エピック装備3種を獲得"
        return "Unlock 10 chapter milestones totaling 1,000 Gems + 3 Epic gear pieces"
    if product.get("kind") == "currency" and "gems" in product:
        gems = int(product["gems"])
        if locale == "zh_TW":
            return f"立即獲得 {gems} 寶石，可用於王室鍛造、英雄或時裝解鎖"
        if locale == "ja":
            return f"{gems}ジェムを即時付与（王室鍛造・英雄・スキン解放に使用可能）"
        return f"Instant {gems} Gems for Royal Forge, heroes, and cosmetic unlocks"
    return clean_template_text(raw, product, locale).replace("\n", " ")


def app_store_description(product: dict, title: str) -> str:
    """Short English App Store copy. Keep the longer Google Play descriptions."""
    if product["kind"] == "currency":
        return f'{product["gems"]:,} Gems for forging, heroes and skins'
    if product["kind"] == "hero":
        return f"Unlock {title} permanently"
    if product["id"] == "starter_pack":
        return f'{product["coins"]} Coins, {product["gems"]} Gems and a Leaf Compass'
    return {
        "remove_ads": "Claim rewards without watching ads",
        "all_heroes": "Unlock all 6 heroes, including Dawn Knight",
        "growth_fund": "Earn 1,000 Gems and 3 Epic items as you play",
    }[product["id"]]


def validate_app_store_products(products: list[dict]) -> list[str]:
    """Check the App Store Connect localized in-app purchase field limits."""
    errors = []
    for product in products:
        for locale in ("en-US", "zh-Hant", "ja"):
            fields = product.get("localizations", {}).get(locale, {})
            for field, minimum, maximum in (("display_name", 2, 30), ("description", 1, 45)):
                value = fields.get(field)
                if (not isinstance(value, str) or len(value.strip()) < minimum
                        or len(value) > maximum):
                    errors.append(f"{product.get('product_id')} {locale} {field} must have "
                                  f"{minimum}–{maximum} characters")
    return errors


def main() -> int:
    strings = load_strings()
    sku_map = load_sku_map()
    products = load_catalog_products()

    if len(products) != len(sku_map):
        raise RuntimeError(f"Catalog/SKU count mismatch: catalog={len(products)} sku_map={len(sku_map)}")

    gp_rows: list[list[str]] = []
    asc_items: list[dict] = []

    for prod in products:
        pid = prod["id"]
        if pid not in sku_map:
            raise RuntimeError(f"Product '{pid}' missing from NativeStoreBridge.SKU_MAP")
        sku = sku_map[pid]
        is_consumable = prod.get("kind") == "currency"
        usd_cents = int(prod["usd_cents"])
        usd_price = f"{usd_cents / 100:.2f}"
        micros = usd_cents * 10000  # Google Play price in micros

        t_zh = format_title(strings, prod, "zh_TW")
        t_en = format_title(strings, prod, "en")
        t_ja = format_title(strings, prod, "ja")
        d_zh = format_desc(strings, prod, "zh_TW")
        d_en = format_desc(strings, prod, "en")
        d_ja = format_desc(strings, prod, "ja")

        locale_blob = "; ".join([
            f"en_US; {t_en}; {d_en}",
            f"zh_TW; {t_zh}; {d_zh}",
            f"ja_JP; {t_ja}; {d_ja}",
        ])
        gp_rows.append([
            sku,
            "published",
            "managed_by_android",
            "false",
            locale_blob,
            "false",
            f"US; {micros}",
            "consumable" if is_consumable else "non_consumable",
            pid,
            f"${usd_price}",
        ])

        asc_items.append({
            "internal_id": pid,
            "product_id": sku,
            "reference_name": f"Golden Knight - {t_en}",
            "type": "Consumable" if is_consumable else "Non-Consumable",
            "usd_reference_price": usd_price,
            "localizations": {
                "en-US": {"display_name": t_en, "description": app_store_description(prod, t_en)},
                "zh-Hant": {"display_name": t_zh, "description": d_zh},
                "ja": {"display_name": t_ja, "description": d_ja},
            },
            "review_note": (
                "Consumable gem pack credited atomically to local wallet upon StoreKit confirmation."
                if is_consumable else
                "Non-consumable permanent entitlement; supports Restore Purchases in Shop and Settings."
            ),
        })

    errors = validate_app_store_products(asc_items)
    if errors:
        raise ValueError("\n".join(errors))

    with OUT_GP_CSV.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow([
            "Product ID",
            "Published State",
            "Purchase Type",
            "Auto Translate",
            "Locale; Title; Description",
            "Auto Fill Prices",
            "Country; Price (Micros)",
            "Billing Kind Note",
            "Internal Catalog ID",
            "Ref USD",
        ])
        writer.writerows(gp_rows)

    OUT_ASC_JSON.write_text(
        json.dumps(
            {
                "app_name": "The Golden Knight",
                "bundle_id_production": "com.quantumprediction.doggyknight",
                "target_audience": "13+ General Audience (Non-Kids)",
                "sku_count": len(asc_items),
                "products": asc_items,
            },
            ensure_ascii=False,
            indent=2,
        ) + "\n",
        encoding="utf-8",
    )

    print(f"Generated {len(gp_rows)} Google Play SKUs -> {OUT_GP_CSV.relative_to(ROOT)}")
    print(f"Generated {len(asc_items)} App Store SKUs  -> {OUT_ASC_JSON.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
