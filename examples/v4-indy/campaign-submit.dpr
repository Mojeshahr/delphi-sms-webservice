// V4 /campaign/submit - ساخت و نهایی‌سازی کمپین در یک درخواست؛ ممکن است اعتبار مصرف شود.
//
// نسخه Indy؛ به OpenSSL کنار فایل اجرایی نیاز دارد.
// اگر آزادید انتخاب کنید، examples/v4/ را بردارید.
//   set PAYAM_RESAN_API_KEY=...
//   campaign-submit.exe
program CampaignSubmitIndy;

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
  Recipients: TJSONArray;
  PhoneBookGroupIds: TJSONArray;
  Body: TStringStream;
  Response, Detail: TJSONValue;
begin
  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('title', 'کمپین نمونه');
  Payload.AddPair('note', 'نمونه اتصال Delphi');
  Payload.AddPair('sender', StrToInt64(GetEnvironmentVariable('PAYAM_RESAN_SENDER')));
  Payload.AddPair('text', 'سفارش شما ثبت شد.');
  Payload.AddPair('sendTime', TJSONNull.Create);
  Recipients := TJSONArray.Create;
  Recipients.Add(Int64(9121112222));
  Payload.AddPair('recipients', Recipients);
  PhoneBookGroupIds := TJSONArray.Create;
  Payload.AddPair('phoneBookGroupIds', PhoneBookGroupIds);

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
    Answer := Http.Post('https://www.payam-resan.com/uapi/v4/campaign/submit', Body);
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
  Writeln('کمپین: ', Detail.GetValue('campaignId').Value);
  Writeln('وضعیت: ', Detail.GetValue('status').Value, '، ', Detail.GetValue('statusTitle').Value);
  if Detail.GetValue('scheduledAt') is TJSONNull then
    Writeln('زمان ارسال: فوری')
  else
    Writeln('زمان ارسال: ', Detail.GetValue('scheduledAt').Value);

  Ssl.Free;
  Http.Free;
end.
// docs:end
