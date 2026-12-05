// V4 /SendTokenMulti - یک قالب، چند گیرنده، مقادیر متفاوت.
//
// نسخه Indy؛ به OpenSSL کنار فایل اجرایی نیاز دارد.
// اگر آزادید انتخاب کنید، examples/v4/ را بردارید.
//   set PAYAM_RESAN_API_KEY=...
//   send-token-multi.exe
program SendTokenMultiIndy;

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
  TemplateKey: string;
  Payload: TJSONObject;
  Recipients: TJSONArray;
  First: TJSONObject;
  Parameters: TJSONArray;
  Second: TJSONObject;
  Body: TStringStream;
  Response, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
begin
  TemplateKey := GetEnvironmentVariable('PAYAM_RESAN_TEMPLATE_KEY');
  if TemplateKey = '' then
    TemplateKey := 'verifycode';

  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('templateKey', TemplateKey);
  Recipients := TJSONArray.Create;
  First := TJSONObject.Create;
  First.AddPair('destination', Int64(9121112222));
  First.AddPair('userTraceId', '1001');
  Parameters := TJSONArray.Create;
  Parameters.Add('123456');
  First.AddPair('parameters', Parameters);
  Recipients.AddElement(First);
  Second := TJSONObject.Create;
  Second.AddPair('destination', Int64(9121113333));
  Second.AddPair('userTraceId', '1002');
  Parameters := TJSONArray.Create;
  Parameters.Add('654321');
  Second.AddPair('parameters', Parameters);
  Recipients.AddElement(Second);
  Payload.AddPair('recipients', Recipients);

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
    Answer := Http.Post('https://www.payam-resan.com/uapi/v4/SendTokenMulti', Body);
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

  if not (Response.GetValue('result') is TJSONArray) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  Items := Response.GetValue('result').AsArray;
  for Index := 0 to Items.Count - 1 do
  begin
    Item := Items.Items[Index];
    Writeln(Item.GetValue('userTraceId').Value, ' => شناسه ', Item.GetValue('id').Value);
    Writeln('پارت: ', Item.GetValue('parts').Value, '، هزینه: ', Item.GetValue('credit').Value, ' ریال');
    Writeln('خط: ', Item.GetValue('sender').Value, '، متن نهایی: ', Item.GetValue('finalText').Value);
  end;

  Ssl.Free;
  Http.Free;
end.
// docs:end
