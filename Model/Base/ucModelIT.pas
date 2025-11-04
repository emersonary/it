unit ucModelIT;

interface

uses
  Windows,
  TypInfo,
  Sysutils,
  System.Generics.Collections,
  System.Generics.Defaults,
  System.Classes;

type

 tListIT = class ;

 tITClass = class of tIT ;

 tIT = class
 private
  vOwner     : tIT       ;
  vIndex     : Integer   ;
  vAttribing : Boolean   ;
  vParsing   : Boolean   ;
  function GetJsonText: String ;
  procedure SetJsonText( const pJsonText : String ) ;
  procedure SetFormatSettings ;
 protected
  class function EnabledMiliSeconds : Boolean ; virtual ;
 public
  function Next     : tIT ;
  function Previous : tIT ;
  function IDLessProps : Boolean ; virtual ;
  function ITClass : tITClass ;
  class function DateTimeFormatSettings: tFormatSettings; static;
  procedure Lock ;
  procedure UnLock ;
  procedure Resset( const pAlsoInit : Boolean = False ) ;
  function Assign( const pIT : tIT ): tIT ; virtual ;
  function IsEqual( const pIT : tIT ): Boolean ; virtual ;
  procedure Init ; virtual ;
  procedure InitID ; virtual ;
  procedure InitName ; virtual ;
  function OwnerListIT : tListIT ;
  constructor Create( const pOwner : tIT = nil ) ; virtual ;
  destructor Destroy ; override ;
  property Index : Integer read vIndex ;
  property Owner : tIT read vOwner ;
  property JsonText : String read GetJsontext write SetJsonText ;
  property Attribing : Boolean read vAttribing ;
  property Parsing   : Boolean read vParsing   ;
 end ;

 tITID<TIDType> = class ;

 tITID<TIDType> = class( tIT )
 private
  vID   : TIDType  ;
  vName : String   ;
  function IsDefaultValue( const pID : TIDType ): Boolean ;
  procedure SetDefaultValue( var pID : TIDType ) ;
  procedure SetID(const Value: TIDType);
  procedure SetName(const Value: String);
 protected
  procedure Init     ; override ;
  procedure InitID   ; override ;
  procedure InitName ; override ;
 public
  function IDLessProps : Boolean ; override ;
  procedure DeleteSelf ;
  function Next     : tITID<TIDType> ; virtual ;
  function Previous : tITID<TIDType> ; virtual ;
  function Assign( const pITID : tITID<TIDType> ): tITID<TIDType> ;
 published
  property ID   : TIDType read vID   write SetID ;
  property Name : String  read vName write SetName ;
 end ;

 tITIDInt    = tITID<Integer>      ;
 tITIDInt64  = tITID<Int64>        ;
 tITIDBool   = tITID<Boolean>      ;
 tITIDChar   = tITID<Char>         ;
 tITIDByte   = tITID<Byte>         ;
 tITIDString = tITID<String>       ;


 TListITEnumerator = class
 private
  vIndex  : Integer ;
  vListIT : tListIT ;
 public
  constructor Create( pListIT : tListIT );
  function GetCurrent: Pointer ; inline;
  function MoveNext: Boolean; inline;
  property Current: Pointer read GetCurrent;
 end;

 tListIT = class( tIT )
 private
  vList : tList ;
  function GetItem( const pIndex : Integer ): tIT ;
  procedure RefreshIndex( const pFromIndex : Integer ) ;
 protected
  procedure DoAfterAdd( const pIT : tIT ) ; virtual ;
  procedure DoBeforeDelete( const pIT : tIT ) ; virtual ;
 public
  function Append( const pListIT : tListIT ): tListIT ;
  function Assign( const pIT : tIT ): tIT ; override ;
  function IsEqual( const pIT : tIT ): Boolean ; override ;
  function First : tIT ;
  function Last  : tIT ;
  function GetEnumerator: TListITEnumerator ; inline ;
  class function ITClass : tITClass ; virtual ;
  function IndexOf( const pItem : tIT ): Integer ;
  function Count : Integer ;
  function Add( const pIT : tIT = nil ): tIT ; virtual ;
  procedure Delete( const pIndex : Integer ) ;
  procedure Clear ;
  constructor Create( const pOwner : tIT = nil ) ; override ;
  destructor Destroy ; override ;
  property Items[ const pIndex : Integer ]: tIT read GetItem ; default ;
 end ;

 tListIT<TObj : tIT> = class( tListIT )
 private
  function GetItem( const pIndex : Integer ): TObj ;
  class function ITClass : tITClass ; override ;
 public
  function Append( const pListIT : tListIT<tObj> ): tListIT<tObj> ;
  function Assign( const pListIT : tListIT<tObj> ): tListIT<tObj> ;
  function First : TObj ; virtual ;
  function Last  : TObj ; virtual ;
  function IndexOf( const pItem : TObj ): Integer ;
  function Add( const pT : tIT = nil ): TObj ;
  property Items[ const pIndex : Integer ]: TObj read GetItem ; default ;
 end ;

 tListITID<TIDType {: record} ; TObj : tITID<TIDType >> = class( tListIT<tITID<TIDType>> )
 private
  vUniqueName    : Boolean ;
  vSequence      : TIDType ;
  vMapID         : TDictionary<TIDType, tITID<TIDType >> ;
  vMapName       : TDictionary<string, tITID<TIDType >> ;
  vAutoIncrement : Boolean ;
  function GetItem( const pIndex : Integer ): TObj ;
  function NextID : TIDType ;
  function IndexOfID( const pID : TIDType ): Integer ;
  function IndexOfName( const pName : String ): Integer ;
  class function ITClass : tITClass ; override ;
  procedure IncSequence ;
  procedure SetUniqueName( const Value : Boolean ) ;
  procedure InitMapName ;
  procedure SetAutoIncrement( const Value : Boolean ) ;
 protected
  procedure DoBeforeDelete( const pIT : tIT ) ; override ;
  procedure DoAfterAdd( const pIT : tIT ) ; override ;
 public
  property AutoIncrement : Boolean read vAutoIncrement write SetAutoIncrement ;
  property UniqueName : Boolean read vUniqueName write SetUniqueName ;
  constructor Create( const pIT : tIT = nil ) ; override ;
  destructor Destroy ; override ;
  function Add( const pTObj : tIT = nil ): TObj ;
  function DeleteByID( const pID : TIDType ): Boolean ;
  function ByID( const pID : TIDType ; const pCreating : Boolean = false ): TObj ;
  function ByName( const pName : String ; const pCreating : Boolean = false ): TObj ;
  property Items[ const pIndex : Integer ]: TObj read GetItem ; default ;
 end ;

 tITIDTree<TIDType : record> = class( tITID<TIDType> )
 private
  vParent   : tITIDTree<TIDType> ;
  vChildren : tListITID<TIDType,tITIDTree<TIDType>> ;
  function GetParentId : TIDType ;
  procedure SetParentId( const Value : TIDType ) ;
  function GetTreeJsontext : String ;
 public
  function Add( const pITIDTree : tITIDTree<TIDType> = nil ): tITIDTree<TIDType> ;
  constructor Create( const pOwner : tIT = nil ) ; override ;
  property Children : tListITID<TIDType,tITIDTree<TIDType>> read vChildren write vChildren ;
  property Parent : tITIDTree<TIDType> read vParent write vParent ;
 published
  property ParentId     : TIDType read GetParentId write SetParentId ;
  property TreeJsonText : String  read GetTreeJsontext ;
 end ;

 tListITIDTree<TIDType : record;TObj : tITIDTree<TIDType>> = class( tListITID<TIDType,TObj> )
 private
  vChildren : tListITID<TIDType,TObj> ;
 protected
  procedure DoAfterAdd( const pIT : tIT ) ; override ;
  procedure DoBeforeDelete( const pIT : tIT ) ; override ;
 public
  constructor Create( const pOwner : tIT = nil ) ; override ;
 published
  property Children : tListITID<TIDType,TObj> read vChildren write vChildren ;
 end ;

 tOnGetTextFromJS = function ( const pIT             : tIT                ;
                               const pAdditionalTags : tListIT<tIT> = nil ): String ;

 tOnIT       = procedure ( const pIT : tIT ) ;

 tOnAssignIT  = function ( const pITFrom, pITTo : tIT ): tIT ;

 tOnIsEqualIT = function ( const pITFrom, pITTo : tIT ): Boolean ;

 tOnGetJSFromText = function ( const pStr : String ;
                               const pIT  : tIT    ): tIT ;

 tJsonParserEventHandler = class
 public
  OnGetTextFromJs    : tOnGetTextFromJS ;
  OnGetJsFromText    : tOnGetJSFromText ;
  OnGetBeautifulJson : tOnGetTextFromJS ;
  OnRessetIT         : tOnIT            ;
  OnDestroyIT        : tOnIT            ;
  OnInitIT           : tOnIT            ;
  OnAssignIT         : tOnAssignIT      ;
  OnIsEqualIT        : tOnIsEqualIT     ;
 end ;

 var
  JsonParserEventHandler : tJsonParserEventHandler ;
  vSetFormatCS           : TRTLCriticalSection     ;

 function IsKeyable( const lKind : TTypeKind ): Boolean;

implementation

{ tIT }

class function tIT.DateTimeFormatSettings: tFormatSettings;
begin

 Result := SysUtils.FormatSettings ;

 if EnabledMiliSeconds then
 begin
  Result.DecimalSeparator := '.' ;
  Result.LongTimeFormat   := 'hh:nn:ss.zzz' ;
  Result.ShortTimeFormat  := 'hh:nn:ss.zzz' ;
 end ;

end;

destructor tIT.Destroy;
begin

 try

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnDestroyIT ) then
    JsonParserEventHandler.OnDestroyIT( Self )
   else
    raise exception.Create( 'tIT.Destroy : JsonParserEventHandler.OnDestroyIT não atribuído' ) ;

  end
  else
   raise exception.Create( 'tIT.Destroy : JsonParserEventHandler não instanciado' ) ;

 finally

 end ;

 inherited ;

end;

class function tIT.EnabledMiliSeconds: Boolean;
begin
 Result := False ;
end;

function tIT.Assign( const pIT : tIT ): tIT ;
begin

 try

  Lock ;

  vAttribing := True ;

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnAssignIT ) then
    Result := JsonParserEventHandler.OnAssignIT( pIT, Self )
   else
    raise exception.Create( 'tIT.Assign: JsonParserEventHandler.OnAssignIT não atribuído' ) ;

  end
  else
   raise exception.Create( 'tIT.Assign: JsonParserEventHandler não instanciado' ) ;

 finally

  Unlock ;
  vAttribing := False ;

 end ;

end ;

constructor tIT.Create( const pOwner : tIT ) ;
begin

 vOwner := pOwner ;
 vIndex := -1     ;
 Init ;

end ;

function tIT.GetJsonText: String;
begin

 SetFormatSettings ;

 try

  Lock ;
  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetTextFromJs ) then
    Result := JsonParserEventHandler.OnGetTextFromJs( Self )
   else
    raise exception.Create('tIT.GetJsonText: JsonParserEventHandler.OnGetTextFromJs não atribuído');

  end
  else
   raise exception.Create('tIT.GetJsonText: JsonParserEventHandler não instanciado');

 finally
  Unlock ;
 end ;

end;

function tIT.IDLessProps: Boolean;
begin

 Result := False ;

end ;

procedure tIT.Init;
begin

 try

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnInitIT ) then
    JsonParserEventHandler.OnInitIT( Self )
   else
    raise exception.Create( 'tIT.Init : JsonParserEventHandler.OnInitIT não atribuído' ) ;

  end
  else
   raise exception.Create( 'tIT.Init : JsonParserEventHandler não instanciado' ) ;

 finally

 end ;

end;

procedure tIT.InitID;
begin
 // Nada aqui
end;

procedure tIT.InitName;
begin
 // Nada aqui
end ;

function tIT.IsEqual( const pIT : tIT ): Boolean ;
begin

 try

  Lock ;

  vAttribing := True ;

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnIsEqualIT ) then
    Result := JsonParserEventHandler.OnIsEqualIT( Self, pIT )
   else
    raise exception.Create( 'tIT.IsEqual: JsonParserEventHandler.OnIsEqual não atribuído' ) ;

  end
  else
   raise exception.Create( 'tIT.IsEqual: JsonParserEventHandler não instanciado' ) ;

 finally

  Unlock ;
  vAttribing := False ;

 end ;

end ;

function tIT.ITClass: tITClass;
begin
 Result := tITClass( ClassType ) ;
end;

procedure tIT.Lock;
begin
 // nada aqui por enquanto
end;

function tIT.Next: tIT;
begin

 if ( vOwner <> nil ) and ( vIndex <> -1 ) and ( vIndex < tListIT( vOwner ).Count - 1 ) then
  Result := tListIT( vOwner )[ vIndex + 1 ]
 else
  Result := nil ;

end ;

function tIT.OwnerListIT: tListIT;
begin

 if vOwner is tListIT then
  Result := vOwner as tListIT
 else
  Result := nil ;

end;

function tIT.Previous: tIT;
begin

 if ( vOwner <> nil ) and ( vIndex <> -1 ) and ( vIndex > 0 ) then
  Result := tListIT( vOwner )[ vIndex - 1 ]
 else
  Result := nil ;

end ;

procedure tIT.Resset( const pAlsoInit : Boolean = False ) ;
begin

 try

  Lock ;

  vAttribing := True ;

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnRessetIT ) then
    JsonParserEventHandler.OnRessetIT( Self )
   else
    raise exception.Create( 'tIT.Resset: JsonParserEventHandler.OnRessetIT não atribuído' ) ;

  end
  else
   raise exception.Create( 'tIT.Resset: JsonParserEventHandler não instanciado' ) ;

 finally

  Unlock ;
  vAttribing := False ;

 end ;

 if pAlsoInit then
  Init ;

end;

procedure tIT.SetFormatSettings;
begin

 // nada aqui por enquanto

end ;

procedure tIT.SetJsonText( const pJsonText : String ) ;
begin

 try

  Lock ;

  vAttribing := True ;
  vParsing   := True ;

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetJsFromText ) then
    JsonParserEventHandler.OnGetJsFromText( pJsonText, Self )
   else
    raise exception.Create('tIT.SetJsonText: JsonParserEventHandler.OnGetJsFromText não atribuído');

  end
  else
   raise exception.Create('tIT.SetJsonText: JsonParserEventHandler não instanciado');

 finally

  Unlock ;
  vAttribing := False ;
  vParsing   := False ;

 end ;

end ;

procedure tIT.UnLock;
begin
 // nada aqui por enquanto
end;

{ tListIT }

function tListIT.Add( const pIT : tIT = nil ): tIT;
var
 lIndex : Integer ;
begin

 if pIT = nil then
  Result := ITClass.Create( Self )
 else
 begin

  Result := pIT ;

  if Result.vOwner = nil then
   Result.vOwner := Self ;

 end ;

 try

  DoAfterAdd( Result ) ;

 finally

  lIndex := vList.Add( Result ) ;

  if Result.vOwner = Self then
   Result.vIndex := lIndex  ;

 end ;

end ;

function tListIT.Append( const pListIT : tListIT ): tListIT ;
var
 lIT : tIT ;
begin

 for lIT in pListIT do
  Add.Assign( lIT ) ;

 Result := Self ;

end ;

function tListIT.Assign( const pIT : tIT ): tIT ;
begin

 Result := inherited Assign( pIT ) ;
 Clear ;
 Append( pIT as tListIT ) ;


end ;

procedure tListIT.Clear;
begin

 while Count <> 0 do
  Delete( Count - 1 ) ;

end ;

function tListIT.Count: Integer;
begin
 Result := vList.Count ;
end;

constructor tListIT.Create(const pOwner: tIT);
begin

 inherited ;

 vList := tList.Create ;

end ;

procedure tListIT.RefreshIndex( const pFromIndex : Integer ) ;
begin

 for var Contador := pFromIndex to vList.Count - 1 do
  Items[ Contador ].vIndex := Contador ;

end ;

procedure tListIT.Delete( const pIndex : Integer ) ;
var
 lIT : tIT ;
begin

 lIT := Items[ pIndex ] ;

 DoBeforeDelete( lIT ) ;

 if lIT.vOwner = Self then
  lIT.Free ;

 vList.Delete( pIndex ) ;

 RefreshIndex( pIndex ) ;

end ;

destructor tListIT.Destroy;
begin

 Clear ;
 vList.Free ;
 inherited ;

end;

procedure tListIT.DoAfterAdd(const pIT: tIT);
begin
 // Nada aqui
end;

procedure tListIT.DoBeforeDelete(const pIT: tIT);
begin
 // Nada aqui
end;

function tListIT.First: tIT;
begin

 if Count <> 0 then
  Result := Items[ 0 ]
 else
  Result := nil ;

end;

function tListIT.GetEnumerator: TListITEnumerator;
begin
 Result := TListITEnumerator.Create( Self ) ;
end ;

function tListIT.GetItem( const pIndex : Integer ): tIT ;
begin
 Result := vList[ pIndex ] ;
end;

function tListIT.IndexOf( const pItem : tIT ): Integer ;
begin
 Result := vList.IndexOf( pItem ) ;
end;

function tListIT.IsEqual( const pIT : tIT ): Boolean ;
begin

 Result := ( inherited IsEqual( pIT ) ) and
           ( ( pIT as tListIT ).Count = Count ) ;

 if Result then
 begin

  for var Contador := 0 to Count - 1 do
  begin

   if not Items[ Contador ].IsEqual( ( pIT as tListIt )[ Contador ] ) then
    Exit( False ) ;

  end ;

 end ;

end ;

{ tListIT<T> }

function tListIT<TObj>.Add( const pT : tIT = nil ): TObj;
begin
 Result := inherited Add( pT ) as TObj ;
end;

function tListIT<TObj>.GetItem( const pIndex : Integer ): TObj ;
begin
 Result := inherited GetItem( pIndex ) as TObj ;
end;

function tListIT<TObj>.IndexOf( const pItem : TObj ): Integer ;
begin

 Result := inherited IndexOf( pItem ) ;

end;

class function tListIT<TObj>.ITClass: tITClass;
begin
 Result := TObj ;
end;

class function tListIT.ITClass: tITClass;
begin
 Result := tIT ;
end;

function tListIT.Last: tIT;
begin

 if Count <> 0 then
  Result := Items[ Count - 1 ]
 else
  Result := nil ;

end;

{ TListaITEnumerator }

constructor TListITEnumerator.Create(pListIT: tListIT);
begin

 inherited Create ;
 vIndex  := -1      ;
 vListIT := pListIT ;

end;

function TListITEnumerator.GetCurrent: Pointer;
begin
 Result := vListIT[ vIndex ] ;
end;

function TListITEnumerator.MoveNext: Boolean;
begin

 Inc( vIndex ) ;
 Result := vIndex < vListIT.Count ;

end;


{ tListITID<T> }

function tListITID<TIDType,TObj>.Add( const pTObj : tIT ): TObj ;
begin

 Result := inherited Add( pTObj ) as TObj ;

end;

function tListITID<TIDType,TObj>.ByID( const pID : TIDType; const pCreating : Boolean ): TObj ;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfID( pID ) ;

 if lIndex <> -1 then
  Exit( Items[ lIndex ] as TObj )
 else
 begin

  if pCreating then
  begin

   Result := Add as TObj ;
   ( Result as tITID<TIDType> ).ID := pID ;

  end
  else
   Result := nil ;

 end ;

end;

function tListITID<TIDType,TObj>.ByName( const pName : String; const pCreating: Boolean): TObj;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfName( pName ) ;

 if lIndex <> -1 then
  Exit( Items[ lIndex ] as TObj )
 else
 begin

  if pCreating then
  begin

   Result := Add as TObj ;
   ( Result as tITID<TIDType> ).Name := pName ;

  end
  else
   Result := nil ;

 end ;

end;

constructor tListITID<TIDType, TObj>.Create(const pIT: tIT);
begin

 inherited;

 vMapID := TDictionary<TIDType, tITID<TIDType >>.Create ;
 UniqueName := True ;

end ;

function tListITID<TIDType,TObj>.DeleteByID( const pID : TIDType ): Boolean ;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfID( pID ) ;

 if lIndex <> -1 then
 begin

  Delete( lIndex ) ;
  Exit( True ) ;

 end ;

 Exit( False ) ;

end ;

destructor tListITID<TIDType, TObj>.Destroy;
begin

 FreeAndNil( vMapID )   ;
 FreeAndNil( vMapName ) ;

 inherited ;

end;

procedure tListITID<TIDType, TObj>.DoAfterAdd( const pIT : tIT ) ;
var
 lITID : tITID<TIDType> ;
begin

 inherited;

 lITID := pIT as tITID<TIDType> ;

 if ( lITID.IsDefaultValue( lITID.ID ) ) and
    ( vAutoIncrement ) and
    ( lITID.Owner = Self ) then
  lITID.ID := NextID ;


end;

procedure tListITID<TIDType, TObj>.DoBeforeDelete(const pIT: tIT);
begin

 inherited ;

 pIT.InitID ;

 if vMapName <> nil then
  pIT.InitName ;



end ;

function tListITID<TIDType, TObj>.GetItem(const pIndex: Integer): TObj;
begin

 Result := inherited GetItem( pIndex ) as tObj ;

end;

function tListIT<TObj>.Append( const pListIT : tListIT<tObj> ): tListIT<tObj> ;
begin

 Result := inherited Append( pListIT ) as tListIT<tObj> ;

end ;

function tListIT<TObj>.Assign( const pListIT : tListIT<tObj> ): tListIT<tObj> ;
begin

 Result := inherited Assign( pListIT ) as tListIT<tObj> ;

end ;

function tListIT<TObj>.First: TObj ;
begin

 Result := inherited First as TObj ;

end;

function tListITID<TIDType,TObj>.IndexOfID( const pID : TIDType ): Integer ;
var
 lITID    : tITID<TIDType>  ;
 Contador : Integer ;
begin

 if vMapID.TryGetValue( pID, lITID ) then
  Result := lITID.Index
 else
  Result := -1 ;

end ;

function tListITID<TIDType,TObj>.IndexOfName( const pName : String ): Integer ;
var
 lITID    : tITID<TIDType>   ;
 Contador : Integer ;
begin

 for Contador := 0 to Count - 1 do
 begin

  lITID := Items[ Contador ] ;

  if lITID.Name = pName then
   Exit( Contador ) ;

 end ;

 Exit( -1 ) ;

end ;


class function tListITID<TIDType,TObj>.ITClass: tITClass;
begin
 Result := TObj ;
end;

function tListIT<TObj>.Last: TObj ;
begin

 Result := inherited Last as TObj ;

end;

function IsKeyable( const lKind : TTypeKind ): Boolean;
begin

 Result := lKind in [ tkInt64,
                      tkInteger,
                      tkEnumeration,
                      tkChar,
                      tkWChar,
                      tkString,
                      tkUString,
                      tkWString ] ;

end ;

procedure tListITID<TIDType,TObj>.IncSequence ;
var
 lKind : TTypeKind ;
 lInt  : Integer   ;
begin

 lKind := PTypeInfo(TypeInfo(TIDType))^.Kind ;

 if IsKeyable( lKind ) then
 begin

  case lKind of
    tkInteger     : Inc(PInteger(@vSequence)^) ;
    tkInt64       : Inc(PInt64(@vSequence)^) ;
    tkChar,
    tkWChar       : Inc(PByte(@vSequence)^);
  else
    raise Exception.Create('Increment not supported for this type.') ;
  end;

 end
 else
  raise Exception.Create('Increment not supported for this type.') ;

end;

function tListITID<TIDType,TObj>.NextID: TIDType;
begin

 IncSequence ;
 Result := vSequence ;

end;

procedure tListITID<TIDType, TObj>.InitMapName ;
var
 lITID : tITID<TIDType> ;
begin

 vMapName.Clear ;

 for lITID in Self do
 begin

  if not vMapName.ContainsKey( lITID.Name ) then
   vMapName.Add( lITID.Name, lITID )
  else
   raise exception.Create( 'Duplicated Name: ' + lITID.Name ) ;

 end ;

end ;

procedure tListITID<TIDType, TObj>.SetAutoIncrement( const Value : Boolean ) ;
begin

 vAutoIncrement := Value ;

end ;

procedure tListITID<TIDType, TObj>.SetUniqueName(const Value: Boolean);
begin

 if Value then
 begin

  if vMapName = nil then
  begin

   vMapName := TDictionary<string, tITID<TIDType >>.Create ;
   InitMapName ;

  end ;

 end
 else
 begin

  if vMapName <> nil then
   FreeAndNil( vMapName ) ;

 end ;

 vUniqueName := Value ;

end ;

{ tITIDTree }

function tITIDTree<TIDType>.Add( const pITIDTree : tITIDTree<TIDType> ): tITIDTree<TIDType> ;
var
 lITIDTree : tITIDTree<TIDType> ;
begin

 if Owner = nil then
  vOwner := pITIDTree.Owner ;

 if pITIDTree <> nil then
  lITIDTree := pITIDTree
 else
  lITIDTree := ( Owner as tListIT ).ITClass.Create( Owner ) as tITIDTree<TIDType> ;

 lITIDTree.Parent := Self ;

 Result           := ( Owner as tListIT ).Add( lITIDTree ) as tITIDTree<TIDType> ;

end ;

constructor tITIDTree<TIDType>.Create(const pOwner: tIT);
begin

 inherited ;
 vChildren := tListITID<TIDType,tITIDTree<TIDType>>.Create( Self ) ;

end;

function tITIDTree<TIDType>.GetParentId: TIDType;
begin

 if vParent <> nil then
  Result := vParent.ID
 else
  Result := -1 ;

end ;

function tITIDTree<TIDType>.GetTreeJsontext: String;
var
 lList : tListIT<tIT> ;
begin

 SetFormatSettings ;

 try

  Lock ;
  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetTextFromJs ) then
   begin
    lList := tListIT<tIT>.Create ;
    lList.Add( Children ) ;
    Result := JsonParserEventHandler.OnGetTextFromJs( Self, lList ) ;
    lList.Free ;
   end
   else
    raise exception.Create('tIT.GetJsonText: JsonParserEventHandler.OnGetTextFromJs não atribuído');

  end
  else
   raise exception.Create('tIT.GetJsonText: JsonParserEventHandler não instanciado');

 finally
  Unlock ;
 end ;

end;

function tITID<TIDType>.IsDefaultValue(const pID : TIDType): Boolean;
var
 lKind : TTypeKind ;
 lInt  : Integer   ;
begin

 lKind := PTypeInfo(TypeInfo(TIDType))^.Kind ;

 if IsKeyable( lKind ) then
 begin

  case lKind of
    tkInteger     : Result := PInteger(@pID)^ = -1 ;
    tkEnumeration : Result := PByte(@pID)^ = 0  ;
    tkInt64       : Result := PInt64(@pID)^   = -1 ;
    tkChar,
    tkWChar       : Result := PByte(@pID)^    = 0  ;
    tkUString,
    tkString,
    tkWString     : Result := pString(@ID)^ = '' ;
  else
    raise Exception.Create('Increment not supported for this type.');
  end;

 end
 else
  Result := False ;

end;

function tITID<TIDType>.Next: tITID<TIDType>;
begin

 Result := inherited Next as tITID<TIDType> ;

end ;

function tITID<TIDType>.Previous: tITID<TIDType>;
begin

 Result := inherited Previous as tITID<TIDType> ;

end ;

procedure tITID<TIDType>.SetDefaultValue(var pID : TIDType) ;
var
 lKind : TTypeKind ;
 lInt  : Integer   ;
begin

 lKind := PTypeInfo(TypeInfo(TIDType))^.Kind ;

 if IsKeyable( lKind ) then
 begin

  case lKind of
    tkInteger     : PInteger(@pID)^ := -1 ;
    tkEnumeration : PInteger(@pID)^ := 0  ;
    tkInt64       : PInt64(@pID)^   := -1 ;
    tkWChar,
    tkChar        : PByte(@pID)^    := 0 ;
    tkString,
    tkUString,
    tkWString     : pString(@ID)^   := '' ;
  else
    raise Exception.Create('Increment not supported for this type.');
  end;

 end ;

end;

procedure tITID<TIDType>.SetID( const Value : TIDType ) ;
begin

 if vOwner <> nil then
 begin

  if TComparer<TIDType>.Default.Compare(vID, Value) <> 0 then
  begin

   if not IsDefaultValue( vID ) then
    tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapID.Remove( vID ) ;

   if not IsDefaultValue( Value ) then
    tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapID.Add( Value, Self ) ;

  end ;

 end ;

 vID := Value ;

end ;

procedure tITID<TIDType>.SetName( const Value : String ) ;
begin

 if vOwner <> nil then
 begin

  if tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapName <> nil then
  begin

   if vName <> Value then
   begin

    if vName <> '' then
     tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapName.Remove( vName ) ;

    if Value <> '' then
     tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapName.Add( Value, Self ) ;

   end ;

  end ;

 end ;

 vName := Value ;

end ;

procedure tITIDTree<TIDType>.SetParentId(const Value: TIDType);
begin

 if IsDefaultValue( Value ) then
  vParent := nil
 else
  vParent := tListITIDTree<TIDType,tITIDTree<TIDType>>( vOwner ).ByID( Value ) as tITIDTree<TIDType> ;

end;

{ tListITIDTree<T> }

constructor tListITIDTree<TIDType,TObj>.Create(const pOwner: tIT);
begin

 inherited;
 vChildren := tListITID<TIDType,TObj>.Create( Self ) ;

end;

procedure tListITIDTree<TIDType,TObj>.DoAfterAdd( const pIT : tIT ) ;
var
 lITIDTree : tITIDTree<TIDType> ;
 lParentITIDTree : tITIDTree<TIDType> ;
begin

 inherited ;

 lITIDTree := pIT as tITIDTree<TIDType> ;

 if ( lITIDTree.Parent <> nil ) and ( not lITIDTree.IsDefaultValue( lITIDTree.Parent.ID ) ) then
 begin

  lParentITIDTree := ById( lITIDTree.Parent.ID ) ;

  if lParentITIDTree <> nil then
   lParentITIDTree.vChildren.Add( lITIDTree ) ;

 end
 else
 begin

  vChildren.Add( lITIDTree ) ;

 end ;

end;

procedure tListITIDTree<TIDType,TObj>.DoBeforeDelete( const pIT : tIT ) ;
var
 lITIDTree : tITIDTree<TIDType> ;
 lParentITIDTree : tITIDTree<TIDType> ;
 lITIDTreeChild : tITIDTree<TIDType> ;
begin

 lITIDTree := pIT as tITIDTree<TIDType> ;

 for lITIDTreeChild in lITIDTree.vChildren do
  DeleteByID( lITIDTreeChild.ID ) ;

 if lITIDTree.Parent <> nil then
 begin

  lParentITIDTree := ById( lITIDTree.Parent.ID ) ;

  if lParentITIDTree <> nil then
   lParentITIDTree.vChildren.DeleteByID( lITIDTree.ID ) ;

 end
 else
  vChildren.DeleteByID( lITIDTree.ID ) ;

 inherited ;

end;

{ tITID }

function tITID<TIDType>.Assign(const pITID: tITID<TIDType>): tITID<TIDType>;
begin

 Result := inherited Assign( pITID ) as tITID<TIDType> ;

end;

procedure tITID<TIDType>.DeleteSelf;
begin

 if vOwner <> nil then
  tListITID<TIDType, tITID<TIDType>>( vOwner ).Delete( Index )
 else
  raise exception.Create( 'tITID<TIDType>.DeleteSelf: Owner is null' ) ;

end ;

function tITID<TIDType>.IDLessProps: Boolean;
begin
 Result := True ;
end;

procedure tITID<TIDType>.Init;
begin

 inherited ;

 InitID ;

end ;

procedure tITID<TIDType>.InitID;
begin

 if not IsDefaultValue( vID ) then
 begin

  if ( vOwner <> nil ) and ( tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapID <> nil ) then
   tListITID<TIDType,tITID<TIDType>>( vOwner ).vMapID.Remove( vID ) ;

  SetDefaultValue( vID ) ;

 end ;

end;

procedure tITID<TIDType>.InitName;
begin

 inherited ;
 Name := '' ;

end;

initialization

 with FormatSettings do
 begin
  ShortDateFormat   := 'dd/MM/yyyy' ;
  LongTimeFormat    := 'hh:mm:ss'   ;
 end ;

 JsonParserEventHandler := nil ;

 InitializeCriticalSection( vSetFormatCS ) ;

finalization

 JsonParserEventHandler.Free ;

 DeleteCriticalSection( vSetFormatCS ) ;

end.
