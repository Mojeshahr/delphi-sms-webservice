// V4 /phonebook/group-with-contacts - ساخت گروه همراه مخاطبان.
//
// نسخه Indy؛ به OpenSSL کنار فایل اجرایی نیاز دارد.
// اگر آزادید انتخاب کنید، examples/v4/ را بردارید.
//   set PAYAM_RESAN_API_KEY=...
//   phonebook-group-with-contacts.exe
program PhonebookGroupWithContactsIndy;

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
  Contacts: TJSONArray;
  First: TJSONObject;
  Body: TStringStream;
  Response, Detail, Item: TJSONValue;
  Items: TJSONArray;
  Index: Integer;
  Problems: TJSONArray;
  ProblemIndex: Integer;
begin
  Payload := TJSONObject.Create;
  Payload.AddPair('apiKey', GetEnvironmentVariable('PAYAM_RESAN_API_KEY'));
  Payload.AddPair('name', 'مشتریان نمونه');
  Contacts := TJSONArray.Create;
  First := TJSONObject.Create;
  First.AddPair('mobile', Int64(9121112222));
  First.AddPair('firstName', 'علی');
  First.AddPair('lastName', 'احمدی');
  Contacts.AddElement(First);
  Payload.AddPair('contacts', Contacts);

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
    Answer := Http.Post('https://www.payam-resan.com/uapi/v4/phonebook/group-with-contacts', Body);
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
  Writeln('شناسه گروه: ', Detail.GetValue('groupId').Value);
  Writeln('ردیف‌ها: ', Detail.GetValue('totalRows').Value, '، درج‌شده: ', Detail.GetValue('inserted').Value);
  Items := Detail.GetValue('errors').AsArray;
  for Index := 0 to Items.Count - 1 do
  begin
    Item := Items.Items[Index];
    Writeln('ردیف ', Item.GetValue('index').Value, ': ', Item.GetValue('title').Value);
    Problems := Item.GetValue('problems').AsArray;
    for ProblemIndex := 0 to Problems.Count - 1 do
      Writeln(Problems.Items[ProblemIndex].Value);
  end;
  if Items.Count > 0 then
    Halt(1);

  Ssl.Free;
  Http.Free;
end.
// docs:end
