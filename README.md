<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="پیام رسان">
</a>

<h1>نمونه‌کدهای Delphi وب‌سرویس پیام رسان</h1>

اتصال به وب‌سرویس <a href="https://payam-resan.com"><b>پنل پیامکی پیام رسان</b></a> با Delphi<br>
یک فایل قابل اجرا به‌ازای هر متد سرویس، بدون هیچ وابستگی

[![API](https://img.shields.io/badge/API-V4%20%26%20V3-0a7cbd)](https://payam-resan.com)
[![Delphi](https://img.shields.io/badge/Delphi-XE8%2B-e62e2e)](https://www.embarcadero.com/products/delphi)
[![Dependencies](https://img.shields.io/badge/dependencies-none-2ea44f)](examples/v4/)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<b>فارسی</b> · <a href="README.en.md">English</a>

</div>

<sub>دنبال زبان دیگری هستید؟ همین نمونه‌ها برای زبان‌های دیگر هم در
[github.com/Mojeshahr](https://github.com/Mojeshahr) هست.</sub>

---

نسخه V4 برای اتصال‌های تازه پیشنهاد می‌شود. نمونه‌های V3 برای سازگاری با
برنامه‌های موجود و مراجعه نگه داشته شده‌اند.

## شروع سریع (V4، نسخه پیشنهادی)

```
git clone https://github.com/Mojeshahr/delphi-sms-webservice.git
cd delphi-sms-webservice

set PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
set PAYAM_RESAN_SENDER=30004040

dcc32 examples\v4\get-account-info.dpr
get-account-info.exe
```

با [get-account-info.dpr](examples/v4/get-account-info.dpr) شروع کنید؛ چیزی
ارسال نمی‌کند و اعتباری مصرف نمی‌کند. نمایش اعتبار و خطوط مجاز یعنی کلید و
اتصال کار می‌کنند.

**پیش‌نیاز:** دلفی XE8 به بعد برای نمونه‌های `THTTPClient`، یا XE6 به بعد
برای نمونه‌های Indy. هر فایل یک برنامه کنسولی مستقل است؛ نیازی به گروه پروژه،
یونیت مشترک یا بسته اضافه ندارد. `System.JSON` و `System.Net.HttpClient` در RTL هستند.

نمونه‌ها متغیرها را از محیط می‌خوانند و [.env.example](.env.example) را بارگذاری
نمی‌کنند. متغیرها را پیش از اجرا در همان ترمینال تنظیم کنید. برای قالب‌ها،
`PAYAM_RESAN_TEMPLATE_KEY` را از قالب تأییدشده در `GetToken` بگیرید؛ مقدار پیش‌فرض
`verifycode` است. ویرایش مخاطبان به `PAYAM_RESAN_GROUP_ID` و گزارش یا نهایی‌سازی
کمپین به `PAYAM_RESAN_CAMPAIGN_ID` نیاز دارد.

پیش از اجرای عملیاتی، شماره‌ها و مقادیر نمونه را عوض کنید. ارسال و نهایی‌سازی
کمپین ممکن است اعتبار مصرف کند؛ عملیات دفترچه تلفن داده‌های حساب را تغییر می‌دهد.

---

## کدام متد V4 مناسب است

<div dir="rtl">

| نیاز | متد |
|---|---|
| یک متن به چند گیرنده با شناسه پی‌گیری | `SendBulk` یا `Send` با POST |
| متن جدا برای هر گیرنده | `SendMultiple` |
| کد ۴ تا ۸ رقمی بدون قالب اختصاصی | `SendOtp` |
| خواندن کد با تماس، حتی به شماره ثابت | `SendVoiceOtp` |
| قالب تأییدشده به یک شماره | `SendTokenSingle` با POST |
| مقادیر قالب در یک رشته با جداکننده نقطه‌ویرگول | `SendTokenSingleConcatParam` با POST |
| قالب با شناسه پی‌گیری و مقدارهای متفاوت | `SendTokenMulti` |
| بررسی ثبت پیام پس از قطع ارتباط | `StatusByUserTraceId` |
| برآورد هزینه کمپین پیش از ارسال | `campaign/draft` |

</div>

در V4 هر دو متد `Send` و `SendBulk` با POST کار می‌کنند و ساختار درخواست و پاسخ
یکسان دارند. هر دو چند گیرنده با شناسه پی‌گیری جداگانه می‌پذیرند.

---

## همه متدهای V4 (نسخه پیشنهادی)

نشانی پایه عملیاتی `https://www.payam-resan.com/uapi/v4` است.
برای هر عملیات، یک فایل مستقل برای هر لایه HTTP وجود دارد.

<div dir="rtl">

| نمونه | Indy | روش و مسیر | کار |
|---|---|---|---|
| [get-account-info.dpr](examples/v4/get-account-info.dpr) | [Indy](examples/v4-indy/get-account-info.dpr) | `POST /GetAccountInfo` | اعتبار و خطوط مجاز کلید |
| [send.dpr](examples/v4/send.dpr) | [Indy](examples/v4-indy/send.dpr) | `POST /Send` | یک متن به گیرندگان با شناسه پی‌گیری |
| [send-bulk.dpr](examples/v4/send-bulk.dpr) | [Indy](examples/v4-indy/send-bulk.dpr) | `POST /SendBulk` | یک متن به چند گیرنده |
| [send-multiple.dpr](examples/v4/send-multiple.dpr) | [Indy](examples/v4-indy/send-multiple.dpr) | `POST /SendMultiple` | متن جدا برای هر گیرنده |
| [send-otp.dpr](examples/v4/send-otp.dpr) | [Indy](examples/v4-indy/send-otp.dpr) | `POST /SendOtp` | کد ۴ تا ۸ رقمی پیامکی، بدون قالب اختصاصی |
| [send-voice-otp.dpr](examples/v4/send-voice-otp.dpr) | [Indy](examples/v4-indy/send-voice-otp.dpr) | `POST /SendVoiceOtp` | کد ۴ تا ۸ رقمی صوتی؛ شماره ثابت هم پذیرفته می‌شود |
| [send-token-multi.dpr](examples/v4/send-token-multi.dpr) | [Indy](examples/v4-indy/send-token-multi.dpr) | `POST /SendTokenMulti` | یک قالب تأییدشده برای چند گیرنده |
| [send-token-single.dpr](examples/v4/send-token-single.dpr) | [Indy](examples/v4-indy/send-token-single.dpr) | `POST /SendTokenSingle` | قالب با پارامترهای جداگانه |
| [send-token-single-get.dpr](examples/v4/send-token-single-get.dpr) | [Indy](examples/v4-indy/send-token-single-get.dpr) | `GET /SendTokenSingle` | همان، با پارامترهای query |
| [send-token-single-concat-param.dpr](examples/v4/send-token-single-concat-param.dpr) | [Indy](examples/v4-indy/send-token-single-concat-param.dpr) | `POST /SendTokenSingleConcatParam` | قالب با پارامترهای جداشده با نقطه‌ویرگول |
| [send-token-single-concat-param-get.dpr](examples/v4/send-token-single-concat-param-get.dpr) | [Indy](examples/v4-indy/send-token-single-concat-param-get.dpr) | `GET /SendTokenSingleConcatParam` | همان، با پارامترهای query |
| [get-token.dpr](examples/v4/get-token.dpr) | [Indy](examples/v4-indy/get-token.dpr) | `POST /GetToken` | فهرست قالب‌ها و وضعیت تأیید؛ توکن ورود تولید نمی‌کند |
| [status-by-id.dpr](examples/v4/status-by-id.dpr) | [Indy](examples/v4-indy/status-by-id.dpr) | `POST /StatusById` | وضعیت تحویل با شناسه پیام |
| [status-by-user-trace-id.dpr](examples/v4/status-by-user-trace-id.dpr) | [Indy](examples/v4-indy/status-by-user-trace-id.dpr) | `POST /StatusByUserTraceId` | وضعیت تحویل با شناسه پی‌گیری خودتان |
| [get-inbox.dpr](examples/v4/get-inbox.dpr) | [Indy](examples/v4-indy/get-inbox.dpr) | `POST /GetInbox` | پیام‌های خوانده‌نشده؛ پیام‌های برگشتی خوانده‌شده می‌شوند |
| [phonebook-groups.dpr](examples/v4/phonebook-groups.dpr) | [Indy](examples/v4-indy/phonebook-groups.dpr) | `POST /phonebook/groups` | فهرست گروه‌های دفترچه تلفن |
| [phonebook-group.dpr](examples/v4/phonebook-group.dpr) | [Indy](examples/v4-indy/phonebook-group.dpr) | `POST /phonebook/group` | ساخت گروه |
| [phonebook-group-with-contacts.dpr](examples/v4/phonebook-group-with-contacts.dpr) | [Indy](examples/v4-indy/phonebook-group-with-contacts.dpr) | `POST /phonebook/group-with-contacts` | ساخت گروه همراه مخاطبان |
| [phonebook-contacts.dpr](examples/v4/phonebook-contacts.dpr) | [Indy](examples/v4-indy/phonebook-contacts.dpr) | `POST /phonebook/contacts` | افزودن یا ویرایش مخاطبان گروه |
| [phonebook-contacts-remove.dpr](examples/v4/phonebook-contacts-remove.dpr) | [Indy](examples/v4-indy/phonebook-contacts-remove.dpr) | `POST /phonebook/contacts/remove` | حذف مخاطبان گروه |
| [campaign-draft.dpr](examples/v4/campaign-draft.dpr) | [Indy](examples/v4-indy/campaign-draft.dpr) | `POST /campaign/draft` | پیش‌نویس و برآورد هزینه، بدون ارسال |
| [campaign-draft-finalize.dpr](examples/v4/campaign-draft-finalize.dpr) | [Indy](examples/v4-indy/campaign-draft-finalize.dpr) | `POST /campaign/draft/finalize` | نهایی‌سازی پیش‌نویس برای ارسال |
| [campaign-submit.dpr](examples/v4/campaign-submit.dpr) | [Indy](examples/v4-indy/campaign-submit.dpr) | `POST /campaign/submit` | ساخت و نهایی‌سازی کمپین در یک درخواست |
| [campaign-get.dpr](examples/v4/campaign-get.dpr) | [Indy](examples/v4-indy/campaign-get.dpr) | `POST /campaign/get` | پیشرفت و هزینه کمپین |
| [campaign-search.dpr](examples/v4/campaign-search.dpr) | [Indy](examples/v4-indy/campaign-search.dpr) | `POST /campaign/search` | جست‌وجوی کمپین‌ها، یک صفحه در هر درخواست |
| [campaign-recipients.dpr](examples/v4/campaign-recipients.dpr) | [Indy](examples/v4-indy/campaign-recipients.dpr) | `POST /campaign/recipients` | گیرندگان و وضعیت‌های کمپین، یک صفحه در هر درخواست |

</div>

در بدنه JSON متدهای POST، املای فیلدها `apiKey`، `templateKey`، `destination`،
`p1` تا `p10` یا `p` است. دو واریانت GET از `ApiKey`، `TemplateKey`،
`Destination`، `P1` تا `P10` یا `P` استفاده می‌کنند. مقدارهای query را با
`TNetEncoding.URL.Encode` دقیقاً یک بار encode کنید. POST را ترجیح دهید تا کلید
و مقادیر قالب در نشانی و لاگ سرور قرار نگیرند.

**شناسه‌ها را رشته نگه دارید.** شناسه پیام، پی‌گیری، گروه و کمپین در V4 رشته
هستند، حتی اگر فقط رقم داشته باشند. شماره تلفن و خط فرستنده همچنان عدد JSON
هستند و باید با `Int64` ساخته شوند. مبلغ‌های V4 به ریال هستند.

فیلدهای پاسخ `success`، `errorCode`، `error`، `moreInfo` و `result` هستند.
پیش از خواندن نتیجه، `success` را بررسی کنید؛ HTTP `200` به‌تنهایی نشانه موفقیت
نیست. پاسخ `429` یا خطای سرور ممکن است پاکت JSON معمول را نداشته باشد.
`moreInfo` می‌تواند جزئیات سقف مصرف را نگه دارد. کد خطای API برابر `20` مربوط
به سهمیه OTP حساب است؛ HTTP `429` محدودیت جداگانه نرخ درخواست است.

برای زمان‌بندی، وقت محلی تهران با مبنای `UTC+03:30` و قالب
`YYYY-MM-DDTHH:mm:ss` بفرستید. بخش اعشاری ثانیه اختیاری است؛ `Z` یا offset
اضافه نکنید. `sendTime: null` یعنی ارسال فوری. فیلد `time` پیام ورودی قالب
`yyyy-MM-dd HH:mm:ss` دارد و آن هم به وقت تهران است.

مخاطبان دفترچه تلفن با `mobile` تطبیق داده می‌شوند. افزودن شماره جدید و حذف
شماره قبلی دو عملیات جدا هستند؛ ابتدا موفقیت افزودن را بررسی کنید. حتی با
`success: true` آرایه `errors` را بخوانید. `phonebook/groups` فقط مشخصات و
تعداد مخاطبان گروه را می‌دهد؛ متد فهرست مخاطبان در قرارداد وجود ندارد.

متد `campaign/draft` هزینه را بدون ارسال برآورد می‌کند. نهایی‌سازی، پیش‌نویس موجود
را برای ارسال ثبت می‌کند؛ `campaign/submit` ساخت و نهایی‌سازی را یکجا انجام
می‌دهد. خطای نهایی‌سازی پیش‌نویس را نگه می‌دارد و خطای submit آن را حذف می‌کند.
از `scheduledAt: null` در پاسخ نهایی‌سازی به‌تنهایی زمان ارسال را نتیجه نگیرید؛
وضعیت کمپین را هم بررسی کنید. فهرست گیرندگان پس از `recipientsSeeded: true`
آماده است. صفحه‌ها از `1` شروع می‌شوند و نباید از `totalPages` جلوتر بروند.
`reducedCredit` هزینه خالص پس از برگشت اعتبار است. کد وضعیت گیرنده کمپین با
`statusCode` گزارش تحویل فرق دارد.

متد `GetInbox` پیام‌های خوانده‌نشده را می‌دهد و پیام‌های برگشتی را خوانده‌شده
علامت می‌زند؛ آن‌ها را در همین اجرا ذخیره کنید.

---

## آزمایش بدون ارسال پیامک

برای V4 نشانی پایه نمونه را به
`https://www.payam-resan.com/uapi/v4/sandbox` تغییر دهید. `SendMultiple` در این
محیط ارائه نمی‌شود. محیط آزمایشی پیامک نمی‌فرستد و اعتباری مصرف نمی‌کند؛ برای
بررسی کلید واقعی و خطوط مجاز، اطلاعات حساب را از محیط عملیاتی بخوانید.

---

## دو مسیر HTTP

<div dir="rtl">

| | نمونه‌های پیشنهادی RTL | نمونه‌های Indy |
|---|---|---|
| V4 | [examples/v4/](examples/v4/) | [examples/v4-indy/](examples/v4-indy/) |
| سازگاری V3 | [examples/v3/](examples/v3/) | [examples/v3-indy/](examples/v3-indy/) |
| کلاس HTTP | `THTTPClient` | `TIdHTTP` |
| کف نسخه دلفی | XE8 | XE6 برای `System.JSON` |
| TLS روی ویندوز | از خود سیستم | فایل‌های OpenSSL کنار برنامه |

</div>

برای اتصال تازه، نمونه‌های RTL را بردارید. مجموعه‌های Indy برای برنامه‌هایی
هستند که همین حالا از Indy استفاده می‌کنند. در نسخه‌های قدیمی Indy، شکست
handshake ممکن است نیاز به تنظیم `SSLOptions.Method` روی دست‌کم `sslvTLSv1_2` داشته باشد.

---

## استفاده در برنامه

هنگام ساخت بدنه و خواندن پاسخ RTL، `TEncoding.UTF8` را حفظ کنید؛ حذف آن ممکن
است متن فارسی را با کدپیج ویندوز خراب کند. همه درخواست‌ها هدر اختیاری
`source-app: fsc-delphi` دارند تا برنامه فراخوان مشخص باشد.

این‌ها برنامه‌های کنسولی یک‌بارمصرف هستند. در برنامه طولانی‌مدت، کلاینت HTTP،
بدنه JSON و پاسخ تجزیه‌شده را در `try..finally` آزاد کنید. فرزندهای واگذارشده
با `AddPair` یا `AddElement` متعلق به والد هستند؛ فقط والد را آزاد کنید.
مسیر خطای نمونه‌ها با `Halt(1)` کل پردازش را متوقف می‌کند.

شماره موبایل را به `9121112222` یا `989121112222`، بدون صفر ابتدایی یا `+`،
تبدیل کنید. هرجا متد می‌پذیرد، برای هر گیرنده `userTraceId` یکتا بفرستید.
پس از قطع ارتباط، پیش از ارسال دوباره `StatusByUserTraceId` را بررسی کنید.
متدهای قالب تکی ورودی شناسه پی‌گیری ندارند؛ در صورت نیاز از `SendTokenMulti`
با یک گیرنده استفاده کنید. وضعیت‌های در جریان `0`، `1`، `2`، `3` و `10` را
با فاصله چند دقیقه استعلام کنید و روی `statusCode` شرط بگذارید، نه متن فارسی
وضعیت. کد `8` یعنی شناسه پی‌گیری پیدا نشده است.

---

## V3 برای سازگاری و مراجعه

برای اتصال‌های موجود V3، نشانی پایه همان
`https://www.payam-resan.com/api/V3` است. آزمون اتصال را با
[account-info.dpr](examples/v3/account-info.dpr) شروع کنید. بزرگی حروف فیلدهای
V3 مانند `ApiKey`، `Success` و `Result` حفظ شده است؛ شناسه پیام و پی‌گیری عددی
هستند. برای شناسه‌های ارسالی و شماره‌ها `Int64` به کار ببرید.
`Send` با GET و رشته شماره‌های جداشده با کاما کار می‌کند؛ برای ارسال عملیاتی
با شناسه پی‌گیری `SendBulk` را ترجیح دهید. سقف گیرندگان هر درخواست در
`SendBulk`، `SendMultiple` و `SendTokenMulti` برابر ۹۹ است.

عملیات معمول V3 پاسخ HTTP `200` دارند؛ هر دو واریانت `SendTokenSingleConcatParam`
پاسخ‌های `429` و `default` را هم تعریف می‌کنند. پاسخ غیر 2xx ممکن است پاکت معمول
را نداشته باشد؛ پیش از خواندن فیلدها ساختار پاسخ را بررسی کنید.

### همه متدهای V3

<div dir="rtl">

| نمونه | Indy | روش و مسیر | کار |
|---|---|---|---|
| [account-info.dpr](examples/v3/account-info.dpr) | [Indy](examples/v3-indy/account-info.dpr) | `POST /AccountInfo` | اعتبار و خطوط فعال |
| [send.dpr](examples/v3/send.dpr) | [Indy](examples/v3-indy/send.dpr) | `GET /Send` | ارسال ساده با `GET` |
| [send-bulk.dpr](examples/v3/send-bulk.dpr) | [Indy](examples/v3-indy/send-bulk.dpr) | `POST /SendBulk` | یک متن به چند گیرنده، با شناسه پی‌گیری |
| [send-multiple.dpr](examples/v3/send-multiple.dpr) | [Indy](examples/v3-indy/send-multiple.dpr) | `POST /SendMultiple` | متن جدا برای هر گیرنده |
| [token-list.dpr](examples/v3/token-list.dpr) | [Indy](examples/v3-indy/token-list.dpr) | `POST /TokenList` | فهرست قالب‌ها |
| [send-token-single.dpr](examples/v3/send-token-single.dpr) | [Indy](examples/v3-indy/send-token-single.dpr) | `POST /SendTokenSingle` | ارسال قالب به یک شماره |
| [send-token-single-get.dpr](examples/v3/send-token-single-get.dpr) | [Indy](examples/v3-indy/send-token-single-get.dpr) | `GET /SendTokenSingle` | همان، با `GET` |
| [send-token-single-concat-param.dpr](examples/v3/send-token-single-concat-param.dpr) | [Indy](examples/v3-indy/send-token-single-concat-param.dpr) | `POST /SendTokenSingleConcatParam` | مقادیر قالب در رشته `p` با جداکننده نقطه‌ویرگول |
| [send-token-single-concat-param-get.dpr](examples/v3/send-token-single-concat-param-get.dpr) | [Indy](examples/v3-indy/send-token-single-concat-param-get.dpr) | `GET /SendTokenSingleConcatParam` | همان، با `GET` |
| [send-token-multi.dpr](examples/v3/send-token-multi.dpr) | [Indy](examples/v3-indy/send-token-multi.dpr) | `POST /SendTokenMulti` | یک قالب، چند گیرنده |
| [status-by-id.dpr](examples/v3/status-by-id.dpr) | [Indy](examples/v3-indy/status-by-id.dpr) | `POST /StatusById` | وضعیت با شناسه سامانه |
| [status-by-user-trace-id.dpr](examples/v3/status-by-user-trace-id.dpr) | [Indy](examples/v3-indy/status-by-user-trace-id.dpr) | `POST /StatusByUserTraceId` | وضعیت با شناسه خودتان |
| [get-inbox.dpr](examples/v3/get-inbox.dpr) | [Indy](examples/v3-indy/get-inbox.dpr) | `POST /GetInbox` | پیامک‌های رسیده |

</div>

`SendTokenSingleConcatParam` مقادیر را به ترتیب جای‌گاه، در `p` با جداکننده
`;` می‌گیرد. نمونه‌ها از `BARCODE-AAA;شیراز` برای `{1}` و `{2}` قالب `postcode`
استفاده می‌کنند. `TokenList` قالب‌ها را نشان می‌دهد؛ وضعیت `2` یعنی تأییدشده.
متد `GetInbox` نسخه ۳ پیام‌های برگشتی را برای همیشه حذف می‌کند؛ در همین اجرا آن‌ها
را ذخیره کنید. نام فیلد فرستنده در آن `Form` است.

برای آزمایش V3، `V3` را با `V3SandBox` عوض کنید؛ `TokenList` در آن موجود نیست.
این شبیه‌ساز هر کلیدی را می‌پذیرد و اعتبار و خطوط نمونه می‌دهد؛ موفقیت آن،
کلید محیط عملیاتی را تأیید نمی‌کند.

---

## امنیت کلید

کلید یک راز است. آن را از متغیر محیطی `PAYAM_RESAN_API_KEY` بخوانید و در فایل
اجرایی کامپایل نکنید. برای برنامه دسکتاپ نصب‌شده روی دستگاه مشتری، کلید باید
روی سرور تحت کنترل شما باشد و برنامه دسکتاپ آن سرور را صدا بزند. متدهای POST
را ترجیح دهید؛ GET کلید و مقادیر را در نشانی می‌گذارد. اگر کلید لو رفت، آن را
از پنل باطل و کلید تازه صادر کنید.

---

## بررسی کامپایل و گزارش خطا

نمونه‌ها با Free Pascal در حالت سازگاری دلفی و یونیت‌های جایگزین RTL و Indy
بررسی می‌شوند. این کار نحو، شکل فراخوانی‌ها و پردازش پاسخ را می‌سنجد؛ رفتار
زمان اجرای Embarcadero را تأیید نمی‌کند. اولین کامپایل روی RAD Studio شما آزمون
محیط مقصد است. جزئیات در [testing/](testing/) آمده است.

اگر خطای کامپایل یا رفتار متفاوتی دیدید، با ذکر نسخه دلفی، نام نمونه و متن خطا
[issue باز کنید](https://github.com/Mojeshahr/delphi-sms-webservice/issues).

---

## ساختار

<div dir="rtl">

| مسیر | محتوا |
|---|---|
| [examples/v4/](examples/v4/) | ۲۶ عملیات مستقل V4 با `THTTPClient`، پیشنهاد اصلی |
| [examples/v4-indy/](examples/v4-indy/) | همان ۲۶ عملیات با `TIdHTTP` |
| [examples/v3/](examples/v3/) | ۱۳ عملیات V3 برای سازگاری |
| [examples/v3-indy/](examples/v3-indy/) | همان ۱۳ عملیات با Indy |
| [testing/](testing/) | ابزار بررسی روی لینوکس و محدودیت‌های آن |
| [.env.example](.env.example) | نمونه متغیرهای محیطی |

</div>

---

## مستندات و پشتیبانی

راهنمای کامل در [docs.payam-resan.com](https://docs.payam-resan.com) است.
توصیف ماشین‌خوان OpenAPI در
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec) قرار دارد.

سؤال یا خطایی هست؟ [issue باز کنید](https://github.com/Mojeshahr/delphi-sms-webservice/issues)
یا با [پشتیبانی](https://payam-resan.com) تماس بگیرید.

## مجوز

منتشرشده با مجوز MIT. متن کامل در [LICENSE](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>پنل پیامکی پیام رسان - موج شهر</b>&nbsp;
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mojeshahr-dark.svg">
      <img src=".github/assets/mojeshahr-light.svg" width="16" height="16" alt="" align="top">
    </picture>
  </sub>
  <br>
  <sub>
    <a href="https://payam-resan.com">payam-resan.com</a>
    &nbsp;·&nbsp;
    <a href="https://mojeshahr.ir">mojeshahr.ir</a>
  </sub>
</div>
