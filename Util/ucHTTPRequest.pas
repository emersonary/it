unit ucHTTPRequest;

interface

uses
 Json,
 REST.Client ;

type
 tHttpRequest = class
 private
  vRESTRequest  : TRESTRequest  ;
  vRESTResponse : TRESTResponse ;
  vRESTClient   : TRESTClient   ;
 public
  constructor Create ;
  destructor Destroy ; override ;
  function Get( const pURL : String ): tJsonValue ;
 end ;

implementation

{ tHttpRequest }

constructor tHttpRequest.Create;
begin

 vRESTRequest  := TRESTRequest.Create( nil )  ;
 vRESTResponse := TRESTResponse.Create( nil ) ;
 vRESTClient   := TRESTClient.Create( nil )   ;

 vRESTRequest.Client   := vRESTClient   ;
 vRESTRequest.Response := vRESTResponse ;

 inherited ;

end ;

destructor tHttpRequest.Destroy;
begin

 vRESTClient.Free   ;
 vRESTResponse.Free ;
 vRESTRequest.Free  ;

 inherited ;

end ;

function tHttpRequest.Get(const pURL: String): tJsonValue;
begin

 vRESTClient.BaseURL := pURL ;
 vRESTRequest.Execute ;
 Result := vRESTResponse.JSONValue ;

end ;

end.

