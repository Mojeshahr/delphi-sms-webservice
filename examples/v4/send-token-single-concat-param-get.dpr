// V4 /SendTokenSingleConcatParam - ارسال قالب با P در query؛ برای محیط عملیاتی POST را ترجیح دهید.
//
// System.Net.HttpClient و System.JSON در RTL دلفی XE8 به بعد هستند.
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
  Answer: IHTTPResponse;
  TemplateKey: string;
  Url: string;
  Response, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
begin
  TemplateKey := GetEnvironmentVariable('PAYAM_RESAN_TEMPLATE_KEY');
  if TemplateKey = '' then
    TemplateKey := 'verifycode';

  Url := 'https://www.payam-resan.com/uapi/v4/SendTokenSingleConcatParam'
       + '?ApiKey=' + TNetEncoding.URL.Encode(GetEnvironmentVariable('PAYAM_RESAN_API_KEY'))
       + '&TemplateKey=' + TNetEncoding.URL.Encode(TemplateKey)
       + '&Destination=' + TNetEncoding.URL.Encode('9121112222')
       + '&P=' + TNetEncoding.URL.Encode('123456');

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

  Client.Free;
end.
// docs:end
