unit uEXEParamsToStringList ;

interface

uses
 SysUtils,
 Classes ;

function GetEXEParam ( const pProp  : String ): String ;
function SetEXEParam ( const pProp,
                             pValue : String ): String ;
function CopyEXEParam( const pProp  : String ): String ;

implementation

var
 vEXEParams : tStringList ;

function PropLowerCase( const pParam : String ): String ;
var
 lPos : Integer ;
begin

 Result := pParam ;
 lPos   := Pos( '=', Result ) ;

 if lPos <> 0 then
  Result := LowerCase( Copy( Result, 1, lPos ) ) +
            Copy( Result, lPos + 1, Length( Result ) ) ;

end ;

procedure FeedExeParams( const pEXEParams : tStringList ) ;
var
 Contador : Integer ;
begin

 for Contador := 1 to ParamCount do
  vEXEParams.Add( PropLowerCase( ParamStr( Contador ) ) ) ;

end;

function GetEXEParam( const pProp : String ) : String ;
begin
 Result := vEXEParams.Values[ LowerCase( pProp ) ] ;
end ;

function SetEXEParam( const pProp, pValue : String ) : String ;
begin

 if pValue <> '' then
  Result := LowerCase( pProp ) + '=' + pValue + ' '
 else
  Result := '' ;

end ;

function CopyEXEParam( const pProp : String ) : String ;
begin

 Result := SetEXEParam( pProp, GetEXEParam( pProp ) ) ;

end ;

initialization

 vEXEParams := TStringList.Create ;

 FeedExeParams( vExeParams ) ;

finalization ;

 vEXEParams.Free ;

end.
