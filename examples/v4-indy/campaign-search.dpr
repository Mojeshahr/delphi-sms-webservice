// V4 /campaign/search - جست‌وجوی کمپین‌ها، یک صفحه در هر درخواست.
//
// نسخه Indy؛ به OpenSSL کنار فایل اجرایی نیاز دارد.
// اگر آزادید انتخاب کنید، examples/v4/ را بردارید.
//   set PAYAM_RESAN_API_KEY=...
//   campaign-search.exe
program CampaignSearchIndy;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  Classes,
  System.JSON,
  IdHTTP,
  IdSSLOpenSSL;

// docs:start
var
  Http: TIdHTTP;
  Ssl: TIdSSLIOHandlerSocketOpenSSL;
  Answer: string;
  Payload: TJSONObject;
  Body: TStringStream;
  Response, Detail, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
begin
  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('titleContains', TJSONNull.Create);
  Payload.AddPair('noteContains', TJSONNull.Create);
  Payload.AddPair('state', TJSONNull.Create);
  Payload.AddPair('createdFrom', TJSONNull.Create);
  Payload.AddPair('createdTo', TJSONNull.Create);
  Payload.AddPair('page', Int64(1));

  Http := TIdHTTP.Create(nil);
  Ssl := TIdSSLIOHandlerSocketOpenSSL.Create(nil);
  Http.IOHandler := Ssl;
  Http.ConnectTimeout := 30000;
  Http.ReadTimeout := 30000;
  Http.Request.CustomHeaders.Values['source-app'] := 'fsc-delphi';
  Http.Request.ContentType := 'application/json';
  Http.Request.Charset := 'utf-8';

  Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
  try
    Answer := Http.Post('https://www.payam-resan.com/uapi/v4/campaign/search', Body);
  finally
    Body.Free;
  end;

  Response := TJSONObject.ParseJSONValue(Answer);

  if Response = nil then
  begin
    Writeln('پاسخ JSON معتبر نیست.');
    Halt(1);
  end;
  if (Response.GetValue('success') = nil) or
     (Response.GetValue('errorCode') = nil) or
     (Response.GetValue('error') = nil) or
     (Response.GetValue('moreInfo') = nil) or
     (Response.GetValue('result') = nil) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;
  if not (SameText(Response.GetValue('success').ToJSON, 'true') or
          SameText(Response.GetValue('success').ToJSON, 'false')) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  if not SameText(Response.GetValue('success').Value, 'true') then
  begin
    if not (Response.GetValue('moreInfo') is TJSONNull) then
      Writeln('جزئیات: ', Response.GetValue('moreInfo').Value);
    Writeln('ناموفق. کد ', Response.GetValue('errorCode').Value,
            ': ', Response.GetValue('error').Value);
    Halt(1);
  end;

  if not (Response.GetValue('result') is TJSONObject) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  Detail := Response.GetValue('result');
  Writeln('صفحه ', Detail.GetValue('page').Value, ' از ', Detail.GetValue('totalPages').Value,
          '، کل: ', Detail.GetValue('totalCount').Value);
  Items := Detail.GetValue('items').AsArray;
  for Index := 0 to Items.Count - 1 do
  begin
    Item := Items.Items[Index];
    Writeln(Item.GetValue('campaignId').Value, ': ', Item.GetValue('title').Value, '، ', Item.GetValue('statusTitle').Value);
  end;
  // برای صفحه بعد page را زیاد کنید؛ از totalPages جلوتر نروید.

  Ssl.Free;
  Http.Free;
end.
// docs:end
