unit ucJPDelphi;

interface

uses
 Json,
 TypInfo,
 REST.Json,
 SysUtils,
 ucJsonParser,
 Variants,
 ucAux,
 Classes,
 ucModelIT ;

type
 tJSDelphi = class( tCustomJsonParser )
 private

  class function GetJsonFieldValueInteger( const pJsonObj : tObject  ;
                                           const pPropName : String  ;
                                           var   pFieldObj : tObject ): Integer ;

  class function GetJsonFieldValueInt64( const pJsonObj : tObject  ;
                                         const pPropName : String  ;
                                         var   pFieldObj : tObject ): Int64 ;

  class function GetJsonFieldValueChar( const pJsonObj : tObject  ;
                                        const pPropName : String  ;
                                        var   pFieldObj : tObject ): Char ;

  class function GetJsonFieldValueFloat( const pJsonObj : tObject  ;
                                         const pPropName : String  ;
                                         var   pFieldObj : tObject ): Double ;

  class function GetJsonFieldValueString( const pJsonObj : tObject  ;
                                          const pPropName : String  ;
                                          var   pFieldObj : tObject ): String ;

  class function GetJsonFieldValue( const pJsonObj  : tObject ;
                                    const pPropName : String  ;
                                    var pFieldObj   : tObject ): Variant;

 protected

  class function AttribEnum      ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribInt       ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribInt64     ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribChar      ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribFloat     ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribString    ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;
  class function AttribStringList( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; override ;

  class function AttribID( const pObj         : tObject      ;
                           const pIT          : tIT          ;
                           const pIterateOper : tIterateOper ): Boolean; override ;

  class function ObjFromFieldName( const pObj         : tObject      ;
                                   const pFieldName   : String       ;
                                   const pIterateOper : tIterateOper ): tObject ; override ;

  /// <summary> Adiciona node tipo inteiro ao JSON OBJ </summary>
  class function AddParameter( const pJsonObj : tObject ; const pName : String  ; const pVariant : Variant ): Boolean overload ; override ;

  /// <summary> Adiciona node tipo JSON OBJ ao JSON OBJ </summary>
  class function AddParameter( const pJsonObj : tObject ; const pName : String  ; const pIT  : tIT ): Boolean ; overload ; override ;

  class function AddParameter( const pJsonObj : tObject ; const pName, pJsonText : String ): Boolean overload ; override ;

  /// <summary> Adiciona node tipo JSON OBJ ao JSON OBJ </summary>
  class function ListAttribPropsToJson( const pJsonObj : tObject ; const pName : String  ; const pListIT  : tListIT ): Boolean ; overload ; override ;

  class function ListAttribJSONToProps( const pJsonObj : tObject ; const pName : String  ; const pListIT  : tListIT ): Boolean ; overload ; override ;

 public
  class function ParseJsonText ( const pJsonText : String    ;
                                 const pIT       : tIT = nil ): tIT ; override ;
  class function JsonTextFromJS( const pIT             : tIT                ;
                                 const pAdditionalTags : tListIT<tIT> = nil ): String ;
  class function BeautifulJson( const pIT             : tIT                ;
                                const pAdditionalTags : tListIT<tIT> = nil ): String ;
 end ;

implementation

{ tJSDelphi }

class function tJSDelphi.AddParameter( const pJsonObj : tObject ; const pName : String ; const pVariant : Variant ): Boolean;
begin

 Result := True ;

 with pJsonObj as tJsonObject do
 begin

  case VarType( pVariant ) of
   varSmallint,
   varInteger,
   varSingle,
   varDouble,
   varCurrency,
   varDate,
   varShortInt,
   varByte,
   varWord,
   varLongWord,
   varInt64,
   varUInt64  : AddPair( LowerCase( pName ), tJsonNumber.Create( Double( pVariant ) ) ) ;
   varBoolean : AddPair( LowerCase( pName ), tJsonBool.Create( pVariant ) ) ;
   varString,
   varUString : AddPair( LowerCase( pName ), String( pVariant ) ) ;
  end ;

 end ;

end;

class function tJSDelphi.AddParameter( const pJsonObj : tObject ; const pName, pJsonText : String ): Boolean ;
begin

 Result := True ;

 with pJsonObj as tJsonObject do
  AddPair( LowerCase( pName ), TJSONObject.ParseJSONValue( pJsonText ) as tJsonObject ) ;

end;

function Compare2Props( const pIT1, pIT2 : tIT ; const pPropName, pTypeInfo : String ): Boolean ;
begin

 if pTypeInfo <> 'tdatetime' then
  Result := GetPropValue( pIT1, pPropName ) = GetPropValue( pIT2, pPropName )
 else
  Result := DateTimeToStr( GetPropValue( pIT1, pPropName ) ) = DateTimeToStr( GetPropValue( pIT2, pPropName ) ) ;

end ;

class function tJSDelphi.AttribChar( const pObj          : tObject     ;
                                     const pIT           : tIT         ;
                                     const pPropName     : String      ;
                                     const pTypeInfo     : String      ;
                                     const pIterateOper : tIterateOper ): Boolean ;
var
 lObj     : tObject ;
 lVariant : Variant ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     SetPropValue( pIT, pPropName, GetJsonFieldValueChar( pObj, pPropName, lObj ) )
                    else
                     SetPropValue( pIT, pPropName, #0 ) ;

                    Result := True ;

                   end ;

  ioFromITToJson : begin
                    lVariant := Chr( Byte( GetPropValue( pIT, pPropName ) ) ) ;
                    Result   := AddParameter( pObj, pPropName, lVariant ) ;
                   end ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeInfo ) ;

 end;


end;

class function tJSDelphi.AttribFloat( const pObj         : tObject      ;
                                      const pIT          : tIT          ;
                                      const pPropName    : String       ;
                                      const pTypeInfo    : String       ;
                                      const pIterateOper : tIterateOper ): Boolean ;
var
 lObj      : tObject ;
 lDateTime : Double  ;
 lVariant  : Variant ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT :  begin

                     if pObj <> nil then
                     begin

                      if pTypeInfo = 'tdatetime' then
                       SetPropValue( pIT, pPropName, StrToDateTime( GetJsonFieldValueString( pObj, pPropName, lObj ) ) )
                      else
                       SetPropValue( pIT, pPropName, GetJsonFieldValueFloat( pObj, pPropName, lObj ) ) ;

                     end
                     else
                      SetPropValue( pIT, pPropName, 0 ) ;

                    end ;

  ioFromITToJson : begin

                    if pTypeInfo = 'tdatetime' then
                    begin

                     lDateTime := GetPropValue( pIT, pPropName ) ;
                     lVariant  := DateTimeToStr( lDateTime ) ;
                     Result    := AddParameter( pObj, pPropName, lVariant ) ;

                    end
                    else
                     Result    := AddParameter( pObj, pPropName, GetPropValue( pIT, pPropName ) ) ;

                   end ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeinfo ) ;

 end ;

end;

class function tJSDelphi.AttribID( const pObj         : tObject      ;
                                   const pIT          : tIT          ;
                                   const pIterateOper : tIterateOper ): Boolean ;
var
 lObj : tObject ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     SetPropValue( pIT, 'id', GetJsonFieldValue( pObj, 'id', lObj ) )
                    else
                     pIT.InitID ;

                   end ;

  ioFromITToJson : Result := AddParameter( pObj, 'id', GetPropValue( pIT, 'id' ) ) ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, 'id', '' ) ;

 end ;

end;

class function tJSDelphi.AttribInt( const pObj         : tObject      ;
                                    const pIT          : tIT          ;
                                    const pPropName    : String       ;
                                    const pTypeInfo    : String       ;
                                    const pIterateOper : tIterateOper ): Boolean ;
var
 lObj : tObject ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     SetPropValue( pIT, pPropName, GetJsonFieldValueInteger( pObj, pPropName, lObj ) )
                    else
                     SetPropValue( pIT, pPropName, 0 ) ;

                   end ;

  ioFromITToJson : Result := AddParameter( pObj, pPropName, GetPropValue( pIT, pPropName ) ) ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeInfo ) ;

 end ;

end ;

class function tJSDelphi.AttribEnum( const pObj         : tObject      ;
                                     const pIT          : tIT          ;
                                     const pPropName    : String       ;
                                     const pTypeInfo    : String       ;
                                     const pIterateOper : tIterateOper ): Boolean ;
var
 lObj  : tObject ;
 lBool : Boolean ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                    begin

                     if pTypeInfo = 'boolean' then
                      SetPropValue( pIT, pPropName, LowerCase( GetJsonFieldValueString( pObj, pPropName, lObj ) ) = 'true' )
                     else
                      SetPropValue( pIT, pPropName, GetJsonFieldValueString( pObj, pPropName, lObj ) ) ;

                    end
                    else
                     SetPropValue( pIT, pPropName, 0 ) ;

                   end ;

  ioFromITToJson : begin

                    if pTypeInfo = 'boolean' then
                    begin
                     lBool := GetPropValue( pIT, pPropName ) ;
                     Result := AddParameter( pObj, pPropName, lBool ) ;
                    end
                    else
                     Result := AddParameter( pObj, pPropName, GetPropValue( pIT, pPropName ) ) ;

                   end ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeInfo ) ;

 end ;

end ;

class function tJSDelphi.AttribInt64( const pObj         : tObject      ;
                                      const pIT          : tIT          ;
                                      const pPropName    : String       ;
                                      const pTypeInfo    : String       ;
                                      const pIterateOper : tIterateOper ): Boolean ;
var
 lObj : tObject ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     SetPropValue( pIT, pPropName, GetJsonFieldValueInt64( pObj, pPropName, lObj ) )
                    else
                     SetPropValue( pIT, pPropName, 0 ) ;

                   end ;

  ioFromITToJson : Result := AddParameter( pObj, pPropName, GetPropValue( pIT, pPropName ) ) ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeInfo ) ;

 end;


end;

class function tJSDelphi.AttribStringList( const pObj         : tObject      ;
                                           const pIT          : tIT          ;
                                           const pPropName    : String       ;
                                           const pTypeInfo    : String       ;
                                           const pIterateOper : tIterateOper ): Boolean ;
var
 lObj        : tObject     ;
 lStringList : tStringList ;
 lVariant    : Variant     ;
begin

 Result := True ;

 lStringList := tStringList( NativeInt( GetPropValue( pIT, pPropName ) ) ) ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     lStringList.Text := GetJsonFieldValueString( pObj, pPropName, lObj )
                    else
                     lStringList.Text := '' ;

                   end ;

  ioFromITToJson : begin
                    lVariant := lStringList.Text ;
                    Result   := AddParameter( pObj, pPropName, lVariant ) ;
                   end ;

  ioCompare2ITS  : Result := TrimEnter( lStringList.Text ) = TrimEnter( tStringList( NativeInt( GetPropValue( pObj, pPropName ) ) ).Text ) ;

 end ;

end;

class function tJSDelphi.AttribString( const pObj         : tObject      ;
                                       const pIT          : tIT          ;
                                       const pPropName    : String       ;
                                       const pTypeInfo    : String       ;
                                       const pIterateOper : tIterateOper ): Boolean ;
var
 lObj : tObject ;
begin

 Result := True ;

 case pIterateOper of

  ioFromJsonToIT : begin

                    if pObj <> nil then
                     SetPropValue( pIT, pPropName, GetJsonFieldValueString( pObj, pPropName, lObj ) )
                    else
                     SetPropValue( pIT, pPropName, '' ) ;

                   end ;

  ioFromITToJson : Result := AddParameter( pObj, pPropName, GetPropValue( pIT, pPropName ) ) ;

  ioCompare2ITS  : Result := Compare2Props( pObj as tIT, pIT, pPropName, pTypeInfo ) ;

 end ;

end;

class function tJSDelphi.JsonTextFromJS( const pIT             : tIT                ;
                                         const pAdditionalTags : tListIT<tIT> = nil ): String ;
var
 lJSONObject : TJSONObject ;
begin

 Result := '' ;

 if pIT <> nil then
 begin

  try

   lJSONObject := TJSONObject.Create ;
   AttribPropsToJson( lJSONObject, pIT, pAdditionalTags ) ;
   Result := lJSONObject.ToJSON ;

  finally

   lJSONObject.Free ;

  end ;

 end ;

end;

class function tJSDelphi.ParseJsonText( const pJsonText : String    ;
                                        const pIT       : tIT = nil ): tIT ;
var
 lJSONObject : TJSONObject ;
begin

 Result := nil ;

 if pJsonText <> '' then
 begin

  lJSONObject := TJSONObject.ParseJSONValue( pJsonText ) as tJsonObject ;
  AttribJsonToProps( lJSONObject, pIT ) ;
  lJSONObject.Free ;

 end ;

end;

class function tJSDelphi.ListAttribJSONToProps( const pJsonObj : tObject ;
                                                const pName    : String  ;
                                                const pListIT  : tListIT ): Boolean ;
var
 lJsonArray : tJsonArray ;
 Contador   : Integer    ;
begin

 inherited ;

 Result := True ;

 with pJsonObj as tJsonObject do
 begin

  lJsonArray := Get( pName ).JsonValue as TJSONArray ;

  for Contador := 0 to lJsonArray.Count - 1 do
   if not AttribJsonToProps( lJsonArray.Items[ Contador ], pListIT.Add ) then
    Exit( False ) ;

 end ;

end;

class function tJSDelphi.ListAttribPropsToJson( const pJsonObj : tObject ;
                                                const pName    : String  ;
                                                const pListIT  : tListIT ): Boolean ;
var
 lJsonArray  : tJsonArray  ;
 lJsonObject : tJsonObject ;
 Contador    : Integer     ;
begin

 lJsonArray := TJSONArray.Create ;
 Result     := True              ;

 for Contador := 0 to pListIT.Count - 1 do
 begin
  lJsonObject := tJsonObject.Create ;
  if not AttribPropsToJson( lJsonObject, pListIT[ Contador ] ) then
  begin
   lJsonObject.Free ;
   Exit( False ) ;
  end ;

  lJsonArray.AddElement( lJsonObject ) ;
 end ;

 with pJsonObj as tJsonObject do
  AddPair( LowerCase( pName ), lJsonArray ) ;

end;

class function tJSDelphi.ObjFromFieldName( const pObj         : tObject      ;
                                           const pFieldName   : String       ;
                                           const pIterateOper : tIterateOper ): tObject ;
begin

 if pObj = nil then
  Exit( nil ) ;

 case pIterateOper of
  ioFromJsonToIT,
  ioFromITToJson : Result := ( pObj as tJsonObject ).GetValue( pFieldName ) ;
  ioCompare2ITS  : Result :=  tObject( NativeInt( GetPropValue( pObj, pFieldName ) ) ) ;
 end;

end ;

class function tJSDelphi.AddParameter( const pJsonObj : tObject ; const pName : String ; const pIT : tIT ): Boolean ;
var
 lJsonObject : tJsonObject ;
begin

 with pJsonObj as tJsonObject do
 begin
  lJsonObject := tJsonObject.Create ;
  Result      := AttribPropsToJson( lJsonObject, pIT ) ;
  AddPair( LowerCase( pName ), lJsonObject ) ;
 end ;

end ;

class function tJSDelphi.BeautifulJson( const pIT             : tIT                ;
                                        const pAdditionalTags : tListIT<tIT> = nil ): String ;
var
 lJSONObject : TJSONObject ;
begin

 Result := '' ;

 if pIT <> nil then
 begin

  lJSONObject := TJSONObject.Create ;
  AttribPropsToJson( lJSONObject, pIT, pAdditionalTags ) ;
  Result := TJson.format( lJSONObject ) ;
  lJSONObject.Free ;

 end ;

end;

class function tJSDelphi.GetJsonFieldValue( const pJsonObj  : tObject ;
                                            const pPropName : String  ;
                                            var   pFieldObj : tObject ): Variant;
begin

 Result := null ;

 try

  if not ( pJsonObj is tJsonNull ) then
  begin

   with pJsonObj as tJsonObject do
   begin

    pFieldObj := Get( pPropName ) ;

    if pFieldObj <> nil then
    begin
     pFieldObj := ( pFieldObj as tJsonPair ).JsonValue ;
     Result := ( pFieldObj as TJSONValue ) .Value  ;
    end;

   end ;

  end ;

 except

  on e : exception do
   raise exception.Create( e.Message + ' - ' + pPropName + ' - ' + pJsonObj.ClassName ) ;

 end;

end;

class function tJSDelphi.GetJsonFieldValueChar( const pJsonObj  : tObject ;
                                                const pPropName : String  ;
                                                var pFieldObj   : tObject ): Char ;
begin
 Result := NotFailChar( GetJsonFieldValue( pJsonObj, pPropName, pFieldObj ) ) ;
end;

class function tJSDelphi.GetJsonFieldValueFloat( const pJsonObj  : tObject ;
                                                 const pPropName : String  ;
                                                 var pFieldObj   : tObject ): Double ;
var
 lStr : String ;
begin
 lStr   := GetJsonFieldValue( pJsonObj, pPropName, pFieldObj ) ;
 Result := StrToFloat( lStr, GetJSONFormat ) ;
end;

class function tJSDelphi.GetJsonFieldValueInt64( const pJsonObj  : tObject ;
                                                 const pPropName : String  ;
                                                 var pFieldObj   : tObject ): Int64 ;
begin
 Result := GetJsonFieldValue( pJsonObj, pPropName, pFieldObj ) ;
end;

class function tJSDelphi.GetJsonFieldValueInteger( const pJsonObj  : tObject ;
                                                   const pPropName : String  ;
                                                   var pFieldObj   : tObject ): Integer ;
begin
 Result := GetJsonFieldValue( pJsonObj, pPropName, pFieldObj ) ;
end;

class function tJSDelphi.GetJsonFieldValueString( const pJsonObj  : tObject ;
                                                  const pPropName : String  ;
                                                  var pFieldObj   : tObject ): String ;
begin
 Result := GetJsonFieldValue( pJsonObj, pPropName, pFieldObj ) ;
end;

procedure DoRessetIT( const pIT             : tIT                ) ;
begin
 tJSDelphi.RessetIT( pIT ) ;
end ;

function DoAssignIT( const pITFrom, pITTo : tIT ): tIT ;
begin
 Result := tJSDelphi.AssignIT( pITFrom, pITTo ) ;
end ;

function DoIsEqualIT( const pITFrom, pITTo : tIT ): Boolean ;
begin
 Result := tJSDelphi.IsEqualIT( pITFrom, pITTo ) ;
end ;

procedure DoDestroyIT( const pIT : tIT  ) ;
begin
 tJSDelphi.DestroyOrInitIT( pIT, ioDestroy ) ;
end ;

procedure DoInitIT( const pIT : tIT  ) ;
begin
 tJSDelphi.DestroyOrInitIT( pIT, ioInit ) ;
end ;

function DoGetTextFromJs( const pIT             : tIT                ;
                          const pAdditionalTags : tListIT<tIT> = nil ): String ;
begin
 Result := tJSDelphi.JsonTextFromJS( pIT, pAdditionalTags ) ;
end ;

function DoGetJsFromText( const pStr : String ;
                          const pIT  : tIT    ): tIT ;
begin
 Result := tJSDelphi.ParseJsonText( pStr, pIT ) ;
end ;

function DoGetBeautifulJson( const pIT             : tIT                ;
                             const pAdditionalTags : tListIT<tIT> = nil ): String ;
begin
 Result := tJSDelphi.BeautifulJson( pIT, pAdditionalTags ) ;
end ;

procedure AttribJsonParserEventHandler ;
begin

 JsonParserEventHandler := tJsonParserEventHandler.Create ;

 JsonParserEventHandler.OnGetTextFromJs    := DoGetTextFromJs    ;
 JsonParserEventHandler.OnGetJsFromText    := DoGetJsFromText    ;
 JsonParserEventHandler.OnGetBeautifulJson := DoGetBeautifulJson ;
 JsonParserEventHandler.OnRessetIT         := DoRessetIT         ;
 JsonParserEventHandler.OnDestroyIT        := DoDestroyIT        ;
 JsonParserEventHandler.OnInitIT           := DoInitIT           ;
 JsonParserEventHandler.OnAssignIT         := DoAssignIT         ;
 JsonParserEventHandler.OnIsEqualIT        := DoIsEqualIT        ;

end ;

initialization

 AttribJsonParserEventHandler ;

end.
