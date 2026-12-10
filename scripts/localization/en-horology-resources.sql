-- English (en-US, LanguageId = 1) strings for the theme's own resource keys.
--
-- The theme's copy goes through @T("Horology.*") so it is editable in
-- Admin -> Languages. That means EVERY language the store publishes needs those
-- keys -- not just Arabic. Without this, the English storefront renders the raw
-- key (nop has no fallback).
--
-- Generated from the same source as the Arabic pack, so the two cannot drift.
-- Idempotent: matches keys case-insensitively, updates in place, inserts only
-- what is missing.
--
-- Run:  sqlcmd -S <host> -U sa -P <pw> -C -d nopcommerce -i en-horology-resources.sql
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID('tempdb..#pack') IS NOT NULL DROP TABLE #pack;
CREATE TABLE #pack (
    ResourceName  nvarchar(400) COLLATE SQL_Latin1_General_CP1_CI_AS,
    ResourceValue nvarchar(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS
);

INSERT INTO #pack (ResourceName, ResourceValue) VALUES
  (N'horology.account.alreadyaclient',N'Already a client?'),
  (N'horology.account.anaccount',N'An account,'),
  (N'horology.account.clientaccess',N'Client access'),
  (N'horology.account.clientregistration',N'Client registration'),
  (N'horology.account.firstwordonnewreleases',N'First word on new releases'),
  (N'horology.account.followyourorderskeepaprivatelistof',N'Follow your orders, keep a private list of objects and move through checkout without repeating what we already know.'),
  (N'horology.account.keptclose',N'kept close.'),
  (N'horology.account.newaccounts',N'New accounts'),
  (N'horology.account.orderhistoryanddispatchnotices',N'Order history and dispatch notices'),
  (N'horology.account.orderhistorydispatchnotes',N'Order history & dispatch notes'),
  (N'horology.account.privateliststhatkeepyourselections',N'Private lists that keep your selections'),
  (N'horology.account.quietlykept',N'quietly kept.'),
  (N'horology.account.registeronceandwerememberthe',N'Register once and we remember: the objects you set aside, the addresses you use and everything you have already chosen.'),
  (N'horology.account.returntotheshop',N'Return to the shop'),
  (N'horology.account.savedaddressesandprivatelists',N'Saved addresses and private lists'),
  (N'horology.account.savedaddressesforfastercheckout',N'Saved addresses for faster checkout'),
  (N'horology.account.theclientdesk',N'The client desk,'),
  (N'horology.catalog.archivesearch',N'Archive search'),
  (N'horology.catalog.clearall',N'Clear all'),
  (N'horology.catalog.curatedhighlights',N'Curated highlights'),
  (N'horology.catalog.departmentdescription',N'A considered selection from the {0} department, edited for material honesty and lasting use.'),
  (N'horology.catalog.everyobjectiscataloguedcheckedand',N'Every object is catalogued, checked and dispatched with care.'),
  (N'horology.catalog.filters',N'Filters'),
  (N'horology.catalog.horologystandard',N'Horology standard'),
  (N'horology.catalog.indexsummary.collections',N'{0} collections'),
  (N'horology.catalog.indexsummary.collections.one',N'{0} collection'),
  (N'horology.catalog.indexsummary.objects',N'{0} objects'),
  (N'horology.catalog.indexsummary.objects.one',N'{0} object'),
  (N'horology.catalog.refinetheedit',N'Refine the edit'),
  (N'horology.catalog.showresults',N'Show results'),
  (N'horology.catalog.thecatalogueindex',N'The catalogue index'),
  (N'horology.checkout.aconsideredtransaction',N'A considered transaction.'),
  (N'horology.checkout.addressdeliveryandpaymentare',N'Address, delivery and payment are handled in order. Your cart remains reserved while you complete the protocol.'),
  (N'horology.checkout.checkoutassistance',N'Checkout assistance'),
  (N'horology.checkout.clientdesk',N'Client desk'),
  (N'horology.checkout.paymentnotrequired',N'Payment is not required'),
  (N'horology.checkout.privacydata',N'Privacy & data'),
  (N'horology.checkout.protocolsettlement',N'Protocol · settlement'),
  (N'horology.checkout.shippingreturns',N'Shipping & returns'),
  (N'horology.checkout.thestoresverifiedcheckouthandles',N'The store''s verified checkout handles your details. If anything is unclear, the client desk is one message away.'),
  (N'horology.contact.clientdesk',N'Client desk'),
  (N'horology.contact.correspondencestayswiththedeskand',N'Correspondence stays with the desk and is never shared or resold.'),
  (N'horology.contact.heldinconfidence',N'Held in confidence'),
  (N'horology.contact.includeareferenceorcasenumberandwe',N'Include a reference or case number and we will pull the file before replying.'),
  (N'horology.contact.oneworkingday',N'One working day'),
  (N'horology.contact.referenceswelcome',N'References welcome'),
  (N'horology.contact.repliesleavethedeskwithinone',N'Replies leave the desk within one working day, Monday to Friday.'),
  (N'horology.contact.writetothehouseaboutareferencea',N'Write to the house about a reference, a service or an object you are looking for. Every message is read by a person, and answered in the order it arrived.'),
  (N'horology.footer.aworkingindexofmechanicalwatches',N'A working index of mechanical watches: references, movements and provenance, filed by hand and kept in order.'),
  (N'horology.footer.fromthecabinet',N'From the cabinet'),
  (N'horology.footer.horology',N'Horology'),
  (N'horology.footer.newfilingsworkshopnotes',N'New filings & workshop notes.'),
  (N'horology.footer.occasionalcorrespondenceonrecent',N'Occasional correspondence on recent acquisitions, movement studies and the references behind the index. No noise.'),
  (N'horology.footer.poweredby',N'Powered by'),
  (N'horology.header.clientdesk',N'Client desk'),
  (N'horology.header.curatedreferencesmeasuredtime',N'Curated references & measured time'),
  (N'horology.header.esctoclose',N'Esc to close'),
  (N'horology.header.searchtheindex',N'Search the index'),
  (N'horology.header.themetoggle',N'Theme'),
  (N'horology.header.themetogglehint',N'Switch between light and dark'),
  (N'horology.home.andarealpersonanswers',N'and a real person answers.'),
  (N'horology.home.ashortpullfromthecabinetreferences',N'A short pull from the cabinet — references chosen to sit together, each with its movement, case size and condition printed on the card.'),
  (N'horology.home.askeletonchronographrestingona',N'A skeleton chronograph resting on a watchmaker''s bench'),
  (N'horology.home.awatchisonlyasgoodaswhatcanbe',N'A watch is only as good as what can be verified. We record the reference, the movement, the case measurement and the condition, and we leave the speculation off the card. What is not known is marked unknown.'),
  (N'horology.home.aworkingindexofmechanicalwatches',N'A working index of mechanical watches — references, movements, case sizes and condition, each one recorded on its own card and kept in order.'),
  (N'horology.home.benchnoteno01',N'Bench note no. 01'),
  (N'horology.home.browsethecollection',N'Browse the collection'),
  (N'horology.home.cartaccountandcheckoutrunon',N'Cart, account and checkout run on nopCommerce''s verified flows.'),
  (N'horology.home.catalogue',N'Catalogue'),
  (N'horology.home.catalogue2',N'Catalogue'),
  (N'horology.home.clientdesk',N'Client desk'),
  (N'horology.home.clientfavourites',N'Client favourites · 02'),
  (N'horology.home.conditionstated',N'Condition stated'),
  (N'horology.home.consequence',N'consequence.'),
  (N'horology.home.departmentarchive',N'Department archive'),
  (N'horology.home.everyreferenceisrecordedwithits',N'Every reference is recorded with its source, movement and condition.'),
  (N'horology.home.filings',N'filings.'),
  (N'horology.home.horologyassurances',N'Horology assurances'),
  (N'horology.home.horologyservices',N'Horology services'),
  (N'horology.home.howwefile',N'How we file'),
  (N'horology.home.index',N'index.'),
  (N'horology.home.indexcardno01',N'Index card · No. 01'),
  (N'horology.home.indrawers',N'in drawers.'),
  (N'horology.home.keptonfile',N'kept on file.'),
  (N'horology.home.measuredtime',N'Measured time,'),
  (N'horology.home.movementcase',N'Movement & case'),
  (N'horology.home.movementdocumented',N'Movement documented'),
  (N'horology.home.nextreference',N'Next reference'),
  (N'horology.home.opendrawer',N'Open drawer'),
  (N'horology.home.openthecatalogue',N'Open the catalogue'),
  (N'horology.home.opentheindex',N'Open the index'),
  (N'horology.home.otherdrawers',N'Other drawers'),
  (N'horology.home.permanentcollection',N'Permanent collection · 01'),
  (N'horology.home.previousreference',N'Previous reference'),
  (N'horology.home.provenanceonfile',N'Provenance on file'),
  (N'horology.home.recent',N'Recent'),
  (N'horology.home.recentfilings',N'Recent filings'),
  (N'horology.home.recordsof',N'Records of'),
  (N'horology.home.referencedrawers',N'reference drawers'),
  (N'horology.home.referencedrawers2',N'Reference drawers');

INSERT INTO #pack (ResourceName, ResourceValue) VALUES
  (N'horology.home.referencefirst',N'Reference first'),
  (N'horology.home.securecheckout',N'Secure checkout'),
  (N'horology.home.securesettlement',N'Secure settlement'),
  (N'horology.home.seethefullindex',N'See the full index'),
  (N'horology.home.thecabinet',N'The cabinet'),
  (N'horology.home.thecabinetholdsmorethanoneshelfthe',N'The cabinet holds more than one shelf. The other drawers keep the same standard — plainly described, filed the same way.'),
  (N'horology.home.thecollection',N'The collection,'),
  (N'horology.home.thecurrentfiling',N'The current filing'),
  (N'horology.home.thedrawers',N'The drawers'),
  (N'horology.home.thewider',N'The wider'),
  (N'horology.home.viewtheedit',N'View the edit'),
  (N'horology.home.watchmakeratbench',N'A watchmaker working at the bench'),
  (N'horology.home.writetotheclientdesk',N'Write to the client desk'),
  (N'horology.product.clientcare',N'Client care'),
  (N'horology.product.mpn',N'MPN'),
  (N'horology.product.objectstudy',N'Object study'),
  (N'horology.product.securecheckout',N'Secure checkout'),
  (N'horology.product.selectuptofourpiecesfromthecatalog',N'Select up to four pieces from the catalog to weigh their calibre, case dimensions and finish side by side.'),
  (N'horology.product.shippingandreturns',N'Shipping & returns'),
  (N'horology.product.sidebyside',N'Side by side'),
  (N'horology.product.thedossier',N'The dossier'),
  (N'horology.product.thereference',N'The reference'),
  (N'horology.product.views',N'{0} views'),
  (N'horology.product.views.one',N'{0} view'),
  (N'horology.wishlist.aselectionsharedfromthecatalogue',N'A selection shared from the catalogue. Add an object to your own cart, or start a list of your own.'),
  (N'horology.wishlist.asharedselection',N'A shared selection'),
  (N'horology.wishlist.keeptheobjectsyouareconsidering',N'Keep the objects you are considering here. They will wait, quietly, while you decide.'),
  (N'horology.wishlist.objectssetasidewhileyouconsider',N'Objects set aside while you consider them. Prices, quantities and notes stay here until you are ready.'),
  (N'horology.wishlist.theprivatelist',N'The private list');


-- nop's importer stores keys lowercased (LoadLocaleResourcesFromStream calls
-- name.ToLowerInvariant()) and GetResourceAsync lowercases the lookup key. Match
-- that, so this pack does not depend on the database collation being
-- case-insensitive. Binary collation is used for the comparison because the
-- database collation is case-insensitive and would otherwise match nothing.
UPDATE l
   SET l.ResourceName = LOWER(l.ResourceName) COLLATE SQL_Latin1_General_CP1_CI_AS
  FROM LocaleStringResource l
  JOIN #pack p ON l.ResourceName = p.ResourceName
 WHERE l.LanguageId = 1
   AND l.ResourceName COLLATE Latin1_General_BIN
       <> LOWER(l.ResourceName) COLLATE Latin1_General_BIN;

UPDATE l
   SET l.ResourceValue = p.ResourceValue
  FROM LocaleStringResource l
  JOIN #pack p ON l.ResourceName = p.ResourceName
 WHERE l.LanguageId = 1;

INSERT INTO LocaleStringResource (ResourceName, ResourceValue, LanguageId)
SELECT p.ResourceName, p.ResourceValue, 1
  FROM #pack p
 WHERE NOT EXISTS (
        SELECT 1 FROM LocaleStringResource l
         WHERE l.LanguageId = 1 AND l.ResourceName = p.ResourceName
       );

SELECT COUNT(*) AS [en_horology_resources]
  FROM LocaleStringResource
 WHERE LanguageId = 1 AND ResourceName LIKE 'horology.%';

DROP TABLE #pack;
COMMIT;
