# Production catalog replacement readiness

Status: **preparation only; no production connection or mutation performed.**

## Catalog selection

Inputs: `catalog-import/source/watches.json` and
`catalog-import/source/superclone.json`.

- 558 source candidates total.
- 465 eligible: 225 approved mirror products and 240 selected Super Clone products.
- 93 excluded once: 63 unapproved brands; 30 Patek products outside Nautilus /
  Aquanaut.
- 93 excluded, counted once: 63 unapproved-brand products (41 Audemars Piguet,
  15 Vacheron Constantin, 7 Jacob & Co.) and 30 Patek products not identified
  as Nautilus/Aquanaut by name. Validation CSV records all reasons per row.
- Use source SKUs where present. For missing SKUs, generate stable
  `ELM-WC-{WooCommerce product ID}`. Exclude invalid (>400 characters) or
  duplicate nonempty source SKUs. Check all final SKUs against live catalog.
- 239 eligible Super Clone products lack optional product-type metadata. Keep
  field empty. Do not infer or fabricate it.
- No other mandatory metadata is absent according to current source validation.
  All eligible prices use EGP. Generate original descriptions only from verified
  factual fields; do not copy source descriptions.

Artifacts: `prepare_approved_catalog.py`; generated reports and data in
`catalog-import/production_review/`:
`approved_products.json`, `approved_products.csv`, `catalog_validation.csv`,
`catalog_validation_summary.json`.

## Strategies

- Import missing product-type values empty: safest. nopCommerce core `Product`
  has `ProductTypeId` for platform product kind, separate from WooCommerce
  `pa_typeb` (mirror/Super Clone classification). Do not map these semantically
  different fields. Save source type in a dedicated attribute only when present.
- Source SKU plus generated fallback: approved. Generate `ELM-WC-{WooCommerce
  product ID}` when source SKU empty. nopCommerce allows nullable SKU, while
  native XLSX importer uses SKU to match products; check final SKUs against
  production catalog before import.
- Leave optional metadata empty: supported and avoids invented facts. Required
  platform defaults (product type, tax, visibility, inventory policy) must be
  explicit in the staging import mapping and tested against nopCommerce 4.90.

## Production identity and backup prerequisites

Secret environment variable `NOP_PROD_CONN` parses to the production SQL Server
host and database (identifiers redacted for the public repository). Current env
password was compared locally (without printing) and matches password in exposed
chat/checked-in config.
Do not connect. Rotate password and replace secret-managed env value. Checked-in
`src/Presentation/Nop.Web/App_Data/appsettings.json` also contains credentials.

User states full backup was made manually, but no artifact, timestamp, restore
record, or provider PITR evidence is available here.
Require full database backup or provider-native PITR covering all nopCommerce
business tables and configuration. Record backup/PITR ID and UTC restore point.
Restore to isolated database; verify schema, representative/full table counts,
connectivity, and application startup before production maintenance window.
Backup must be newer than start of change window. Record restore operator and
successful test evidence.

## Schema dependencies known from source

Direct product references in nopCommerce mapping builders include:

- Historical: `OrderItem.ProductId`. Preserve order and order item rows. Keep old
  product rows for historical references or soft-delete only after confirming
  application history behavior; never cascade-delete order items.
- Customer/cart operations: `ShoppingCartItem.ProductId`,
  `BackInStockSubscription.ProductId`.
- Product-owned mappings: `ProductCategory`, `ProductManufacturer`,
  `ProductPicture`, product attribute mapping/value/combination tables,
  `ProductSpecificationAttribute`, `ProductVideo`, `TierPrice`,
  `ProductWarehouseInventory`, `StockQuantityHistory`,
  `ProductProductTagMapping`, `ProductReview` and review dependents,
  `DiscountProductMapping`, `FilterLevelValueProductMapping`, cross-sell and
  related product mappings.
- Shared entities to preserve: `Picture` (check all references before orphan
  cleanup), categories, manufacturers, product attributes/options, specification
  attributes/options, tags, discounts, warehouses, stores, customers, orders.
- Additional references to inspect live: `Product.ParentGroupedProductId`,
  `ProductAttributeValue.AssociatedProductId`, `CustomerRole.PurchasedWithProductId`,
  text `RequiredProductIds`, generic attributes, localized properties, URL
  records, ACL/store mappings, triggers, and plugin tables.

Source mapping evidence is in `src/Libraries/Nop.Data/Mapping/Builders/`,
especially `Catalog/*Product*Builder.cs`, `Orders/OrderItemBuilder.cs`,
`Orders/ShoppingCartItemBuilder.cs`, `Discounts/DiscountProductMappingBuilder.cs`,
and `FilterLevels/FilterLevelValueProductMappingBuilder.cs`.

## Read-only inspection and eventual replacement plan

Existing build includes `Microsoft.Data.SqlClient.dll`; can run a one-off
read-only inventory using a least-privilege login with SQL `SELECT` rights only.
Do not use compromised checked-in credentials. Inspection should query server and
database identity, `sys.tables`, `sys.foreign_keys`, `sys.foreign_key_columns`,
columns containing product IDs, triggers, row counts, and references to product
IDs from order/business tables. Restrict execution to read-only transaction and
set `ApplicationIntent=ReadOnly` where provider supports it.

After owner confirms target and backup:

1. Inspect live constraints and count order, cart, subscription, category,
   manufacturer, picture, and plugin references to old products.
2. Import 465 candidates into isolated staging database; generate descriptions
   from verified factual attributes; add source `pa_typeb` only where provided.
   Preserve EGP prices and source stock availability. Validate image mappings.
3. Maintenance window: stop writes. Capture baseline protected counts and keys.
   Snapshot old products. Remove only product-owned association rows after
   identifying order/history references. Preserve order-linked products; do not
   delete order items. Preserve shared records. Unreferenced pictures may be
   removed only after reference-count proof.
4. Import approved products, rebuild mappings, validate SKU uniqueness, image
   references, and all FKs. Compare protected table counts and order history.
5. Roll back by restoring tested full backup/PITR to isolated target and verify;
   use provider-approved restore to production. Do not rely on reverse deletes
   after production traffic resumes. Keep maintenance window until smoke tests
   pass.

No production write before live inspection, restore test, exact impact report,
and user's final execution confirmation.
