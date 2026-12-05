// SendTokenSingleConcatParam با GET - مقدارهای قالب در رشته p داخل نشانی.
// مقدارها به ترتیب جای‌گاه قالب و با جداکننده ; در رشته p قرار می‌گیرند.
//
// برای آزمایش دستی مناسب است، برای محیط عملیاتی نه: در GET هم کلید حساب و هم
// مقدار رمز یک‌بارمصرف داخل نشانی می‌نشینند و در لاگ وب‌سرور و هدر Referer
// ثبت می‌شوند. واریانت POST را بردارید.
//
// جز خود دلفی به چیزی وابسته نیست. System.Net.HttpClient و System.JSON هر دو
// در RTL هستند و از XE8 به بعد در دسترس‌اند.
//
//   set PAYAM_RESAN_API_KEY=...
//   send-token-single-concat-param-get.exe
program SendTokenSingleConcatParamGet;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  Classes,
  System.JSON,
  System.NetEncoding,
  System.Net.HttpClient,
  System.Net.URLClient;

// docs:start
var
  Client: THTTPClient;
  Url: string;
  Answer: IHTTPResponse;
  Response, Message: TJSONValue;
  Sent: TJSONArray;
  Index: Integer;
begin
  Url := 'https://www.payam-resan.com/api/V3/SendTokenSingleConcatParam'
       + '?ApiKey=' + TNetEncoding.URL.Encode(GetEnvironmentVariable('PAYAM_RESAN_API_KEY'))
       + '&TemplateKey=' + TNetEncoding.URL.Encode('postcode')
       + '&Destination=' + TNetEncoding.URL.Encode('9121112222')
       + '&p=' + TNetEncoding.URL.Encode('BARCODE-AAA;شیراز');

  Client := THTTPClient.Create;
  Client.ConnectionTimeout := 30000;
  Client.ResponseTimeout := 30000;

  Answer := Client.Get(Url, nil,
    [TNameValuePair.Create('source-app', 'fsc-delphi')]);

  Response := TJSONObject.ParseJSONValue(Answer.ContentAsString(TEncoding.UTF8));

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
    Writeln('شناسه ', Message.GetValue('Id').Value,
            '، متن نهایی: ', Message.GetValue('FinalText').Value);
  end;

  Client.Free;
end.
// docs:end
