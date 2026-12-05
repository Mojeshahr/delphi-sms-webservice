// SendTokenMulti - نسخه Indy.
//
// این نسخه برای پروژه‌هایی است که کل لایه شبکه‌شان روی Indy سوار است. اگر
// آزادید انتخاب کنید، examples/v3/ را بردارید که به RTL خود دلفی تکیه می‌کند
// و تنظیم OpenSSL نمی‌خواهد. شرح کامل متد در فایل هم‌نام مجموعه اصلی آمده.
//
// روی ویندوز، TIdSSLIOHandlerSocketOpenSSL به فایل‌های OpenSSL کنار برنامه
// نیاز دارد. نبودشان رایج‌ترین خطای این مسیر است.
//
//   set PAYAM_RESAN_API_KEY=...
//   send-token-multi.exe
program SendTokenMultiIndy;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  Classes,
  IdHTTP,
  IdSSLOpenSSL,
  System.JSON;

// docs:start
var
  Http: TIdHTTP;
  Ssl: TIdSSLIOHandlerSocketOpenSSL;
  Payload, First, Second: TJSONObject;
  Recipients, Sent, FirstParams, SecondParams: TJSONArray;
  Body: TStringStream;
  Response, Message: TJSONValue;
  Answer: string;
  Index: Integer;
begin
  // قالب نمونه: «مرسوله شما از {2} تحویل پست شد. بارکد مرسوله پستی: {1}»
  FirstParams := TJSONArray.Create;
  FirstParams.Add('BARCODE-AAA');
  FirstParams.Add('شیراز');

  First := TJSONObject.Create;
  First.AddPair('Destination', Int64(9121112222));
  First.AddPair('UserTraceId', Int64(1001));
  First.AddPair('Parameters', FirstParams);

  SecondParams := TJSONArray.Create;
  SecondParams.Add('BARCODE-BBB');
  SecondParams.Add('تبریز');

  Second := TJSONObject.Create;
  Second.AddPair('Destination', Int64(9121113333));
  Second.AddPair('UserTraceId', Int64(1002));
  Second.AddPair('Parameters', SecondParams);

  Recipients := TJSONArray.Create;
  Recipients.AddElement(First);
  Recipients.AddElement(Second);

  Payload := TJSONObject.Create;
  Payload.AddPair('ApiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('TemplateKey', 'postcode');
  Payload.AddPair('Recipients', Recipients);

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
    Answer := Http.Post('https://www.payam-resan.com/api/V3/SendTokenMulti', Body);
  finally
    Body.Free;
  end;

  Response := TJSONObject.ParseJSONValue(Answer);

  if Response = nil then
  begin
    Writeln('پاسخ JSON معتبر نیست.');
    Halt(1);
  end;
  if (Response.GetValue('Success') = nil) or
     (Response.GetValue('ErrorCode') = nil) or
     (Response.GetValue('Error') = nil) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;
  if not (SameText(Response.GetValue('Success').ToJSON, 'true') or
          SameText(Response.GetValue('Success').ToJSON, 'false')) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  if not SameText(Response.GetValue('Success').Value, 'true') then
  begin
    Writeln('ناموفق. کد ', Response.GetValue('ErrorCode').Value,
            ': ', Response.GetValue('Error').Value);
    Halt(1);
  end;

  Sent := Response.GetValue('Result').AsArray;
  for Index := 0 to Sent.Count - 1 do
  begin
    Message := Sent.Items[Index];
    Writeln(Message.GetValue('UserTraceId').Value, ' => ',
            Message.GetValue('FinalText').Value);
  end;

  Ssl.Free;
  Http.Free;
end.
// docs:end
