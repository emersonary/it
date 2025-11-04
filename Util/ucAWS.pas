unit ucAWS;

interface

uses
 Data.Cloud.CloudAPI,
 Data.Cloud.AmazonAPI,
 IdHTTP,
 ucAWSGlacier,
 Json,
 SysUtils,
 Classes ;

type
 tAWS = class
 private
  vAmazonConnectionInfo : TAmazonConnectionInfo ;
 public
  constructor Create ;
  destructor Destroy ; override ;
  function S3LinkFromFileName( const pFileName : String ): String ;
  function UpLoadToGlacier( const pFileName, pPayLoad : String ): Boolean ;
 end ;

implementation

{ tAWS }

constructor tAWS.Create ;
begin
 inherited ;

 vAmazonConnectionInfo := TAmazonConnectionInfo.Create( nil ) ;

 with vAmazonConnectionInfo do
 begin

  AccountName         := cAccessKey                         ;
  AccountKey          := cSecretKey                         ;
  TableEndpoint       := 'sdb.amazonaws.com'                ;
  QueueEndpoint       := 'queue.amazonaws.com'              ;
  StorageEndpoint     := 's3-' + cRegion + '.amazonaws.com' ;
  UseDefaultEndpoints := False                              ;

 end ;

end ;

destructor tAWS.Destroy ;
begin
 vAmazonConnectionInfo.Free ;
 inherited ;
end;

function tAWS.S3LinkFromFileName( const pFileName : String ): String ;
var
 lStorageService : TAmazonStorageService ;
 lResponse       : TCloudResponseInfo    ;
 lMetaData       : tStringList           ;
 lHeaders        : tStringList           ;
 lImageStream    : TBytesStream          ;
 lObjectName     : String                ;
begin

 Result          := '' ;
 lStorageService := TAmazonStorageService.Create( vAmazonConnectionInfo ) ;
 lResponse       := TCloudResponseInfo.Create ;
 lMetaData       := TStringList.Create        ;
 lHeaders        := TStringList.Create        ;
 lMetaData.Values[ 'FullFileName' ] := pFileName ;
 lHeaders.Values[ 'Content-Type' ] := 'image/jpeg' ;

 lImageStream := TBytesStream.Create ;
 lImageStream.LoadFromFile( pFileName ) ;

 lObjectName := LowerCase( ExtractFileName( pFileName ) ) ;

 if lStorageService.UploadObject( 'messagebrokerimages',
                                  lObjectName,
                                  lImageStream.Bytes,
                                  False,
                                  lMetaData,
                                  lHeaders,
                                  amzbaPublicRead,
                                  lResponse ) then
  Result := 'https://messagebrokerimages.s3.us-east-2.amazonaws.com/' + lObjectName ;

 lHeaders.Free        ;
 lMetaData.Free       ;
 lResponse.Free       ;
 lStorageService.Free ;

end;

function tAWS.UpLoadToGlacier( const pFileName, pPayLoad : String ): Boolean ;
var
 lIdHTTP     : tIdHTTP       ;
 lResponse   : tStringStream ;
 lPost       : tStringStream ;
 lStr        : String        ;
 lURL        : String        ;
begin

 lIdHTTP           := tIdHTTP.Create( nil ) ;
 lResponse         := TStringStream.Create ;
 lURL              := 'glacier.us-east-2.amazonaws.com/AKIAWYFT5IJTYI4TAS55/vaults/backupmarketdata/archives' ;

 lPost := TStringStream.Create( pPayLoad ) ;

 try
  lIdHTTP.Post( lURL, lPost, lResponse ) ;
 except
  on e: exception do
   raise e ;
 end ;

 if lResponse.DataString <> '' then
 begin

  lStr := lResponse.DataString ;

  {
  lStr := ZDecompressString ( lResponse.DataString ) ;

  Result := tListaRelQuoteDayAttribs.CreateFromText( nil, lStr ) ;
  }
 end ;

 lPost.Free     ;
 lResponse.Free ;
 lIdHTTP.Free   ;

end ;

end.
