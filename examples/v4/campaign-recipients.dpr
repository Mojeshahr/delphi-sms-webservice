// V4 /campaign/recipients - گیرندگان کمپین پس از recipientsSeeded=true؛ یک صفحه در هر درخواست.
//
// System.Net.HttpClient و System.JSON در RTL دلفی XE8 به بعد هستند.
//   set PAYAM_RESAN_API_KEY=...
//   campaign-recipients.exe
program CampaignRecipients;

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
  Body: TStringStream;
  Response, Detail, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
begin
  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('campaignId', GetEnvironmentVariable('PAYAM_RESAN_CAMPAIGN_ID'));
  Payload.AddPair('page', Int64(1));

  Client := THTTPClient.Create;
  Client.ConnectionTimeout := 30000;
  Client.ResponseTimeout := 30000;

  Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
  try
    Answer := Client.Post(
      'https://www.payam-resan.com/uapi/v4/campaign/recipients',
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
  Writeln('صفحه ', Detail.GetValue('page').Value, ' از ', Detail.GetValue('totalPages').Value,
          '، کل: ', Detail.GetValue('totalCount').Value);
  Items := Detail.GetValue('items').AsArray;
  for Index := 0 to Items.Count - 1 do
  begin
    Item := Items.Items[Index];
    // وضعیت گیرنده کمپین با statusCode گزارش تحویل فرق دارد.
    if Item.GetValue('status') is TJSONNull then
      Writeln(Item.GetValue('mobile').Value, ': هنوز ارسال نشده')
    else
      Writeln(Item.GetValue('mobile').Value, ': ', Item.GetValue('status').Value, '، ', Item.GetValue('statusTitle').Value);
    Writeln('هزینه خالص: ', Item.GetValue('reducedCredit').Value, ' ریال');
    if not (Item.GetValue('sentAt') is TJSONNull) then
      Writeln('زمان ارسال: ', Item.GetValue('sentAt').Value);
  end;
  // برای صفحه بعد page را زیاد کنید؛ از totalPages جلوتر نروید.

  Client.Free;
end.
// docs:end
