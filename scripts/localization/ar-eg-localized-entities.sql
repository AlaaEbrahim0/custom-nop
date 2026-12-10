-- Arabic (ar-EG, LanguageId = 2) localization of nopCommerce *entities*.
--
-- Locale string resources live in App_Data/Localization/ar-EG.nopres.xml and are
-- imported through the admin language-pack import. Everything in this file is a
-- LocalizedProperty row instead: names/titles/bodies of records the admin edits
-- (categories, countries, topics, menus, ...), which nop resolves through
-- ILocalizedEntity rather than through the resource table.
--
-- Idempotent: each block deletes the Arabic rows for its group and re-inserts
-- them, and rows are matched to entities by their natural key (Name/Title) rather
-- than by Id, so this is safe to re-run on any install of this catalog.
--
-- Run:  sqlcmd -S <host> -U sa -P <pw> -C -d nopcommerce -i ar-eg-localized-entities.sql
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;


-- ===== cat.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup='Category';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Category','Name',N'المجموعة',2,Id FROM Category WHERE Name='The Collection';


-- ===== menu.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup IN ('MenuItem','Menu');
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'الصفحة الرئيسية',2,Id FROM MenuItem WHERE Title=N'Home page';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'المنتجات الجديدة',2,Id FROM MenuItem WHERE Title=N'New products';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'بحث',2,Id FROM MenuItem WHERE Title=N'Search';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'حسابي',2,Id FROM MenuItem WHERE Title=N'My account';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'المدونة',2,Id FROM MenuItem WHERE Title=N'Blog';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'اتصل بنا',2,Id FROM MenuItem WHERE Title=N'Contact us';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'خريطة الموقع',2,Id FROM MenuItem WHERE Title=N'Sitemap';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'الأخبار',2,Id FROM MenuItem WHERE Title=N'News';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'المنتجات التي شوهدت مؤخرًا',2,Id FROM MenuItem WHERE Title=N'Recently viewed products';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'قائمة المقارنة',2,Id FROM MenuItem WHERE Title=N'Compare products list';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'الطلبات',2,Id FROM MenuItem WHERE Title=N'Orders';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'العناوين',2,Id FROM MenuItem WHERE Title=N'Addresses';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'سلة التسوق',2,Id FROM MenuItem WHERE Title=N'Shopping cart';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'قائمة الرغبات',2,Id FROM MenuItem WHERE Title=N'Wishlist';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'MenuItem','Title',N'التقديم لحساب بائع',2,Id FROM MenuItem WHERE Title=N'Apply for vendor account';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Menu','Name',N'الفئات',2,Id FROM Menu WHERE Name=N'Categories';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Menu','Name',N'القائمة',2,Id FROM Menu WHERE Name=N'Menu';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Menu','Name',N'معلومات',2,Id FROM Menu WHERE Name=N'Information';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Menu','Name',N'خدمة العملاء',2,Id FROM Menu WHERE Name=N'Customer service';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Menu','Name',N'حسابي',2,Id FROM Menu WHERE Name=N'My account';


-- ===== cur.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup='Currency';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الجنيه المصري',2,Id FROM Currency WHERE Name=N'Egyptian Pound';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الدولار الأمريكي',2,Id FROM Currency WHERE Name=N'US Dollar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الدولار الأسترالي',2,Id FROM Currency WHERE Name=N'Australian Dollar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الجنيه الإسترليني',2,Id FROM Currency WHERE Name=N'British Pound';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الدولار الكندي',2,Id FROM Currency WHERE Name=N'Canadian Dollar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'اليوان الصيني',2,Id FROM Currency WHERE Name=N'Chinese Yuan Renminbi';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'اليورو',2,Id FROM Currency WHERE Name=N'Euro';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'دولار هونغ كونغ',2,Id FROM Currency WHERE Name=N'Hong Kong Dollar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الين الياباني',2,Id FROM Currency WHERE Name=N'Japanese Yen';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الروبل الروسي',2,Id FROM Currency WHERE Name=N'Russian Rouble';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الكرونة السويدية',2,Id FROM Currency WHERE Name=N'Swedish Krona';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Currency','Name',N'الروبية الهندية',2,Id FROM Currency WHERE Name=N'Indian Rupee';


-- ===== topics.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup='Topic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'من نحن',2,Id FROM Topic WHERE SystemName=N'AboutUs';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'شروط الاستخدام',2,Id FROM Topic WHERE SystemName=N'ConditionsOfUse';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'المنتديات',2,Id FROM Topic WHERE SystemName=N'ForumWelcomeMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'مرحبًا بكم في متجرنا',2,Id FROM Topic WHERE SystemName=N'HomepageText';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'حول تسجيل الدخول / إنشاء الحساب',2,Id FROM Topic WHERE SystemName=N'LoginRegistrationInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'إشعار الخصوصية',2,Id FROM Topic WHERE SystemName=N'PrivacyInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'الشحن والإرجاع',2,Id FROM Topic WHERE SystemName=N'ShippingInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Title',N'شروط الخدمة للبائعين',2,Id FROM Topic WHERE SystemName=N'VendorTermsOfService';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>هورولوجي دار ساعات، لا متجر أقسام. كل مرجع في الكتالوج يُفحص ويُصوَّر ويُسجَّل على بطاقته: الحركة، ومقاس العلبة، والحالة، ومصدره.</p><p>نحتفظ بمخزون صغير مدروس. وإذا لم تكن القطعة على المستوى المطلوب، لا تدخل الأدراج. وإن كنت تبحث عن قطعة بعينها، راسل المكتب وسنستدعي ملفها.</p>',2,Id FROM Topic WHERE SystemName=N'AboutUs';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>كل ساعة تبيعها هورولوجي موصوفة بأكبر دقة ممكنة. المراجع والحركة ومقاس العلبة والحالة مسجّلة على بطاقة كل قطعة، والصور تُظهر الساعة نفسها التي ستستلمها.</p><p>تصف ملاحظات الحالة التلف الناتج عن الاستخدام بصراحة؛ فالقطع العتيقة والمستعملة ليست جديدة وستظهر عليها علامات استخدام. وإن احتجت تفصيلًا غير موجود في الإعلان، اسأل قبل الشراء.</p>',2,Id FROM Topic WHERE SystemName=N'ConditionsOfUse';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>تجمع هورولوجي ما تحتاجه فقط لمعالجة الطلب: اسمك وعنوان التوصيل وبيانات التواصل وسجل الطلبات. تُعالَج بيانات بطاقة الدفع لدى مزوّد الدفع ولا تُخزَّن على هذا الموقع.</p><p>لا نبيع بيانات العملاء ولا نؤجرها ولا نشاركها. ويمكنك أن تطلب من المكتب تصدير بيانات حسابك أو حذفها في أي وقت.</p>',2,Id FROM Topic WHERE SystemName=N'PrivacyInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>تُشحن جميع الساعات مؤمَّنة بالكامل وتتطلب توقيعًا عند التسليم. ويتم الإرسال خلال يومي عمل من تأكيد الدفع.</p><p>وإذا لم تكن القطعة مطابقة للوصف، أرجعها غير مستعملة وفي تغليفها الأصلي خلال 14 يومًا من التسليم لاسترداد كامل المبلغ. تواصل مع المكتب قبل إرجاع أي شيء حتى نصدر المستندات الصحيحة.</p>',2,Id FROM Topic WHERE SystemName=N'ShippingInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>يحفظ الحساب سجل طلباتك وعناوينك المحفوظة وقائمة رغباتك في مكان واحد، ويجعل إتمام الطلب أسرع في المرة القادمة.</p><p>ويمكنك إتمام الطلب كضيف دون إنشاء حساب — وستصلك تأكيدات الطلب بالبريد الإلكتروني على أي حال.</p>',2,Id FROM Topic WHERE SystemName=N'LoginRegistrationInfo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>هورولوجي دار ساعات: فهرس عملي للساعات الميكانيكية، تُسجَّل كل قطعة على بطاقتها وتُحفظ بالترتيب.</p>',2,Id FROM Topic WHERE SystemName=N'HomepageText';


-- ===== topics2.sql =====
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Topic','Body',N'<p>إذا كنت تستفسر عن قطعة بعينها، أرفق رقم المرجع أو الملف وسنستدعي الملف قبل الرد. وللخدمة أو الترميم أو طلب البحث، أخبرنا بما تعرفه وسنتابع من هناك.</p>',2,Id FROM Topic WHERE SystemName='ContactUs' AND NOT EXISTS (SELECT 1 FROM LocalizedProperty l WHERE l.LanguageId=2 AND l.LocaleKeyGroup='Topic' AND l.LocaleKey='Body' AND l.EntityId=Topic.Id);


-- ===== store.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup='Store';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Store',N'DefaultTitle',N'هورولوجي — دار ساعات',2,Id FROM Store;
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Store',N'HomepageTitle',N'ساعات ميكانيكية دقيقة، مسجّلة في الملف',2,Id FROM Store;
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Store',N'HomepageDescription',N'فهرس عملي للساعات الميكانيكية: المراجع والحركات ومقاسات العلب والحالة، كل قطعة مسجّلة على بطاقتها.',2,Id FROM Store;
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Store',N'DefaultMetaDescription',N'فهرس عملي للساعات الميكانيكية: المراجع والحركات ومقاسات العلب والحالة، كل قطعة مسجّلة على بطاقتها.',2,Id FROM Store;


-- ===== geo.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup IN ('Country','StateProvince');
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أفغانستان',2,Id FROM Country WHERE Name=N'Afghanistan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر أولاند',2,Id FROM Country WHERE Name=N'Åland Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ألبانيا',2,Id FROM Country WHERE Name=N'Albania';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الجزائر',2,Id FROM Country WHERE Name=N'Algeria';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ساموا الأمريكية',2,Id FROM Country WHERE Name=N'American Samoa';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أندورا',2,Id FROM Country WHERE Name=N'Andorra';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أنغولا',2,Id FROM Country WHERE Name=N'Angola';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أنغويلا',2,Id FROM Country WHERE Name=N'Anguilla';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أنتاركتيكا',2,Id FROM Country WHERE Name=N'Antarctica';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أنتيغوا وبربودا',2,Id FROM Country WHERE Name=N'Antigua and Barbuda';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الأرجنتين',2,Id FROM Country WHERE Name=N'Argentina';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أرمينيا',2,Id FROM Country WHERE Name=N'Armenia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أروبا',2,Id FROM Country WHERE Name=N'Aruba';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أستراليا',2,Id FROM Country WHERE Name=N'Australia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'النمسا',2,Id FROM Country WHERE Name=N'Austria';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أذربيجان',2,Id FROM Country WHERE Name=N'Azerbaijan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الباهاما',2,Id FROM Country WHERE Name=N'Bahamas';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'البحرين',2,Id FROM Country WHERE Name=N'Bahrain';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بنغلاديش',2,Id FROM Country WHERE Name=N'Bangladesh';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بربادوس',2,Id FROM Country WHERE Name=N'Barbados';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بيلاروس',2,Id FROM Country WHERE Name=N'Belarus';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بلجيكا',2,Id FROM Country WHERE Name=N'Belgium';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بليز',2,Id FROM Country WHERE Name=N'Belize';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بنين',2,Id FROM Country WHERE Name=N'Benin';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'برمودا',2,Id FROM Country WHERE Name=N'Bermuda';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بوتان',2,Id FROM Country WHERE Name=N'Bhutan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بوليفيا (دولة بوليفيا المتعددة القوميات)',2,Id FROM Country WHERE Name=N'Bolivia (Plurinational State of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بونير وسينت أوستاتيوس وسابا',2,Id FROM Country WHERE Name=N'Bonaire, Sint Eustatius and Saba';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'البوسنة والهرسك',2,Id FROM Country WHERE Name=N'Bosnia and Herzegovina';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بوتسوانا',2,Id FROM Country WHERE Name=N'Botswana';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزيرة بوفيه',2,Id FROM Country WHERE Name=N'Bouvet Island';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'البرازيل',2,Id FROM Country WHERE Name=N'Brazil';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إقليم المحيط الهندي البريطاني',2,Id FROM Country WHERE Name=N'British Indian Ocean Territory';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بروناي دار السلام',2,Id FROM Country WHERE Name=N'Brunei Darussalam';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بلغاريا',2,Id FROM Country WHERE Name=N'Bulgaria';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بوركينا فاسو',2,Id FROM Country WHERE Name=N'Burkina Faso';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بوروندي',2,Id FROM Country WHERE Name=N'Burundi';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كابو فيردي',2,Id FROM Country WHERE Name=N'Cabo Verde';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كمبوديا',2,Id FROM Country WHERE Name=N'Cambodia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الكاميرون',2,Id FROM Country WHERE Name=N'Cameroon';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كندا',2,Id FROM Country WHERE Name=N'Canada';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر كايمان',2,Id FROM Country WHERE Name=N'Cayman Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جمهورية أفريقيا الوسطى',2,Id FROM Country WHERE Name=N'Central African Republic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تشاد',2,Id FROM Country WHERE Name=N'Chad';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تشيلي',2,Id FROM Country WHERE Name=N'Chile';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الصين',2,Id FROM Country WHERE Name=N'China';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزيرة كريسماس',2,Id FROM Country WHERE Name=N'Christmas Island';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر كوكوس (كيلينغ)',2,Id FROM Country WHERE Name=N'Cocos (Keeling) Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كولومبيا',2,Id FROM Country WHERE Name=N'Colombia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر القمر',2,Id FROM Country WHERE Name=N'Comoros';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الكونغو',2,Id FROM Country WHERE Name=N'Congo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الكونغو (جمهورية الكونغو الديمقراطية)',2,Id FROM Country WHERE Name=N'Congo (Democratic Republic of the)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر كوك',2,Id FROM Country WHERE Name=N'Cook Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوستاريكا',2,Id FROM Country WHERE Name=N'Costa Rica';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوت ديفوار',2,Id FROM Country WHERE Name=N'Côte d''Ivoire';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كرواتيا',2,Id FROM Country WHERE Name=N'Croatia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوبا',2,Id FROM Country WHERE Name=N'Cuba';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوراساو',2,Id FROM Country WHERE Name=N'Curaçao';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'قبرص',2,Id FROM Country WHERE Name=N'Cyprus';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'التشيك',2,Id FROM Country WHERE Name=N'Czechia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الدنمارك',2,Id FROM Country WHERE Name=N'Denmark';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جيبوتي',2,Id FROM Country WHERE Name=N'Djibouti';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'دومينيكا',2,Id FROM Country WHERE Name=N'Dominica';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جمهورية الدومينيكان',2,Id FROM Country WHERE Name=N'Dominican Republic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الإكوادور',2,Id FROM Country WHERE Name=N'Ecuador';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مصر',2,Id FROM Country WHERE Name=N'Egypt';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'السلفادور',2,Id FROM Country WHERE Name=N'El Salvador';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غينيا الاستوائية',2,Id FROM Country WHERE Name=N'Equatorial Guinea';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إريتريا',2,Id FROM Country WHERE Name=N'Eritrea';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إستونيا',2,Id FROM Country WHERE Name=N'Estonia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إسواتيني',2,Id FROM Country WHERE Name=N'Eswatini';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إثيوبيا',2,Id FROM Country WHERE Name=N'Ethiopia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر فوكلاند (مالفيناس)',2,Id FROM Country WHERE Name=N'Falkland Islands (Malvinas)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر فارو',2,Id FROM Country WHERE Name=N'Faroe Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فيجي',2,Id FROM Country WHERE Name=N'Fiji';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فنلندا',2,Id FROM Country WHERE Name=N'Finland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فرنسا',2,Id FROM Country WHERE Name=N'France';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غيانا الفرنسية',2,Id FROM Country WHERE Name=N'French Guiana';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بولينيزيا الفرنسية',2,Id FROM Country WHERE Name=N'French Polynesia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الأقاليم الجنوبية الفرنسية',2,Id FROM Country WHERE Name=N'French Southern Territories';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الغابون',2,Id FROM Country WHERE Name=N'Gabon';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غامبيا',2,Id FROM Country WHERE Name=N'Gambia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جورجيا',2,Id FROM Country WHERE Name=N'Georgia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ألمانيا',2,Id FROM Country WHERE Name=N'Germany';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غانا',2,Id FROM Country WHERE Name=N'Ghana';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جبل طارق',2,Id FROM Country WHERE Name=N'Gibraltar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'اليونان',2,Id FROM Country WHERE Name=N'Greece';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غرينلاند',2,Id FROM Country WHERE Name=N'Greenland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غرينادا',2,Id FROM Country WHERE Name=N'Grenada';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غوادلوب',2,Id FROM Country WHERE Name=N'Guadeloupe';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غوام',2,Id FROM Country WHERE Name=N'Guam';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غواتيمالا',2,Id FROM Country WHERE Name=N'Guatemala';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غيرنزي',2,Id FROM Country WHERE Name=N'Guernsey';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غينيا',2,Id FROM Country WHERE Name=N'Guinea';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غينيا بيساو',2,Id FROM Country WHERE Name=N'Guinea-Bissau';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'غيانا',2,Id FROM Country WHERE Name=N'Guyana';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'هايتي',2,Id FROM Country WHERE Name=N'Haiti';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزيرة هيرد وجزر ماكدونالد',2,Id FROM Country WHERE Name=N'Heard Island and McDonald Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الكرسي الرسولي',2,Id FROM Country WHERE Name=N'Holy See';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'هندوراس',2,Id FROM Country WHERE Name=N'Honduras';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'هونغ كونغ',2,Id FROM Country WHERE Name=N'Hong Kong';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'هنغاريا',2,Id FROM Country WHERE Name=N'Hungary';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'آيسلندا',2,Id FROM Country WHERE Name=N'Iceland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الهند',2,Id FROM Country WHERE Name=N'India';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إندونيسيا',2,Id FROM Country WHERE Name=N'Indonesia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إيران (جمهورية إيران الإسلامية)',2,Id FROM Country WHERE Name=N'Iran (Islamic Republic of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'العراق',2,Id FROM Country WHERE Name=N'Iraq';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أيرلندا',2,Id FROM Country WHERE Name=N'Ireland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزيرة مان',2,Id FROM Country WHERE Name=N'Isle of Man';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إسرائيل',2,Id FROM Country WHERE Name=N'Israel';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إيطاليا',2,Id FROM Country WHERE Name=N'Italy';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جامايكا',2,Id FROM Country WHERE Name=N'Jamaica';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'اليابان',2,Id FROM Country WHERE Name=N'Japan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جيرزي',2,Id FROM Country WHERE Name=N'Jersey';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الأردن',2,Id FROM Country WHERE Name=N'Jordan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كازاخستان',2,Id FROM Country WHERE Name=N'Kazakhstan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كينيا',2,Id FROM Country WHERE Name=N'Kenya';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كيريباتي',2,Id FROM Country WHERE Name=N'Kiribati';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوريا (جمهورية كوريا الشعبية الديمقراطية)',2,Id FROM Country WHERE Name=N'Korea (Democratic People''s Republic of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كوريا (جمهورية كوريا)',2,Id FROM Country WHERE Name=N'Korea (Republic of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الكويت',2,Id FROM Country WHERE Name=N'Kuwait';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'قيرغيزستان',2,Id FROM Country WHERE Name=N'Kyrgyzstan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'لاوس (جمهورية لاوس الديمقراطية الشعبية)',2,Id FROM Country WHERE Name=N'Lao People''s Democratic Republic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'لاتفيا',2,Id FROM Country WHERE Name=N'Latvia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'لبنان',2,Id FROM Country WHERE Name=N'Lebanon';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ليسوتو',2,Id FROM Country WHERE Name=N'Lesotho';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ليبيريا',2,Id FROM Country WHERE Name=N'Liberia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ليبيا',2,Id FROM Country WHERE Name=N'Libya';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ليختنشتاين',2,Id FROM Country WHERE Name=N'Liechtenstein';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ليتوانيا',2,Id FROM Country WHERE Name=N'Lithuania';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'لوكسمبورغ',2,Id FROM Country WHERE Name=N'Luxembourg';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ماكاو',2,Id FROM Country WHERE Name=N'Macao';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مقدونيا الشمالية',2,Id FROM Country WHERE Name=N'North Macedonia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مدغشقر',2,Id FROM Country WHERE Name=N'Madagascar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ملاوي',2,Id FROM Country WHERE Name=N'Malawi';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ماليزيا',2,Id FROM Country WHERE Name=N'Malaysia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر المالديف',2,Id FROM Country WHERE Name=N'Maldives';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مالي',2,Id FROM Country WHERE Name=N'Mali';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مالطا',2,Id FROM Country WHERE Name=N'Malta';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر مارشال',2,Id FROM Country WHERE Name=N'Marshall Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مارتينيك',2,Id FROM Country WHERE Name=N'Martinique';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'موريتانيا',2,Id FROM Country WHERE Name=N'Mauritania';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'موريشيوس',2,Id FROM Country WHERE Name=N'Mauritius';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مايوت',2,Id FROM Country WHERE Name=N'Mayotte';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'المكسيك',2,Id FROM Country WHERE Name=N'Mexico';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ميكرونيزيا (ولايات ميكرونيزيا الموحدة)',2,Id FROM Country WHERE Name=N'Micronesia (Federated States of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مولدوفا (جمهورية مولدوفا)',2,Id FROM Country WHERE Name=N'Moldova (Republic of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'موناكو',2,Id FROM Country WHERE Name=N'Monaco';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'منغوليا',2,Id FROM Country WHERE Name=N'Mongolia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الجبل الأسود',2,Id FROM Country WHERE Name=N'Montenegro';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'مونتسرات',2,Id FROM Country WHERE Name=N'Montserrat';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'المغرب',2,Id FROM Country WHERE Name=N'Morocco';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'موزمبيق',2,Id FROM Country WHERE Name=N'Mozambique';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ميانمار',2,Id FROM Country WHERE Name=N'Myanmar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ناميبيا',2,Id FROM Country WHERE Name=N'Namibia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ناورو',2,Id FROM Country WHERE Name=N'Nauru';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'نيبال',2,Id FROM Country WHERE Name=N'Nepal';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'هولندا',2,Id FROM Country WHERE Name=N'Netherlands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'كاليدونيا الجديدة',2,Id FROM Country WHERE Name=N'New Caledonia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'نيوزيلندا',2,Id FROM Country WHERE Name=N'New Zealand';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'نيكاراغوا',2,Id FROM Country WHERE Name=N'Nicaragua';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'النيجر',2,Id FROM Country WHERE Name=N'Niger';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'نيجيريا',2,Id FROM Country WHERE Name=N'Nigeria';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'نيوي',2,Id FROM Country WHERE Name=N'Niue';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزيرة نورفولك',2,Id FROM Country WHERE Name=N'Norfolk Island';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر ماريانا الشمالية',2,Id FROM Country WHERE Name=N'Northern Mariana Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'النرويج',2,Id FROM Country WHERE Name=N'Norway';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'عُمان',2,Id FROM Country WHERE Name=N'Oman';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'باكستان',2,Id FROM Country WHERE Name=N'Pakistan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بالاو',2,Id FROM Country WHERE Name=N'Palau';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فلسطين',2,Id FROM Country WHERE Name=N'Palestine, State of';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بنما',2,Id FROM Country WHERE Name=N'Panama';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بابوا غينيا الجديدة',2,Id FROM Country WHERE Name=N'Papua New Guinea';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'باراغواي',2,Id FROM Country WHERE Name=N'Paraguay';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بيرو',2,Id FROM Country WHERE Name=N'Peru';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الفلبين',2,Id FROM Country WHERE Name=N'Philippines';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر بيتكيرن',2,Id FROM Country WHERE Name=N'Pitcairn';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بولندا',2,Id FROM Country WHERE Name=N'Poland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'البرتغال',2,Id FROM Country WHERE Name=N'Portugal';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'بورتوريكو',2,Id FROM Country WHERE Name=N'Puerto Rico';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'قطر',2,Id FROM Country WHERE Name=N'Qatar';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ريونيون',2,Id FROM Country WHERE Name=N'Réunion';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'رومانيا',2,Id FROM Country WHERE Name=N'Romania';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الاتحاد الروسي',2,Id FROM Country WHERE Name=N'Russian Federation';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'رواندا',2,Id FROM Country WHERE Name=N'Rwanda';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سان بارتيلمي',2,Id FROM Country WHERE Name=N'Saint Barthélemy';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سانت هيلينا وأسينشين وتريستان دا كونا',2,Id FROM Country WHERE Name=N'Saint Helena, Ascension and Tristan da Cunha';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سانت كيتس ونيفيس',2,Id FROM Country WHERE Name=N'Saint Kitts and Nevis';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سانت لوسيا',2,Id FROM Country WHERE Name=N'Saint Lucia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سان مارتن (الجزء الفرنسي)',2,Id FROM Country WHERE Name=N'Saint Martin (French part)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سان بيير وميكلون',2,Id FROM Country WHERE Name=N'Saint Pierre and Miquelon';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سانت فينسنت والغرينادين',2,Id FROM Country WHERE Name=N'Saint Vincent and the Grenadines';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ساموا',2,Id FROM Country WHERE Name=N'Samoa';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سان مارينو',2,Id FROM Country WHERE Name=N'San Marino';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ساو تومي وبرينسيبي',2,Id FROM Country WHERE Name=N'Sao Tome and Principe';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'المملكة العربية السعودية',2,Id FROM Country WHERE Name=N'Saudi Arabia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'السنغال',2,Id FROM Country WHERE Name=N'Senegal';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'صربيا',2,Id FROM Country WHERE Name=N'Serbia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سيشل',2,Id FROM Country WHERE Name=N'Seychelles';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سيراليون',2,Id FROM Country WHERE Name=N'Sierra Leone';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سنغافورة',2,Id FROM Country WHERE Name=N'Singapore';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سينت مارتن (الجزء الهولندي)',2,Id FROM Country WHERE Name=N'Sint Maarten (Dutch part)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سلوفاكيا',2,Id FROM Country WHERE Name=N'Slovakia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سلوفينيا',2,Id FROM Country WHERE Name=N'Slovenia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر سليمان',2,Id FROM Country WHERE Name=N'Solomon Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الصومال',2,Id FROM Country WHERE Name=N'Somalia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جنوب أفريقيا',2,Id FROM Country WHERE Name=N'South Africa';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جورجيا الجنوبية وجزر ساندويتش الجنوبية',2,Id FROM Country WHERE Name=N'South Georgia and the South Sandwich Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جنوب السودان',2,Id FROM Country WHERE Name=N'South Sudan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'إسبانيا',2,Id FROM Country WHERE Name=N'Spain';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سريلانكا',2,Id FROM Country WHERE Name=N'Sri Lanka';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'السودان',2,Id FROM Country WHERE Name=N'Sudan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سورينام',2,Id FROM Country WHERE Name=N'Suriname';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سفالبارد وجان ماين',2,Id FROM Country WHERE Name=N'Svalbard and Jan Mayen';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'السويد',2,Id FROM Country WHERE Name=N'Sweden';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'سويسرا',2,Id FROM Country WHERE Name=N'Switzerland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الجمهورية العربية السورية',2,Id FROM Country WHERE Name=N'Syrian Arab Republic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تايوان (مقاطعة الصين)',2,Id FROM Country WHERE Name=N'Taiwan, Province of China';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'طاجيكستان',2,Id FROM Country WHERE Name=N'Tajikistan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تنزانيا (جمهورية تنزانيا المتحدة)',2,Id FROM Country WHERE Name=N'Tanzania, United Republic of';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تايلاند',2,Id FROM Country WHERE Name=N'Thailand';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تيمور الشرقية',2,Id FROM Country WHERE Name=N'Timor-Leste';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'توغو',2,Id FROM Country WHERE Name=N'Togo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'توكيلاو',2,Id FROM Country WHERE Name=N'Tokelau';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تونغا',2,Id FROM Country WHERE Name=N'Tonga';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'ترينيداد وتوباغو',2,Id FROM Country WHERE Name=N'Trinidad and Tobago';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تونس',2,Id FROM Country WHERE Name=N'Tunisia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تركيا',2,Id FROM Country WHERE Name=N'Turkey';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'تركمانستان',2,Id FROM Country WHERE Name=N'Turkmenistan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر توركس وكايكوس',2,Id FROM Country WHERE Name=N'Turks and Caicos Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'توفالو',2,Id FROM Country WHERE Name=N'Tuvalu';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أوغندا',2,Id FROM Country WHERE Name=N'Uganda';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أوكرانيا',2,Id FROM Country WHERE Name=N'Ukraine';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الإمارات العربية المتحدة',2,Id FROM Country WHERE Name=N'United Arab Emirates';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'المملكة المتحدة لبريطانيا العظمى وأيرلندا الشمالية',2,Id FROM Country WHERE Name=N'United Kingdom of Great Britain and Northern Ireland';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر الولايات المتحدة النائية الصغيرة',2,Id FROM Country WHERE Name=N'United States Minor Outlying Islands';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الولايات المتحدة الأمريكية',2,Id FROM Country WHERE Name=N'United States of America';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أوروغواي',2,Id FROM Country WHERE Name=N'Uruguay';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'أوزبكستان',2,Id FROM Country WHERE Name=N'Uzbekistan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فانواتو',2,Id FROM Country WHERE Name=N'Vanuatu';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فنزويلا (جمهورية فنزويلا البوليفارية)',2,Id FROM Country WHERE Name=N'Venezuela (Bolivarian Republic of)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'فيتنام',2,Id FROM Country WHERE Name=N'Vietnam';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر فيرجن (البريطانية)',2,Id FROM Country WHERE Name=N'Virgin Islands (British)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'جزر فيرجن (الأمريكية)',2,Id FROM Country WHERE Name=N'Virgin Islands (U.S.)';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'واليس وفوتونا',2,Id FROM Country WHERE Name=N'Wallis and Futuna';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'الصحراء الغربية',2,Id FROM Country WHERE Name=N'Western Sahara';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'اليمن',2,Id FROM Country WHERE Name=N'Yemen';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'زامبيا',2,Id FROM Country WHERE Name=N'Zambia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'Country','Name',N'زيمبابوي',2,Id FROM Country WHERE Name=N'Zimbabwe';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'القاهرة',2,Id FROM StateProvince WHERE Name=N'Cairo';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الإسكندرية',2,Id FROM StateProvince WHERE Name=N'Alexandria';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الإسماعيلية',2,Id FROM StateProvince WHERE Name=N'Ismailia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'أسوان',2,Id FROM StateProvince WHERE Name=N'Aswan';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'أسيوط',2,Id FROM StateProvince WHERE Name=N'Asyut';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'البحيرة',2,Id FROM StateProvince WHERE Name=N'Beheira';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'بني سويف',2,Id FROM StateProvince WHERE Name=N'Beni Suef';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الدقهلية',2,Id FROM StateProvince WHERE Name=N'Dakahlia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'دمياط',2,Id FROM StateProvince WHERE Name=N'Damietta';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الفيوم',2,Id FROM StateProvince WHERE Name=N'Faiyum';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الغربية',2,Id FROM StateProvince WHERE Name=N'Gharbia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الجيزة',2,Id FROM StateProvince WHERE Name=N'Giza';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'كفر الشيخ',2,Id FROM StateProvince WHERE Name=N'Kafr El Sheikh';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الأقصر',2,Id FROM StateProvince WHERE Name=N'Luxor';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'مطروح',2,Id FROM StateProvince WHERE Name=N'Matruh';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'المنيا',2,Id FROM StateProvince WHERE Name=N'Minya';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'المنوفية',2,Id FROM StateProvince WHERE Name=N'Monufia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الوادي الجديد',2,Id FROM StateProvince WHERE Name=N'New Valley';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'شمال سيناء',2,Id FROM StateProvince WHERE Name=N'North Sinai';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'بورسعيد',2,Id FROM StateProvince WHERE Name=N'Port Said';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'القليوبية',2,Id FROM StateProvince WHERE Name=N'Qalyubia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'قنا',2,Id FROM StateProvince WHERE Name=N'Qena';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'البحر الأحمر',2,Id FROM StateProvince WHERE Name=N'Red Sea';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'الشرقية',2,Id FROM StateProvince WHERE Name=N'Sharqia';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'سوهاج',2,Id FROM StateProvince WHERE Name=N'Sohag';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'جنوب سيناء',2,Id FROM StateProvince WHERE Name=N'South Sinai';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT 'StateProvince','Name',N'السويس',2,Id FROM StateProvince WHERE Name=N'Suez';


-- ===== ent.sql =====
DELETE FROM LocalizedProperty WHERE LanguageId=2 AND LocaleKeyGroup IN (N'DeliveryDate',N'ProductAvailabilityRange',N'ShippingMethod',N'ReturnRequestReason',N'ReturnRequestAction');
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'DeliveryDate','Name',N'1-2 يوم',2,Id FROM DeliveryDate WHERE Name=N'1-2 days';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'DeliveryDate','Name',N'3-5 أيام',2,Id FROM DeliveryDate WHERE Name=N'3-5 days';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'DeliveryDate','Name',N'أسبوع',2,Id FROM DeliveryDate WHERE Name=N'1 week';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ProductAvailabilityRange','Name',N'2-4 أيام',2,Id FROM ProductAvailabilityRange WHERE Name=N'2-4 days';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ProductAvailabilityRange','Name',N'7-10 أيام',2,Id FROM ProductAvailabilityRange WHERE Name=N'7-10 days';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ProductAvailabilityRange','Name',N'أسبوعان',2,Id FROM ProductAvailabilityRange WHERE Name=N'2 weeks';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ShippingMethod','Name',N'بري',2,Id FROM ShippingMethod WHERE Name=N'Ground';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ShippingMethod','Name',N'جوي في اليوم التالي',2,Id FROM ShippingMethod WHERE Name=N'Next Day Air';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ShippingMethod','Name',N'جوي في اليوم الثاني',2,Id FROM ShippingMethod WHERE Name=N'2nd Day Air';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestReason','Name',N'استلمت منتجًا خاطئًا',2,Id FROM ReturnRequestReason WHERE Name=N'Received Wrong Product';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestReason','Name',N'طلبت منتجًا خاطئًا',2,Id FROM ReturnRequestReason WHERE Name=N'Wrong Product Ordered';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestReason','Name',N'كانت هناك مشكلة في المنتج',2,Id FROM ReturnRequestReason WHERE Name=N'There Was A Problem With The Product';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestAction','Name',N'إصلاح',2,Id FROM ReturnRequestAction WHERE Name=N'Repair';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestAction','Name',N'استبدال',2,Id FROM ReturnRequestAction WHERE Name=N'Replacement';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId) SELECT N'ReturnRequestAction','Name',N'رصيد المتجر',2,Id FROM ReturnRequestAction WHERE Name=N'Store Credit';


-- Sanity check: every group we localize should have Arabic rows.
SELECT LocaleKeyGroup, COUNT(*) AS [rows]
FROM LocalizedProperty
WHERE LanguageId = 2
GROUP BY LocaleKeyGroup
ORDER BY LocaleKeyGroup;

COMMIT;
