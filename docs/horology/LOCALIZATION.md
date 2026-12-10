# Localization — Arabic (RTL) and future languages

The Horology storefront ships one complete Arabic (Egypt) storefront and a theme
that contains **no hardcoded user-facing English**. Adding a third language means
translating data, not editing views.

---

## 1. How a string reaches the screen

nopCommerce has **no fallback**: `LocalizationService.GetResourceAsync` returns the
raw resource key when a translation is missing. A missing Arabic entry therefore
renders as `checkout.paymentmethod` on the page, not as English. This is why the
store is verified by crawling for raw keys (see §6) rather than by eyeballing.

Strings come from four different stores. Each needs its own translation path:

| What | Where it lives | How it is translated |
| --- | --- | --- |
| UI labels (`@T("Checkout.PaymentMethod")`) | `LocaleStringResource` | language pack XML / SQL |
| Theme copy (`@T("Horology.*")`) | `LocaleStringResource` | language pack XML / SQL |
| Record names (categories, countries, topics, menus, currencies, …) | `LocalizedProperty` | per-entity SQL |
| Emails | `LocalizedProperty` (`MessageTemplate`) | per-entity SQL |

`LocalizedProperty` rows are matched on `(LocaleKeyGroup, LocaleKey, EntityId,
LanguageId)`, where `LocaleKeyGroup` is the **entity class name** (`Topic`,
`Country`, `MenuItem`, `MessageTemplate`, …) and `LocaleKey` is the property name
(`Name`, `Title`, `Body`, `Subject`).

---

## 2. The committed artefacts

All under `scripts/localization/`:

| File | Contents | Rows |
| --- | --- | --- |
| `scripts/localization/ar-EG.nopres.xml` | nop language-pack XML — the canonical, admin-importable pack | 2,615 |
| `scripts/localization/ar-eg-resources.sql` | same pack as idempotent SQL (generated from the XML) | 2,615 |
| `scripts/localization/en-horology-resources.sql` | the 129 theme keys in **English** (see §3) | 129 |
| `scripts/localization/ar-eg-localized-entities.sql` | record names/titles/bodies | 348 |
| `scripts/localization/ar-eg-message-templates.sql` | all 54 active email templates | 108 |

> **The pack deliberately lives in `scripts/localization/`, not in
> `App_Data/Localization/`.** nop's installer (`InstallLanguagesAsync`) imports
> *every* `*.nopres.xml` in `App_Data/Localization/` into the **default** language.
> A pack parked there would be silently imported as English on a fresh install.
> Keep it out of that folder; import it via the admin instead.

The XML is the source of truth for string resources; the SQL file is generated
from it so a fresh dev database can be localized in one command. If you edit the
XML, regenerate the SQL (§5).

### Applying everything to a database

```bash
PW=$(docker exec atelier_web sh -c 'sed -n 3p /app/App_Data/appsettings.json' \
      | sed -E 's/.*Password=([^;]*);.*/\1/')

for f in ar-eg-resources en-horology-resources ar-eg-localized-entities ar-eg-message-templates; do
  docker cp scripts/localization/$f.sql atelier_db:/tmp/$f.sql
  docker exec atelier_db /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$PW" -C -d nopcommerce -i /tmp/$f.sql
done

docker exec atelier_redis redis-cli FLUSHALL   # required: resources are cached
```

All three scripts are **idempotent** — they delete this language's rows for the
groups they own and re-insert, matching entities by natural key rather than `Id`.
Re-running them is safe and produces identical row counts.

In production, prefer **Admin → Configuration → Languages → Import** with
`ar-EG.nopres.xml`, then run the two `LocalizedProperty` scripts. Flush the cache
afterwards (`Admin → System → Clear cache`).

---

## 3. Theme keys (`Horology.*`)

The theme's own copy is namespaced `Horology.<Area>.<PascalSlug>` — 129 unique keys
(136 call sites; 7 strings are reused), verified to collide with no existing nop key.

**Every published language needs these keys.** Because the theme now resolves copy
through `@T()`, a language without them renders the raw key. That is why
`en-horology-resources.sql` exists: it seeds the English storefront. If you add a
third language, it needs the theme keys too — not just the nop corpus.

**Keys are stored lowercase.** nop's importer writes `name.ToLowerInvariant()` and
`GetResourceAsync` lowercases the lookup key, so the committed SQL lowercases on
insert (the XML keeps PascalCase, matching nop's own shipped pack). Without this the
data only works on a case-insensitive collation.

Areas are `Home`, `Catalog`, `Product`, `Checkout`, `Account`, `Contact`, `Header`,
`Footer`, `Wishlist`, `Shared`.

```cshtml
@* plain label *@
@T("Horology.Product.SecureCheckout")

@* with a format argument — one translatable unit, so Arabic word order can differ *@
@T("Horology.Catalog.IndexSummary.Objects", totalProducts)
```

**Never split a count from its noun.** `@count @T("object")` cannot be translated
correctly, because Arabic puts the number first but changes the noun's form.
Put `{0}` in the resource instead (see `Horology.Catalog.IndexSummary.*`).

**Do not re-introduce bilingual helpers.** The theme previously used a
`bool Rtl` + `string L(en, ar)` pair in 14 views to pick a string per direction.
That bypassed the admin entirely, so a translator could not fix a typo. Those
helpers are gone; use `@T()` and edit the resource.

---

## 4. Adding a third language

1. **Copy the pack.** `cp scripts/localization/ar-EG.nopres.xml fr-FR.nopres.xml`,
   then replace each `<Value>` with the new translation. Keep every
   `Name="..."` unchanged — those are the keys.
2. **Keep placeholders.** `{0}`, `{1}` … must survive verbatim.
3. **Create the language** in Admin → Languages, then **Import** the pack.
4. **Translate the entities.** Copy `ar-eg-localized-entities.sql` and
   `ar-eg-message-templates.sql`, swap the `LanguageId`, and translate the values.
   These are not covered by the language pack — countries, topics and emails stay
   in the old language otherwise.
   The theme keys (`Horology.*`) **are** in the pack, so a full copy of
   `ar-EG.nopres.xml` covers them; only `en-horology-resources.sql` is English-only.
5. **Verify** with the raw-key crawl in §6.

For a right-to-left language other than Arabic, the theme's RTL CSS is keyed on
`[dir="rtl"]`, which nop sets from `Language.Rtl`. No CSS change is needed.

---

## 5. Regenerating the resource SQL from the XML

```bash
python3 - <<'PY'
import xml.etree.ElementTree as ET
root = ET.parse('src/Presentation/Nop.Web/scripts/localization/ar-EG.nopres.xml').getroot()
rows = [(r.get('Name'), r.find('Value').text or '') for r in root.findall('LocaleResource')]
print(len(rows), 'resources')   # feed these into the same INSERT ... #pack pattern
PY
```

The SQL uses `COLLATE SQL_Latin1_General_CP1_CI_AS` on its temp table and matches
keys case-insensitively, mirroring `LocalizationService.ImportResourcesFromXmlAsync`
(nop lowercases keys on read). Do not switch the collation: the DB default is
case-sensitive and the join then fails on keys whose casing differs.

---

## 6. Verifying a localized store

Crawl for raw keys — this is the real test, since missing resources render as the
key itself:

```bash
curl -s -c /tmp/jar -b /tmp/jar -L \
  'http://localhost:8090/changelanguage/2?returnUrl=%2F' -o /dev/null
for p in / /the-collection /cart /login /register /contactus /onepagecheckout; do
  curl -s -b /tmp/jar "http://localhost:8090$p"
done | grep -oE '^[a-z][a-z0-9]*(\.[a-z0-9]+)+$' | sort -u
```

Any output is a missing key. Expected result: empty.

Also confirm the document direction and that nothing overflows horizontally:

```js
document.documentElement.lang          // "ar"
document.documentElement.dir           // "rtl"
document.documentElement.scrollWidth === document.documentElement.clientWidth  // true
```

### What is intentionally still Latin

- **Brand and model names** — `Cartier`, `Patek Philippe Nautilus 5712/1A-001`.
  Product data, not UI.
- **The language selector** — languages are listed in their own script
  (`English` / `العربية`), which is the convention.
- **SKUs / reference numbers** — `ELM-WC-1091676`.
- **`nopCommerce` in the contact email's `From:` line** — hardcoded in
  `WorkflowMessageService.SendContactUsMessageAsync` (nop core, not the theme).
  Left alone deliberately: patching core for one word is not worth the upgrade
  cost. Set `CommonSettings.UseSystemEmailForContactUsForm = false` to drop the
  prefix entirely if a client objects.

---

## 7. RTL rules the theme follows

These were learned the hard way; breaking them re-breaks Arabic layout.

- **No `direction: ltr` on localized text.** It was previously applied to
  "hardcoded English" blocks. Once the copy is Arabic it reverses the bidi run and
  parks terminal punctuation at the visual start of the line. Only two
  `direction: ltr` rules remain, both for genuinely Latin/numeric runs (rating
  stars, prices/SKUs).
- **No `letter-spacing` on Arabic.** Arabic is cursive; tracking splits the joins
  between letters. RTL rules set `letter-spacing: 0` and
  `text-transform: none` (Arabic has no case).
- **Loose leading on display type.** Arabic stacks ascenders and descenders;
  Latin display leading (`1.02`–`1.04`) makes two-line headlines collide. RTL
  display headings use `line-height: 1.32`–`1.34`.
- **No negative tracking** on Arabic headings, for the same reason as above.
- **Counts and nouns stay in one resource**, never concatenated in Razor.

---

## 8. Re-skinning note

Because all copy is in resources, a rebrand only touches
`Content/css/horology.css` (tokens) and images — see
[CUSTOMIZATION.md](CUSTOMIZATION.md). Translating a client store never requires
editing a view.
