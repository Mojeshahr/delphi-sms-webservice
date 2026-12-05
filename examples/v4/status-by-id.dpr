// V4 /StatusById - وضعیت تحویل با شناسه‌های رشته‌ای پیام.
//
// System.Net.HttpClient و System.JSON در RTL دلفی XE8 به بعد هستند.
//   set PAYAM_RESAN_API_KEY=...
//   status-by-id.exe
program StatusById;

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
  Ids: TJSONArray;
  Body: TStringStream;
  Response, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
  Code: Integer;
  Again: string;
begin
  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Ids := TJSONArray.Create;
  Ids.Add('516000000000000001');
  Ids.Add('516000000000000002');
  Payload.AddPair('ids', Ids);

  Client := THTTPClient.Create;
  Client.ConnectionTimeout := 30000;
  Client.ResponseTimeout := 30000;

  Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
  try
    Answer := Client.Post(
      'https://www.payam-resan.com/uapi/v4/StatusById',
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

  if not (Response.GetValue('result') is TJSONArray) then
  begin
    Writeln('ساختار پاسخ وب‌سرویس معتبر نیست.');
    Halt(1);
  end;

  Items := Response.GetValue('result').AsArray;
  for Index := 0 to Items.Count - 1 do
  begin
    Item := Items.Items[Index];
    Code := StrToIntDef(Item.GetValue('statusCode').Value, -1);
    if (Code = 0) or (Code = 1) or (Code = 2) or (Code = 3) or (Code = 10) then
      Again := ' (بعداً دوباره بپرسید)'
    else
      Again := '';
    Writeln(Item.GetValue('id').Value, ': ', Item.GetValue('status').Value, Again);
    if not (Item.GetValue('rejectionReason') is TJSONNull) then
      Writeln('دلیل رد: ', Item.GetValue('rejectionReason').Value);
  end;

  Client.Free;
end.
// docs:end
