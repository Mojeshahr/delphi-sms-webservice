// V4 /phonebook/group-with-contacts - ساخت گروه همراه مخاطبان.
//
// System.Net.HttpClient و System.JSON در RTL دلفی XE8 به بعد هستند.
//   set PAYAM_RESAN_API_KEY=...
//   phonebook-group-with-contacts.exe
program PhonebookGroupWithContacts;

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

  Client := THTTPClient.Create;
  Client.ConnectionTimeout := 30000;
  Client.ResponseTimeout := 30000;

  Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
  try
    Answer := Client.Post(
      'https://www.payam-resan.com/uapi/v4/phonebook/group-with-contacts',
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

  Client.Free;
end.
// docs:end
