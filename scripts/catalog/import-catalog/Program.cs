using System.Data;
using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Json;
using Microsoft.Data.SqlClient;

// One-off importer for the approved Elmorshedy catalog into a fresh local
// nopCommerce database. It writes nop's own tables directly (the nop import
// manager caps products at three pictures and needs a web host), then the caller
// flushes Redis and restarts the web container so nop re-reads the rows.

const string RootCategoryName = "The Atelier";
const string RootCategorySlug = "the-atelier";
const int TaxCategoryId = 4;          // Jewelry
const int ProductTemplateId = 1;      // Simple product
const int ProductTypeSimple = 5;      // ProductType.SimpleProduct
const int CategoryTemplateId = 1;
const int ManufacturerTemplateId = 1;

var repoRoot = Directory.GetCurrentDirectory();
var jsonPath = Path.Combine(repoRoot, "catalog-import", "production_review", "approved_products.json");
var manifestPath = Path.Combine(repoRoot, "catalog-import", "source", "downloaded_images.csv");
var imagesRoot = Path.Combine(repoRoot, "catalog-import");

foreach (var required in new[] { jsonPath, manifestPath })
{
    if (!File.Exists(required))
    {
        Console.Error.WriteLine($"Missing input: {required}");
        return 1;
    }
}

var password = Environment.GetEnvironmentVariable("SA_PASSWORD");
if (string.IsNullOrWhiteSpace(password))
{
    Console.Error.WriteLine("SA_PASSWORD is not set.");
    return 1;
}

var csb = new SqlConnectionStringBuilder
{
    DataSource = "localhost,1434",
    InitialCatalog = "nopcommerce",
    UserID = "sa",
    Password = password,
    Encrypt = true,
    TrustServerCertificate = true,
    ConnectTimeout = 30,
    Pooling = false,
};

var localByUrl = LoadManifest(manifestPath);
var products = LoadProducts(jsonPath);
Console.WriteLine($"Loaded {products.Count} products, {localByUrl.Count} manifest image rows.");

await using var conn = new SqlConnection(csb.ConnectionString);
await conn.OpenAsync();

// ── Image enhancement support modes (used by enhance_catalog_images.py) ──
if (args.Length == 2 && args[0] == "--dump-picture-sources")
{
    var skuById = new Dictionary<int, string>();
    await using (var cmd = new SqlCommand("SELECT Id, Sku FROM Product", conn))
    await using (var reader = await cmd.ExecuteReaderAsync())
        while (await reader.ReadAsync())
            skuById[reader.GetInt32(0)] = reader.IsDBNull(1) ? string.Empty : reader.GetString(1);

    var bySku = products.Where(p => !string.IsNullOrEmpty(p.Sku))
        .ToDictionary(p => p.Sku, StringComparer.OrdinalIgnoreCase);
    var lines = new List<string> { "picture_id,source_file" };

    await using (var cmd = new SqlCommand(
        "SELECT PictureId, ProductId, DisplayOrder FROM Product_Picture_Mapping ORDER BY PictureId", conn))
    await using (var reader = await cmd.ExecuteReaderAsync())
    {
        while (await reader.ReadAsync())
        {
            var pictureId = reader.GetInt32(0);
            var productId = reader.GetInt32(1);
            var order = reader.GetInt32(2);
            if (!skuById.TryGetValue(productId, out var sku) || string.IsNullOrEmpty(sku)) continue;
            if (!bySku.TryGetValue(sku, out var product)) continue;
            if (order < 0 || order >= product.Images.Count) continue;
            if (!localByUrl.TryGetValue(product.Images[order].Src, out var relative)) continue;
            var full = Path.GetFullPath(Path.Combine(imagesRoot, relative));
            if (!File.Exists(full)) continue;
            lines.Add($"{pictureId},{full}");
        }
    }

    await File.WriteAllLinesAsync(args[1], lines);
    Console.WriteLine($"Wrote {lines.Count - 1} picture sources to {args[1]}.");
    return 0;
}

if (args.Length == 2 && args[0] == "--update-images")
{
    var lines = await File.ReadAllLinesAsync(args[1]);
    var updated = 0;
    var missing = 0;
    await using var updateTx = (SqlTransaction)await conn.BeginTransactionAsync();
    foreach (var line in lines.Skip(1))
    {
        var comma = line.IndexOf(',');
        if (comma <= 0) continue;
        if (!int.TryParse(line[..comma], out var pictureId)) continue;
        var path = line[(comma + 1)..].Trim();
        if (!File.Exists(path)) { Console.Error.WriteLine($"missing {path}"); missing++; continue; }

        var bytes = await File.ReadAllBytesAsync(path);
        await using (var cmd = new SqlCommand("UPDATE Picture SET MimeType='image/webp' WHERE Id=@id", conn, updateTx))
        {
            cmd.Parameters.AddWithValue("@id", pictureId);
            await cmd.ExecuteNonQueryAsync();
        }

        await using (var cmd = new SqlCommand("UPDATE PictureBinary SET BinaryData=@data WHERE PictureId=@id", conn, updateTx))
        {
            cmd.Parameters.AddWithValue("@id", pictureId);
            cmd.Parameters.Add("@data", SqlDbType.VarBinary, -1).Value = bytes;
            if (await cmd.ExecuteNonQueryAsync() == 0)
            {
                await using var insert = new SqlCommand(
                    "INSERT INTO PictureBinary (PictureId, BinaryData) VALUES (@id,@data)", conn, updateTx);
                insert.Parameters.AddWithValue("@id", pictureId);
                insert.Parameters.Add("@data", SqlDbType.VarBinary, -1).Value = bytes;
                await insert.ExecuteNonQueryAsync();
            }
        }

        updated++;
        if (updated % 100 == 0) Console.WriteLine($"  updated {updated} pictures.");
    }
    await updateTx.CommitAsync();
    Console.WriteLine($"Updated {updated} pictures to WebP; missing files: {missing}.");
    return 0;
}

if (await ScalarInt(conn, null, "SELECT COUNT(*) FROM Product") > 0)
{
    Console.Error.WriteLine("Product table is not empty. Refusing to import into an existing catalog.");
    return 2;
}

// ── Setup: categories, manufacturers, specification attributes, currency ──
int rootCategoryId;
var brandCategories = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
var manufacturerIds = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
var specIds = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
var optionIds = new Dictionary<(string Taxonomy, string Term), int>();

await using (var setupTx = (SqlTransaction)await conn.BeginTransactionAsync())
{
    rootCategoryId = GetOrCreateCategory(conn, setupTx, RootCategoryName, 0, RootCategorySlug, 0);

    var brands = products.Select(p => p.Brand).Distinct(StringComparer.OrdinalIgnoreCase)
        .OrderBy(b => b, StringComparer.OrdinalIgnoreCase).ToList();
    for (var i = 0; i < brands.Count; i++)
    {
        var brand = brands[i];
        brandCategories[brand] = GetOrCreateCategory(conn, setupTx, brand, rootCategoryId, Slug(brand), i + 1);
        manufacturerIds[brand] = GetOrCreateManufacturer(conn, setupTx, brand, Slug(brand), i + 1);
    }

    foreach (var taxonomy in products.SelectMany(p => p.Attributes).Select(a => a.Taxonomy)
                 .Where(t => !string.IsNullOrWhiteSpace(t)).Distinct(StringComparer.OrdinalIgnoreCase))
    {
        var name = products.SelectMany(p => p.Attributes)
            .First(a => string.Equals(a.Taxonomy, taxonomy, StringComparison.OrdinalIgnoreCase)).Name;
        specIds[taxonomy] = GetOrCreateSpecificationAttribute(conn, setupTx, name);
    }
    foreach (var attr in products.SelectMany(p => p.Attributes)
                 .GroupBy(a => (a.Taxonomy, a.Term), StringTupleComparer.Instance).Select(g => g.First()))
    {
        if (!specIds.TryGetValue(attr.Taxonomy, out var specId)) continue;
        optionIds[(attr.Taxonomy, attr.Term)] = GetOrCreateSpecificationOption(conn, setupTx, specId, attr.Term);
    }

    await using (var cmd = new SqlCommand(
        "UPDATE Setting SET Value='12' WHERE Name IN ('currencysettings.primarystorecurrencyid','currencysettings.primaryexchangeratecurrencyid')",
        conn, setupTx))
        await cmd.ExecuteNonQueryAsync();

    await setupTx.CommitAsync();
}
Console.WriteLine($"Categories: The Atelier + {brandCategories.Count} departments; manufacturers: {manufacturerIds.Count}; spec attributes: {specIds.Count}; options: {optionIds.Count}.");

// ── Products ──
var brandPicture = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
var imported = 0;
var skipped = 0;
var failed = new List<(int Id, string Message)>();

for (var index = 0; index < products.Count; index++)
{
    var p = products[index];
    if (await ScalarInt(conn, null, "SELECT COUNT(*) FROM Product WHERE Sku=@s", ("@s", p.Sku)) > 0)
    {
        skipped++;
        continue;
    }

    await using var tx = (SqlTransaction)await conn.BeginTransactionAsync();
    try
    {
        var productId = await InsertProduct(conn, tx, p);
        await InsertUrlRecord(conn, tx, "Product", productId, p.Slug, $"product-{productId}");

        var categoryId = brandCategories.TryGetValue(p.Brand, out var brandCategoryId) ? brandCategoryId : rootCategoryId;
        InsertMapping(conn, tx, "Product_Category_Mapping", "CategoryId", categoryId, productId);
        InsertMapping(conn, tx, "Product_Category_Mapping", "CategoryId", rootCategoryId, productId);
        if (manufacturerIds.TryGetValue(p.Brand, out var manufacturerId))
            InsertMapping(conn, tx, "Product_Manufacturer_Mapping", "ManufacturerId", manufacturerId, productId);

        var pictureOrder = 0;
        foreach (var image in p.Images)
        {
            if (!localByUrl.TryGetValue(image.Src, out var relativePath)) continue;
            var file = Path.Combine(imagesRoot, relativePath);
            if (!File.Exists(file)) continue;

            var pictureId = await InsertPicture(conn, tx, file, p.Name, $"{p.Sku}-{pictureOrder + 1}".ToLowerInvariant());
            await using (var cmd = new SqlCommand(
                "INSERT INTO Product_Picture_Mapping (PictureId, ProductId, DisplayOrder) VALUES (@pic,@prod,@ord)",
                conn, tx))
            {
                cmd.Parameters.AddWithValue("@pic", pictureId);
                cmd.Parameters.AddWithValue("@prod", productId);
                cmd.Parameters.AddWithValue("@ord", pictureOrder);
                await cmd.ExecuteNonQueryAsync();
            }
            if (pictureOrder == 0 && !brandPicture.ContainsKey(p.Brand)) brandPicture[p.Brand] = pictureId;
            pictureOrder++;
        }

        var specOrder = 0;
        foreach (var attr in p.Attributes)
        {
            if (!optionIds.TryGetValue((attr.Taxonomy, attr.Term), out var optionId)) continue;
            await using var cmd = new SqlCommand(
                "INSERT INTO Product_SpecificationAttribute_Mapping (ProductId, SpecificationAttributeOptionId, AttributeTypeId, AllowFiltering, ShowOnProductPage, DisplayOrder) VALUES (@prod,@opt,0,0,1,@ord)",
                conn, tx);
            cmd.Parameters.AddWithValue("@prod", productId);
            cmd.Parameters.AddWithValue("@opt", optionId);
            cmd.Parameters.AddWithValue("@ord", specOrder++);
            await cmd.ExecuteNonQueryAsync();
        }

        await tx.CommitAsync();
        imported++;
    }
    catch (Exception ex)
    {
        await tx.RollbackAsync();
        failed.Add((p.Id, ex.Message));
        Console.Error.WriteLine($"FAILED {p.Id} {p.Sku}: {ex.Message}");
    }

    if (imported % 25 == 0)
        Console.WriteLine($"  {index + 1}/{products.Count} processed, {imported} imported, {skipped} skipped, {failed.Count} failed.");
}

// Re-use the first product picture of each brand as its department/manufacturer picture.
foreach (var (brand, pictureId) in brandPicture)
{
    if (!manufacturerIds.TryGetValue(brand, out var mid)) continue;
    if (brandCategories.TryGetValue(brand, out var categoryId))
    {
        await using var cmd = new SqlCommand("UPDATE Category SET PictureId=@pic WHERE Id=@id", conn);
        cmd.Parameters.AddWithValue("@pic", pictureId);
        cmd.Parameters.AddWithValue("@id", categoryId);
        await cmd.ExecuteNonQueryAsync();
    }
    await using (var cmd = new SqlCommand("UPDATE Manufacturer SET PictureId=@pic WHERE Id=@id", conn))
    {
        cmd.Parameters.AddWithValue("@pic", pictureId);
        cmd.Parameters.AddWithValue("@id", mid);
        await cmd.ExecuteNonQueryAsync();
    }
}

Console.WriteLine($"Done. imported={imported} skipped={skipped} failed={failed.Count}.");
if (failed.Count > 0)
{
    Console.WriteLine("Failures:");
    foreach (var f in failed) Console.WriteLine($"  {f.Id}: {f.Message}");
    return 3;
}
return 0;

// ── helpers ──────────────────────────────────────────────────────────────

static async Task<int> InsertProduct(SqlConnection conn, SqlTransaction tx, ProductRow p)
{
    const string sql = @"
INSERT INTO Product (
    Name, MetaTitle, MetaDescription, Sku, ShortDescription, FullDescription, AdminComment,
    ProductTypeId, ParentGroupedProductId, VisibleIndividually, ProductTemplateId, VendorId, ShowOnHomepage,
    AllowCustomerReviews, ApprovedRatingSum, NotApprovedRatingSum, ApprovedTotalReviews, NotApprovedTotalReviews,
    SubjectToAcl, LimitedToStores, IsGiftCard, GiftCardTypeId,
    RequireOtherProducts, AutomaticallyAddRequiredProducts, IsDownload, DownloadId, UnlimitedDownloads,
    MaxNumberOfDownloads, DownloadActivationTypeId, HasSampleDownload, SampleDownloadId, HasUserAgreement,
    IsRecurring, RecurringCycleLength, RecurringCyclePeriodId, RecurringTotalCycles,
    IsRental, RentalPriceLength, RentalPricePeriodId,
    IsShipEnabled, IsFreeShipping, ShipSeparately, AdditionalShippingCharge, DeliveryDateId,
    IsTaxExempt, TaxCategoryId, ManageInventoryMethodId, ProductAvailabilityRangeId, UseMultipleWarehouses,
    WarehouseId, StockQuantity, DisplayStockAvailability, DisplayStockQuantity, MinStockQuantity,
    LowStockActivityId, NotifyAdminForQuantityBelow, BackorderModeId, AllowBackInStockSubscriptions,
    OrderMinimumQuantity, OrderMaximumQuantity, AllowAddingOnlyExistingAttributeCombinations,
    DisplayAttributeCombinationImagesOnly, NotReturnable, DisableBuyButton, DisableWishlistButton,
    AvailableForPreOrder, CallForPrice, Price, OldPrice, ProductCost, CustomerEntersPrice,
    MinimumCustomerEnteredPrice, MaximumCustomerEnteredPrice, BasepriceEnabled, BasepriceAmount,
    BasepriceUnitId, BasepriceBaseAmount, BasepriceBaseUnitId, MarkAsNew, Weight, Length, Width, Height,
    DisplayOrder, Published, Deleted, CreatedOnUtc, UpdatedOnUtc, AgeVerification, MinimumAgeToPurchase
) OUTPUT INSERTED.Id VALUES (
    @name, @metaTitle, @metaDescription, @sku, @short, @full, @admin,
    5, 0, 1, 1, 0, 0,
    1, 0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 0, 0,
    0, 0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0,
    1, 0, 0, 0, 0,
    0, 4, 1, 0, 0,
    0, @stock, 1, 0, 0,
    0, 1, 0, 1,
    1, 10000, 0,
    0, 0, 0, 0,
    0, 0, @price, @oldPrice, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 1, 0, GETUTCDATE(), GETUTCDATE(), 0, 0
)";
    await using var cmd = new SqlCommand(sql, conn, tx);
    cmd.Parameters.AddWithValue("@name", p.Name);
    cmd.Parameters.AddWithValue("@metaTitle", Truncate(p.Name, 400));
    cmd.Parameters.AddWithValue("@metaDescription", Truncate(p.ShortText, 400));
    cmd.Parameters.AddWithValue("@sku", p.Sku);
    cmd.Parameters.AddWithValue("@short", p.ShortDescription);
    cmd.Parameters.AddWithValue("@full", p.FullDescription);
    cmd.Parameters.AddWithValue("@admin", $"Imported from approved catalog source {p.Id}.");
    cmd.Parameters.AddWithValue("@stock", p.InStock ? 10 : 0);
    cmd.Parameters.AddWithValue("@price", p.Price);
    cmd.Parameters.AddWithValue("@oldPrice", p.OldPrice);
    return Convert.ToInt32(await cmd.ExecuteScalarAsync(), CultureInfo.InvariantCulture);
}

static async Task<int> InsertPicture(SqlConnection conn, SqlTransaction tx, string file, string alt, string seoName)
{
    var bytes = await File.ReadAllBytesAsync(file);
    var mime = Path.GetExtension(file).ToLowerInvariant() switch
    {
        ".png" => "image/png",
        ".webp" => "image/webp",
        ".gif" => "image/gif",
        _ => "image/jpeg",
    };

    int pictureId;
    await using (var cmd = new SqlCommand(
        "INSERT INTO Picture (MimeType, SeoFilename, AltAttribute, TitleAttribute, IsNew) OUTPUT INSERTED.Id VALUES (@mime,@seo,@alt,@alt,0)",
        conn, tx))
    {
        cmd.Parameters.AddWithValue("@mime", mime);
        cmd.Parameters.AddWithValue("@seo", Truncate(seoName, 200));
        cmd.Parameters.AddWithValue("@alt", Truncate(alt, 500));
        pictureId = Convert.ToInt32(await cmd.ExecuteScalarAsync(), CultureInfo.InvariantCulture);
    }

    await using (var cmd = new SqlCommand("INSERT INTO PictureBinary (PictureId, BinaryData) VALUES (@id,@data)", conn, tx))
    {
        cmd.Parameters.AddWithValue("@id", pictureId);
        cmd.Parameters.Add("@data", SqlDbType.VarBinary, -1).Value = bytes;
        await cmd.ExecuteNonQueryAsync();
    }

    return pictureId;
}

static void InsertMapping(SqlConnection conn, SqlTransaction tx, string table, string column, int leftId, int productId)
{
    using var cmd = new SqlCommand(
        $"INSERT INTO {table} ({column}, ProductId, IsFeaturedProduct, DisplayOrder) VALUES (@left,@prod,0,0)", conn, tx);
    cmd.Parameters.AddWithValue("@left", leftId);
    cmd.Parameters.AddWithValue("@prod", productId);
    cmd.ExecuteNonQuery();
}

static async Task InsertUrlRecord(SqlConnection conn, SqlTransaction tx, string entity, int entityId, string slug, string fallback)
{
    slug = string.IsNullOrWhiteSpace(slug) ? fallback : Truncate(slug.Trim(), 400);
    var existing = await ScalarInt(conn, tx, "SELECT COUNT(*) FROM UrlRecord WHERE Slug=@s", ("@s", slug));
    if (existing > 0) slug = Truncate($"{slug}-{entity.ToLowerInvariant()}-{entityId}", 400);

    await using var cmd = new SqlCommand(
        "INSERT INTO UrlRecord (EntityName, Slug, EntityId, IsActive, LanguageId) VALUES (@e,@s,@id,1,0)", conn, tx);
    cmd.Parameters.AddWithValue("@e", entity);
    cmd.Parameters.AddWithValue("@s", slug);
    cmd.Parameters.AddWithValue("@id", entityId);
    await cmd.ExecuteNonQueryAsync();
}

static int GetOrCreateCategory(SqlConnection conn, SqlTransaction tx, string name, int parentId, string slug, int order)
{
    using (var find = new SqlCommand("SELECT TOP 1 Id FROM Category WHERE Name=@n AND ParentCategoryId=@p", conn, tx))
    {
        find.Parameters.AddWithValue("@n", name);
        find.Parameters.AddWithValue("@p", parentId);
        var found = find.ExecuteScalar();
        if (found is not null and not DBNull) return Convert.ToInt32(found, CultureInfo.InvariantCulture);
    }

    using var cmd = new SqlCommand(@"
INSERT INTO Category (Name, CategoryTemplateId, ParentCategoryId, PictureId, PageSize, AllowCustomersToSelectPageSize,
    PageSizeOptions, ShowOnHomepage, SubjectToAcl, LimitedToStores, Published, Deleted, DisplayOrder,
    CreatedOnUtc, UpdatedOnUtc, PriceRangeFiltering, PriceFrom, PriceTo, ManuallyPriceRange, RestrictFromVendors)
OUTPUT INSERTED.Id VALUES (@n,1,@p,0,12,1,'6,9,12',0,0,0,1,0,@o,GETUTCDATE(),GETUTCDATE(),0,0,0,0,0)", conn, tx);
    cmd.Parameters.AddWithValue("@n", name);
    cmd.Parameters.AddWithValue("@p", parentId);
    cmd.Parameters.AddWithValue("@o", order);
    var id = Convert.ToInt32(cmd.ExecuteScalar(), CultureInfo.InvariantCulture);
    InsertUrlRecordSync(conn, tx, "Category", id, slug, $"category-{id}");
    return id;
}

static int GetOrCreateManufacturer(SqlConnection conn, SqlTransaction tx, string name, string slug, int order)
{
    using (var find = new SqlCommand("SELECT TOP 1 Id FROM Manufacturer WHERE Name=@n", conn, tx))
    {
        find.Parameters.AddWithValue("@n", name);
        var found = find.ExecuteScalar();
        if (found is not null and not DBNull) return Convert.ToInt32(found, CultureInfo.InvariantCulture);
    }

    using var cmd = new SqlCommand(@"
INSERT INTO Manufacturer (Name, ManufacturerTemplateId, PictureId, PageSize, AllowCustomersToSelectPageSize,
    PageSizeOptions, SubjectToAcl, LimitedToStores, Published, Deleted, DisplayOrder, CreatedOnUtc, UpdatedOnUtc,
    PriceRangeFiltering, PriceFrom, PriceTo, ManuallyPriceRange)
OUTPUT INSERTED.Id VALUES (@n,1,0,12,1,'6,9,12',0,0,1,0,@o,GETUTCDATE(),GETUTCDATE(),0,0,0,0)", conn, tx);
    cmd.Parameters.AddWithValue("@n", name);
    cmd.Parameters.AddWithValue("@o", order);
    var id = Convert.ToInt32(cmd.ExecuteScalar(), CultureInfo.InvariantCulture);
    InsertUrlRecordSync(conn, tx, "Manufacturer", id, slug, $"manufacturer-{id}");
    return id;
}

static int GetOrCreateSpecificationAttribute(SqlConnection conn, SqlTransaction tx, string name)
{
    using (var find = new SqlCommand("SELECT TOP 1 Id FROM SpecificationAttribute WHERE Name=@n", conn, tx))
    {
        find.Parameters.AddWithValue("@n", name);
        var found = find.ExecuteScalar();
        if (found is not null and not DBNull) return Convert.ToInt32(found, CultureInfo.InvariantCulture);
    }

    using var cmd = new SqlCommand("INSERT INTO SpecificationAttribute (Name, DisplayOrder) OUTPUT INSERTED.Id VALUES (@n,0)", conn, tx);
    cmd.Parameters.AddWithValue("@n", name);
    return Convert.ToInt32(cmd.ExecuteScalar(), CultureInfo.InvariantCulture);
}

static int GetOrCreateSpecificationOption(SqlConnection conn, SqlTransaction tx, int specId, string name)
{
    using (var find = new SqlCommand("SELECT TOP 1 Id FROM SpecificationAttributeOption WHERE SpecificationAttributeId=@s AND Name=@n", conn, tx))
    {
        find.Parameters.AddWithValue("@s", specId);
        find.Parameters.AddWithValue("@n", name);
        var found = find.ExecuteScalar();
        if (found is not null and not DBNull) return Convert.ToInt32(found, CultureInfo.InvariantCulture);
    }

    using var cmd = new SqlCommand("INSERT INTO SpecificationAttributeOption (Name, SpecificationAttributeId, DisplayOrder) OUTPUT INSERTED.Id VALUES (@n,@s,0)", conn, tx);
    cmd.Parameters.AddWithValue("@n", name);
    cmd.Parameters.AddWithValue("@s", specId);
    return Convert.ToInt32(cmd.ExecuteScalar(), CultureInfo.InvariantCulture);
}

static void InsertUrlRecordSync(SqlConnection conn, SqlTransaction tx, string entity, int entityId, string slug, string fallback)
{
    slug = string.IsNullOrWhiteSpace(slug) ? fallback : Truncate(slug.Trim(), 400);
    using (var check = new SqlCommand("SELECT COUNT(*) FROM UrlRecord WHERE Slug=@s", conn, tx))
    {
        check.Parameters.AddWithValue("@s", slug);
        if (Convert.ToInt32(check.ExecuteScalar(), CultureInfo.InvariantCulture) > 0)
            slug = Truncate($"{slug}-{entity.ToLowerInvariant()}-{entityId}", 400);
    }
    using var cmd = new SqlCommand(
        "INSERT INTO UrlRecord (EntityName, Slug, EntityId, IsActive, LanguageId) VALUES (@e,@s,@id,1,0)", conn, tx);
    cmd.Parameters.AddWithValue("@e", entity);
    cmd.Parameters.AddWithValue("@s", slug);
    cmd.Parameters.AddWithValue("@id", entityId);
    cmd.ExecuteNonQuery();
}

static async Task<int> ScalarInt(SqlConnection conn, SqlTransaction? tx, string sql, params (string Name, object Value)[] ps)
{
    await using var cmd = new SqlCommand(sql, conn, tx);
    foreach (var (name, value) in ps) cmd.Parameters.AddWithValue(name, value);
    var result = await cmd.ExecuteScalarAsync();
    return result is null or DBNull ? 0 : Convert.ToInt32(result, CultureInfo.InvariantCulture);
}

static Dictionary<string, string> LoadManifest(string path)
{
    var map = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    var rows = ParseCsv(File.ReadAllText(path));
    if (rows.Count == 0) return map;
    var header = rows[0];
    var urlIndex = Array.FindIndex(header, h => h.Trim().Equals("image_url", StringComparison.OrdinalIgnoreCase));
    var pathIndex = Array.FindIndex(header, h => h.Trim().Equals("local_path", StringComparison.OrdinalIgnoreCase));
    if (urlIndex < 0 || pathIndex < 0) throw new InvalidOperationException("Manifest header missing image_url/local_path.");
    foreach (var row in rows.Skip(1))
    {
        if (row.Length <= Math.Max(urlIndex, pathIndex)) continue;
        var url = row[urlIndex].Trim();
        var local = row[pathIndex].Trim();
        if (url.Length > 0 && local.Length > 0) map[url] = local;
    }
    return map;
}

static List<ProductRow> LoadProducts(string path)
{
    using var doc = JsonDocument.Parse(File.ReadAllText(path));
    var list = new List<ProductRow>();
    foreach (var e in doc.RootElement.EnumerateArray())
    {
        var prices = e.GetProperty("prices");
        var price = ParseDecimal(prices.GetProperty("price").GetString());
        var regular = ParseDecimal(prices.TryGetProperty("regular_price", out var rp) ? rp.GetString() : null);
        var attrs = e.GetProperty("attributes").EnumerateArray()
            .Select(a => new AttrRow(
                a.GetProperty("name").GetString() ?? "",
                a.GetProperty("taxonomy").GetString() ?? "",
                a.GetProperty("terms").EnumerateArray().Select(t => t.GetProperty("name").GetString() ?? "").FirstOrDefault() ?? ""))
            .Where(a => a.Taxonomy.Length > 0 && a.Term.Length > 0)
            .ToList();
        var images = e.GetProperty("images").EnumerateArray()
            .Select(i => new ImageRow(i.GetProperty("src").GetString() ?? ""))
            .Where(i => i.Src.Length > 0).ToList();
        var name = e.GetProperty("name").GetString() ?? "";
        var brandRaw = e.GetProperty("brands").EnumerateArray().Select(b => b.GetProperty("name").GetString() ?? "").FirstOrDefault() ?? "";
        var brand = CanonicalBrand(brandRaw);
        var facts = attrs.Select(a => $"{a.Name}: {a.Term}").ToList();
        var shortText = facts.Count > 0 ? $"{brand} · {string.Join(" · ", facts.Take(3))}" : brand;
        var shortHtml = $"<p>{WebUtility.HtmlEncode(shortText)}</p>";
        var fullHtml = new StringBuilder();
        fullHtml.Append("<p>").Append(WebUtility.HtmlEncode(name)).Append("</p>");
        if (facts.Count > 0)
        {
            fullHtml.Append("<ul>");
            foreach (var fact in facts) fullHtml.Append("<li>").Append(WebUtility.HtmlEncode(fact)).Append("</li>");
            fullHtml.Append("</ul>");
        }

        list.Add(new ProductRow(
            e.GetProperty("id").GetInt32(),
            name,
            e.GetProperty("slug").GetString() ?? "",
            e.GetProperty("sku").GetString() ?? "",
            brand,
            price,
            regular > price ? regular : 0m,
            e.GetProperty("is_in_stock").GetBoolean(),
            attrs,
            images,
            shortText,
            shortHtml,
            fullHtml.ToString()));
    }
    return list;
}

static decimal ParseDecimal(string? value)
    => decimal.TryParse(value, NumberStyles.Any, CultureInfo.InvariantCulture, out var d) ? d : 0m;

static string CanonicalBrand(string raw)
{
    var b = raw.Trim();
    if (b.Equals("omega", StringComparison.OrdinalIgnoreCase)) return "Omega";
    if (b.Equals("rolex", StringComparison.OrdinalIgnoreCase)) return "Rolex";
    if (b.Equals("cartier", StringComparison.OrdinalIgnoreCase)) return "Cartier";
    if (b.Equals("patek philippe", StringComparison.OrdinalIgnoreCase)) return "Patek Philippe";
    return b;
}

static string Slug(string value)
{
    var sb = new StringBuilder();
    foreach (var c in value.ToLowerInvariant())
    {
        if (char.IsLetterOrDigit(c)) sb.Append(c);
        else if (sb.Length > 0 && sb[^1] != '-') sb.Append('-');
    }
    return sb.ToString().Trim('-');
}

static string Truncate(string value, int max)
    => value.Length <= max ? value : value[..max];

static List<string[]> ParseCsv(string text)
{
    var rows = new List<string[]>();
    var fields = new List<string>();
    var sb = new StringBuilder();
    var inQuotes = false;
    for (var i = 0; i < text.Length; i++)
    {
        var c = text[i];
        if (inQuotes)
        {
            if (c == '"')
            {
                if (i + 1 < text.Length && text[i + 1] == '"') { sb.Append('"'); i++; }
                else inQuotes = false;
            }
            else sb.Append(c);
        }
        else
        {
            if (c == '"') inQuotes = true;
            else if (c == ',') { fields.Add(sb.ToString()); sb.Clear(); }
            else if (c == '\n') { fields.Add(sb.ToString()); rows.Add(fields.ToArray()); fields.Clear(); sb.Clear(); }
            else if (c != '\r') sb.Append(c);
        }
    }
    if (sb.Length > 0 || fields.Count > 0) { fields.Add(sb.ToString()); rows.Add(fields.ToArray()); }
    if (rows.Count > 0 && rows[0].Length > 0) rows[0][0] = rows[0][0].TrimStart('﻿');
    return rows;
}

sealed record AttrRow(string Name, string Taxonomy, string Term);
sealed record ImageRow(string Src);
sealed record ProductRow(
    int Id, string Name, string Slug, string Sku, string Brand,
    decimal Price, decimal OldPrice, bool InStock,
    List<AttrRow> Attributes, List<ImageRow> Images,
    string ShortText, string ShortDescription, string FullDescription);

sealed class StringTupleComparer : IEqualityComparer<(string Taxonomy, string Term)>
{
    public static readonly StringTupleComparer Instance = new();
    public bool Equals((string Taxonomy, string Term) x, (string Taxonomy, string Term) y)
        => string.Equals(x.Taxonomy, y.Taxonomy, StringComparison.OrdinalIgnoreCase)
           && string.Equals(x.Term, y.Term, StringComparison.OrdinalIgnoreCase);
    public int GetHashCode((string Taxonomy, string Term) obj)
        => HashCode.Combine(obj.Taxonomy.ToLowerInvariant(), obj.Term.ToLowerInvariant());
}
