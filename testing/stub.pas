// A stand-in for the service, answering the shape each method really returns.
program stub;

{$mode objfpc}{$H+}

uses
  SysUtils, Classes, fphttpserver, HTTPDefs, fpjson, jsonparser;

type
  TStub = class
    procedure Handle(Sender: TObject; var ARequest: TFPHTTPConnectionRequest;
      var AResponse: TFPHTTPConnectionResponse);
  end;

var
  Server: TFPHTTPServer;
  Handler: TStub;
  LogFile: TextFile;
  ExpectedRequests: TJSONObject;

function SameJSON(Expected, Actual: TJSONData): Boolean;
var
  Index: Integer;
  Key: string;
begin
  Result := False;
  if (Actual = nil) or (Expected.JSONType <> Actual.JSONType) then
    Exit;
  if Expected.JSONType = jtObject then
  begin
    if Expected.Count <> Actual.Count then
      Exit;
    for Index := 0 to Expected.Count - 1 do
    begin
      Key := TJSONObject(Expected).Names[Index];
      if not SameJSON(Expected.Items[Index], TJSONObject(Actual).Find(Key)) then
        Exit;
    end;
  end
  else if Expected.JSONType = jtArray then
  begin
    if Expected.Count <> Actual.Count then
      Exit;
    for Index := 0 to Expected.Count - 1 do
      if not SameJSON(Expected.Items[Index], Actual.Items[Index]) then
        Exit;
  end
  else if Expected.AsJSON <> Actual.AsJSON then
    Exit;
  Result := True;
end;

function BodyFor(const AMethod: string): string;
const
  Head = '{"Success":true,"ErrorCode":null,"Error":null,"Result":';
begin
  if AMethod = 'AccountInfo' then
    Result := Head + '{"Credit":152340.5,"AvailableSenders":[30004040,50001111]}}'
  else if AMethod = 'TokenList' then
    Result := Head + '[{"Key":"verifycode","TextTemplate":"کد تأیید شما {1} است","VoiceTemplate":null,"Status":2},{"Key":"postcode","TextTemplate":"مرسوله شما از {2} تحویل پست شد","VoiceTemplate":null,"Status":1}]}'
  else if AMethod = 'GetInbox' then
    Result := Head + '[{"Id":771,"Text":"لغو","Form":9121112222,"To":30004040,"Time":"2026-09-04 11:20:03"}]}'
  else if AMethod = 'Send' then
    Result := Head + '[{"Id":687330950172013,"UserTraceId":687330950172013},{"Id":687330950172014,"UserTraceId":687330950172014}]}'
  else if (AMethod = 'SendBulk') or (AMethod = 'SendMultiple') then
    Result := Head + '[{"Id":687330950172013,"UserTraceId":1001},{"Id":687330950172014,"UserTraceId":1002}]}'
  else if AMethod = 'SendTokenSingle' then
    Result := Head + '[{"UserTraceId":null,"Id":687330950172013,"Sender":30004040,"FinalText":"کد تأیید شما 123456 است"}]}'
  else if AMethod = 'SendTokenSingleConcatParam' then
    Result := Head + '[{"UserTraceId":null,"Id":9007199254740993,"Sender":50002454,"FinalText":"مرسوله شما از شیراز تحویل پست شد. بارکد مرسوله پستی: BARCODE-AAA"}]}'
  else if AMethod = 'SendTokenMulti' then
    Result := Head + '[{"UserTraceId":1001,"Id":687330950172013,"Sender":30004040,"FinalText":"مرسوله شما از شیراز تحویل پست شد"},{"UserTraceId":1002,"Id":687330950172014,"Sender":30004040,"FinalText":"مرسوله شما از تبریز تحویل پست شد"}]}'
  else if AMethod = 'StatusById' then
    Result := Head + '[{"Id":687330950172013,"UserTraceId":1001,"StatusCode":4,"Status":"تحویل به گوشی"},{"Id":687330950172014,"UserTraceId":1002,"StatusCode":1,"Status":"ارسال شده، بدون وضعیت"}]}'
  else if AMethod = 'StatusByUserTraceId' then
    Result := Head + '[{"Id":687330950172013,"UserTraceId":1001,"StatusCode":4,"Status":"تحویل به گوشی"},{"Id":0,"UserTraceId":1002,"StatusCode":8,"Status":"شناسه پیدا نشد"}]}'
  else
    Result := '{"Success":false,"ErrorCode":404,"Error":"no stub for ' + AMethod + '","Result":null}';
end;

function V4BodyFor(const AMethod: string): string;
const
  Head = '{"success":true,"errorCode":null,"error":null,"moreInfo":null,"result":';
  MessageItem = '{"id":"516000000000000001","userTraceId":"1001","parts":1,"credit":1000';
  Campaign = '{"campaignId":"520000000000000001","title":"کمپین نمونه","status":1,"statusTitle":"در صف","processed":0,"total":1,"percent":0,"reducedCredit":0,"recipientsSeeded":true,"statusCounts":[{"status":0,"title":"در صف","count":1}]}';
begin
  if AMethod = 'GetAccountInfo' then
    Result := Head + '{"credit":152340.5,"availableSenders":[30004040,50001111]}}'
  else if AMethod = 'GetToken' then
    Result := Head + '[{"key":"verifycode","textTemplate":"کد تأیید شما {1} است","status":2},{"key":"pending","textTemplate":"نمونه","status":4}]}'
  else if AMethod = 'GetInbox' then
    Result := Head + '[{"id":"771","text":"لغو","from":9121112222,"to":30004040,"time":"2026-09-04 11:20:03"}]}'
  else if (AMethod = 'Send') or (AMethod = 'SendBulk') or (AMethod = 'SendMultiple') then
    Result := Head + '[' + MessageItem + '}]}'
  else if (AMethod = 'SendOtp') or (AMethod = 'SendVoiceOtp') or (AMethod = 'SendTokenMulti') then
    Result := Head + '[' + MessageItem + ',"sender":30004040,"finalText":"کد تأیید شما 123456 است"}]}'
  else if (AMethod = 'SendTokenSingle') or (AMethod = 'SendTokenSingleConcatParam') then
    Result := Head + '[{"id":"516000000000000001","userTraceId":null,"parts":1,"credit":1000,"sender":30004040,"finalText":"کد تأیید شما 123456 است"}]}'
  else if (AMethod = 'StatusById') or (AMethod = 'StatusByUserTraceId') then
    Result := Head + '[{"id":"516000000000000001","userTraceId":"1001","statusCode":4,"status":"تحویل به گوشی","rejectionReason":null},{"id":"516000000000000002","userTraceId":"1002","statusCode":1,"status":"در صف","rejectionReason":null},{"id":"0","userTraceId":"1003","statusCode":8,"status":"پیدا نشد","rejectionReason":null},{"id":"516000000000000004","userTraceId":"1004","statusCode":21,"status":"رد شده","rejectionReason":"متن نامعتبر"}]}'
  else if AMethod = 'phonebook/groups' then
    Result := Head + '[{"id":"530000000000000001","name":"مشتریان نمونه","contactCount":null,"note":null,"iconKey":null},{"id":"530000000000000002","name":"نمونه","contactCount":2,"note":null,"iconKey":null}]}'
  else if AMethod = 'phonebook/group' then
    Result := Head + '{"groupId":"530000000000000001"}}'
  else if AMethod = 'phonebook/group-with-contacts' then
    Result := Head + '{"groupId":"530000000000000001","totalRows":1,"inserted":1,"errors":[],"message":null}}'
  else if AMethod = 'phonebook/contacts' then
    Result := Head + '{"groupId":"530000000000000001","errors":[]}}'
  else if AMethod = 'phonebook/contacts/remove' then
    Result := Head + '{"groupId":"530000000000000001","removed":1}}'
  else if AMethod = 'campaign/draft' then
    Result := Head + '{"campaignId":"520000000000000001","totalRecipients":1,"excludedCount":0,"requiredCredit":1000,"currentCredit":152340.5,"canAfford":true,"readyToSubmit":true,"issues":[]}}'
  else if (AMethod = 'campaign/draft/finalize') or (AMethod = 'campaign/submit') then
    Result := Head + '{"campaignId":"520000000000000001","status":1,"statusTitle":"در صف","scheduledAt":null}}'
  else if AMethod = 'campaign/get' then
    Result := Head + Campaign + '}'
  else if AMethod = 'campaign/search' then
    Result := Head + '{"page":1,"totalPages":1,"totalCount":1,"items":[' + Campaign + ']}}'
  else if AMethod = 'campaign/recipients' then
    Result := Head + '{"page":1,"totalPages":1,"totalCount":2,"items":[{"mobile":9121112222,"status":null,"statusTitle":"هنوز ارسال نشده","reducedCredit":0,"sentAt":null},{"mobile":9121113333,"status":1,"statusTitle":"ارسال شده","reducedCredit":1000,"sentAt":"2026-01-01T10:00:00"}]}}'
  else
    Result := '{"success":false,"errorCode":404,"error":"unknown stub endpoint","moreInfo":null,"result":null}';
end;

procedure TStub.Handle(Sender: TObject; var ARequest: TFPHTTPConnectionRequest;
  var AResponse: TFPHTTPConnectionResponse);
var
  Method, Body: string;
  Parts: TStringArray;
  Expected, Actual: TJSONData;
  Query: TJSONObject;
  Index: Integer;
begin
  Parts := ARequest.PathInfo.Split('/');
  Method := Parts[High(Parts)];

  Writeln(LogFile, ARequest.Method, ' ', ARequest.PathInfo,
          '?', ARequest.QueryString);
  Writeln(LogFile, '  ctype: ', ARequest.ContentType);
  Writeln(LogFile, '  body:  ', ARequest.Content);
  Flush(LogFile);

  Writeln(LogFile, '  source-app: ', ARequest.CustomHeaders.Values['source-app']);
  Flush(LogFile);

  if Pos('/uapi/v4/', ARequest.PathInfo) = 1 then
    Body := V4BodyFor(Copy(ARequest.PathInfo, Length('/uapi/v4/') + 1, MaxInt))
  else
    Body := BodyFor(Method);
  if ARequest.CustomHeaders.Values['source-app'] <> 'fsc-delphi' then
    Body := '{"success":false,"Success":false,"errorCode":9,"ErrorCode":9,"error":"source-app missing","Error":"source-app missing","moreInfo":null,"result":null}';

  Expected := ExpectedRequests.Find(ARequest.Method + ' ' + ARequest.PathInfo);
  if Expected <> nil then
  begin
    Actual := nil;
    try
      if ARequest.Method = 'GET' then
      begin
        Query := TJSONObject.Create;
        Actual := Query;
        for Index := 0 to ARequest.QueryFields.Count - 1 do
          Query.Add(ARequest.QueryFields.Names[Index], ARequest.QueryFields.ValueFromIndex[Index]);
      end
      else
        Actual := GetJSON(ARequest.Content);
      if not SameJSON(Expected, Actual) then
      begin
        Writeln(LogFile, 'REQUEST MISMATCH: ', ARequest.Method, ' ', ARequest.PathInfo);
        Writeln(LogFile, '  expected: ', Expected.AsJSON);
        Writeln(LogFile, '  actual:   ', Actual.AsJSON);
        Flush(LogFile);
        Body := '{"success":false,"Success":false,"errorCode":9,"ErrorCode":9,"error":"request mismatch","Error":"request mismatch","moreInfo":null,"result":null}';
      end;
    finally
      Actual.Free;
    end;
  end;

  if GetEnvironmentVariable('STUB_RESPONSE') = 'invalid-json' then
    Body := '<html>upstream unavailable</html>'
  else if GetEnvironmentVariable('STUB_RESPONSE') = 'missing-envelope' then
    Body := '{}'
  else if GetEnvironmentVariable('STUB_RESPONSE') = 'invalid-success' then
    Body := '{"success":"true","Success":"true","errorCode":null,"ErrorCode":null,"error":null,"Error":null,"moreInfo":null,"result":null}'
  else if GetEnvironmentVariable('STUB_RESPONSE') = 'invalid-result' then
    Body := '{"success":true,"errorCode":null,"error":null,"moreInfo":null,"result":null}'
  else if GetEnvironmentVariable('STUB_RESPONSE') = 'row-errors' then
    Body := '{"success":true,"errorCode":null,"error":null,"moreInfo":null,"result":{"groupId":"530000000000000001","totalRows":2,"inserted":1,"errors":[{"index":"2","title":"invalid contact","problems":["invalid mobile"]}]}}';
  AResponse.Content := Body;
  AResponse.ContentType := 'application/json; charset=utf-8';
  AResponse.Code := 200;
  // fphttpserver sends the response itself; calling SendContent here as well
  // produced a reply the client read as empty.
end;

begin
  DefaultSystemCodePage := CP_UTF8;
  DefaultUnicodeCodePage := CP_UTF8;
  SetMultiByteConversionCodePage(CP_UTF8);
  with TStringList.Create do
  try
    LoadFromFile('testing/requests.json');
    ExpectedRequests := TJSONObject(GetJSON(Text));
  finally
    Free;
  end;
  AssignFile(LogFile, '/tmp/stub.log');
  Rewrite(LogFile);
  Writeln(LogFile, 'stub: listening');
  Flush(LogFile);

  Handler := TStub.Create;
  Server := TFPHTTPServer.Create(nil);
  try
    Server.Port := 8099;
    Server.OnRequest := @Handler.Handle;
    Server.Active := True;
  finally
    Server.Free;
    Handler.Free;
    ExpectedRequests.Free;
    CloseFile(LogFile);
  end;
end.
