<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="Payam Resan">
</a>

<h1>Delphi examples for the Payam Resan SMS web service</h1>

Talk to the <a href="https://payam-resan.com"><b>Payam Resan SMS panel</b></a> from Delphi<br>
One runnable file per API method, with no dependencies

[![API](https://img.shields.io/badge/API-V4%20%26%20V3-0a7cbd)](https://payam-resan.com)
[![Delphi](https://img.shields.io/badge/Delphi-XE8%2B-e62e2e)](https://www.embarcadero.com/products/delphi)
[![Dependencies](https://img.shields.io/badge/dependencies-none-2ea44f)](#quick-start-v4-recommended)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<a href="README.md">فارسی</a> · <b>English</b>

</div>

<sub>Looking for another language? The same examples exist for the others at
[github.com/Mojeshahr](https://github.com/Mojeshahr).</sub>

---

V4 is recommended for new integrations. V3 examples remain available for
existing applications and reference.

## Quick start (V4, recommended)

```
git clone https://github.com/Mojeshahr/delphi-sms-webservice.git
cd delphi-sms-webservice

set PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
set PAYAM_RESAN_SENDER=30004040

dcc32 examples\v4\get-account-info.dpr
get-account-info.exe
```

Start with [get-account-info.dpr](examples/v4/get-account-info.dpr). It sends
nothing and spends no credit. If it prints your balance and allowed sender
lines, the key and connection work.

**Requires** Delphi XE8 or later for the `THTTPClient` examples, or XE6 or
later for the Indy examples. Every example is a standalone console program;
no project group, shared client unit or additional package is needed.
`System.JSON` and `System.Net.HttpClient` ship in the RTL.

The examples read environment variables; they do not load
[.env.example](.env.example). Set them in the same terminal before running.
For templates, set `PAYAM_RESAN_TEMPLATE_KEY` to an approved key from `GetToken`
(the default is `verifycode`). Contact changes need `PAYAM_RESAN_GROUP_ID`;
campaign reports and finalization need `PAYAM_RESAN_CAMPAIGN_ID`.

Replace sample recipients and values before using production. Sending and
campaign finalization can spend credit; phonebook operations change account data.

---

## Which V4 method do I want

| If you want to… | Use |
|---|---|
| send one text to several people with tracking ids | `SendBulk` or `Send` (POST) |
| send a different text to each recipient | `SendMultiple` |
| send a 4–8 digit code without a dedicated template | `SendOtp` |
| read a code by phone, including to a landline | `SendVoiceOtp` |
| send an approved template to one number | `SendTokenSingle` (POST) |
| supply template values in one semicolon-separated string | `SendTokenSingleConcatParam` (POST) |
| send a template with tracking ids and different values | `SendTokenMulti` |
| check whether a timed-out send was registered | `StatusByUserTraceId` |
| estimate a campaign before sending | `campaign/draft` |

`Send` and `SendBulk` in V4 both use POST and share the same request and response
schemas. Both accept multiple recipients with individual tracking ids.

---

## The V4 methods (recommended)

The production base URL is `https://www.payam-resan.com/uapi/v4`.
Each operation has one independent example for each HTTP stack.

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

POST JSON uses `apiKey`, `templateKey`, `destination`, `p1`–`p10` or `p`.
The two GET variants use `ApiKey`, `TemplateKey`, `Destination`, `P1`–`P10` or
`P`. Encode query values exactly once with `TNetEncoding.URL.Encode`.
Prefer POST to keep the key and template values out of URLs and server logs.

**Keep IDs as strings.** V4 message, tracking, group and campaign IDs are
strings, including numeric-looking values. Phone numbers and sender lines
remain JSON numbers; use `Int64`. V4 monetary values are in rials.

The response fields are `success`, `errorCode`, `error`, `moreInfo` and
`result`. Check `success` before reading the result. HTTP `200` alone does not
prove success; HTTP `429` and server errors can lack the usual JSON envelope.
`moreInfo` can contain additional quota details. API error `20` is the account's
OTP quota limit; HTTP `429` is a separate request rate limit.

For scheduling, use Tehran local time (`UTC+03:30`) as
`YYYY-MM-DDTHH:mm:ss`, with optional fractional seconds and no `Z` or offset.
`sendTime: null` means immediate sending. Inbox `time` instead uses
`yyyy-MM-dd HH:mm:ss`, also in Tehran time.

Phonebook contacts are matched by `mobile`. Adding a new number and removing
an old one are separate operations; check the addition succeeded first.
Check the returned `errors` array even when `success` is true.
`phonebook/groups` returns metadata and counts; there is no contact-list endpoint.

`campaign/draft` estimates costs without sending. Finalization sends an existing
draft; `campaign/submit` creates and finalizes in one request. A failed
finalization preserves the draft; a failed submission deletes it. A null
`scheduledAt` from finalization alone does not determine the sending time;
also check the campaign status. Campaign recipient lists are ready after
`recipientsSeeded: true`. Pages start at `1`; do not exceed `totalPages`.
`reducedCredit` is net cost after refunds. Campaign recipient status codes use
a separate table from delivery `statusCode` values.

`GetInbox` returns unread messages and marks returned messages as read.
Store them during the same run.

---

## Testing without sending

For V4, change the base URL in an example to
`https://www.payam-resan.com/uapi/v4/sandbox`. `SendMultiple` is unavailable
there. The sandbox sends no SMS and spends no credit; a production account-info
request is the check for your real key and allowed lines.

---

## Two HTTP styles

| | Recommended RTL examples | Indy examples |
|---|---|---|
| V4 | [examples/v4/](examples/v4/) | [examples/v4-indy/](examples/v4-indy/) |
| V3 compatibility | [examples/v3/](examples/v3/) | [examples/v3-indy/](examples/v3-indy/) |
| HTTP class | `THTTPClient` | `TIdHTTP` |
| Minimum Delphi | XE8 | XE6 (`System.JSON`) |
| TLS on Windows | system TLS | OpenSSL DLLs beside the executable |

Use the RTL examples for new integrations. The Indy sets support applications
that already use Indy. On older Indy releases, a failed TLS handshake may
require setting `SSLOptions.Method` to at least `sslvTLSv1_2`.

---

## Using the examples in an application

Keep `TEncoding.UTF8` when constructing request streams and reading RTL
responses. Otherwise Persian text can be corrupted by the Windows code page.
All requests include the optional header
`source-app: fsc-delphi` to identify the calling application.

These are one-shot console programs. In a long-running application, protect
the HTTP client, request payload and parsed response with `try..finally`.
JSON parents own children passed to `AddPair` and `AddElement`; free the parent
only. The examples' `Halt(1)` failure paths stop the process.

Normalize mobile numbers to `9121112222` or `989121112222`, without a leading
zero or `+`. Keep a unique `userTraceId` for each recipient where supported.
After a timeout, check `StatusByUserTraceId` before resending. The single-template
methods have no tracking-id input; use `SendTokenMulti` for one recipient when
tracking is needed. Poll pending delivery codes `0`, `1`, `2`, `3`, `10` after
a few minutes; branch on `statusCode`, not the Persian status description.
Code `8` means the tracking id was not found.

---

## V3 compatibility and reference

For existing V3 integrations, the base URL remains
`https://www.payam-resan.com/api/V3`. Start with
[account-info.dpr](examples/v3/account-info.dpr) to check the connection.
V3 keeps its original field casing (`ApiKey`, `Success`, `Result`) and numeric
message and tracking IDs. Use `Int64` for outbound IDs and phone numbers.
`Send` uses GET and a comma-separated recipient string; prefer `SendBulk` for
production sending with tracking ids. Bulk, multiple and multi-template sends
accept at most 99 recipients per request.

Normal V3 operations document HTTP `200`; both `SendTokenSingleConcatParam`
variants also document `429` and `default` responses. Non-2xx replies may lack
the normal envelope, so validate the response before reading its fields.

### The V3 methods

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

`SendTokenSingleConcatParam` uses `p`, with values separated by `;` in
placeholder order. The examples use `BARCODE-AAA;شیراز` for `{1}` and `{2}` of
`postcode`. `TokenList` lists templates; status `2` means approved.
V3 `GetInbox` permanently removes returned messages; save them in the same run.
Its sender field is spelled `Form`.

For V3 tests, replace `V3` with `V3SandBox`; `TokenList` is unavailable there.
This simulator accepts any key and returns sample credit and lines. Its success
does not verify your production key.

---

## Keeping the key safe

The API key is a secret. Read it from `PAYAM_RESAN_API_KEY`, never compile it
into a binary. For a desktop application installed on customers' machines,
keep the key on a server you control and have the desktop call that server.
Prefer POST methods; GET puts credentials and values in URLs. Revoke a leaked
key in the panel and issue a new one.

---

## Build verification and reporting issues

The examples are checked with Free Pascal in Delphi compatibility mode using
stand-in RTL and Indy units. This checks syntax, call shapes and response
handling; it does not verify Embarcadero's runtime. The first compile on your
RAD Studio is the target-platform test. See [testing/](testing/).

Please [open an issue](https://github.com/Mojeshahr/delphi-sms-webservice/issues)
with your Delphi version, example name and compiler error or unexpected behavior.

---

## Layout

| Path | What it is |
|---|---|
| [examples/v4/](examples/v4/) | 26 standalone V4 operations with `THTTPClient` (recommended) |
| [examples/v4-indy/](examples/v4-indy/) | The same 26 operations with `TIdHTTP` |
| [examples/v3/](examples/v3/) | 13 V3 operations for compatibility |
| [examples/v3-indy/](examples/v3-indy/) | The same 13 V3 operations with Indy |
| [testing/](testing/) | Linux verification harness and its limitations |
| [.env.example](.env.example) | Environment variable template |

---

## Documentation and support

The full guide is at [docs.payam-resan.com](https://docs.payam-resan.com).
The machine-readable OpenAPI description is in
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec).

Question or bug? [Open an issue](https://github.com/Mojeshahr/delphi-sms-webservice/issues)
or contact [support](https://payam-resan.com).

## License

Released under the MIT license. Full text in [LICENSE](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>Payam Resan SMS Panel - Moje Shahr</b>&nbsp;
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
