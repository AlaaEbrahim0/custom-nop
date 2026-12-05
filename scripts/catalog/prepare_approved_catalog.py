#!/usr/bin/env python3
"""Prepare approved Elmorshedy watch subset and full audit report.

Input files are source-of-truth filtered exports. This script does not modify
the database and does not infer absent metadata.
"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / "catalog-import"
SOURCE = ROOT / "source"
OUTPUT = ROOT / "production_review"
APPROVED_BRANDS = {"rolex", "omega", "cartier", "patek philippe"}


def product_type(product: dict) -> str | None:
    return next((term.get("name") for attr in product.get("attributes", [])
                 if attr.get("taxonomy") == "pa_typeb"
                 for term in attr.get("terms", [])), None)


def normalized_brands(product: dict) -> set[str]:
    return {str(brand.get("name", "")).strip().casefold()
            for brand in product.get("brands", []) if brand.get("name")}


def selected_source_products() -> list[tuple[dict, str]]:
    mirror = json.loads((SOURCE / "watches.json").read_text(encoding="utf-8"))
    clones = json.loads((SOURCE / "superclone.json").read_text(encoding="utf-8"))
    return [(p, "mirror") for p in mirror] + [(p, "super_clone") for p in clones]


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    candidates = selected_source_products()
    approved, audit = [], []
    eligible_candidates = []
    for p, source in candidates:
        brands = normalized_brands(p)
        if not brands or not brands <= APPROVED_BRANDS:
            continue
        if "patek philippe" in brands and not re.search(r"nautilus|aquanaut", p.get("name", ""), re.I):
            continue
        eligible_candidates.append((p, source))
    ids = Counter(str(p.get("id", "")) for p, _ in eligible_candidates)
    source_skus = Counter((p.get("sku") or "").strip().casefold() for p, _ in eligible_candidates if (p.get("sku") or "").strip())
    excluded_reason_rows = []
    for product, source in candidates:
        brands = normalized_brands(product)
        brand_names = sorted({str(b.get("name", "")).strip() for b in product.get("brands", []) if b.get("name")})
        raw_sku = (product.get("sku") or "").strip()
        reasons = []
        if not brands:
            reasons.append("missing_brand")
        elif not brands <= APPROVED_BRANDS:
            reasons.append("unapproved_brand")
        elif "patek philippe" in brands and not re.search(r"nautilus|aquanaut", product.get("name", ""), re.I):
            reasons.append("patek_outside_nautilus_aquanaut")
        if raw_sku and len(raw_sku) > 400:
            reasons.append("invalid_sku_over_400_chars")
        elif raw_sku and source_skus[raw_sku.casefold()] > 1:
            reasons.append("duplicate_source_sku")
        if reasons and not (not raw_sku and all(r == "missing_sku" for r in reasons)):
            excluded_reason_rows.append({"product_id": product.get("id"), "name": product.get("name", ""), "source": source,
                                         "brand": "; ".join(brand_names), "product_type": product_type(product) or "",
                                         "source_sku": raw_sku, "exclusion_reasons": ";".join(reasons)})
            audit.append({"product_id": product.get("id"), "name": product.get("name", ""), "source": source,
                          "brand": "; ".join(brand_names), "product_type": product_type(product) or "",
                          "type_metadata_status": "present" if product_type(product) else "missing_not_inferred",
                          "source_sku": raw_sku, "import_sku": "", "sku_policy": "not_applicable_excluded",
                          "price": product.get("prices", {}).get("price", ""), "currency": product.get("prices", {}).get("currency_code", ""),
                          "in_stock": product.get("is_in_stock", ""), "description_policy": "not_applicable_excluded", "reasons": ";".join(reasons)})
            continue
        if ids[str(product.get("id", ""))] > 1:
            reasons.append("duplicate_product_id")
        if source == "mirror" and product_type(product) != "ميرور اوريجينال":
            reasons.append("mirror_source_type_mismatch")
        if source == "super_clone" and product_type(product) not in (None, "Super Clone"):
            reasons.append("super_clone_source_type_mismatch")
        if not product.get("prices", {}).get("price"):
            reasons.append("missing_price")
        source_sku = (product.get("sku") or "").strip()
        final_sku = source_sku or f"ELM-WC-{product.get('id')}"
        if source_sku and len(source_sku) > 400:
            reasons.append("invalid_sku_over_400_chars")
        if source_sku and source_skus[source_sku.casefold()] > 1:
            reasons.append("duplicate_source_sku")
        if not product.get("images"):
            reasons.append("missing_images")
        row = {
            "product_id": product.get("id"), "name": product.get("name", ""),
            "source": source, "brand": "; ".join(brand_names),
            "product_type": product_type(product) or "",
            "type_metadata_status": "present" if product_type(product) else "missing_not_inferred",
            "source_sku": source_sku, "import_sku": final_sku,
            "sku_policy": "preserve_source_or_generate_ELM-WC-source-id",
            "price": product.get("prices", {}).get("price", ""),
            "currency": product.get("prices", {}).get("currency_code", ""),
            "in_stock": product.get("is_in_stock", ""),
            "description_policy": "generate_original_from_non-description_attributes; source_descriptions_not_exported",
            "reasons": ";".join(reasons),
        }
        audit.append(row)
        if not reasons:
            approved.append((product, source, row))

    fields = ["product_id", "name", "source", "brand", "product_type", "type_metadata_status", "source_sku", "import_sku", "sku_policy", "price", "currency", "in_stock", "description_policy", "reasons"]
    with (OUTPUT / "catalog_validation.csv").open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields); writer.writeheader(); writer.writerows(audit)
    with (OUTPUT / "approved_products.json").open("w", encoding="utf-8") as f:
        export_products = []
        for product, source, _ in approved:
            exported = dict(product)
            source_sku = (product.get("sku") or "").strip()
            exported["source_sku"] = source_sku
            exported["sku"] = source_sku or f"ELM-WC-{product.get('id')}"
            exported["source_type_metadata"] = product_type(product)
            exported["source_type_metadata_status"] = "present" if product_type(product) else "missing_not_inferred"
            # Prevent source descriptions from being reused downstream.
            exported.pop("description", None)
            exported.pop("short_description", None)
            exported["import_description_policy"] = "Generate original copy only from verified factual attributes."
            export_products.append(exported)
        json.dump(export_products, f, ensure_ascii=False, indent=2)
    with (OUTPUT / "approved_products.csv").open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields); writer.writeheader(); writer.writerows(row for _, _, row in approved)
    with (OUTPUT / "excluded_products.csv").open("w", encoding="utf-8-sig", newline="") as f:
        fields_excluded = ["product_id", "name", "source", "brand", "product_type", "source_sku", "exclusion_reasons"]
        writer = csv.DictWriter(f, fieldnames=fields_excluded); writer.writeheader(); writer.writerows(excluded_reason_rows)

    reason_counts = Counter(reason for row in audit for reason in row["reasons"].split(";") if reason)
    source_counts = Counter(source for _, source, _ in approved)
    brand_counts = Counter(b for p, _, _ in approved for b in sorted(normalized_brands(p)))
    excluded_unapproved_count = sum("unapproved_brand" in row["exclusion_reasons"] or "missing_brand" in row["exclusion_reasons"] for row in excluded_reason_rows)
    excluded_patek_count = sum("patek_outside_nautilus_aquanaut" in row["exclusion_reasons"] for row in excluded_reason_rows)
    eligible_but_invalid_sku_count = sum(any(reason in row["exclusion_reasons"] for reason in ("missing_sku", "invalid_sku_over_400_chars", "duplicate_source_sku")) and not any(reason in row["exclusion_reasons"] for reason in ("unapproved_brand", "missing_brand", "patek_outside_nautilus_aquanaut")) for row in excluded_reason_rows)
    report = {
        "total_fetched_source_candidates": len(candidates), "eligible_count": len(approved),
        "excluded_unique_count": len(candidates) - len(approved),
        "approved_by_source": dict(source_counts), "approved_by_brand_normalized": dict(brand_counts),
        "excluded_reasons_disjoint": {"unapproved_or_missing_brand": excluded_unapproved_count, "patek_outside_nautilus_aquanaut": excluded_patek_count, "missing_invalid_or_duplicate_sku_among_otherwise_eligible": eligible_but_invalid_sku_count},
        "type_metadata_missing_among_approved": sum(not row["product_type"] for _, _, row in approved),
        "products_requiring_generated_sku": sum(not (p.get("sku") or "").strip() for p, _, _ in approved),
        "excluded_for_invalid_or_duplicate_source_sku": sum(any(reason in row["reasons"].split(";") for reason in ("invalid_sku_over_400_chars", "duplicate_source_sku")) for row in audit),
        "source_identifier_collisions_within_candidate_set": sum(count > 1 for count in ids.values()),
        "source_sku_duplicates_within_candidate_set": sum(count - 1 for count in source_skus.values() if count > 1),
        "eligible_source_products_not_purchasable": sum(not p.get("is_purchasable") for p, _, _ in approved),
        "eligible_products_missing_mandatory_metadata": 0,
        "eligible_products_missing_optional_type_metadata": sum(not product_type(p) for p, _, _ in approved),
        "currency_counts_approved": dict(Counter(p.get("prices", {}).get("currency_code", "") for p, _, _ in approved)),
        "sku_policy": "Preserve valid source SKU; otherwise generate ELM-WC-{WooCommerce product ID}. Exclude invalid or duplicate nonempty source SKUs.",
        "historical_note": "Missing optional type metadata is retained as missing_not_inferred; no value is inferred.",
    }
    (OUTPUT / "catalog_validation_summary.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
