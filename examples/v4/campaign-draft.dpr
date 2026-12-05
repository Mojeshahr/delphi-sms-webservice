// V4 /campaign/draft - پیش‌نویس و برآورد هزینه؛ تا نهایی‌سازی پیامی ارسال نمی‌شود.
//
// System.Net.HttpClient و System.JSON در RTL دلفی XE8 به بعد هستند.
//   set PAYAM_RESAN_API_KEY=...
//   campaign-draft.exe
program CampaignDraft;

{$APPTYPE CONSOLE}

uses
  SysUtils,
  Classes,
  System.JSON,
  System.Net.HttpClient,
  System.Net.URLClient;

// docs:start
var
  Client: THTTPClient;
  Answer: IHTTPResponse;
  Payload: TJSONObject;
  Recipients: TJSONArray;
  PhoneBookGroupIds: TJSONArray;
  Body: TStringStream;
  Response, Detail: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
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

  Client := THTTPClient.Create;
  Client.ConnectionTimeout := 30000;
  Client.ResponseTimeout := 30000;

  Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
  try
    Answer := Client.Post(
      'https://www.payam-resan.com/uapi/v4/campaign/draft',
      Body, nil,
      [TNameValuePair.Create('Content-Type', 'application/json; charset=utf-8'),
       TNameValuePair.Create('source-app', 'fsc-delphi')]);
  finally
    Body.Free;
  end;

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

  if not (Response.GetValue('result') is TJSONObject) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  Detail := Response.GetValue('result');
  Writeln('کمپین: ', Detail.GetValue('campaignId').Value);
  Writeln('totalRecipients: ', Detail.GetValue('totalRecipients').Value);
  Writeln('excludedCount: ', Detail.GetValue('excludedCount').Value);
  Writeln('requiredCredit: ', Detail.GetValue('requiredCredit').Value);
  Writeln('currentCredit: ', Detail.GetValue('currentCredit').Value);
  Writeln('canAfford: ', Detail.GetValue('canAfford').Value);
  Writeln('readyToSubmit: ', Detail.GetValue('readyToSubmit').Value);
  Items := Detail.GetValue('issues').AsArray;
  for Index := 0 to Items.Count - 1 do
    Writeln('نیاز به بررسی: ', Items.Items[Index].Value);

  Client.Free;
end.
// docs:end
