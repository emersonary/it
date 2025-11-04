unit ucHttpAsync;

interface

uses
 Classes,
 SysUtils,
 System.Net.HttpClientComponent,
 System.Net.HttpClient,
 Json ;

type

 tOnResponse = procedure( const pIDLog    : Integer ;
                          const pResponse : String  ) of object ;

 tResponseHttp = record
  IDLog    : Integer ;
  Response : String  ;
 end ;

 tHttpAsync = class( tThread )
 private
  vPost       : Boolean     ;
  vURL        : String      ;
  vBody       : String      ;
  vHeaders    : String      ;
  vOnResponse : tOnResponse ;
  vIDLog      : Integer     ;
 private
  vResponseHttp : tResponseHttp ;
  procedure InternalOnResponse( const pIDLog    : Integer ;
                                const pResponse : String  ) ;
 public
  property OnResponse   : tOnResponse   read vOnResponse   write vOnResponse ;
  property ResponseHttp : tResponseHttp read vResponseHttp ;
  procedure Execute ; override ;

  constructor SynchExec( const pIDLog      : Integer     ;
                         const pPost       : Boolean     ;
                         const pHeaders    : String      ;
                         const pURL        : String      ;
                         const pBody       : String      ) ;

  constructor Create( const pIDLog      : Integer     ;
                      const pPost       : Boolean     ;
                      const pHeaders    : String      ;
                      const pURL        : String      ;
                      const pBody       : String      ;
                      const pOnResponse : tOnResponse ) ;
 end ;

implementation

constructor tHttpAsync.Create( const pIDLog      : Integer     ;
                               const pPost       : Boolean     ;
                               const pHeaders    : String      ;
                               const pURL        : String      ;
                               const pBody       : String      ;
                               const pOnResponse : tOnResponse ) ;
begin

 vIDLog          := pIDLog      ;
 vPost           := pPost       ;
 vURL            := pURL        ;
 vBody           := pBody       ;
 vHeaders        := pHeaders    ;
 vOnResponse     := pOnResponse ;
 FreeOnTerminate := True        ;

 inherited Create( False ) ;

end;

procedure tHttpAsync.Execute ;
var
 lPost       : tStringStream  ;
 lStr        : String         ;
 lJsonObject : tJsonObject    ;
 lHeaders    : tStringList    ;
 Contador    : Integer        ;
 lHTTPClient : TNetHTTPClient ;
 lResponse   : IHTTPResponse  ;
begin

 lHTTPClient             := TNetHTTPClient.Create(nil) ;
 lHTTPClient.ContentType := 'application/json'         ;

 lPost     := TStringStream.Create( vBody ) ;

 if vHeaders <> '' then
 begin

  lHeaders      := tStringList.Create ;
  lHeaders.Text := vHeaders ;

  for Contador := 0 to lHeaders.Count - 1 do
   lHTTPClient.CustomHeaders[ lHeaders.Names[ Contador ] ] := lHeaders.Values[ lHeaders.Names[ Contador ] ] ;

  lHeaders.Free ;

 end ;

 try

  if vPost then
   lResponse := lHttpClient.Post(vURL, lPost )
  else
   lResponse := lHttpClient.Get(vURL ) ;

 except
  on e: exception do
   raise e ;
 end ;

 if lResponse.ContentAsString <> '' then
  if Assigned( vOnResponse ) then
   vOnResponse( vIDLog, lResponse.ContentAsString ) ;

 lPost.Free       ;
 lHTTPClient.Free ;

 Terminate ;

end ;

procedure tHttpAsync.InternalOnResponse( const pIDLog    : Integer ;
                                         const pResponse : String  ) ;
begin

 vResponseHttp.IDLog    := pIDLog    ;
 vResponseHttp.Response := pResponse ;

end ;

constructor tHttpAsync.SynchExec( const pIDLog      : Integer     ;
                                  const pPost       : Boolean     ;
                                  const pHeaders    : String      ;
                                  const pURL        : String      ;
                                  const pBody       : String      ) ;
begin

 vIDLog          := pIDLog             ;
 vPost           := pPost              ;
 vURL            := pURL               ;
 vBody           := pBody              ;
 vHeaders        := pHeaders           ;
 vOnResponse     := InternalOnResponse ;
 FreeOnTerminate := False              ;

 inherited Create( True ) ;

 Execute ;

end ;

end.
