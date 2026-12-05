# Contributing

Maintainer notes for this repository: the rules that keep the examples
consistent with the other language repositories and with the documentation site.

For a new integration, start with the V4 examples in [README.md](README.md)
or [README.en.md](README.en.md). This file is about changing the examples.

## Recommended API version: V4

V4 is the primary version for new integrations. Quick starts, method selection,
request and response examples, and integration guidance use V4. Keep both
READMEs in step, with the complete V4 method table first and a separate,
complete V3 table in the compatibility section.

Use [examples/v4/](examples/v4/) as the default implementation and
[examples/v4-indy/](examples/v4-indy/) for applications already using Indy.
Preserve V3 examples for existing integrations and label V3-specific behavior
as compatibility guidance. The full method lists are in the
[V4 table](README.en.md#the-v4-methods-recommended) and
[V3 table](README.en.md#the-v3-methods).

## Rule one: no dependencies

An example runs with a stock Delphi and nothing else. `System.Net.HttpClient`,
`System.JSON` and `System.NetEncoding` are all in the RTL, so there is no
component to install and nothing from GetIt. A reader copies the file into
their project and it builds.

The same rule rules out helpers from this repository. There is no shared client
unit here and there should not be one: a function defined in `utils/` means
nothing to somebody reading the file on the documentation site.

## Rule two: two HTTP variants per version

V4 is the recommended version: [examples/v4/](examples/v4/) uses `THTTPClient`
and [examples/v4-indy/](examples/v4-indy/) uses `TIdHTTP`. Both have 26 operations.
The V3 compatibility sets, [examples/v3/](examples/v3/) and
[examples/v3-indy/](examples/v3-indy/), each have 13 operations.

Within each version, both HTTP sets carry the same file names. A change to a
method's payload, field names or output belongs in both variants.

Only the HTTP call differs. The JSON building and reading, the success check
and the printed output are identical on purpose.

## Rule three: the file name and the program name differ

The reference page slug is kebab-case, so the file is `send-bulk.dpr`, while
Pascal needs an identifier, so the program is `SendBulk`. The Indy set appends
`Indy` to the program name so the two can sit in one project group without a
clash. The file name is what ties an example to its documentation page and is
never changed to match the identifier.

## Rule four: the examples are the documentation

Each file carries `// docs:start` and `// docs:end`. The region between them is
lifted verbatim into the method's page on docs.payam-resan.com, so it is read by
people who have never seen this repository.

Two consequences:

- **Full-line comments are stripped** when the region is lifted. Anything the
  reader must see has to be code. The success check is an `if`, not a note.
- The file name matches the reference page slug exactly. A path with two
  variants gets two files, the plain name for `POST` and a `-get` suffix for
  `GET`.

The API reference is available at [docs.payam-resan.com](https://docs.payam-resan.com).

## Rule five: check the response envelope

V4 uses `success`, `errorCode`, `error`, `moreInfo` and `result`. Validate the
JSON envelope before reading fields; HTTP `429` and server errors can lack it.
HTTP `200` alone does not establish success. Each V4 operation documents `200`,
`429` and `default` responses; `default` describes other HTTP errors rather than
a numeric status code. Read `moreInfo` when present on an API failure.

```pascal
if not SameText(Response.GetValue('success').Value, 'true') then
begin
  Writeln('ناموفق. کد ', Response.GetValue('errorCode').Value,
          ': ', Response.GetValue('error').Value);
  Halt(1);
end;
```

`SameText` rather than `<>` is deliberate. The comparison is against a JSON
boolean rendered as text, and the harness found one implementation returning
`True` where Delphi returns `true`. Case-insensitive costs nothing and removes
a whole class of surprise.

## Rule six: build the body with TEncoding.UTF8

```pascal
Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
```

Leave the encoding off and the Persian text goes out in the default Windows
codepage, so the message arrives as question marks. This is the single most
likely thing to be dropped when someone adapts an example.

## V4 request and response fields

V4 POST fields use lower camel case; the two template GET variants use
`ApiKey`, `TemplateKey`, `Destination`, `P1`–`P10` or `P`. V4 IDs are strings;
phone numbers and sender lines are JSON numbers built with `Int64`. V4 money
is in rials, and scheduled times use Tehran local time without `Z` or an offset.
`Send` and `SendBulk` both use POST; their request and response schemas match.
Start a connection check with `GetAccountInfo`; use `GetToken` to list templates.

```bat
set PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
dcc32 examples\v4\get-account-info.dpr
get-account-info.exe
```

Every request includes the header `source-app: fsc-delphi`.
Keep it on GET requests too. Keep each example self-contained and use the
existing HTTP, UTF-8 stream and JSON patterns.

## Rule seven: a version is a folder

A new service version means a new `examples/v<n>/`. No file inside an existing
version folder is moved or renamed; older versions still have users.

## Secrets

The key comes from `PAYAM_RESAN_API_KEY` in the environment. No key, no real
phone number and no customer name goes into a file here, not even a dead one.
Example numbers are `9121112222` upward and the example key is
`123456-XXXXXXXXXXXXXXX`.

## Layout

| Path | What it holds |
|---|---|
| [examples/v4/](examples/v4/) | 26 standalone V4 operations using `THTTPClient` (recommended) |
| [examples/v4-indy/](examples/v4-indy/) | the same V4 operations using `TIdHTTP` |
| [examples/v3/](examples/v3/) | V3 compatibility operations using `THTTPClient` |
| [examples/v3-indy/](examples/v3-indy/) | the same with `TIdHTTP` |
| [testing/](testing/) | the Linux build harness, and what it does and does not prove |
| [.env.example](.env.example) | the environment variables the examples read |

## Before every commit

```bash
docker run --rm -v "$PWD:/w:ro" \
  -w /w fpc-check bash testing/run.sh
docker run --rm -v "$PWD:/w:ro" \
  -w /w fpc-check bash testing/run-indy.sh
docker run --rm -v "$PWD:/w:ro" \
  -w /w fpc-check bash testing/run-failure.sh
docker run --rm -v "$PWD:/w:ro" \
  -w /w fpc-check bash testing/run-response-checks.sh
```

Read [testing/README.md](testing/README.md) first. That harness is not a real
Delphi build, and the difference matters when judging what a green run means.

For V4 sandbox calls use `https://www.payam-resan.com/uapi/v4/sandbox`;
`SendMultiple` is unavailable there. The local stub never contacts the service.

## V3 compatibility and reference

V3 keeps its existing endpoints, PascalCase JSON fields (`ApiKey`, `Success`,
`ErrorCode`, `Error`, `Result`) and numeric IDs. Keep using `Int64` for outbound
IDs and phone numbers in these examples. V3 `Send` uses GET and a comma-separated
recipient string; this does not describe V4 `Send`.

Normal V3 operations document HTTP `200`; both `SendTokenSingleConcatParam`
variants also document `429` and `default`, whose replies may lack the envelope.
The V3 sandbox base is `https://www.payam-resan.com/api/V3SandBox`, where
`TokenList` is unavailable. Unlike V4's read marking, V3 `GetInbox` permanently
removes the returned messages and spells the sender field `Form`.

## Git

Semantic messages, `type(scope): subject`, with no explanatory body and no
attribution trailer. Commits here are authored as Payam Resan.
