# بسته آپدیت اپلیکیشن RBC روی Firebase

این فایل ZIP شامل کدهای آماده برای ادغام در پروژه موجود شما بدون بازنویسی از صفر است:

1. **نام دسته و سایر ویژگی‌ها در فاکتور (`lib/screens/invoice_create_screen.dart` و `lib/models/invoice_model.dart`):**
   با انتخاب یا تایپ نام جنس، فیلدهای `category` و `specs` (سایر ویژگی‌ها) به‌طور خودکار پر و در آیتم‌های فاکتور ذخیره می‌شوند.
2. **مرتب‌سازی جدیدترین فاکتورها، هزینه‌ها و رسیدها (`lib/services/rbc_firebase_service.dart`):**
   از `.orderBy('createdAt', descending: true)` برای نمایش جدیدترین موارد در اولویت استفاده شده است.
3. **مشاهده و اشتراک‌گذاری مستقیم تصویر رسید (`lib/widgets/receipt_image_share_view.dart`):**
   ویجت رسید را به تصویر تبدیل کرده و مستقیم به اشتراک می‌گذارد.
4. **ثبت نام کاربری کارمند (`createdBy` و `creatorId`):**
   هنگام ثبت فاکتور، نام کارمند لاگین‌شده همراه با `FieldValue.serverTimestamp()` ذخیره می‌شود.
5. **حذف قطعی فاکتور توسط مدیر برای همه (`deleteInvoiceForEveryone`):**
   ابتدا `isDeleted: true` را اعمال و سپس سند را از Firestore حذف می‌کند و لیست با `snapshots()` زنده همگام می‌ماند.
