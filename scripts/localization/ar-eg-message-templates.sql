-- Arabic (LanguageId = 2) message templates.
--
-- nop renders customer/store emails from MessageTemplate, resolved per language
-- through LocalizedProperty (LocaleKeyGroup='MessageTemplate', LocaleKey =
-- 'Subject'/'Body'). Without these rows every email is English regardless of the
-- shopper's chosen language.
--
-- Tokens (%Order.OrderNumber%, %if (...)%, endif%) and the HTML are preserved
-- verbatim from the English originals; only prose is translated.
--
-- Idempotent: deletes this language's template rows first, and matches templates
-- by Name rather than Id.
--
-- Run:  sqlcmd -S <host> -U sa -P <pw> -C -d nopcommerce -i ar-eg-message-templates.sql
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DELETE FROM LocalizedProperty
 WHERE LanguageId = 2 AND LocaleKeyGroup = 'MessageTemplate';

INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تعليق جديد على المدونة.',2,Id FROM MessageTemplate WHERE Name=N'Blog.BlogComment';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
تمت إضافة تعليق جديد على منشور المدونة "%BlogComment.BlogPostTitle%".
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Blog.BlogComment';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار توفر المنتج',2,Id FROM MessageTemplate WHERE Name=N'Customer.BackInStock';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
المنتج <a target="_blank" href="%BackInStockSubscription.ProductUrl%">%BackInStockSubscription.ProductName%</a> متوفر الآن.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Customer.BackInStock';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تفعيل البريد الإلكتروني',2,Id FROM MessageTemplate WHERE Name=N'Customer.EmailValidationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
لتفعيل حسابك <a href="%Customer.AccountActivationURL%">اضغط هنا</a>.
<br />
<br />
%Store.Name%
',2,Id FROM MessageTemplate WHERE Name=N'Customer.EmailValidationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تفعيل البريد الإلكتروني',2,Id FROM MessageTemplate WHERE Name=N'Customer.EmailRevalidationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%!
<br />
لتأكيد عنوان بريدك الإلكتروني الجديد <a href="%Customer.EmailRevalidationURL%">اضغط هنا</a>.
<br />
<br />
%Store.Name%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Customer.EmailRevalidationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. وصلتك رسالة خاصة جديدة',2,Id FROM MessageTemplate WHERE Name=N'Customer.NewPM';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
وصلتك رسالة خاصة جديدة.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Customer.NewPM';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. استعادة كلمة المرور',2,Id FROM MessageTemplate WHERE Name=N'Customer.PasswordRecovery';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
لتغيير كلمة المرور <a href="%Customer.PasswordRecoveryURL%">اضغط هنا</a>.
<br />
<br />
%Store.Name%
',2,Id FROM MessageTemplate WHERE Name=N'Customer.PasswordRecovery';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'مرحبًا بك في %Store.Name%',2,Id FROM MessageTemplate WHERE Name=N'Customer.WelcomeMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'نرحّب بك في <a href="%Store.URL%"> %Store.Name%</a>.
<br />
<br />
يمكنك الآن الاستفادة من الخدمات التي نقدمها لك، ومنها:
<br />
<br />
سلة دائمة - تبقى المنتجات التي تضيفها إلى سلتك حتى تحذفها أو تُتم الطلب.
<br />
دفتر العناوين - يمكننا الآن توصيل منتجاتك إلى عنوان آخر غير عنوانك! هذا مثالي لإرسال هدايا أعياد الميلاد مباشرة إلى صاحبها.
<br />
سجل الطلبات - اطّلع على سجل مشترياتك من متجرنا.
<br />
تقييمات المنتجات - شارك رأيك في المنتجات مع عملائنا الآخرين.
<br />
<br />
للمساعدة في أي من خدماتنا الإلكترونية، راسل صاحب المتجر: <a href="mailto:%Store.Email%">%Store.Email%</a>.
<br />
<br />
ملاحظة: أُدخل عنوان البريد الإلكتروني هذا في صفحة التسجيل لدينا. إذا كان هذا البريد بريدك ولم تسجّل في موقعنا، فأرسل رسالة إلى <a href="mailto:%Store.Email%">%Store.Email%</a>.
',2,Id FROM MessageTemplate WHERE Name=N'Customer.WelcomeMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار بمشاركة جديدة.',2,Id FROM MessageTemplate WHERE Name=N'Forums.NewForumPost';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
تمت إضافة مشاركة جديدة في الموضوع <a href="%Forums.TopicURL%">"%Forums.TopicName%"</a> في منتدى <a href="%Forums.ForumURL%">"%Forums.ForumName%"</a>.
<br />
<br />
اضغط <a href="%Forums.TopicURL%">هنا</a> لمزيد من المعلومات.
<br />
<br />
كاتب المشاركة: %Forums.PostAuthor%
<br />
نص المشاركة: %Forums.PostBody%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Forums.NewForumPost';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار بموضوع جديد.',2,Id FROM MessageTemplate WHERE Name=N'Forums.NewForumTopic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
تم إنشاء موضوع جديد <a href="%Forums.TopicURL%">"%Forums.TopicName%"</a> في منتدى <a href="%Forums.ForumURL%">"%Forums.ForumName%"</a>.
<br />
<br />
اضغط <a href="%Forums.TopicURL%">هنا</a> لمزيد من المعلومات.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Forums.NewForumTopic';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%GiftCard.SenderName% أرسل لك بطاقة هدايا من %Store.Name%',2,Id FROM MessageTemplate WHERE Name=N'GiftCard.Notification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
وصلتك بطاقة هدايا من %Store.Name%
</p>
<p>
عزيزي %GiftCard.RecipientName%،
<br />
<br />
أرسل لك %GiftCard.SenderName% (%GiftCard.SenderEmail%) بطاقة هدايا بقيمة %GiftCard.Amount% من <a href="%Store.URL%"> %Store.Name%</a>
</p>
<p>
رمز بطاقة الهدايا: %GiftCard.CouponCode%
</p>
<p>
%GiftCard.Message%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'GiftCard.Notification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تسجيل عميل جديد',2,Id FROM MessageTemplate WHERE Name=N'NewCustomer.Notification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
سجّل عميل جديد في متجرك، وفيما يلي بياناته:
<br />
الاسم الكامل: %Customer.FullName%
<br />
البريد الإلكتروني: %Customer.Email%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewCustomer.Notification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. طلب إرجاع جديد.',2,Id FROM MessageTemplate WHERE Name=N'NewReturnRequest.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
قدّم %Customer.FullName% طلب إرجاع جديد، وفيما يلي التفاصيل:
<br />
رقم الطلب: %ReturnRequest.CustomNumber%
<br />
المنتج: %ReturnRequest.Product.Quantity% × المنتج: %ReturnRequest.Product.Name%
<br />
سبب الإرجاع: %ReturnRequest.Reason%
<br />
الإجراء المطلوب: %ReturnRequest.RequestedAction%
<br />
ملاحظات العميل:
<br />
%ReturnRequest.CustomerComment%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewReturnRequest.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. طلب جديد لحذف حساب عميل (GDPR)',2,Id FROM MessageTemplate WHERE Name=N'Customer.Gdpr.DeleteRequest';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'%Customer.Email% طلب حذف حسابه. يمكنك مراجعة الطلب في لوحة الإدارة.',2,Id FROM MessageTemplate WHERE Name=N'Customer.Gdpr.DeleteRequest';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. طلب إرجاع جديد.',2,Id FROM MessageTemplate WHERE Name=N'NewReturnRequest.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%!
<br />
قدّمت طلب إرجاع جديد، وفيما يلي التفاصيل:
<br />
رقم الطلب: %ReturnRequest.CustomNumber%
<br />
المنتج: %ReturnRequest.Product.Quantity% × المنتج: %ReturnRequest.Product.Name%
<br />
سبب الإرجاع: %ReturnRequest.Reason%
<br />
الإجراء المطلوب: %ReturnRequest.RequestedAction%
<br />
ملاحظات العميل:
<br />
%ReturnRequest.CustomerComment%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewReturnRequest.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تعليق جديد على خبر.',2,Id FROM MessageTemplate WHERE Name=N'News.NewsComment';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
تمت إضافة تعليق جديد على الخبر "%NewsComment.NewsTitle%".
</p>
',2,Id FROM MessageTemplate WHERE Name=N'News.NewsComment';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. رسالة تفعيل الاشتراك.',2,Id FROM MessageTemplate WHERE Name=N'NewsLetterSubscription.ActivationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%NewsLetterSubscription.ActivationUrl%">اضغط هنا لتأكيد اشتراكك في قائمتنا البريدية.</a>
</p>
<p>
إذا وصلتك هذه الرسالة بالخطأ فاحذفها فقط.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewsLetterSubscription.ActivationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. رسالة إلغاء الاشتراك.',2,Id FROM MessageTemplate WHERE Name=N'NewsLetterSubscription.DeactivationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%NewsLetterSubscription.DeactivationUrl%">اضغط هنا لإلغاء اشتراكك في نشرتنا البريدية.</a>
</p>
<p>
إذا وصلتك هذه الرسالة بالخطأ فاحذفها فقط.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewsLetterSubscription.DeactivationMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تم إدخال رقم ضريبة قيمة مضافة جديد.',2,Id FROM MessageTemplate WHERE Name=N'NewVATSubmitted.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
أدخل %Customer.FullName% (%Customer.Email%) رقم ضريبة قيمة مضافة جديدًا، وفيما يلي التفاصيل:
<br />
رقم ضريبة القيمة المضافة: %Customer.VatNumber%
<br />
حالة الرقم: %Customer.VatNumberStatus%
<br />
الاسم المستلَم: %VatValidationResult.Name%
<br />
العنوان المستلَم: %VatValidationResult.Address%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'NewVATSubmitted.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تم إلغاء طلبك',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%،
<br />
تم إلغاء طلبك، وفيما يلي ملخص الطلب.
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a target="_blank" href="%Order.OrderURLForCustomer%">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% %Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُلغي الطلب رقم %Order.OrderNumber%',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
ألغى العميل الطلب رقم %Order.OrderNumber%.
<br />
العميل: %Order.CustomerFullName%،
<br />
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
%Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُلغي الطلب رقم %Order.OrderNumber%',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
أُلغي الطلب رقم %Order.OrderNumber%.
<br />
العميل: %Order.CustomerFullName%،
<br />
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
%Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderCancelled.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. اكتمل طلبك',2,Id FROM MessageTemplate WHERE Name=N'OrderCompleted.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%،
<br />
اكتمل طلبك، وفيما يلي ملخص الطلب.
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a target="_blank" href="%Order.OrderURLForCustomer%">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% %Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderCompleted.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'تم %if (!%Order.IsCompletelyDelivered%) تسليم جزء من endif%طلبك من %Store.Name%.',2,Id FROM MessageTemplate WHERE Name=N'ShipmentDelivered.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%"> %Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%،
<br />
خبر سار! تم %if (!%Order.IsCompletelyDelivered%) تسليم جزء من endif%طلبك.
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% المنتجات المسلَّمة:
<br />
<br />
%Shipment.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'ShipmentDelivered.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'إيصال الطلب من %Store.Name%.',2,Id FROM MessageTemplate WHERE Name=N'OrderPlaced.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%،
<br />
شكرًا لشرائك من <a href="%Store.URL%">%Store.Name%</a>. فيما يلي ملخص الطلب.
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a target="_blank" href="%Order.OrderURLForCustomer%">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% %Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderPlaced.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إيصال شراء للطلب رقم %Order.OrderNumber%',2,Id FROM MessageTemplate WHERE Name=N'OrderPlaced.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
قام %Order.CustomerFullName% (%Order.CustomerEmail%) للتو بطلب من متجرك، وفيما يلي ملخص الطلب.
<br />
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% %Order.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'OrderPlaced.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'تم %if (!%Order.IsCompletelyShipped%) شحن جزء من endif%طلبك من %Store.Name%.',2,Id FROM MessageTemplate WHERE Name=N'ShipmentSent.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%"> %Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%!
<br />
خبر سار! تم %if (!%Order.IsCompletelyShipped%) شحن جزء من endif%طلبك.
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% المنتجات المشحونة:
<br />
<br />
%Shipment.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'ShipmentSent.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'طلبك من %Store.Name% %if (!%Order.IsCompletelyReadyForPickup%) جاهز جزئيًا endif%لللاستلام.',2,Id FROM MessageTemplate WHERE Name=N'ShipmentReadyForPickup.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%"> %Store.Name%</a>
<br />
<br />
مرحبًا %Order.CustomerFullName%!
<br />
خبر سار! طلبك %if (!%Order.IsCompletelyReadyForPickup%) جاهز جزئيًا endif%لللاستلام.
<br />
رقم الطلب: %Order.OrderNumber%
<br />
تفاصيل الطلب: <a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderURLForCustomer%</a>
<br />
تاريخ الطلب: %Order.CreatedOn%
<br />
<br />
<br />
<br />
عنوان الفاتورة
<br />
%Order.BillingFirstName% %Order.BillingLastName%
<br />
%Order.BillingAddress1%
<br />
%Order.BillingAddress2%
<br />
%Order.BillingCity% %Order.BillingZipPostalCode%
<br />
%Order.BillingStateProvince% %Order.BillingCountry%
<br />
<br />
<br />
<br />
%if (%Order.Shippable%) عنوان الشحن
<br />
%Order.ShippingFirstName% %Order.ShippingLastName%
<br />
%Order.ShippingAddress1%
<br />
%Order.ShippingAddress2%
<br />
%Order.ShippingCity% %Order.ShippingZipPostalCode%
<br />
%Order.ShippingStateProvince% %Order.ShippingCountry%
<br />
<br />
طريقة الشحن: %Order.ShippingMethod%
<br />
<br />
 endif% المنتجات الجاهزة للاستلام:
<br />
<br />
%Shipment.Product(s)%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'ShipmentReadyForPickup.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تقييم جديد لمنتج.',2,Id FROM MessageTemplate WHERE Name=N'Product.ProductReview';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
تمت كتابة تقييم جديد للمنتج "%ProductReview.ProductName%".
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Product.ProductReview';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار انخفاض الكمية. %Product.Name%',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
%Product.Name% (المعرّف: %Product.ID%) كميته منخفضة.
<br />
<br />
الكمية: %Product.StockQuantity%
<br />
</p>
',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار انخفاض الكمية. %Product.Name%',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.AttributeCombination.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
%Product.Name% (المعرّف: %Product.ID%) كميته منخفضة.
<br />
%AttributeCombination.Formatted%
<br />
الكمية: %AttributeCombination.StockQuantity%
<br />
</p>
',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.AttributeCombination.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار انخفاض الكمية. %Product.Name%',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
%Product.Name% (المعرّف: %Product.ID%) كميته منخفضة.
<br />
<br />
الكمية: %Product.StockQuantity%
<br />
</p>
',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار انخفاض الكمية. %Product.Name%',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.AttributeCombination.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
%Product.Name% (المعرّف: %Product.ID%) كميته منخفضة.
<br />
%AttributeCombination.Formatted%
<br />
الكمية: %AttributeCombination.StockQuantity%
<br />
</p>
',2,Id FROM MessageTemplate WHERE Name=N'QuantityBelow.AttributeCombination.VendorNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تغيّرت حالة طلب الإرجاع.',2,Id FROM MessageTemplate WHERE Name=N'ReturnRequestStatusChanged.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
تغيّرت حالة طلب الإرجاع رقم %ReturnRequest.CustomNumber%.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'ReturnRequestStatusChanged.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. منتج أُوصي به',2,Id FROM MessageTemplate WHERE Name=N'Service.EmailAFriend';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%"> %Store.Name%</a>
<br />
<br />
كان %EmailAFriend.Email% يتسوّق في %Store.Name% وأراد مشاركة المنتج التالي معك.
<br />
<br />
<b><a target="_blank" href="%Product.ProductURLForCustomer%">%Product.Name%</a></b>
<br />
%Product.ShortDescription%
<br />
<br />
لمزيد من المعلومات اضغط <a target="_blank" href="%Product.ProductURLForCustomer%">هنا</a>
<br />
<br />
<br />
%EmailAFriend.PersonalMessage%
<br />
<br />
%Store.Name%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Service.EmailAFriend';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. قائمة رغبات',2,Id FROM MessageTemplate WHERE Name=N'Wishlist.EmailAFriend';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%"> %Store.Name%</a>
<br />
<br />
كان %Wishlist.Email% يتسوّق في %Store.Name% وأراد مشاركة قائمة رغبات معك.
<br />
<br />
<br />
لمزيد من المعلومات اضغط <a target="_blank" href="%Wishlist.URLForCustomer%">هنا</a>
<br />
<br />
<br />
%Wishlist.PersonalMessage%
<br />
<br />
%Store.Name%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Wishlist.EmailAFriend';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُضيفت ملاحظة جديدة على الطلب',2,Id FROM MessageTemplate WHERE Name=N'Customer.NewOrderNote';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
أُضيفت ملاحظة جديدة على الطلب في حسابك:
<br />
"%Order.NewNoteText%".
<br />
<a target="_blank" href="%Order.OrderURLForCustomer%">%Order.OrderURLForCustomer%</a>
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Customer.NewOrderNote';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُلغي الدفع المتكرر',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentCancelled.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
%if (%RecurringPayment.CancelAfterFailedPayment%) فشل آخر دفعة للدفع المتكرر ذي المعرّف %RecurringPayment.ID%، لذلك أُلغي. endif% %if (!%RecurringPayment.CancelAfterFailedPayment%) ألغى %Customer.FullName% (%Customer.Email%) للتو الدفع المتكرر ذا المعرّف %RecurringPayment.ID%. endif%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentCancelled.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُلغي الدفع المتكرر',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentCancelled.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
%if (%RecurringPayment.CancelAfterFailedPayment%) يبدو أن بطاقتك الائتمانية لم تُقبل لهذا الدفع المتكرر (<a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderURLForCustomer%</a>)
<br />
لذلك أُلغي اشتراكك. endif% %if (!%RecurringPayment.CancelAfterFailedPayment%) أُلغي الدفع المتكرر ذو المعرّف %RecurringPayment.ID%. endif%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentCancelled.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. فشل آخر دفع متكرر',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentFailed.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
يبدو أن بطاقتك الائتمانية لم تُقبل لهذا الدفع المتكرر (<a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderURLForCustomer%</a>)
<br /> %if (%RecurringPayment.RecurringPaymentType% == "Manual") 
يمكنك إعادة شحن الرصيد وإعادة محاولة الدفع يدويًا أو إلغاؤه من صفحة سجل الطلبات. endif% %if (%RecurringPayment.RecurringPaymentType% == "Automatic") 
يمكنك إعادة شحن الرصيد والانتظار وسنحاول إتمام الدفع مرة أخرى، أو يمكنك إلغاؤه من صفحة سجل الطلبات. endif%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'RecurringPaymentFailed.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. طلب حساب بائع جديد.',2,Id FROM MessageTemplate WHERE Name=N'VendorAccountApply.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
قدّم %Customer.FullName% (%Customer.Email%) طلبًا لحساب بائع، وفيما يلي التفاصيل:
<br />
اسم البائع: %Vendor.Name%
<br />
بريد البائع: %Vendor.Email%
<br />
<br />
يمكنك تفعيله من لوحة الإدارة.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'VendorAccountApply.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. تغيّرت بيانات بائع.',2,Id FROM MessageTemplate WHERE Name=N'VendorInformationChange.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
غيّر البائع %Vendor.Name% (%Vendor.Email%) بياناته للتو.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'VendorInformationChange.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. اتصل بنا',2,Id FROM MessageTemplate WHERE Name=N'Service.ContactUs';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
%ContactUs.Body%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Service.ContactUs';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. اتصل بنا',2,Id FROM MessageTemplate WHERE Name=N'Service.ContactVendor';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
%ContactUs.Body%
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Service.ContactVendor';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. محاولة تسجيل دخول فاشلة',2,Id FROM MessageTemplate WHERE Name=N'Customer.FailedLoginAttempt';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
وصلتك هذا الإشعار لأننا سجّلنا محاولة تسجيل دخول بمصادقة غير صحيحة على <a href="%Store.URL%">%Store.Name%</a>.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Customer.FailedLoginAttempt';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أُرسل طلب عرض سعر جديد رقم %RequestQuote.Id%',2,Id FROM MessageTemplate WHERE Name=N'Misc.RFQ.CustomerSentNewRequest.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
أرسل %Customer.FullName% (%Customer.Email%) للتو طلب عرض سعر جديد.
<br />
<br />
رقم طلب عرض السعر: %RequestQuote.Id%
<br />
تاريخ طلب عرض السعر: %RequestQuote.CreatedOn%
<br />
<br />
اطّلع على التفاصيل في <a href="%RequestQuote.URL%">صفحة طلب عرض السعر</a>
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Misc.RFQ.CustomerSentNewRequest.StoreOwnerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. وصل عرض سعر جديد رقم %Quote.Id%',2,Id FROM MessageTemplate WHERE Name=N'Misc.RFQ.AdminSentNewQuote.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
أرسل صاحب المتجر للتو عرض سعر جديدًا.
<br />
<br />
رقم عرض السعر: %Quote.Id%
<br />
تاريخ عرض السعر: %Quote.CreatedOn%
<br />%if(%Quote.ExpirationOnIsSet%)تاريخ انتهاء عرض السعر: %Quote.ExpirationOn%
<br />endif%
<br />
اطّلع على التفاصيل في <a href="%Quote.URL%">صفحة عرض السعر</a>
</p>
',2,Id FROM MessageTemplate WHERE Name=N'Misc.RFQ.AdminSentNewQuote.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'عزيزي %Customer.FirstName%، تركت بعض المنتجات في سلتك.',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp1';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>مرحبًا %Customer.FirstName%،</p>
<p>لاحظنا أنك تركت منتجًا في سلتك، وهذا تذكير ودي بإتمام الشراء.</p>
<p>تحتوي سلتك حاليًا على المنتجات التالية:</p>
%ShoppingCart.Cart%
<p>يُرجى زيارة <a href="%ShoppingCart.Url%">سلة التسوق</a> لإتمام طلبك</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp1';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'عزيزي %Customer.FirstName%، هل واجهت مشكلة؟ كيف يمكننا مساعدتك؟',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp2';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>مرحبًا %Customer.FirstName%،</p>
<p>لاحظنا أنك تركت شيئًا عند إتمام الطلب:</p>
%ShoppingCart.Cart%
<p>يُرجى زيارة <a href="%ShoppingCart.Url%">سلة التسوق</a> لإتمام طلبك</p>
<p>هل واجهت مشكلة أو لديك أي أسئلة؟ رُد على هذه الرسالة وسنساعدك.</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp2';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'عزيزي %Customer.FirstName%، تركت بعض المنتجات في سلتك.',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp3';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>مرحبًا %Customer.FirstName%،</p>
<p>لاحظنا أنك تركت منتجًا في سلتك، وهذا تذكير ودي بإتمام الشراء.</p>
<p>تحتوي سلتك حاليًا على المنتجات التالية:</p>
%ShoppingCart.Cart%
<p>يُرجى زيارة <a href="%ShoppingCart.Url%">سلة التسوق</a> لإتمام طلبك</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.AbandonedCartFollowUp3';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'لم تُكمل طلبك',2,Id FROM MessageTemplate WHERE Name=N'Reminders.PendingOrderFollowUp1';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<h1>لم تُكمل طلبك</h1>
<p>عزيزي %Order.CustomerFullName%،</p>
<p>لاحظنا أنك لم تُكمل دفع طلبك على <a href="%Store.URL%">%Store.Name%</a></p>
<p>فيما يلي ملخص الطلب:</p>
<p></p>
<p>الاسم: %Order.CustomerFullName% (%Order.CustomerEmail%)</p>
<p>رقم الطلب: %Order.OrderNumber%</p>
<p>تاريخ الطلب: %Order.CreatedOn%</p>
<p>المنتجات:</p>
%Order.Product(s)%
<p>لإتمام طلبك:</p>
<p>زُر موقعنا وقدّم طلبًا جديدًا.</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.PendingOrderFollowUp1';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'لم يكتمل الدفع',2,Id FROM MessageTemplate WHERE Name=N'Reminders.PendingOrderFollowUp2';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<h1>لم تُكمل طلبك</h1>
<p>عزيزي %Order.CustomerFullName%،</p>
<p>لاحظنا أنك لم تُكمل دفع طلبك على <a href="%Store.URL%">%Store.Name%</a></p>
<p>فيما يلي ملخص الطلب:</p>
<p></p>
<p>الاسم: %Order.CustomerFullName% (%Order.CustomerEmail%)</p>
<p>رقم الطلب: %Order.OrderNumber%</p>
<p>تاريخ الطلب: %Order.CreatedOn%</p>
<p>المنتجات:</p>
%Order.Product(s)%
<p>لإتمام طلبك:</p>
<p>اذهب إلى تفاصيل طلبك <a href="%Order.OrderURLForCustomer%">هنا</a> واضغط زر "إعادة محاولة الدفع".</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.PendingOrderFollowUp2';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'التسجيل في %Store.Name%.',2,Id FROM MessageTemplate WHERE Name=N'Reminders.RegistrationFollowUp';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<h1>أكّد بريدك الإلكتروني</h1>
<p>وصلتك هذه الرسالة لأنك سجّلت حديثًا في موقعنا. يُرجى تأكيد عنوان بريدك الإلكتروني بالضغط على الرابط أدناه:</p>
<p><a href="%Customer.AccountActivationURL%">%Customer.AccountActivationURL%</a></p>
<p>تضيف هذه الخطوة أمانًا إضافيًا بالتحقق من ملكيتك لهذا البريد.</p>
<p>شكرًا لك!</p>',2,Id FROM MessageTemplate WHERE Name=N'Reminders.RegistrationFollowUp';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. أكّد طلب الانسحاب.',2,Id FROM MessageTemplate WHERE Name=N'ReturnRequest.WithdrawalLinkMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>استلمنا طلب الانسحاب الخاص بك.
اضغط <a href="%ReturnRequest.WithdrawalUrl%">الرابط</a> لتأكيد الطلب.
</p>
',2,Id FROM MessageTemplate WHERE Name=N'ReturnRequest.WithdrawalLinkMessage';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Subject',N'%Store.Name%. إشعار بالدفعة القادمة',2,Id FROM MessageTemplate WHERE Name=N'NextRecurringPaymentNotification.CustomerNotification';
INSERT INTO LocalizedProperty (LocaleKeyGroup,LocaleKey,LocaleValue,LanguageId,EntityId)
SELECT 'MessageTemplate','Body',N'<p>
<a href="%Store.URL%">%Store.Name%</a>
<br />
<br />
مرحبًا %Customer.FullName%،
<br />
ستُخصم الدفعة التالية للطلب <a href="%Order.OrderURLForCustomer%" target="_blank">%Order.OrderNumber%</a> بعد %RecurringPayment.NextRecurringPaymentDelay% يوم.
<br />
يُرجى التأكد من توفر رصيد كافٍ في بطاقتك للخصم القادم.</p>
',2,Id FROM MessageTemplate WHERE Name=N'NextRecurringPaymentNotification.CustomerNotification';

SELECT COUNT(*) AS [ar_template_rows]
  FROM LocalizedProperty
 WHERE LanguageId = 2 AND LocaleKeyGroup = 'MessageTemplate';

COMMIT;
