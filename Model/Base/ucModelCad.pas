unit ucModelCad;

interface

uses
 Classes,
 ucModelBase,
 SysUtils,
 TypInfo ;

type
 tJS = ucModelBase.tJS ;

 tListaJS      = ucModelBase.tListaJS      ;
 tJSClass      = ucModelBase.tJSClass      ;
 tListaJSClass = ucModelBase.tListaJSClass ;

 tListaCad = class ;

 tSingleCad = class ;

 tID = class( tJS )
 private
  vValue : Int64 ;
  procedure SetValue( const pValue : Int64 ) ;
 public
  procedure Init ; override ;
 published
  property Value : Int64 read vValue write SetValue ;
 end ;

 tIDSite = class( tID )
 private
  vSite  : Integer ;
 public
  procedure Init ; override ;
 published
  property Site  : Integer read vSite  write vSite  ;
 end;

 tIDClass = class of tID ;

 tStatusCad = ( scAtivo,
                scInativo,
                scExcluido ) ;

 tSingleCad = class( tJS )
 private
  function PreviousSingleCad : tSingleCad ;
  function NextSingleCad     : tSingleCad ;
  function GetUniqueHash     : String     ;
  function vDateTime: tDateTime;
 protected
  vID           : tID           ;
  vName         : String        ;
  vStatus       : tStatusCad    ;
  vTSInserted   : tDateTime     ;
  vTSUpdated    : tDateTime     ;
  function TudoBem( var pPropName, pErrorMsg : String ): Boolean ; virtual ;
  procedure SetTSUpdated( const Value : tDateTime ) ; virtual ;
 protected
  procedure ExecuteAfterAdd     ; override ;
  procedure ExecuteBeforeDelete ; override ;
  function OwnerListaCad : tListaCad ;
  procedure SetID   ( const Value  : Integer ) ; override ;
  procedure SetName ( const pName  : String  ) ; override ;
 public
  function CreateNew( const pOwner : tJS = nil ): tSingleCad ; virtual ;
  constructor Create( const pOwner : tJS = nil ) ; override ;
  class function IDClass : tIDClass ; virtual ;
 published

  [ NotNull( True ), PrimaryKey( True ), GreaterThan( 0 ) ]
  property ID           : tID           read vID ;

  [ NotNull( True ), MaxLength( 100 ) ]
  property Name         : String        read vName         write SetName       ;

  [ Domain( Byte( scAtivo    ), 'A', 'Ativo'     ),
    Domain( Byte( scInativo  ), 'I', 'Inativo'   ),
    Domain( Byte( scExcluido ), 'E', 'Excluído'  ) ]
  property Status       : tStatusCad    read vStatus       write vStatus       ;

  property TSInserted   : tDateTime     read vTSInserted   write vTSInserted   ;

  [ NotNull( False ) ]
  property TSUpdated    : tDateTime     read vTSUpdated    write SetTSUpdated   ;

 end ;

 tInfoCad = class( tInfoJS )
 private
  vAutoIncrement : Boolean ;
 published
  property AutoIncrement : Boolean read vAutoIncrement write vAutoIncrement ;
 end ;

 tListaCad = class( tListaJS )
 private
  vIDOrdered   : tList   ;
  vNameOrdered : tList   ;
  vUniqueID    : Boolean ;
  vUniqueName  : Boolean ;
  vIndexName   : Integer ;
  vIndexID     : Integer ;
 private
  function GetItem( const pIndex : Integer ): tSingleCad ;
  function IndexOfID         ( const pID        : Integer    ): Integer    ;
  function IndexOfName       ( const pName      : String     ): Integer    ;
  function SmartIndexOfID    ( const pID        : Integer    ;
                               var   pPosition  : Integer    ): Integer    ;
  function SmartIndexOfName  ( const pDescr     : String     ;
                               var   pPosition  : Integer    ): Integer    ;
  function PreviousSingleCad ( const pSingleCad : tSingleCad ): tSingleCad ;
  function NextSingleCad     ( const pSingleCad : tSingleCad ): tSingleCad ;
  procedure SortByName   ;
  procedure SortByID     ;
  procedure VerifyNameOrdered( const pForce : Boolean = False ) ;
  procedure VerifyIDOrdered( const pForce : Boolean = False )   ;
  procedure MoveToNewPosID      ( const pSingleCad : tSingleCad ;
                                  const pID        : Integer    ) ;
  procedure MoveToNewPosName    ( const pSingleCad : tSingleCad ;
                                  const pName      : String     ) ;
  procedure VerifySortedAdd     ( const pSingleCad : tSingleCad ) ;
  procedure VerifySortedDeleted ( const pSingleCad : tSingleCad ) ;
  function GetItemSortedID(const pIndex: Integer): tSingleCad;
  function GetItemSortedName(const pIndex: Integer): tSingleCad;
 protected
  function Info : tInfoCad ;
  class function InfoJSClass : tInfoJSClass ; override ;
  procedure ExecuteBeforeDelete( const pIndex : Integer ) ; override ;
  function Add( const pJS : tJS = nil ):  tJS ; override ;
  function AddLocking( const pJS : tJS = nil ):  tJS ; override ;
 public
  procedure AppendNewNames( const pListaCad : tListaCad ) ;
  procedure SortListByID ;
  function IDInClause : String ;
  function Assign( const pJS : tJS ): tJS ; override ;
  function CreateNew( const pOwner : tJS = nil ): tListaCad ;
  function AddCad( const pSingleCad : tSingleCad = nil ): tSingleCad ;
  property LastIndexID   : Integer read vIndexID   ;
  property LastIndexName : Integer read vIndexName ;
  procedure AssignNamesToStrings( const pStrings : tStrings ) ;
  class function JSClass : tJSClass ; override ;
  constructor Create( const pOwner : tJS = nil ) ; override ;
  destructor Destroy ; override ;
  function AddDefault( const pID   : Integer ;
                       const pName : String  ): tSingleCad ; overload ; virtual ;
  function AddDefault( const pID   : Integer ): tSingleCad ; overload ; virtual ;
  function AddDefault( const pName : String  ): tSingleCad ; overload ; virtual ;
  function ByID   ( const pID       : Integer         ;
                    const pCreating : Boolean = False ): tSingleCad ; virtual ;
  function ByName ( const pName     : String          ;
                    const pCreating : Boolean = False ): tSingleCad ; virtual ;
  function BySingleCad( const pSingleCad : tSingleCad      ;
                        const pCreating  : Boolean = False ): tSingleCad ; virtual ;
  function ByListaCad( const pListaCad  : tListaCad      ;
                       const pCreating  : Boolean = False ): tListaCad ; virtual ;
  property Items[ const pIndex : Integer ]: tSingleCad read GetItem ; default ;
  property ItemsSortedID  [ const pIndex : Integer ]: tSingleCad read GetItemSortedID   ;
  property ItemsSortedName[ const pIndex : Integer ]: tSingleCad read GetItemSortedName ;
 published
  property UniqueID    : Boolean read vUniqueID   write vUniqueID   ;
  property UniqueName  : Boolean read vUniqueName write vUniqueName ;
 end ;

 tSingleTree = class ;

 TSingleTreeEnumerator = class
 private
  vIndex      : Integer     ;
  vSingleTree : tSingleTree ;
 public
  constructor Create( pSingleTree : tSingleTree );
  function GetCurrent: Pointer ; inline;
  function MoveNext: Boolean; inline;
  property Current: Pointer read GetCurrent;
 end;

 tListaTree = class ;

 tSingleTree = class( tSingleCad )
 private
  vParent  : tSingleTree ;
  // Para inserção em banco de dados via JSON (TEMP ID liga filhos a pais)
  vTempID  : Integer     ;
  function GetItem( const pIndex : Integer ): tSingleTree ;
  function GetNamePai : String ;
  procedure SetParent( const Value : tSingleTree ) ;
  function GetIDPai : Int64 ;
  procedure SetIDPai( const Value : Int64 ) ;
  function GetParentTempID : Integer ;
  function IndexOfID( const pID : Integer ): Integer ;
 protected
  vList   : tList ;
 public
  function ChildIndex : Integer ;
  function ByID( const pID : Integer ): tSingleTree ;
  function OwnerListaTree : tListaTree ;
  function GetEnumerator: TSingleTreeEnumerator ; inline ;
  function Count  : Integer     ;
  property Parent : tSingleTree  read vParent write SetParent ;
  function Add : tSingleTree ; virtual ;
  procedure AddSingleTree( const pSingleTree : tSingleTree ) ;
  procedure DeleteSingleTree( const pIndex : Integer ) ;
  property Items[ const pIndex : Integer ]: tSingleTree read GetItem ; default ;
  property Children : tList read vList ;
  constructor Create( const pOwner : tJS ) ; override ;
  destructor Destroy ; override ;
  property NamePai : String  read GetNamePai ;
 published
  [ IDFieldPai( True ) ]
  property IDPai        : Int64   read GetIDPai        write SetIDPai  ;
  property TempID       : Integer read vTempID         write vTempID   ;
  property ParentTempID : Integer read GetParentTempID ;
 end ;

 tTree = class ;

 TTreeEnumerator = class
 private
  vIndex : Integer  ;
  vTree  : tTree    ;
 public
  constructor Create( pTree : tTree );
  function GetCurrent: Pointer ; inline;
  function MoveNext: Boolean; inline;
  property Current: Pointer read GetCurrent;
 end;

 tTree = class
 private
  vJSClass : tJSClass ;
  vList    : tList    ;
  function GetItem( const pIndex : Integer ): tSingleTree ;
  function IndexOfID( const pID : Integer ): Integer ;
 public
  procedure Delete( const pIndex : Integer ) ;
  function ByID( const pID : Integer ): tSingleTree ;
  function GetEnumerator: TTreeEnumerator ; inline ;
  procedure Add( const pSingleTree : tSingleTree ) ;
  function Count : Integer ;
  property Items[ const pIndex : Integer ]: tSingleTree read GetItem ; default ;
  constructor Create( const pJSClass : tJSClass ) ;
  destructor Destroy ; override ;
 end ;

 tListaTree = class( tListaCad )
 private
  vTree : tTree ;
 public
  procedure FillTempID ;
  function Add( const pJS : tJS = nil ): tJS ; override ;
  class function JSClass : tJSClass ;  override ;
  constructor Create( const pJS : tJS = nil ); override ;
  destructor Destroy ; override ;
  property Tree : tTree read vTree ;
 end ;

 tSingleCadSite = class( tSingleCad )
 public
  function IDSite : tIDSite ;
  class function IDClass : tIDClass ; override ;
 end ;

 tListaCadSite = class( tListaCad )
 public
  class function JSClass : tJSClass ; override ;
 end ;

 tSingleTreeSite = class( tSingleTree )
 public
  class function IDClass : tIDClass ; override ;
 end ;

 tListaTreeSite = class( tListaTree )
 public
  class function JSClass : tJSClass ; override ;
 end ;

 function IsHash( const pHash : String ): Boolean ;

implementation

{ tSingleCad }

function tSingleCad.PreviousSingleCad : tSingleCad ;
var
 lListaCad : tListaCad ;
begin

 lListaCad := OwnerListaCad ;

 if lListaCad <> nil then
  Result := lListaCad.PreviousSingleCad( Self )
 else
  Result := nil ;

end ;

function tSingleCad.NextSingleCad : tSingleCad ;
var
 lListaCad : tListaCad ;
begin

 lListaCad := OwnerListaCad ;

 if lListaCad <> nil then
  Result := lListaCad.NextSingleCad( Self )
 else
  Result := nil ;

end ;

procedure AddList( const pList      : tList      ;
                   const pSingleCad : tSingleCad ;
                   const pIndex,
                         pPosition  : Integer    ) ;
begin

 if pIndex <> -1 then
  pList.Insert ( pIndex, pSingleCad )
 else
 if pPosition <> -1 then
  pList.Insert ( pPosition, pSingleCad )
 else
  pList.Add ( pSingleCad ) ;

end ;

procedure tListaCad.VerifySortedAdd( const pSingleCad : tSingleCad ) ;
var
 lIndex    : Integer ;
 lPosition : Integer ;
begin

 if vIDOrdered <> nil then
 begin

  lIndex := SmartIndexOfID( pSingleCad.ID.Value, lPosition ) ;
  AddList( vIDOrdered, pSingleCad, lIndex, lPosition ) ;

 end;

 if vNameOrdered <> nil then
 begin

  lIndex := SmartIndexOfName( pSingleCad.Name, lPosition ) ;
  AddList( vNameOrdered, pSingleCad, lIndex, lPosition ) ;

 end;

end ;

procedure tListaCad.VerifySortedDeleted( const pSingleCad : tSingleCad ) ;
var
 lIndex    : Integer ;
 lPosition : Integer ;
begin

 if vIDOrdered <> nil then
 begin

  lIndex := SmartIndexOfID( pSingleCad.ID.Value, lPosition ) ;

  if lIndex <> -1 then
   vIDOrdered.Delete( lIndex ) ;

 end;

 if vNameOrdered <> nil then
 begin

  lIndex := SmartIndexOfName( pSingleCad.Name, lPosition ) ;

  if lIndex <> -1 then
   vNameOrdered.Delete( lIndex ) ;

 end;

end ;

function tSingleCad.CreateNew( const pOwner : tJS = nil ): tSingleCad ;
begin
 Result := inherited CreateNew( pOwner ) as tSingleCad ;
end;

procedure tSingleCad.ExecuteAfterAdd ;
var
 lListaCad : tListaCad ;
 lIndex    : Integer   ;
begin

 inherited ;

 lListaCad := OwnerListaCad ;

 if lListaCad <> nil then
 begin

  if lListaCad.Info.AutoIncrement then
  begin

   if OwnerListaCad.Count = 1 then
    vID.Value := 1
   else
    Inc( vID.vValue ) ;

  end ;

  lListaCad.VerifySortedAdd( Self ) ;

 end ;

end;

procedure tSingleCad.ExecuteBeforeDelete;
var
 lListaCad : tListaCad ;
begin

 inherited ;

 lListaCad := OwnerListaCad ;

 if lListaCad <> nil then
  lListaCad.VerifySortedDeleted( Self ) ;

end;

function tSingleCad.OwnerListaCad: tListaCad;
begin

 if Owner is tListaCad then
  Result := Owner as tListaCad
 else
  Result := nil ;

end;

class function tListaCad.InfoJSClass : tInfoJSClass ;
begin
 Result := tInfoCad ;
end ;

procedure tSingleCad.SetID( const Value : Integer ) ;
begin
 {
 if OwnerListaCad.AutoIncrement then
  raise exception.Create( ClassName + ': Tentativa de Set ID com AutoIncrement = True' ) ;
 }
 vID.Value := Value ;

end;

function tSingleCad.TudoBem( var pPropName, pErrorMsg : String ): Boolean;
begin
 Result    := True ;
 pPropName := ''   ;
 pErrorMsg := ''   ;
end;

function tSingleCad.vDateTime: tDateTime;
begin
 vStatus := scAtivo ;
end;

function tSingleCad.GetUniqueHash : String ;
var
 lInt : LongInt ;

 function NumberOfSeconds : Integer ;
 begin
  Result := Trunc( ( Now - StrToDate( '01/01/2000' ) ) * 24 * 60 * 60 ) ;
 end ;
 
begin

 lInt := Integer( Self ) ;
 lInt := lInt * NumberOfSeconds ;
 Result := IntToHex( lInt, 8 ) ;

end ;

class function tSingleCad.IDClass: tIDClass;
begin
 Result := tID ;
end;

constructor tSingleCad.Create( const pOwner : tJS = nil ) ;
begin

 if vID = nil then
  vID := IDClass.Create( Self ) ;

 vID.Init ;

 inherited ;

end;

{ tListaCad }

function tListaCad.Info : tInfoCad ;
begin
 Result := vInfo as tInfoCad ;
end ;

function tListaCad.SmartIndexOfID( const pID       : Integer ;
                                   var   pPosition : Integer ): Integer ;
var
 lMax,
 lMin       : Integer;
 lMaxOld,
 lMinOld    : Integer;
 lCodigo1,
 lCodigo2   : Integer;
begin

 Result    := -1 ;
 pPosition := 0  ;

 if vIDOrdered.Count > 1 then
 begin
  // Inicializa Min Atual
  lMin:=0;
  // Inicializa Min Atual Old
  lMinOld:=0;
  // Inicializa Max Atual
  lMaxOld:=0;
  // Inicializa Max Atual
  lMax := vIDOrdered.Count - 1;

  while ( Result = -1 ) and ( lMax <> lMin ) do
  begin
   // Encontra o meio
   pPosition := Round( ( lMin + lMax ) / 2 );

   lCodigo1 := ItemsSortedID[ pPosition ].ID.vValue ;
   lCodigo2 := pID ;

   if lCodigo1 = lCodigo2 then
   begin
    // Encontrou
    Result := pPosition;
   end
   else
   begin
    // Verifica se diferença entre max e min atuais é 1 (em virtude de arredondamento na div por 2)
    if ( lMax - lMin = 1 ) and ( pPosition < lMax ) then
    begin

     lCodigo1 := ItemsSortedID[ pPosition + 1 ].ID.Value ;
     lCodigo2 := pID ;

     if lCodigo1 = lCodigo2 then
     begin
      // Encontrou
      Result := pPosition + 1;
     end;

    end;

   end;

   // Atualiza o Min e Max atuais de modo a restringir o bloco de procura
   if lCodigo1 > lCodigo2 then
    lMax := pPosition
   else
    lMin := pPosition;

   // Caso não haja mudança nos valoes min e max antigos, os 2 são igualados para a saída desta função
   if ( lMaxOld = lMax ) and ( lMinOld = lMin ) then
    lMin := lMax;

   // Atualiza o min e max antigos
   lMaxOld := lMax;
   lMinOld := lMin;
  end;
 end
 else
 begin
  if vIDOrdered.Count > 0 then
  begin
   if ItemsSortedID[ 0 ].ID.Value = pID then
    Result := 0;
  end;
 end;

 if Result = -1 then
 begin

  if vIDOrdered.Count > 0 then
  begin

   if ItemsSortedID[ vIDOrdered.Count - 1 ].ID.Value < pID then
    pPosition := -1
   else
   if ItemsSortedID[ pPosition ].ID.Value < pID then
    Inc( pPosition ) ;

  end ;

 end ;

end;

function tListaCad.SmartIndexOfName( const pDescr     : String     ;
                                     var   pPosition  : Integer    ): Integer    ;
var
 lMax,
 lMin       : Integer;
 lMaxOld,
 lMinOld    : Integer;
 lCodigo1,
 lCodigo2   : String ;
begin

 Result    := -1 ;
 pPosition := 0  ;

 if vNameOrdered.Count > 1 then
 begin
  // Inicializa Min Atual
  lMin:=0;
  // Inicializa Min Atual Old
  lMinOld:=0;
  // Inicializa Max Atual
  lMaxOld:=0;
  // Inicializa Max Atual
  lMax := vNameOrdered.Count - 1;

  while ( Result = -1 ) and ( lMax <> lMin ) do
  begin
   // Encontra o meio
   pPosition := Round( ( lMin + lMax ) / 2 );

   lCodigo1 := ItemsSortedName[ pPosition ].Name ;
   lCodigo2 := pDescr ;

   if lCodigo1 = lCodigo2 then
   begin
    // Encontrou
    Result := pPosition;
   end
   else
   begin
    // Verifica se diferença entre max e min atuais é 1 (em virtude de arredondamento na div por 2)
    if ( lMax - lMin = 1 ) and ( pPosition < lMax ) then
    begin

     lCodigo1 := ItemsSortedName[ pPosition + 1 ].Name ;
     lCodigo2 := pDescr ;

     if lCodigo1 = lCodigo2 then
     begin
      // Encontrou
      Result := pPosition + 1;
     end;

    end;

   end;

   // Atualiza o Min e Max atuais de modo a restringir o bloco de procura
   if lCodigo1 > lCodigo2 then
    lMax := pPosition
   else
    lMin := pPosition;

   // Caso não haja mudança nos valoes min e max antigos, os 2 são igualados para a saída desta função
   if ( lMaxOld = lMax ) and ( lMinOld = lMin ) then
    lMin := lMax;

   // Atualiza o min e max antigos
   lMaxOld := lMax;
   lMinOld := lMin;
  end;
 end
 else
 begin
  if vNameOrdered.Count > 0 then
  begin
   if ItemsSortedName[ 0 ].Name = pDescr then
    Result := 0;
  end;
 end;

 if Result = -1 then
 begin

  if vNameOrdered.Count > 0 then
  begin

   if ItemsSortedName[ vNameOrdered.Count - 1 ].Name < pDescr then
    pPosition := -1
   else
   if ItemsSortedName[ pPosition ].Name < pDescr then
    Inc( pPosition ) ;

  end ;

 end ;

end;

procedure tListaCad.VerifyIDOrdered( const pForce : Boolean = False ) ;
var
 lSingleCad : tSingleCad ;
begin

 if not Attribing then
 begin

  if ( ( UniqueID ) and ( Count > 15 ) ) or ( pForce ) then
  begin

   if vIDOrdered = nil then
   begin

    vIDOrdered := tList.Create ;

    for lSingleCad in Self do
     vIDOrdered.Add( lSingleCad ) ;

    SortByID ;

   end ;

  end ;

 end ;

end;

procedure tListaCad.VerifyNameOrdered( const pForce : Boolean = False ) ;
var
 lSingleCad : tSingleCad ;
begin

 if not Attribing then
 begin

  if ( UniqueName and ( Count > 15 ) ) or ( pForce ) then
  begin

   if vNameOrdered = nil then
   begin

    vNameOrdered := tList.Create ;

    for lSingleCad in Self do
     vNameOrdered.Add( lSingleCad ) ;

    SortByName ;

   end ;

  end ;

 end ;

end ;

function tListaCad.ByName( const pName     : String          ;
                           const pCreating : Boolean = False ): tSingleCad;
var
 lPosition : Integer ;
begin

 if pName <> '' then
 begin

  VerifyNameOrdered ;

  if vNameOrdered = nil then
   vIndexName := IndexOfName( pName )
  else
   vIndexName := SmartIndexOfName( pName, lPosition ) ;

  if vIndexName <> -1 then
  begin

   if vNameOrdered = nil then
    Result := Items[ vIndexName ]
   else
    Result := ItemsSortedName[ vIndexName ] ;

  end
  else
  begin

   if not pCreating then
    Result := nil
   else
   begin
    Result       := Add as tSingleCad ;
    Result.Name  := pName ;
   end ;

  end ;

 end
 else
  Result := nil ;

end;

function tListaCad.ByID( const pID       : Integer         ;
                         const pCreating : Boolean = False ): tSingleCad;
var
 lPosition : Integer ;
begin

 if pID > 0 then
 begin

  VerifyIDOrdered ;

  if vIDOrdered = nil then
   vIndexID := IndexOfID( pID )
  else
   vIndexID := SmartIndexOfID( pID, lPosition ) ;

  if vIndexID <> -1 then
  begin

   if vIDOrdered = nil then
    Result := Items[ vIndexID ]
   else
    Result := ItemsSortedID[ vIndexID ] ;

  end
  else
  begin

   if not pCreating then
    Result := nil
   else
   begin
    Result          := Add as tSingleCad ;
    Result.ID.Value := pID ;
   end ;

  end ;

 end
 else
  Result := nil ;

end;

class function tListaCad.JSClass: tJSClass ;
begin
 Result := tSingleCad ;
end;

function tListaCad.GetItem( const pIndex : Integer ): tSingleCad ;
begin
 Result := vList[ pIndex ] ;
end ;

procedure tListaCad.ExecuteBeforeDelete( const pIndex : Integer ) ;
var
 lID       : Integer ;
 lName     : String  ;
 lIndex    : Integer ;
 lPosition : Integer ;
begin

 if vIDOrdered <> nil then
 begin

  lID    := ( Items[ pIndex ] as tSingleCad ).ID.Value ;
  lIndex := SmartIndexOfID( lID, lPosition ) ;

  if lIndex <> -1 then
   vIDOrdered.Delete( lIndex ) ;

 end ;

 if vNameOrdered <> nil then
 begin

  lName := ( Items[ pIndex ] as tSingleCad ).Name ;
  lIndex := SmartIndexOfName( lName, lPosition ) ;

  if lIndex <> -1 then
   vNameOrdered.Delete( lIndex ) ;

 end ;

end ;

function tListaCad.GetItemSortedID(const pIndex: Integer): tSingleCad;
begin

 if vIDOrdered = nil then
  VerifyIDOrdered( True ) ;

 Result := vIDOrdered[ pIndex ] ;

end;

function tListaCad.GetItemSortedName(const pIndex: Integer): tSingleCad;
begin

 if vNameOrdered = nil then
  VerifyNameOrdered( True ) ;

 Result := vNameOrdered[ pIndex ] ;

end;

function tListaCad.IndexOfName( const pName : String ): Integer ;
var
 Contador : Integer ;
begin

 Contador := 0  ;
 Result   := -1 ;

 while ( Contador <= Count - 1 ) and ( Result = -1 ) do
 begin

  if Items[ Contador ].Name = pName then
   Result := Contador ;

  Inc( Contador ) ;

 end ;

end;

function tListaCad.IDInClause: String;
var
 lSingleCad : tSingleCad ;
begin

 if Count <> 0 then
 begin

  Result := '( ' ;

  for lSingleCad in Self do
   Result := Result + IntToStr( lSingleCad.ID.Value ) + ', ' ;

  Result := Copy( Result, 1, Length( Result ) - 2 ) + ' )' ;

 end
 else
  Result := '( -1 )' ;

end;

function tListaCad.IndexOfID( const pID : Integer ): Integer ;
var
 Contador : Integer ;
begin

 Contador := 0  ;
 Result   := -1 ;

 while ( Contador <= Count - 1 ) and ( Result = -1 ) do
 begin

  if Items[ Contador ].ID.Value = pID then
   Result := Contador ;

  Inc( Contador ) ;

 end ;

end;

function tListaCad.PreviousSingleCad( const pSingleCad : tSingleCad ): tSingleCad ;
var
 lIndex : Integer ;
begin
 lIndex := vList.IndexOf( pSingleCad ) ;

 if lIndex > 0 then
  Result := vList[ lIndex - 1 ]
 else
  Result := nil ;

end;

function tListaCad.NextSingleCad( const pSingleCad : tSingleCad ): tSingleCad ;
var
 lIndex : Integer ;
begin
 lIndex := vList.IndexOf( pSingleCad ) ;

 if lIndex < Count - 1 then
  Result := vList[ lIndex + 1 ]
 else
  Result := nil ;

end;

constructor tListaCad.Create( const pOwner : tJS = nil ) ;
begin
 inherited ;
 vUniqueID    := True ;
 vUniqueName  := True ;
end ;

function tListaCad.CreateNew( const pOwner : tJS ): tListaCad ;
begin
 Result := inherited CreateNew( pOwner ) as tListaCad ;
end;

destructor tListaCad.Destroy;
begin
 FreeAndNil( vIDOrdered ) ;
 FreeAndNil( vNameOrdered ) ;
 inherited ;
end;

function tListaCad.AddDefault( const pID    : Integer ;
                               const pName  : String  ): tSingleCad ;
begin

 Result := Add as tSingleCad ;

 with Result do
 begin
  ID.Value := pID    ;
  Name     := pName  ;
 end ;

end;

function tListaCad.Add(const pJS: tJS): tJS;
begin

 if pJS <> nil then
 begin

  if UniqueID and ( ByID( ( pJS as tSingleCad ).ID.Value ) <> nil ) then
   raise exception.Create( 'tListaCad.Add/' + ClassName + '.Add: ID Duplicado (' + IntToStr( ( pJS as tSingleCad ).ID.Value ) + ')' );


  if UniqueName and ( ByName( ( pJS as tSingleCad ).Name ) <> nil ) then
   raise exception.Create( 'tListaCad.Add/' + ClassName + '.Add: Name Duplicado (' + ( pJS as tSingleCad ).Name + ')' );

 end ;

 Result := inherited Add( pJS ) ;

end;

function tListaCad.AddCad( const pSingleCad : tSingleCad = nil ): tSingleCad ;
begin
 Result := Add( pSingleCad ) as tSingleCad ;
end;

function tListaCad.AddDefault( const pName  : String  ): tSingleCad ;
begin

 Result := Add as tSingleCad ;

 with Result do
  Name     := pName  ;

end;

function tListaCad.AddLocking(const pJS: tJS): tJS;
begin

 if pJS <> nil then
 begin

  if UniqueID and ( ByID( ( pJS as tSingleCad ).ID.Value ) <> nil ) then
   raise exception.Create( 'tListaCad.Add/' + ClassName + '.Add: ID Duplicado (' + IntToStr( ( pJS as tSingleCad ).ID.Value ) + ')' );


  if UniqueName and ( ByName( ( pJS as tSingleCad ).Name ) <> nil ) then
   raise exception.Create( 'tListaCad.Add/' + ClassName + '.Add: Name Duplicado (' + ( pJS as tSingleCad ).Name + ')' );

 end ;

 Result := inherited Add( pJS ) ;

end;

procedure tListaCad.AppendNewNames( const pListaCad : tListaCad ) ;
var
 lSingleCad  : tSingleCad ;
 lSingleCad2 : tSingleCad ;
begin

 for lSingleCad in pListaCad do
 begin

  lSingleCad2 := ByName( lSingleCad.Name ) ;

  if lSingleCad2 = nil then
   Add.Assign( lSingleCad ) ;

 end ;

end ;

function tListaCad.Assign( const pJS : tJS ): tJS ;
begin
 Result := inherited Assign( pJS ) ;
end;

procedure tListaCad.AssignNamesToStrings( const pStrings : tStrings ) ;
var
 lSingleCad : tSingleCad ;
begin

 pStrings.Clear ;

 for lSingleCad in Self do
  pStrings.Add( lSingleCad.Name ) ;

end;

function tListaCad.AddDefault( const pID    : Integer ): tSingleCad ;
begin

 Result := Add as tSingleCad ;

 with Result do
  ID.Value := pID    ;

end;

function CustomSortProdName( Item1, Item2 : tSingleCad ): Integer ;
begin

 if Item1.Name > Item2.Name then
  Result := 1
 else
 if Item1.Name < Item2.Name then
  Result := -1
 else
  Result := 0 ;

end ;

function CustomSortProdID( Item1, Item2 : tSingleCad ): Integer ;
begin

 if Item1.ID.Value > Item2.ID.Value then
  Result := 1
 else
 if Item1.ID.Value < Item2.ID.Value then
  Result := -1 
 else
  Result := 0 ;

end ;

procedure tListaCad.SortByName ;
begin
 vNameOrdered.Sort( @CustomSortProdName ) ;
end;

procedure tListaCad.SortListByID;
begin
 vList.Sort( @CustomSortProdID ) ;
end ;

procedure tListaCad.SortByID;
begin
 vIDOrdered.Sort( @CustomSortProdID ) ;
end;

function IsHash( const pHash : String ): Boolean ;
var
 Contador : Integer ;
begin

 Result   := Length( pHash ) = 8 ;
 Contador := 1 ;

 while ( Result ) and ( Contador <= 8 ) do
 begin

  Result := ( pHash[ Contador ] in [ '0'..'9' ] ) or
            ( pHash[ Contador ] in [ 'A'..'F' ] ) ;

  Inc( Contador ) ;

 end ;

end ;

function tListaCad.BySingleCad( const pSingleCad : tSingleCad ;
                                const pCreating  : Boolean    ): tSingleCad ;
begin

 if pSingleCad.ID.Value <> -1 then
  Result := ByID( pSingleCad.ID.Value, pCreating )
 else
  Result := ByName( pSingleCad.Name,
                    pCreating ) ;

 Result.Assign( pSingleCad ) ;
 
end;

function tListaCad.ByListaCad( const pListaCad : tListaCad ;
                               const pCreating : Boolean   ): tListaCad ;
var
 Contador : Integer ;                               
begin

 for Contador := 0 to pListaCad.Count - 1 do
  BySingleCad( pListaCad[ Contador ] as tSingleCad, pCreating ) ;

 Result := Self ;
  
end;

{ tSingleTree }

function tSingleTree.Add: tSingleTree ;
begin

 Result         := ( Owner as tListaJS ).Add as tSingleTree ;
 Result.vParent := Self ;
 vList.Add( Result ) ;

 with ( Owner as tListaTree ).Tree.vList do
  Delete( Count - 1 ) ;

end;

function tSingleTree.ChildIndex: Integer;
begin

 if Parent = nil then
  Result := Index
 else
  Result := Parent.vList.IndexOf( Self ) ;

end ;

function tSingleTree.Count : Integer ;
begin
 Result := vList.Count ;
end;

constructor tSingleTree.Create( const pOwner : tJS ) ;
begin
 inherited ;
 vList := tList.Create ;
end;

procedure tSingleTree.DeleteSingleTree(const pIndex: Integer);
begin
 vList.Delete( pIndex ) ;
end;

destructor tSingleTree.Destroy;
begin
 vList.Free ;
 inherited ;
end;

function tSingleTree.GetEnumerator: TSingleTreeEnumerator;
begin
 Result := TSingleTreeEnumerator.Create( Self ) ;
end;

function tSingleTree.GetIDPai: Int64 ;
begin

 if vParent <> nil then
  Result := vParent.ID.Value
 else
  Result := -1 ;

end;

function tSingleTree.GetItem( const pIndex : Integer ): tSingleTree ;
begin
 Result := vList[ pIndex ] ;
end;

function tSingleTree.GetNamePai: String;
begin

 if vParent <> nil then
  Result := vParent.Name
 else
  Result := '' ;

end;

function tSingleTree.GetParentTempID: Integer;
begin

 if vParent <> nil then
  Result := vParent.TempID
 else
  Result := -1 ;

end;

function tSingleTree.OwnerListaTree: tListaTree;
begin

 if Owner is tListaTree then
  Result := Owner as tListaTree
 else
  Result := nil ;

end ;

procedure tSingleTree.SetIDPai( const Value : Int64 ) ;
begin

 if Value = -1 then
  Parent := nil
 else
  Parent := OwnerListaCad.ByID( Value ) as tSingleTree ;

 end;

procedure tSingleTree.SetParent( const Value : tSingleTree ) ;
var
 lIndexSingleTree  : Integer     ;
 lParentSingleTree : tSingleTree ;
 lParent           : tSingleTree ;
begin

 if ( Value <> nil )  and
    ( vParent = nil ) then
 begin

  lParentSingleTree := OwnerListaTree.Tree.ByID( Value.ID.Value ) ;

  if lParentSingleTree <> nil then
  begin

   lParentSingleTree.AddSingleTree( Self ) ;

   OwnerListaTree.Tree.Delete( OwnerListaTree.Tree.IndexOfID( ID.Value ) ) ;

  end
  else
  begin

   lParent           := Parent ;

   while lParent <> nil do
   begin

    lParentSingleTree := lParent.ByID( Value.ID.Value ) ;

    if lParentSingleTree <> nil then
    begin

     lParentSingleTree.AddSingleTree( Self ) ;

     Parent.DeleteSingleTree( lParent.IndexOfID( ID.Value ) ) ;

    end ;

    lParent := lParent.Parent ;

   end ;

  end ;

  {
  if lParentSingleTree = nil then
   lParentSingleTree := Parent.ByID( Value.ID.Value ) ;

  lIndexSingleTree  := OwnerListaTree.Tree.IndexOfID( Value.ID.Value ) ;

  if lIndexSingleTree <> -1 then
  begin

   lParentSingleTree.Add( Self ) ;

  end ;
  }
 end
 else
 if ( Value = nil )  and
    ( vParent <> nil ) then
 begin
  // Desenvolver full move de nodes do single tree
 end ;

 vParent := Value ;

end ;

{ tListaTree }

function tListaTree.Add( const pJS : tJS = nil ): tJS ;
begin
 Result := inherited Add( pJS ) ;

 if ( pJS = nil ) or
    ( ( pJS as tSingleTree ).Parent = nil ) then
  vTree.Add( Result as tSingleTree ) ;

end;

constructor tListaTree.Create(const pJS: tJS);
begin
 inherited;
 vTree := tTree.Create( ClassType ) ;
end;

destructor tListaTree.Destroy;
begin
 vTree.Free ;
 inherited ;
end;

procedure tListaTree.FillTempID;
var
 Contador : Integer ;
begin

 for Contador := 0 to Count - 1 do
  ( Items[ Contador ] as tSingleTree ).TempID := Contador + 1 ;

end;

class function tListaTree.JSClass : tJSClass ;
begin
 Result := tSingleTree ;
end;

{ tTree }

procedure tTree.Add( const pSingleTree : tSingleTree ) ;
begin
 vList.Add( pSingleTree ) ;
end;

function tTree.ByID(const pID: Integer): tSingleTree;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfID( pID ) ;

 if lIndex <> -1 then
  Result := Items[ lIndex ] as tSingleTree
 else
  Result := nil ;

end ;

procedure tSingleTree.AddSingleTree(const pSingleTree: tSingleTree);
begin
 vList.Add( pSingleTree ) ;
end;

function tSingleTree.ByID(const pID: Integer): tSingleTree;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfID( pID ) ;

 if lIndex <> -1 then
  Result := Items[ lIndex ] as tSingleTree
 else
  Result := nil ;

end ;

function tTree.Count: Integer;
begin
 Result := vList.Count ;
end;

constructor tTree.Create( const pJSClass : tJSClass ) ;
begin
 vList    := tList.Create ;
 vJSClass := pJSClass     ;
end;

procedure tTree.Delete(const pIndex: Integer);
begin
 vList.Delete( pIndex ) ;
end;

destructor tTree.Destroy;
begin
 vList.Free ;
 inherited  ;
end;

function tTree.GetEnumerator: TTreeEnumerator;
begin
 Result := TTreeEnumerator.Create( Self ) ;
end;

function tTree.GetItem( const pIndex : Integer ): tSingleTree ;
begin
 Result := vList[ pIndex ] ;
end;

function tTree.IndexOfID( const pID : Integer ): Integer ;
var
 Contador : Integer ;
begin

 Contador := Count - 1 ;
 Result   := -1 ;

 while ( Contador >= 0 ) and
       ( Result = -1 ) do
 begin

  if ( Items[ Contador ] as tSingleTree ).ID.Value = pID then
   Result := Contador ;

  Dec( Contador ) ;

 end ;

end ;

function tSingleTree.IndexOfID( const pID : Integer ): Integer ;
var
 Contador : Integer ;
begin

 Contador := Count - 1 ;
 Result   := -1 ;

 while ( Contador >= 0 ) and
       ( Result = -1 ) do
 begin

  if ( Items[ Contador ] as tSingleTree ).ID.Value = pID then
   Result := Contador ;

  Dec( Contador ) ;

 end ;

end ;

{ tSingleCadSite }

class function tSingleCadSite.IDClass: tIDClass;
begin
 Result := tIDSite ;
end;

function tSingleCadSite.IDSite: tIDSite;
begin
 Result := ID as tIDSite ;
end;

{ tListaCadSite }

class function tListaCadSite.JSClass: tJSClass;
begin
 Result := tSingleCadSite ;
end;

{ tSingleTreeSite }

class function tSingleTreeSite.IDClass: tIDClass;
begin
 Result := tIDSite ;
end;

{ tListaTreeSite }

class function tListaTreeSite.JSClass: tJSClass;
begin
 Result := tSingleTreeSite ;
end;

{ tID }

procedure tID.Init ;
begin
 inherited ;
 vValue := -1 ;
end;

procedure tListaCad.MoveToNewPosID ( const pSingleCad : tSingleCad ;
                                     const pID        : Integer    ) ;
var
 lIndex1,
 lIndex2,
 lPosition : Integer ;
 lNewPos   : Integer ;
begin

 lIndex1 := SmartIndexOfID( pSingleCad.ID.Value, lPosition ) ;
 lIndex2 := SmartIndexOfID( pID, lPosition ) ;

 if ( UniqueID ) and ( lIndex2 <> -1 ) then
 begin

  if pID > 0 then
  begin
   FreeAndNil( vIDOrdered ) ;
   raise exception.Create( 'tListaCad.MoveToNewPosID/' + pSingleCad.ClassName + '.SetID: ID Duplicado (' + IntToStr( pID ) + ')' );
  end ;

  lNewPos := lIndex2 ;
 end
 else
  lNewPos := lPosition ;

 if lNewPos <> lIndex1 then
 begin

  if lNewPos = -1 then
   vIDOrdered.Move( lIndex1, Count - 1 )
  else
  if lNewPos > lIndex1 then
   vIDOrdered.Move( lIndex1, lNewPos - 1 )
  else
   vIDOrdered.Move( lIndex1, lNewPos ) ;

 end ;

end ;

procedure tListaCad.MoveToNewPosName ( const pSingleCad : tSingleCad ;
                                       const pName      : String     ) ;
var
 lIndex1,
 lIndex2,
 lPosition : Integer ;
 lNewPos   : Integer ;
begin

 lIndex1 := SmartIndexOfName( pSingleCad.Name, lPosition ) ;
 lIndex2 := SmartIndexOfName( pName, lPosition ) ;

 if lIndex2 <> -1 then
 begin

  if ( UniqueName ) and ( pName <> '' ) then
  begin
   FreeAndNil( vNameOrdered ) ;
   raise exception.Create( pSingleCad.ClassName + '.SetName: Nome Duplicado (' + pName + ')' );
  end ;

  lNewPos := lIndex2 ;

 end
 else
  lNewPos := lPosition ;

 if lNewPos <> lIndex1 then
 begin

  if lNewPos = -1 then
   vNameOrdered.Move( lIndex1, Count - 1 )
  else
  if lNewPos > lIndex1 then
   vNameOrdered.Move( lIndex1, lNewPos - 1 )
  else
   vNameOrdered.Move( lIndex1, lNewPos ) ;

 end ;

end ;

procedure tID.SetValue( const pValue : Int64 ) ;
var
 lIndex : Integer ;
begin

 if vValue <> pValue then
 begin

  if Owner.Owner is tListaCad then
  begin

   if Owner.InList then
   begin

    with Owner.Owner as tListaCad do
    begin

     if vIDOrdered <> nil then
      MoveToNewPosID( Self.Owner as tSingleCad, pValue )
     else
     begin

      if UniqueID then
      begin

       lIndex := IndexOfID( pValue ) ;

       if lIndex <> -1 then
        raise exception.Create( ClassName + '.SetID: ID Duplicado (' + IntToStr( pValue ) + ')' );

      end ;

     end ;

    end ;

   end ;

  end ;

  vValue := pValue ;

 end ;

end ;

procedure tSingleCad.SetName( const pName : String ) ;
var
 lIndex : Integer ;
begin

 if vName <> pName then
 begin

  if Owner is tListaCad then
  begin

   if not ( Owner as tListaCad ).Attribing then
   begin

    if InList then
    begin

     with Owner as tListaCad do
     begin

      if vNameOrdered <> nil then
       MoveToNewPosName( Self, pName )
      else
      begin

       if UniqueName and ( pName <> '' ) then
       begin

        lIndex := IndexOfName( pName ) ;

        if lIndex <> -1 then
         raise exception.Create( ClassName + '.SetName: Name Duplicado (' + pName + ')' );

       end ;

      end ;

     end ;

    end ;

   end ;

  end ;

  vName := pName ;

 end ;

end ;

procedure tSingleCad.SetTSUpdated( const Value : tDateTime ) ;
begin
 vTSUpdated := Value ;
end;

{ tIDSite }

procedure tIDSite.Init ;
begin
 inherited ;
 vSite := -1 ;
end;

{ TTreeEnumerator }

constructor TTreeEnumerator.Create(pTree: tTree);
begin
 inherited Create  ;
 vIndex   := -1    ;
 vTree    := pTree ;
end;

function TTreeEnumerator.GetCurrent: Pointer;
begin
 Result := vTree[ vIndex ] ;
end;

function TTreeEnumerator.MoveNext: Boolean;
begin
 Inc( vIndex ) ;
 Result := vIndex < vTree.Count ;
end;

{ TSingleTreeEnumerator }

constructor TSingleTreeEnumerator.Create(pSingleTree: tSingleTree);
begin
 inherited Create  ;
 vIndex      := -1          ;
 vSingleTree := pSingleTree ;
end;

function TSingleTreeEnumerator.GetCurrent: Pointer;
begin
 Result := vSingleTree[ vIndex ] ;
end;

function TSingleTreeEnumerator.MoveNext: Boolean;
begin
 Inc( vIndex ) ;
 Result := vIndex < vSingleTree.Count ;
end;

end.
