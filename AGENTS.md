# Working with this repository

You are looking at runnable Delphi examples for the **Payam Resan** SMS web
service (`www.payam-resan.com`), an Iranian SMS provider. **V4 is the recommended
and primary API version.** V3 remains available for compatibility and reference.
Someone is probably asking you to add SMS to a Delphi application — often an
existing business, accounting or inventory program.

Copy the example that matches the method, adapt it, and keep the rules below.

## Read this first: these were not built on real Delphi

The Delphi compiler is Windows-only and commercial, so the examples here were
compiled and run with Free Pascal in Delphi compatibility mode, not with
`dcc32`. That checks syntax, structure and call signatures. It does **not**
prove that Embarcadero's implementation behaves identically — if a signature was
read wrongly, the same mistake sits in both the stand-in and the example and the
test still passes.

So: treat these as a correct shape, not as a verified build. Tell the user that
the first compile on their RAD Studio is the real test, and that a compiler error
here is worth reporting as an issue rather than working around silently.

## Which set to use

V4 has 26 operations in each of two HTTP variants:

| | [examples/v4/](examples/v4/) | [examples/v4-indy/](examples/v4-indy/) |
|---|---|---|
| HTTP | `THTTPClient` | `TIdHTTP` + `TIdSSLIOHandlerSocketOpenSSL` |
| TLS on Windows | from the system | OpenSSL DLLs beside the binary |
| Minimum | XE8 | XE6 |

**Take [examples/v4/](examples/v4/) unless the user's project already runs on Indy.**
Getting OpenSSL in place is the most common source of trouble on the Indy path: that
handler needs the OpenSSL DLLs next to the executable, and their absence is the
usual failure. The Indy set exists for the developer maintaining older software
where adding a second HTTP stack is a nuisance.

Both sets read JSON with `System.JSON`, which has been in the RTL since XE6, so
the Indy set does **not** lower the floor to Delphi 7. Below XE6 the JSON part
has to be replaced with something like SuperObject.

The Indy examples configure no TLS version explicitly. On an older Indy whose
default is SSLv3/TLS 1.0, the handshake will simply fail against this service —
set `SSLOptions.Method` to at least `sslvTLSv1_2` if that happens.

## Running one

```bat
set PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
set PAYAM_RESAN_SENDER=30004040

dcc32 examples\v4\get-account-info.dpr
get-account-info.exe
```

There is no `.dproj` and no project group: every example is a bare
`{$APPTYPE CONSOLE}` program. Start with
[get-account-info.dpr](examples/v4/get-account-info.dpr) — it sends nothing,
spends no credit, and answering proves the key and the connection.

The file name is kebab-case to match the documentation page; the program
identifier inside is Pascal (`SendBulk`). In the Indy set the identifier gets an
`Indy` suffix so both can sit in one project group.

## Rule 1: `TEncoding.UTF8` on the request body

This is the single thing most often dropped when someone adapts an example, and
Persian text is silently mangled when it is:

```pascal
Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
```

On the way back, the `THTTPClient` set uses
`Answer.ContentAsString(TEncoding.UTF8)`. The Indy set relies on
`Http.Request.Charset := 'utf-8'` instead.

## Rule 2: validate the V4 envelope and check `success`

V4 returns `success`, `errorCode`, `error`, `moreInfo` and `result`. Every
operation documents HTTP `200`, `429` and `default` responses. A `200` can carry
an API failure; other HTTP responses may lack the normal envelope. Validate the
JSON and envelope before reading fields. Read `moreInfo` when an API failure
includes extra quota details.

The examples compare with `SameText`, deliberately — one implementation was
found returning `True` where Delphi writes `true`, and a case-insensitive
comparison costs nothing and removes a whole class of surprise.

`errorCode` is only meaningful when `success` is false.

## Rule 3: `.Value` reads scalar JSON values as strings

`GetValue('X').Value` is a `string`, even for numbers and booleans. So codes are
compared as text, or converted first:

```pascal
Code := StrToIntDef(Message.GetValue('statusCode').Value, -1);
```

Arrays come through `Response.GetValue('result').AsArray` into a `TJSONArray`
and are walked by index.

## Rule 4: phone numbers and sender lines use `Int64`

A ten-digit Iranian mobile number overflows a 32-bit integer. Build phone
numbers and sender lines as JSON numbers with `Int64`:

```pascal
First.AddPair('destination', Int64(9121112222));
Payload.AddPair('sender', StrToInt64(GetEnvironmentVariable('PAYAM_RESAN_SENDER')));
```

V4 message IDs, tracking IDs, group IDs and campaign IDs are strings, even
when they contain only digits. Do not convert them to numbers:

```pascal
First.AddPair('userTraceId', '1001');
```

## Rule 5: object lifetime here is wrong for a service

The examples are one-shot console programs, so they are loose about freeing:
only the `TStringStream` is protected with `try..finally`, the client is freed
by a bare statement at the end, and `Payload` and the parsed `Response` are
never freed at all. `Halt(1)` on the failure path skips the cleanup entirely.

**Do not paste that into a long-running application.** Wrap the client, the
payload and the parsed response in `try..finally` blocks. Child objects handed
to a parent with `AddPair` or `AddElement` are owned by the parent — free the
parent only, never the children.

## Rule 6: the key never leaves the machine you control

`GetEnvironmentVariable('PAYAM_RESAN_API_KEY')`. Never compile it into the
binary: a string in an executable is trivially extracted with a hex editor. For
a desktop program installed on customers' machines, the key belongs on a server
the user controls, with the desktop app calling that server.

Prefer POST for both single-template methods. Their GET variants place the
key and template values in the URL and server logs. V4 `Send` uses POST.
Every request includes the header `source-app: fsc-delphi`.

## Rule 7: choose a V4 method

`Send` and `SendBulk` both send one text to several recipients with tracking
IDs using POST. `SendMultiple` gives each recipient a separate text and sender.
For a 4–8 digit code without a dedicated template, use `SendOtp` or
`SendVoiceOtp`; voice also accepts landlines. For approved templates, use
`SendTokenSingle`, `SendTokenSingleConcatParam` or `SendTokenMulti`.
`GetToken` lists templates; it does not generate a login token. Template status
`2` means approved; `1` is pending, `3` rejected and `4` permanently rejected.

### All V4 methods (recommended)

| Example | Indy | HTTP and path | What it does |
|---|---|---|---|
| [get-account-info.dpr](examples/v4/get-account-info.dpr) | [Indy](examples/v4-indy/get-account-info.dpr) | `POST /GetAccountInfo` | Balance and allowed sender lines |
| [send.dpr](examples/v4/send.dpr) | [Indy](examples/v4-indy/send.dpr) | `POST /Send` | One text to recipients with tracking ids |
| [send-bulk.dpr](examples/v4/send-bulk.dpr) | [Indy](examples/v4-indy/send-bulk.dpr) | `POST /SendBulk` | One text to many recipients |
| [send-multiple.dpr](examples/v4/send-multiple.dpr) | [Indy](examples/v4-indy/send-multiple.dpr) | `POST /SendMultiple` | A different text per recipient |
| [send-otp.dpr](examples/v4/send-otp.dpr) | [Indy](examples/v4-indy/send-otp.dpr) | `POST /SendOtp` | A 4–8 digit SMS code without a dedicated template |
| [send-voice-otp.dpr](examples/v4/send-voice-otp.dpr) | [Indy](examples/v4-indy/send-voice-otp.dpr) | `POST /SendVoiceOtp` | A 4–8 digit code by voice; also accepts landlines |
| [send-token-multi.dpr](examples/v4/send-token-multi.dpr) | [Indy](examples/v4-indy/send-token-multi.dpr) | `POST /SendTokenMulti` | One approved template to several recipients |
| [send-token-single.dpr](examples/v4/send-token-single.dpr) | [Indy](examples/v4-indy/send-token-single.dpr) | `POST /SendTokenSingle` | A template with individual parameters |
| [send-token-single-get.dpr](examples/v4/send-token-single-get.dpr) | [Indy](examples/v4-indy/send-token-single-get.dpr) | `GET /SendTokenSingle` | The same, with query parameters |
| [send-token-single-concat-param.dpr](examples/v4/send-token-single-concat-param.dpr) | [Indy](examples/v4-indy/send-token-single-concat-param.dpr) | `POST /SendTokenSingleConcatParam` | A template with semicolon-separated parameters |
| [send-token-single-concat-param-get.dpr](examples/v4/send-token-single-concat-param-get.dpr) | [Indy](examples/v4-indy/send-token-single-concat-param-get.dpr) | `GET /SendTokenSingleConcatParam` | The same, with query parameters |
| [get-token.dpr](examples/v4/get-token.dpr) | [Indy](examples/v4-indy/get-token.dpr) | `POST /GetToken` | Templates and approval statuses; does not generate a login token |
| [status-by-id.dpr](examples/v4/status-by-id.dpr) | [Indy](examples/v4-indy/status-by-id.dpr) | `POST /StatusById` | Delivery status by message ids |
| [status-by-user-trace-id.dpr](examples/v4/status-by-user-trace-id.dpr) | [Indy](examples/v4-indy/status-by-user-trace-id.dpr) | `POST /StatusByUserTraceId` | Delivery status by your tracking ids |
| [get-inbox.dpr](examples/v4/get-inbox.dpr) | [Indy](examples/v4-indy/get-inbox.dpr) | `POST /GetInbox` | Unread messages; returned messages are marked read |
| [phonebook-groups.dpr](examples/v4/phonebook-groups.dpr) | [Indy](examples/v4-indy/phonebook-groups.dpr) | `POST /phonebook/groups` | List phonebook groups |
| [phonebook-group.dpr](examples/v4/phonebook-group.dpr) | [Indy](examples/v4-indy/phonebook-group.dpr) | `POST /phonebook/group` | Create a group |
| [phonebook-group-with-contacts.dpr](examples/v4/phonebook-group-with-contacts.dpr) | [Indy](examples/v4-indy/phonebook-group-with-contacts.dpr) | `POST /phonebook/group-with-contacts` | Create a group with contacts |
| [phonebook-contacts.dpr](examples/v4/phonebook-contacts.dpr) | [Indy](examples/v4-indy/phonebook-contacts.dpr) | `POST /phonebook/contacts` | Add or update group contacts |
| [phonebook-contacts-remove.dpr](examples/v4/phonebook-contacts-remove.dpr) | [Indy](examples/v4-indy/phonebook-contacts-remove.dpr) | `POST /phonebook/contacts/remove` | Remove group contacts |
| [campaign-draft.dpr](examples/v4/campaign-draft.dpr) | [Indy](examples/v4-indy/campaign-draft.dpr) | `POST /campaign/draft` | Create a draft and cost estimate without sending |
| [campaign-draft-finalize.dpr](examples/v4/campaign-draft-finalize.dpr) | [Indy](examples/v4-indy/campaign-draft-finalize.dpr) | `POST /campaign/draft/finalize` | Finalize a draft for sending |
| [campaign-submit.dpr](examples/v4/campaign-submit.dpr) | [Indy](examples/v4-indy/campaign-submit.dpr) | `POST /campaign/submit` | Create and finalize a campaign in one request |
| [campaign-get.dpr](examples/v4/campaign-get.dpr) | [Indy](examples/v4-indy/campaign-get.dpr) | `POST /campaign/get` | Campaign progress and costs |
| [campaign-search.dpr](examples/v4/campaign-search.dpr) | [Indy](examples/v4-indy/campaign-search.dpr) | `POST /campaign/search` | Search campaigns, one page at a time |
| [campaign-recipients.dpr](examples/v4/campaign-recipients.dpr) | [Indy](examples/v4-indy/campaign-recipients.dpr) | `POST /campaign/recipients` | Campaign recipients and their statuses, one page at a time |

## Rule 8: phone numbers have no leading zero

The service wants `9121112222` or `989121112222`. Users type `09121112222` or
`+989121112222`. Normalise before sending, or you get error `13`.

Use the recipient limits documented for the V4 method and account.

## Rule 9: encode the query exactly once

V4 POST fields use `apiKey`, `templateKey`, `destination`, `p1`–`p10` or `p`.
The two single-template GET variants use `ApiKey`, `TemplateKey`, `Destination`,
`P1`–`P10` or `P`. Preserve the casing documented for each operation.

`TNetEncoding.URL.Encode` encodes exactly once. Pre-encoding was a real bug here
before it was caught: Persian text came out as `%C3%9A%C2%A9` where `%DA%A9` was
meant, and the SMS arrived as gibberish.

## Rule 10: send a string `userTraceId` where supported

Use the user's own record ID as a string. After a timeout, check
`StatusByUserTraceId` before resending. A returned `statusCode` of `8` means the
ID was not found. Both status methods take arrays of string IDs.

`SendTokenSingle` and `SendTokenSingleConcatParam` have no tracking-ID input.
If a trace ID is needed for a single template recipient, use `SendTokenMulti`
with one recipient. `SendOtp` and `SendVoiceOtp` also accept `userTraceId`.

## Rule 11: use V4 error meanings

V4 API error `20` is `OtpApiLimitReached`, the user's OTP quota. It is separate
from HTTP `429`, which signals a request rate limit. Quotas and sending limits
depend on the account. Do not use the V3 error table to interpret V4 failures.
For an unclear send outcome, query by tracking ID before resending.

## Rule 12: delivery status is a poll, not a callback

Status codes `0`, `1`, `2`, `3` and `10` mean still in flight — query again
later, and not more often than every few minutes. Code `8` means not found;
codes `17`–`21` represent not-sent outcomes.
Use the V4 status table for other codes; do not guess an unknown code.
Branch on `statusCode`, never on the `status` text, which is Persian prose meant
for humans and can change.

## Rule 13: save V4 inbox messages during retrieval

V4 `GetInbox` returns unread messages and marks returned messages as read.
Store the results during the same run. The sender field is `from`; `time` uses
`yyyy-MM-dd HH:mm:ss` in Tehran local time.

## V4 campaigns and phonebook

`campaign/draft` estimates cost without sending. Finalization submits an
existing draft; `campaign/submit` creates and finalizes in one request. Failed
finalization preserves the draft; failed submission deletes it. A null
`scheduledAt` from finalization alone does not establish the sending time;
check status as well. Wait for `recipientsSeeded: true` before listing campaign
recipients. Pages start at `1` and end at `totalPages`.

Campaign recipient statuses have their own table and are not delivery
`statusCode` values. `reducedCredit` is net cost after refunds; V4 money is in
rials. Scheduled times use Tehran local time, `UTC+03:30`, in
`YYYY-MM-DDTHH:mm:ss` format, optionally with fractional seconds and without
`Z` or an offset. `sendTime: null` means immediate sending.

Phonebook contacts are matched by `mobile`. Check the returned row `errors`
even when `success` is true. Adding a replacement number and removing the old
one are separate operations; confirm the addition succeeded first.
`phonebook/groups` returns metadata and counts, not a contact list.

## Testing V4 without spending credit

Change the base URL to `https://www.payam-resan.com/uapi/v4/sandbox`.
`SendMultiple` is unavailable there. Use production `GetAccountInfo` to verify
the real key and allowed sender lines. The local tests in [testing/](testing/)
use a fake server and do not contact the service.

## V3 compatibility and reference

Use [examples/v3/](examples/v3/) and [examples/v3-indy/](examples/v3-indy/) for
existing V3 integrations. Their production base is
`https://www.payam-resan.com/api/V3`. Start with
[account-info.dpr](examples/v3/account-info.dpr) for a connection check.

V3 keeps PascalCase JSON (`ApiKey`, `Success`, `ErrorCode`, `Error`, `Result`)
and numeric message and tracking IDs. Build outbound IDs and phone numbers
with `Int64`. Normal V3 operations document HTTP `200`; both
`SendTokenSingleConcatParam` variants also document `429` and `default`, whose
replies may lack the usual envelope.

V3 `Send` uses GET and a comma-separated recipient string; prefer `SendBulk`
for sending with tracking IDs. `SendBulk`, `SendMultiple` and `SendTokenMulti`
accept at most 99 recipients per request. OTP normally uses an approved
`SendTokenSingle` template; `TokenList` lists the account's templates.
`SendTokenSingle` has no trace-ID input; use `SendTokenMulti` with one recipient
when a trace ID is needed. The concat-template method also has no trace-ID
input; its returned `UserTraceId` is nullable and determined by the service.

V3 `GetInbox` retrieves the entire current inbox and permanently removes the
returned messages. Later calls cannot retrieve them again. Store them in the
same run. Its sender field is spelled `Form`, not `From`.

V3 error `20` is a request rate limit. Errors `1`, `2`, `3`, `6`, `8`, `9`,
`10`, `11`, `12`, `13`, `14` and `19` need their cause fixed before retrying;
`19` is insufficient credit and `10` an IP outside the allowlist. For error
`100` or an unknown outcome, query `StatusByUserTraceId` before resending.

The V3 sandbox base is `https://www.payam-resan.com/api/V3SandBox`.
`TokenList` is unavailable there. It accepts any key and returns simulated
credit (`1234567`) and sender lines; success does not verify a production key.

### All V3 methods (compatibility)

| Example | Indy | HTTP and path | What it does |
|---|---|---|---|
| [account-info.dpr](examples/v3/account-info.dpr) | [Indy](examples/v3-indy/account-info.dpr) | `POST /AccountInfo` | Credit and active lines |
| [send.dpr](examples/v3/send.dpr) | [Indy](examples/v3-indy/send.dpr) | `GET /Send` | Simple send over `GET` |
| [send-bulk.dpr](examples/v3/send-bulk.dpr) | [Indy](examples/v3-indy/send-bulk.dpr) | `POST /SendBulk` | One text to many recipients, with tracking ids |
| [send-multiple.dpr](examples/v3/send-multiple.dpr) | [Indy](examples/v3-indy/send-multiple.dpr) | `POST /SendMultiple` | A separate text per recipient |
| [token-list.dpr](examples/v3/token-list.dpr) | [Indy](examples/v3-indy/token-list.dpr) | `POST /TokenList` | The account's templates |
| [send-token-single.dpr](examples/v3/send-token-single.dpr) | [Indy](examples/v3-indy/send-token-single.dpr) | `POST /SendTokenSingle` | Send a template to one number |
| [send-token-single-get.dpr](examples/v3/send-token-single-get.dpr) | [Indy](examples/v3-indy/send-token-single-get.dpr) | `GET /SendTokenSingle` | The same, over `GET` |
| [send-token-single-concat-param.dpr](examples/v3/send-token-single-concat-param.dpr) | [Indy](examples/v3-indy/send-token-single-concat-param.dpr) | `POST /SendTokenSingleConcatParam` | Template values in one semicolon-separated `p` string |
| [send-token-single-concat-param-get.dpr](examples/v3/send-token-single-concat-param-get.dpr) | [Indy](examples/v3-indy/send-token-single-concat-param-get.dpr) | `GET /SendTokenSingleConcatParam` | The same, over `GET` |
| [send-token-multi.dpr](examples/v3/send-token-multi.dpr) | [Indy](examples/v3-indy/send-token-multi.dpr) | `POST /SendTokenMulti` | One template, many recipients |
| [status-by-id.dpr](examples/v3/status-by-id.dpr) | [Indy](examples/v3-indy/status-by-id.dpr) | `POST /StatusById` | Status by the service's id |
| [status-by-user-trace-id.dpr](examples/v3/status-by-user-trace-id.dpr) | [Indy](examples/v3-indy/status-by-user-trace-id.dpr) | `POST /StatusByUserTraceId` | Status by your own id |
| [get-inbox.dpr](examples/v3/get-inbox.dpr) | [Indy](examples/v3-indy/get-inbox.dpr) | `POST /GetInbox` | Messages people sent to your lines |

## Where the authoritative answers are

- Method reference and error tables: <https://docs.payam-resan.com>
- Machine-readable OpenAPI: <https://github.com/Mojeshahr/sms-webservice-spec>

If the spec and these examples ever disagree, the spec wins — report it as a bug
rather than guessing.
