unit ucJsonParser;

interface

uses

 TypInfo,
 SysUtils,
 Variants,
 System.Generics.Collections,
 Rtti,
 Json.Types,
 Classes,
 ucAux,
 ucModelIT ;

type

 tIterateOper = ( ioFromJsonToIT,
                  ioFromITToJson,
                  ioCompare2ITS,
                  ioDestroy,
                  ioInit,
                  ioAssign,
                  ioAppend8 ) ;

 tCustomJsonParser = class
 private

  class function IteratePropsAndExec( const pObj         : tObject      ;
                                      const pIT          : tIT          ;
                                      const pIterateOper : tIterateOper ): Boolean ;

  class procedure IteratePropsAndExecDestroy( const pIT : tIT ) ;

  class procedure IteratePropsAndExecInit( const pIT : tIT ) ;

 protected

  class function AttribEnum      ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribInt       ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribInt64     ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribChar      ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribFloat     ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribString    ( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;
  class function AttribStringList( const pObj : tObject ; const pIT : tIT ; const pPropName : String ; const pTypeInfo    : String  ; const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;

  class function ObjFromFieldName( const pObj         : tObject      ;
                                   const pFieldName   : String       ;
                                   const pIterateOper : tIterateOper ): tObject ; virtual ; abstract ;

  class function AttribID( const pObj         : tObject      ;
                           const pIT          : tIT          ;
                           const pIterateOper : tIterateOper ): Boolean ; virtual ; abstract ;

  class function AddParameter( const pJsonObj : tObject ; const pName : String  ; const pVariant : Variant ): Boolean overload ; virtual ; abstract ;

  class function AddParameter( const pJsonObj : tObject ; const pName : String  ; const pJsonText : String ): Boolean overload ; virtual ; abstract ;

  /// <summary> Adiciona node tipo JSON OBJ ao JSON OBJ </summary>
  class function AddParameter( const pJsonObj : tObject ; const pName : String  ; const pIT  : tIT ): Boolean ; overload ; virtual ; abstract ;

  /// <summary> Adiciona node tipo JSON OBJ ao JSON OBJ </summary>
  class function ListAttribPropsToJson( const pJsonObj : tObject ; const pName : String  ; const pListaIT  : tListIT ): Boolean ; overload ; virtual ; abstract ;

  class function ListAttribJSONToProps( const pJsonObj : tObject ; const pName : String  ; const pListaIT  : tListIT ): Boolean ; overload ; virtual ; abstract ;

  class function AttribJSONToProps ( const pJsonObj        : tObject         ;
                                      const pIT             : tIT            ): Boolean ;

  class function AttribPropsToJson ( const pJsonObj        : tObject            ;
                                     const pIT             : tIT                ;
                                     const pAdditionalTags : tListIT<tIT> = nil ): Boolean ;
 public
  { TODO -oEmerson -cMelhoria : Implementar criacao de tJS cfe class definida no json (params.type) }
  class function ParseJsonText   ( const pJsonText : String    ;
                                   const pIT       : tIT = nil ): tIT ; virtual ; abstract ;
  class function JsonTextFromJS  ( const pIT       : tIT ): String ; virtual ; abstract ;
  class function BeautifulJson   ( const pIT : tIT ) : String ; virtual ; abstract ;
  class procedure RessetIT       ( const pIT       : tIT = nil ) ;
  class function AssignIT        ( const pITFrom, pITTo : tIT ): tIT ;
  class function IsEqualIT       ( const pITFrom, pITTo : tIT ): Boolean ;
  class procedure DestroyOrInitIT( const pIT : tIT ; const pIterateOper : tIterateOper ) ;
 end ;

implementation

type

 tFieldProp = record
  Name       : String    ;
  Kind       : TTypeKind ;
  TypeInfo   : String    ;
  ObjClass   : tClass    ;
  HasSetProc : Boolean   ;
  IsObj      : Boolean   ;
  IsIT       : Boolean   ;
 end ;

 tListFieldProp = array of tFieldProp ;

 tITProps = class
 private
  PropCount    : Integer        ;
  PropCountIT  : Integer        ;
  PropCountObj : Integer        ;
  PropList     : tListFieldProp ;
  PropListIT   : tListFieldProp ;
  PropListObj  : tListFieldProp ;
  procedure FeedFromPropList( const lPropList  : pPropList ;
                              const pPropCount : Integer   ) ;
 end ;

 tMapITProps = tDictionary<tITClass,tITProps> ;

 tCtrlITProps = class
 private
  vMapITProps : tMapITProps ;
  function CheckPropList( const pIT : tIT ): tITProps ;
 public
  constructor Create ;
  destructor Destroy ; override ;
  function GetPropList( const pIT      : tIT      ;
                        out pPropCount : Integer  ): tListFieldProp ;
  function GetPropListIT( const pIT      : tIT      ;
                          out pPropCount : Integer  ): tListFieldProp ;
  function GetPropListObj( const pIT      : tIT      ;
                           out pPropCount : Integer  ): tListFieldProp ;
 end;


var
 vCtrlITProps : tCtrlITProps ;

function StrToDateTimeMiliSeconds( const pStr : String ): tDateTime ;
var
 lMili : Integer ;
begin

 if Copy( pStr, Length( pStr ) - 3, 1 ) = '.' then
 begin

  Result := StrToDateTime( Copy( pStr, 1 , Length( pStr ) - 4 ) ) +
            ( StrToInt( Copy( pStr, Length( pStr ) - 2, 3 ) ) / 24 / 60 / 60 / 1000 ) ;

 end
 else
  Result := StrToDateTime( pStr ) ;

end ;

class function tCustomJsonParser.AssignIT( const pITFrom , pITTo : tIT ): tIT ;
begin

 Result := pITFrom ;

 IteratePropsAndExec( pITFrom,
                      pITTo,
                      ioAssign ) ;

end ;

class function tCustomJsonParser.AttribJSONToProps( const pJsonObj        : tObject         ;
                                                    const pIT             : tIT             ): Boolean ;
begin

 Result := IteratePropsAndExec( pJsonObj,
                                pIT,
                                ioFromJsonToIT ) ;

 if Result then
 begin

  if pIT is tListIT then
  begin

   ( pIT as tListIT ).Clear ;
   Result := ListAttribJSONToProps( pJsonObj, 'items', pIT as tListIT ) ;

  end ;

 end ;

end ;

class function tCustomJsonParser.IsEqualIT(const pITFrom, pITTo: tIT): Boolean;
begin

 Result := IteratePropsAndExec( pITFrom,
                                pITTo,
                                ioCompare2ITS ) ;

end ;

class function tCustomJsonParser.IteratePropsAndExec( const pObj         : tObject      ;
                                                      const pIT          : tIT          ;
                                                      const pIterateOper : tIterateOper ): Boolean ;
var
 lPropValue : Variant        ;
 Contador   : Integer        ;
 lPropList  : tListFieldProp ;
 lCountProp : Integer        ;
 lPropInfo  : tFieldProp     ;
 lAssign    : Boolean        ;

 procedure AssignClass ;
 begin

  if tObject( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ) is tIT then
   tIT( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ).Assign( tIT( NativeInt( GetPropValue( pObj, lPropInfo.Name ) ) ) )
  else
  if tObject( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ) is tStringList then
   tStringList( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ).Text := tStringList( NativeInt( GetPropValue( pObj, lPropInfo.Name ) ) ).Text ;


 end ;

begin

 Result := True ;

 if pIterateOper = ioDestroy then
 begin

  IteratePropsAndExecDestroy( pIT ) ;
  Exit ;

 end ;

 if pIterateOper = ioInit then
 begin

  IteratePropsAndExecInit( pIT ) ;
  Exit ;

 end ;

 lAssign := pIterateOper = ioAssign ;

 with pIT do
 begin

  try

   lPropList := vCtrlITProps.GetPropList( pIT, lCountProp ) ;

   if pIT.IDLessProps then
    Result := AttribID( pObj,
                        pIT,
                        pIterateOper ) ;


   for Contador := 0 to lCountProp - 1 do
   begin

    if not Result then
     Exit ;

    lPropInfo := lPropList[ Contador ] ;

    if ( lPropInfo.HasSetProc ) or
       ( lPropInfo.Kind = tkClass ) then
    begin

     if lAssign then
     begin

      if lPropInfo.Kind = tkClass then
       AssignClass
      else
       SetPropValue( pIT, lPropInfo.Name, GetPropValue( pObj, lPropInfo.Name ) ) ;

      Continue ;

     end ;

     case lPropInfo.Kind of
      tkUnknown      : ;
      tkInteger      : Result := AttribInt( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;
      tkInt64        : Result := AttribInt64( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;
      tkChar,
      tkWChar        : Result := AttribChar( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;
      tkEnumeration  : Result := AttribEnum( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;
      tkFloat        : Result := AttribFloat( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;

       tkString
      ,tkLString
      ,tkWString
      ,tkUString
                     : Result := AttribString( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;
      tkSet          : ;
      tkClass        : begin

                        lPropValue           := GetPropValue( pIT, lPropInfo.Name ) ;

                        if lPropValue = 0 then
                        begin

                         { TODO -oEmerson -cImplementação : Implementar conforme orientações do Rodrigo. }
                         // CheckExistance( lPropInfo.Name, pIT.ClassTypeFromProp( lPropInfo.Name ) ) ;
                         lPropValue := GetPropValue( pIT, lPropInfo.Name ) ;

                        end ;

                        if lPropValue <> '0' then
                        begin

                         if tObject( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ) is tIT then
                         begin

                          if pIterateOper = ioFromITToJson then
                           Result := AddParameter( pObj, lPropInfo.Name, tIT( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ) )
                          else
                           Result := IteratePropsAndExec( ObjFromFieldName( pObj, lPropInfo.Name, pIterateOper ), tIT( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ), pIterateOper ) ;

                         end
                         else
                          Result := AttribStringList( pObj, pIT, lPropInfo.Name, lPropInfo.TypeInfo, pIterateOper ) ;

                        end ;

                       end ;
      tkMethod       : ;
      tkVariant      : ;
      tkArray        : ;
      tkRecord       : ;
      tkInterface    : ;
      tkDynArray     : ;

     end ;

    end ;

   end ;

  finally

  end;

 end;

end ;

class procedure tCustomJsonParser.IteratePropsAndExecDestroy( const pIT : tIT ) ;
var
 lPropValue : Variant        ;
 Contador   : Integer        ;
 lPropList  : tListFieldProp ;
 lCountProp : Integer        ;
 lPropInfo  : tFieldProp     ;

begin

 with pIT do
 begin

  try

   lPropList := vCtrlITProps.GetPropListIT( pIT, lCountProp ) ;

   for Contador := 0 to lCountProp - 1 do
   begin

    lPropInfo := lPropList[ Contador ] ;

    lPropValue := GetPropValue( pIT, lPropInfo.Name ) ;

    if lPropValue <> '0' then
     tObject( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ).Free ;

   end ;

  finally

  end;

 end;

end ;

class procedure tCustomJsonParser.IteratePropsAndExecInit( const pIT : tIT ) ;
var
 lPropValue : Variant        ;
 Contador   : Integer        ;
 lPropList  : tListFieldProp ;
 lCountProp : Integer        ;
 lPropInfo  : tFieldProp     ;

begin

 with pIT do
 begin

  try

   lPropList := vCtrlITProps.GetPropListIT( pIT, lCountProp ) ;

   for Contador := 0 to lCountProp - 1 do
   begin

    lPropInfo := lPropList[ Contador ] ;

    lPropValue := GetPropValue( pIT, lPropInfo.Name ) ;

    if lPropValue <> '0' then
    begin

     if tObject( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ) is tIT then
      tIT( NativeInt( GetPropValue( pIT, lPropInfo.Name ) ) ).Init ;

    end ;

   end ;

  finally

  end;

 end;

end ;

class procedure tCustomJsonParser.RessetIT( const pIT : tIT ) ;
begin

 AttribJSONToProps( nil, pIT ) ;

end ;

class procedure tCustomJsonParser.DestroyOrInitIT( const pIT : tIT ; const pIterateOper : tIterateOper ) ;
begin

 IteratePropsAndExec( nil,
                      pIT,
                      pIterateOper ) ;

end ;

class function tCustomJsonParser.AttribPropsToJson( const pJsonObj        : tObject            ;
                                                    const pIT             : tIT                ;
                                                    const pAdditionalTags : tListIT<tIT> = nil ): Boolean ;
var
 lPropCount : Integer   ;
 lPropList  : pPropList ;
 lTypeInfo  : pTypeInfo ;
 lPropValue : Variant   ;
 lName      : String    ;
 Contador   : Integer   ;
begin

 Result := IteratePropsAndExec( pJsonObj,
                                pIT,
                                ioFromITToJson )  ;

 if Result then
 begin

  if pIT is tListIT then
   Result := ListAttribPropsToJson( pJsonObj, 'items', pIT as tListIT ) ;

  if Result then
  begin

   if pAdditionalTags <> nil then
    Result := ListAttribPropsToJson( pJsonObj, 'children', pAdditionalTags ) ;

  end ;

 end ;

end ;


{ tCtrlITProps }

constructor tCtrlITProps.Create;
begin

 vMapITProps := tMapITProps.Create ;

end;

destructor tCtrlITProps.Destroy;
begin

 for var lPair in vMapITProps do
  lPair.Value.Free ;

 vMapITProps.Free ;
 inherited ;

end;

function tCtrlITProps.CheckPropList( const pIT : tIT ): tITProps ;
var
 lPropList  : pPropList ;
begin

 if not vMapITProps.TryGetValue( pIT.ITClass, Result ) then
 begin

  Result           := tITProps.Create ;
  Result.PropCount := System.TypInfo.GetPropList( pIT, lPropList ) ;
  Result.FeedFromPropList( lPropList, Result.PropCount ) ;

  vMapITProps.Add( pIT.ITClass, Result ) ;

  if Result.PropCount <> 0 then
   FreeMem( lPropList ) ;

 end ;

end ;

function tCtrlITProps.GetPropList( const pIT      : tIT      ;
                                   out pPropCount : Integer  ): tListFieldProp ;
var
 lITProps   : tITProps  ;
begin

 lITProps   := CheckPropList( pIT ) ;
 pPropCount := lITProps.PropCount ;
 Result     := lITProps.PropList  ;

end ;

function tCtrlITProps.GetPropListIT( const pIT      : tIT      ;
                                     out pPropCount : Integer  ): tListFieldProp ;
var
 lITProps   : tITProps  ;
begin

 lITProps   := CheckPropList( pIT ) ;
 pPropCount := lITProps.PropCountIT ;
 Result     := lITProps.PropListIT  ;

end ;

function tCtrlITProps.GetPropListObj( const pIT      : tIT     ;
                                      out pPropCount : Integer ): tListFieldProp ;
var
 lITProps   : tITProps  ;
begin

 lITProps   := CheckPropList( pIT )  ;
 pPropCount := lITProps.PropCountObj ;
 Result     := lITProps.PropListObj  ;

end ;

{ tITProps }

procedure tITProps.FeedFromPropList( const lPropList  : pPropList ;
                                     const pPropCount : Integer   ) ;
var
 lITCount  : Integer   ;
 lTypeData : PTypeData ;
begin

 SetLength( PropList, pPropCount ) ;
 SetLength( PropListObj, 0 ) ;
 SetLength( PropListIT, 0 ) ;

 for var Contador := 0 to pPropCount - 1 do
 begin

  PropList[ Contador ].Name       := LowerCase( lPropList[ Contador ].Name )   ;
  PropList[ Contador ].Kind       := lPropList[ Contador ].PropType^.Kind      ;
  PropList[ Contador ].TypeInfo   := LowerCase( lPropList[ Contador ].PropType^.Name ) ;
  PropList[ Contador ].ObjClass   := nil   ;
  PropList[ Contador ].IsObj      := False ;
  PropList[ Contador ].IsIT       := False ;
  PropList[ Contador ].HasSetProc := Assigned( lPropList[ Contador ].SetProc ) ;

  if PropList[ Contador ].Kind = tkClass then
  begin

   lTypeData := GetTypeData( lPropList[ Contador ].PropType^ ) ;

   PropList[ Contador ].ObjClass   := lTypeData^.ClassType ;
   PropList[ Contador ].IsObj      := True  ;
   PropList[ Contador ].IsIT       := False ;

   SetLength( PropListObj, PropCountObj + 1 ) ;

   PropListObj[ PropCountObj ].Name       := PropList[ Contador ].Name       ;
   PropListObj[ PropCountObj ].Kind       := PropList[ Contador ].Kind       ;
   PropListObj[ PropCountObj ].TypeInfo   := PropList[ Contador ].TypeInfo   ;
   PropListObj[ PropCountObj ].ObjClass   := PropList[ Contador ].ObjClass   ;
   PropListObj[ PropCountObj ].IsObj      := PropList[ Contador ].IsObj      ;
   PropListObj[ PropCountObj ].IsIT       := PropList[ Contador ].IsIT       ;
   PropListObj[ PropCountObj ].HasSetProc := PropList[ Contador ].HasSetProc ;

   Inc( PropCountObj ) ;

   if lTypeData^.ClassType.InheritsFrom( tIT ) then
   begin

    SetLength( PropListIT, PropCountIT + 1 ) ;

    PropList[ Contador ].IsIT       := True ;

    PropListIT[ PropCountIT ].Name       := PropList[ Contador ].Name       ;
    PropListIT[ PropCountIT ].Kind       := PropList[ Contador ].Kind       ;
    PropListIT[ PropCountIT ].TypeInfo   := PropList[ Contador ].TypeInfo   ;
    PropListIT[ PropCountIT ].ObjClass   := PropList[ Contador ].ObjClass   ;
    PropListIT[ PropCountIT ].IsObj      := PropList[ Contador ].IsObj      ;
    PropListIT[ PropCountIT ].IsIT       := PropList[ Contador ].IsIT       ;
    PropListIT[ PropCountIT ].HasSetProc := PropList[ Contador ].HasSetProc ;

    Inc( PropCountIT ) ;

   end ;

  end ;

 end ;

end ;

initialization

 vCtrlITProps := tCtrlITProps.Create ;

finalization

 vCtrlITProps.Free ;

end.

