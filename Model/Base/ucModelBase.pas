unit ucModelBase ;

interface

{$METHODINFO ON}

uses
 ucAux,
 TypInfo,
 Variants,
 Json.Types,
 Json,
 Windows,
 SysUtils,
 Classes ;

type

 tOnChangeBeforeSave = procedure( const pStringList : tStringList ) ;

 JsonStr = String ;

 tListaJSClass = class of tListaJS ;

 TableNameAttribute = class( tCustomAttribute )
 private
  vTableName : String ;
 public
  property TableName : String read vTableName ;
  constructor Create( const pTableName : String ) ;
 end ;

 FieldNameAttribute = class( tCustomAttribute )
 private
  vFieldName : String ;
 public
  property FieldName : String read vFieldName ;
  constructor Create( const pFieldName : String ) ;
 end ;

 NotNullAttribute = class( tCustomAttribute )
 private
  vNotNull : Boolean ;
 public
  property NotNull : Boolean read vNotNull ;
  constructor Create( const pNotNull  : Boolean ) ;
 end ;

 CommentAttribute = class( tCustomAttribute )
 private
  vComment : String ;
 public
  property Comment : String read vComment ;
  constructor Create( const pComment  : String ) ;
 end ;

 { TODO -oEmerson -cMelhoria : Verificar se eh necessario manter }
 DisableDBFieldAttribute = class( tCustomAttribute )
 private
  vDisable : Boolean ;
 public
  property Disable : Boolean read vDisable ;
  constructor Create( const pDisable : Boolean ) ;
 end ;

 PrimaryKeyAttribute = class( tCustomAttribute )
 private
  vPrimaryKey : Boolean ;
 public
  property PrimaryKey : Boolean read vPrimaryKey ;
  constructor Create( const pPrimaryKey : Boolean ) ;
 end ;

 ForeignKeyAttribute = class( tCustomAttribute )
 private
  vListaJSClass   : tListaJSClass ;
  vPropName       : String        ;
  vIDSitePropName : String        ;
 public
  property ListaJSClass   : tListaJSClass read vListaJSClass   ;
  property PropName       : String        read vPropName       ;
  property IDSitePropName : String        read vIDSitePropName ;
  constructor Create( const pListaJSClass   : tListaJSClass ) ;
 end ;

 DomainAttribute = class( tCustomAttribute )
 private
  vTyp  : Byte   ;
  vCh   : Char   ;
  vStr  : String ;
 public
  constructor Create( const pTyp  : Byte   ;
                      const pChar : Char   ;
                      const pStr  : String ) ;
 public
  property Typ  : Byte   read vTyp  ;
  property Ch   : Char   read vCh   ;
  property Str  : String read vStr  ;
 end ;

 CustomRangeAttribute = class( tCustomAttribute )
 public
  function Expression : String ; virtual ; abstract ;
 end ;

 RangeAttribute = class( CustomRangeAttribute )
 private
  vMinValue  : Variant ;
  vMaxValue  : Variant ;
 public
  constructor Create( const pMinValue : Integer ;
                      const pMaxValue : Integer ) ; overload ;
  constructor Create( const pValue : Integer ) ; overload ;
  constructor Create( const pMinValue : String ;
                      const pMaxValue : String ) ; overload ;
  constructor Create( const pValue : String ) ; overload ;
  function Expression : String ; override ;
  property MinValue  : Variant read vMinValue ;
  property MaxValue  : Variant read vMaxValue ;
 end ;

 GreaterThanAttribute = class( CustomRangeAttribute )
 private
  vValue   : Variant ;
  vOrEqual : Boolean ;
  function CompOperator : String ;
 public
  function Expression : String ; override ;
  constructor Create( const pValue   : Integer ;
                      const pOrEqual : Boolean = False ) ; overload ;
  constructor Create( const pValue   : String ;
                      const pOrEqual : Boolean = False ) ; overload ;
  property Value    : Variant read vValue   ;
  property OrEqual  : Boolean read vOrEqual ;
 end ;

 LesserThanAttribute = class( CustomRangeAttribute )
 private
  vValue   : Variant ;
  vOrEqual : Boolean ;
  function CompOperator : String ;
 public
  function Expression : String ; override ;
  constructor Create( const pValue   : Integer ;
                      const pOrEqual : Boolean = False ) ; overload ;
  constructor Create( const pValue   : String ;
                      const pOrEqual : Boolean = False ) ; overload ;
  property Value    : Variant read vValue   ;
  property OrEqual  : Boolean read vOrEqual ;
 end ;

 MaxLengthAttribute = class( tCustomAttribute )
 private
  vMaxLength  : Integer ;
 public

  constructor Create( const pMaxLength : Integer ) ; overload ;

  property MaxLength  : Integer read vMaxLength ;

 end ;

 IndexedAttribute = class( tCustomAttribute )
 private
  vUnique : Integer ;
 public

  constructor Create( const pUnique : Integer ) ; overload ;

  property Unique : Integer read vUnique ;

 end ;

 IDFieldPaiAttribute = class( tCustomAttribute )
 private
  vIDFieldPai : Boolean ;
 public
  property IDFieldPai : Boolean read vIDFieldPai ;
  constructor Create( const pIDFieldPai : Boolean ) ;
 end ;

 tJS = class ;

  /// <summary> Classe utilizada para centralizar calculos de forma apartada do tJS</summary>
 tJSCalc = class ;

 tJSClass = class of tJS ;

 tListaJS = class ;

 tInfoJS = class ;

 tInfoJSClass = class of tInfoJS ;

 tConfig = class
 private
  vOwner             : tJS     ;
  vEnableMiliSeconds : Boolean ;
  vOmitNulls         : Boolean ;
  vThreadSafe        : Boolean ;
  procedure SetThreadSafe( const pThreadSafe : Boolean ) ;
 public
  constructor Create( const pOwner : tJS ) ;
  property EnableMiliSeconds : Boolean read vEnableMiliSeconds write vEnableMiliSeconds ;
  property OmitNulls         : Boolean read vOmitNulls         write vOmitNulls         ;
  property ThreadSafe        : Boolean read vThreadSafe        write SetThreadSafe      ;
 end ;

 /// <summary> tJS é a classe ancestral para geração de conteúdo JSON e CSV </summary>
 tJS = class
 private

  vInList          : Boolean  ;
  vTempIndex       : Integer  ;

  /// <summary> Variável que guarda Qtde de propriedades Publicadas </summary>
  vPropCount       : Integer ;

  /// <summary> Owner da Classe, ou seja, tJS que instanciou a classe. </summary>
  vOwner           : tJS           ;

  /// <summary> Variável interna utilizada como controle para o processo de atribuição do JSON para a classe</summary>
  vAttribing       : Boolean       ;
  vParsing         : Boolean       ;

  vJSCalc          : tJSCalc ;

  vCreatedAt       : tDateTime ;

  vCriticalSection : TRTLCriticalSection ;

  vIsDestroying    : Boolean             ;
  /// <summary> Retorna o Owner caso o mesmo seja do tipo tListaJS. Caso contrário retorna nil</summary>
  function GetOwnerListaJS: tListaJS ;
  { TODO -oEmerson -cCorrreção : Verificar propriedade para ler valor pela string do atributo (pode ser usada em classes ancestrais) }

  /// Retorna dados da propriedade no formato tJSField </summary>
  function GetProp( const pProp : String ): Variant ;

  /// Seta dados da propriedade no formato tJSField </summary>
  procedure SetProp( const pProp : String ; const Value : Variant ) ;

  function GetJsonText : String ;
  procedure SetJsonText( const Value : String ) ;
 protected
  vConfig                      : tConfig  ;
  vInfo                        : tInfoJS  ;

  procedure SetID   ( const Value  : Integer ) ; virtual ; abstract ;
  procedure SetName ( const pName  : String  ) ; virtual ; abstract ;

  class function InfoJSClass : tInfoJSClass ; virtual ;
  /// <summary> Inicializa propriedades tJS. Vazia nesta classe</summary>

  /// <summary> Esta procedure é executada toda vez q esta clase é adicionada a um tListaJS. Está vazia nesta classe</summary>
  procedure ExecuteAfterAdd     ; virtual ;
  procedure ExecuteBeforeDelete ; virtual ;

  function GetJSCalc : tJSCalc ;

 public
  function PropNameList : tStringList ;
  procedure SetTempIndex( const pTempIndex : Integer ) ;
  property Attribing : Boolean read vAttribing ;
  class function EnabledMiliSeconds : Boolean ; virtual ;
  property IsDestroying : Boolean read vIsDestroying ;
  procedure Clear ; virtual ;
  property CreatedAt : tDateTime read vCreatedAt write vCreatedAt ;
  function ClassTypeFromProp(const pPropName: String): tClass; virtual ;
  procedure CheckExistance( const pName      : String ;
                            const pClassType : tClass ) ; virtual ;
  procedure Lock   ;
  procedure UnLock ;
  property InList : Boolean read vInList ;
  procedure SaveToFile( const pFileName : String ) ;
  procedure LoadFromFile( const pFileName : String ) ;
  constructor CreateFromFile( const pOwner : tJS ; const pFileName : String ) ; overload ;
  constructor CreateFromText( const pOwner : tJS ; const pText     : String ) ; overload ;
  constructor CreateFromFile( const pFileName : String ) ; overload ;
  constructor CreateFromText( const pText     : String ) ; overload ;

  function Next     : tJS ; virtual ;
  function Previous : tJS ; virtual ;

  procedure SetAttribing( const pAttribing : Boolean ) ;
  function MySelf : tJS ;
  class function DateTimeFormatSettings : tFormatSettings ;
  property Config : tConfig read vConfig write vConfig ;
  function IfLast ( const pThen, pElse : Variant ): Variant ;
  function IfFirst( const pThen, pElse : Variant ): Variant ;
  function IsLast : Boolean ;
  function IsFirst: Boolean ;

  function CreateJsonAsStringList : tStringList ;
  property JsonText : String read GetJsonText write SetJsonText ;
  function BeautifulJsonText : String ;
  property Prop[ const pProp : String ]: Variant read GetProp write SetProp ;
  property JSCalc : tJSCalc read GetJSCalc write vJSCalc ;

  procedure Init ; Virtual ;

  procedure Resset( const pAlsoInit : Boolean = False ); Virtual ;

  function CreateNew( const pOwner : tJS = nil ): tJS ; virtual ;

  procedure CreateInfo ;

  procedure AttribInfo ;

  /// <summary> Retorna o índice deste nó em relação ao owner tipo tListaJS. Caso contrário retorna -1 </summary>
  function Index : Integer ;

  /// <summary> Retorna o índice deste nó em relação ao owner tipo tListaJS. Caso contrário retorna -1 </summary>
  procedure DeleteMe ;

  /// <summary> Atribui valor do parêmtro pJS a esta classe </summary>
  function Assign( const pJS : tJS ): tJS ; virtual ;

  /// <summary> Instância classe com ou sem Owner </summary>
  constructor Create        ( const pOwner : tJS = nil ) ; virtual ;

  /// <summary> Retorna quantidade de propriedades </summary>
  function PropCount : Integer ;

  destructor Destroy ; override ;

  /// <summary> Owner da classe (qdo existir) </summary>
  property Owner : tJS read vOwner write vOwner ;

  /// <summary> Owner da classe qdo o mesmo for do tipo tListaJS </summary>
  property OwnerListaJS : tListaJS read GetOwnerListaJS ;
 published
  property InfoJS : tInfoJS read vInfo write vInfo ;
 end ;

 tJSCalc = class( tJS )
 private
  vJS : tJS ;
 protected
  property JS : tJS read vJS write vJS ;
 end ;

 tInfoJS = class( tJS )
 private
  vCType : String ;
 published
  property CType : String read vCType write vCType ;
 end ;

 /// <summary> tListaJS armezena lista de tJS e também é herdado de tJS </summary>

 tProcReduc = procedure  ( var pResult   : Double ;
                           const pJS     : tJS    ) ;


 TListaJSEnumerator = class
 private
  vIndex   : Integer  ;
  vListaJS : tListaJS ;
 public
  constructor Create( pListaJS : tListaJS );
  function GetCurrent: Pointer ; inline;
  function MoveNext: Boolean; inline;
  property Current: Pointer read GetCurrent;
 end;

 tListaJS = class( tJS )
 private
  /// <summary> retorna o tJS referente a posição da lista (pIndex) </summary>
  function GetItem( const pIndex : Integer ): tJS ;
  procedure RefreshTempIndex( const pIndex : Integer = 0 ) ;
  procedure FeedBackwards ;
 protected
  /// <summary> Lista de ponteiros que armazena relação de tJS </summary>
  vList    : tList ;

  /// <summary> Variável q guarda o tipo de classe tJS referenciada pelos ponteiros </summary>
  vJSClass   : tJSClass      ;
  vBackwards : tListaJS      ;

  function GetCSV : String ;
  procedure SetCSV( const pCSV: String = '' );

  procedure ExecuteBeforeDelete( const pIndex : Integer ) ; virtual ;

 public
  function Backwards : tListaJS ;
  function AddUnique( const pJS : tJS ): Integer ;
  function LoadFromCSVFile( const pFileName    : String          ;
                            const pUniqueLines : Boolean = False ): tListaJS ;
  function CreateNew( const pOwner : tJS = nil ): tListaJS ; virtual ;
  procedure CustomSort( const pCompare : TListSortCompare ) ; virtual ;

  /// <summary> Cria clase tJS (Itens) </summary>
  function CreateJS( const pJSClass : tJSClass = nil ): tJS ;
  procedure AppendCSV(const pCSV: String);
  function First : tJS ;
  function Last  : tJS ;

  function GetEnumerator: TListaJSEnumerator ; inline ;

  /// <summary> Retorna tipo da classe tJS </summary>
  class function JSClass : tJSClass ; virtual ;

  /// <summary> Inicializa esta classe e cada tJS referenciado na lista </summary>
  procedure Init ; override ;

  procedure Resset( const pAlsoInit : Boolean = False ); override ;

  /// <summary> Retorna a posição de deerminado tJS </summary>
  function IndexOf( const pJS : tJS ): Integer ;

  function IndexOfProp( const pPropName : String ; const pValue : Variant ): Integer ;

  /// <summary> Attribui conteúdo de classe tListaJS a esta classe, referenciado no parâmeotro (q na prática é do tipo tListaJS) </summary>
  function Assign( const pJS : tJS ): tJS ; override ;

  { TODO -oEmerson -cMelhoria : Verificar pq Append está tão lento }
  /// <summary> Adiciona conteúdo de classe tListaJS a esta classe, referenciado no parâmeotro (q na prática é do tipo tListaJS) </summary>
  function Append( const pListaJS : tListaJS ): tListaJS ; virtual ;

  function MoveFrom( const pListaJS : tListaJS ): tListaJS ; virtual ;

  /// <summary> Retorna o tipo da classe tListaJS </summary>
  function ClassType : tListaJSClass ;

  /// <summary> Adicionar tJS a lista de classes </summary>
  function Add( const pJS : tJS = nil ):  tJS ; virtual ;
  function Insert( const pIndex : Integer ; const pJS : tJS = nil ):  tJS ; virtual ;
  procedure AddListaJS( const pListaJS : tListaJS ) ;
  function AddLocking( const pJS : tJS = nil ):  tJS ; virtual ;
  function AddFromClassName( const pJSClass : tJSClass ): tJS ;

  constructor CreateFromCSVFile ( const pOwner    : tJS    ;
                                  const pFileName : String ) ;

  constructor CreateFromCSV ( const pOwner : tJS    ;
                              const pCSV   : String ) ;

  /// <summary> Lê e escreve arquivo CSV </summary>
  property CSV : String read GetCSV write SetCSV ;

  /// <summary> Apagar tJS de determinada posição </summary>
  procedure Delete( const pIndex : Integer ) ;

  /// <summary> Limpa conteúdo da lista de tJS </summary>
  procedure Clear ; override ;

  /// <summary> Retorna quantidade de tJS's desta classe </summary>
  function Count : Integer ;

  function SaveToCSV( const pFileName : String ; const pChangeBeforeSave : tOnChangeBeforeSave = nil ): Boolean ;

  constructor Create( const pOwner : tJS = nil ) ; override ;
  destructor Destroy ; override ;

  /// <summary> Items se refere a determinado tJS referente à posição (pIndex) </summary>
  property Items[ const pIndex : Integer ]: tJS read GetItem ; default ;

  function Reduce( const pProcReduc : tProcReduc ): Double ;

 published

 end ;

 tOnGetTextFromJS = function ( const pJS : tJS ): String ;

 tOnGetJSFromText = function ( const pStr : String ;
                               const pJS  : tJS    ): tJS ;

 tJsonParserEventHandler = class
 public
  OnGetTextFromJs    : tOnGetTextFromJS ;
  OnGetJsFromText    : tOnGetJSFromText ;
  OnGetBeautifulJson : tOnGetTextFromJS ;
 end ;

 tListaJS2 = class( tListaJS ) ;

 procedure BuildStringListFromString( const pStringList : tStringList ; pTexto : String ) ;

 procedure BuildStringListFromStringSeparator( const pStringList : tStringList ; pTexto : String ; const pSeparator : Char ) ;

 procedure SetFormatSettings ;

 procedure EmptyRepeatedLines( const pStringList : tStringList ) ;


// function ( const pJS : tJS ): String ;
// function ( const pText : String ;
//            const pJS   : tJS    ) ;

 var
  JsonParserEventHandler : tJsonParserEventHandler ;
  vSetFormatCS           : TRTLCriticalSection     ;

implementation

procedure SetFormatSettings ;
begin

 EnterCriticalSection( vSetFormatCS ) ;

 try
  FormatSettings.DecimalSeparator      := ',' ;
  FormatSettings.ThousandSeparator     := '.' ;
  JSONFormatSettings.DecimalSeparator  := '.' ;
  JSONFormatSettings.ThousandSeparator := ',' ;
 finally
  LeaveCriticalSection( vSetFormatCS ) ;
 end ;

end ;

procedure tJS.CreateInfo ;
begin

 try
  Lock ;
  if vInfo = nil then
  begin
   vInfo        := InfoJSClass.Create( Self ) ;
   AttribInfo ;
  end ;

 finally
  Unlock ;
 end;
end ;

function tJS.CreateJsonAsStringList: tStringList;
begin
 try
  Lock ;
  Result      := tStringList.Create ;
  Result.Text := JsonText           ;
 finally
  Unlock ;
 end ;
end;

procedure tJS.AttribInfo;
begin

 vInfo.Ctype  := LowerCase( ClassName ) ;

end ;

function tJS.BeautifulJsonText: String;
begin

 SetFormatSettings ;

 try

  Lock ;
  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetBeautifulJson ) then
    Result := JsonParserEventHandler.OnGetBeautifulJson( Self )
   else
    raise exception.Create('tJS.BeautifulJsonText: JsonParserEventHandler.OnGetBeautifulJson não atribuído');

  end
  else
   raise exception.Create('tJS.BeautifulJsonText: JsonParserEventHandler não instanciado');

 finally
  Unlock ;
 end ;

end;

class function tJS.InfoJSClass : tInfoJSClass ;
begin
 Result := tInfoJS ;
end ;

procedure tJS.SaveToFile( const pFileName : String ) ;
var
 lStringList : tStringList ;
begin

 try
  Lock ;
  lStringList      := tStringList.Create ;
  lStringList.Text := JsonText ;
  lStringList.SaveToFile( pFileName ) ;
  lStringList.Free ;
 finally
  Unlock ;
 end;

end;

procedure tJS.SetAttribing( const pAttribing : Boolean ) ;
begin
 vAttribing := pAttribing ;
end;

procedure tJS.SetJsonText( const Value : String ) ;
begin

 try

  Lock ;

  vAttribing := True ;
  vParsing   := True ;

  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetJsFromText ) then
    JsonParserEventHandler.OnGetJsFromText( Value, Self )
   else
    raise exception.Create('tJS.SetJsonText: JsonParserEventHandler.OnGetJsFromText não atribuído');

  end
  else
   raise exception.Create('tJS.SetJsonText: JsonParserEventHandler não instanciado');

 finally

  Unlock ;
  vAttribing := False ;
  vParsing   := False ;

 end ;
 
end;

procedure tJS.SetProp( const pProp : String ; const Value : Variant ) ;
var
 lPropList  : pPropList ;
begin

 vPropCount := GetPropList( ClassInfo,
                            lPropList ) ;
 SetPropValue( Self, pProp, Value ) ;
 FreeMem( lPropList ) ;

end;

procedure tJS.UnLock;
begin

 if Config.ThreadSafe then
  LeaveCriticalSection( vCriticalSection ) ;

end;

constructor TListaJSEnumerator.Create( pListaJS : tListaJS );
begin
 inherited Create     ;
 vIndex   := -1       ;
 vListaJS := pListaJS ;
end;

function TListaJSEnumerator.GetCurrent: Pointer ;
begin
 Result := vListaJS[ vIndex ] ;
end;

function TListaJSEnumerator.MoveNext: Boolean;
begin
  Inc( vIndex ) ;
  Result := vIndex < vListaJS.Count ;
end;

function tListaJS.AddFromClassName( const pJSClass : tJSClass ): tJS ;
begin
 Result := Add( CreateJS( pJSClass ) ) ;
end ;

procedure tListaJS.AddListaJS(const pListaJS: tListaJS);
var
 lJS : tJS ;
begin

 for lJS in pListaJS do
  Add( lJS ) ;

end;

function tListaJS.AddLocking(const pJS: tJS): tJS;
var
 lIndex : Integer ;
begin
 try
  Lock ;
  if pJS = nil then
   Result := CreateJS
  else
  begin

   Result     := pJS  ;

   if pJS.Owner = nil then
    pJS.Owner := Self ;

  end ;

  lIndex := vList.Add( Result ) ;

  if Result.Owner = Self then
  begin
   Result.vTempIndex := lIndex ;
   Result.ExecuteAfterAdd ;
  end ;

 finally
//  Unlock ;
 end;
end;

function tListaJS.AddUnique( const pJS : tJS ): Integer ;
begin

 if IndexOf( pJS ) = -1 then
  Result := Add( pJS ).Index
 else
  Result := -1 ;

end;

procedure tJS.SetTempIndex( const pTempIndex : Integer ) ;
begin
 vTempIndex := pTempIndex ;
end ;

function tListaJS.CreateJS( const pJSClass : tJSClass = nil ) : tJS ;
begin

 try
 
//  Lock ;

  if pJSClass = nil then
   Result := JSClass.Create( Self )
  else
   Result := pJSClass.Create( Self ) ;

 finally
//  Unlock ;
 end ;
end ;

function tListaJS.CreateNew( const pOwner : tJS = nil ): tListaJS ;
begin
 Result := inherited CreateNew( pOwner ) as tListaJS ;
end;

procedure tListaJS.CustomSort( const pCompare : TListSortCompare );
begin

 vList.Sort( pCompare ) ;

 RefreshTempIndex ;

end;

function tListaJS.Add( const pJS : tJS = nil ): tJS ;
var
 lIndex : Integer ;
begin

 try
  Lock ;
  if pJS = nil then
   Result := CreateJS
  else
  begin

   Result     := pJS  ;

   if pJS.Owner = nil then
    pJS.Owner := Self ;

  end ;

  lIndex := vList.Add( Result ) ;

  if Result.Owner = Self then
  begin
   Result.vTempIndex := lIndex ;
   Result.ExecuteAfterAdd ;
  end ;

 finally
  Unlock ;
 end;

end ;

function tJS.CreateNew( const pOwner : tJS = nil ): tJS ;
begin

 try

  Lock ;
  
  if pOwner <> nil then
   Result := tJSClass( ClassType ).Create( pOwner )
  else
   Result := tJSClass( ClassType ).Create( vOwner ) ;

  Result.Assign( Self ) ;
  
 finally
  Unlock ;
 end ;
 
end ;

constructor tJS.Create( const pOwner: tJS = nil );
begin

 inherited Create ;

 vOwner                    := pOwner                 ;
 vConfig                   := tConfig.Create( Self ) ;
 vConfig.EnableMiliSeconds := EnabledMiliSeconds     ;
 vCreatedAt                := Now                    ;

 Init ;

end;

constructor tJS.CreateFromFile( const pOwner : tJS ; const pFileName: String);
begin
 Create( pOwner ) ;
 LoadFromFile( pFileName ) ;
end;

constructor tJS.CreateFromText( const pOwner : tJS ; const pText : String ) ;
begin
 Create( pOwner ) ;
 JsonText := pText ;
end;

destructor tJS.Destroy;
var
 lPropCount : Integer   ;
 lPropList  : pPropList ;
 Contador   : Integer   ;
 lTypeInfo  : pTypeInfo ;
 lPropValue : Variant   ;
 lName      : String    ;
begin

 vIsDestroying := True ;

 try

  Lock ;

  FreeAndNil( vInfo ) ;

  lPropCount := GetPropList( ClassInfo,
                             lPropList ) ;

  for Contador := 0 to lPropCount - 1 do
  begin

   lName                := lPropList[ Contador ].Name ;

   if GetPropInfo( ClassInfo, lName ) <> nil then
   begin

    lTypeInfo            := lPropList[ Contador ].PropType^ ;

    if lTypeInfo.Kind = tkClass then
    begin

     lPropValue           := GetPropValue( Self, lName ) ;

     if lPropValue <> '0' then
     begin

      if ( tObject( NativeInt( GetPropValue( Self, lName ) ) ) is tJS ) and
         ( tJS( NativeInt( GetPropValue( Self, lName ) ) ).Owner = Self ) then
       tJS( NativeInt( GetPropValue( Self, lName ) ) ).Free

     end ;

    end ;

   end ;

  end ;

  FreeMem( lPropList ) ;

 finally
  Unlock ;
 end ;

 if vConfig.ThreadSafe then
  DeleteCriticalSection(  vCriticalSection ) ;

 vConfig.Free ;

end ;

procedure tListaJS.Clear ;
begin

 while Count <> 0 do
  Delete( Count - 1 ) ;

end;

function tListaJS.Count: Integer;
begin
 Result := vList.Count ;
end;

constructor tListaJS.Create(const pOwner: tJS = nil );
begin
 vList          := tList.Create ;
 vJSClass       := JSClass      ;
 inherited  ;
 CreateInfo ;
end;

procedure tListaJS.ExecuteBeforeDelete( const pIndex : Integer ) ;
begin
 // Nada aqui...
end ;

procedure tListaJS.RefreshTempIndex( const pIndex : Integer = 0 ) ;
var
 Contador : Integer ;
begin

 if not vIsDestroying then
  for Contador := pIndex to Count - 1 do
   Items[ Contador ].vTempIndex := Contador ;

end ;

procedure tListaJS.Resset( const pAlsoInit : Boolean ) ;
var
 lJS : tJS ;
begin

 inherited Resset( pAlsoInit ) ;

 for lJS in Self do
  lJS.Resset( pAlsoInit ) ;

end;

procedure tListaJS.Delete(const pIndex: Integer);
begin

 try

  Lock ;

  ExecuteBeforeDelete( pIndex ) ;

  if Items[ pIndex ].Owner = Self then
   Items[ pIndex ].Free ;

  vList.Delete( pIndex ) ;

  RefreshTempIndex( pIndex ) ;

 finally

  Unlock ;

 end ;

end;

destructor tListaJS.Destroy;
begin

 vIsDestroying := True ;

 vBackwards.Free ;

 if ( Count <> 0 ) and
    ( Items[ 0 ].Owner = Self ) then
  Clear ;

 vList.Free ;

 inherited ;

end;

function tListaJS.First : tJS ;
begin

 if Count <> 0 then
  Result := Items[ 0 ]
 else
  Result := nil ;

end ;

{
procedure tJS.FreeJSON;
begin

 if vOwner = nil then
  FreeAndNil( vJSON )
 else
  vJSON := nil ;

end;

procedure tListaJS.FreeJSON;
var
 Contador : Integer ;
begin

 inherited ;

 for Contador := 0 to Count - 1 do
  tJS( vList[ Contador ] ).FreeJSON ;

end;
}
function tListaJS.GetEnumerator: TListaJSEnumerator;
begin
 Result := TListaJSEnumerator.Create( Self ) ;
end;

function tListaJS.GetItem(const pIndex: Integer): tJS ;
begin
 Result := vList[ pIndex ] ;
end;

{ TODO -oEmerson -cMelhoria :
Implementar Metodo de Classe com e sem procedure SET
( Assign ou Ponteiro) }
function tJS.Assign( const pJS : tJS ): tJS ;
var
 lPropCount : Integer   ;
 lPropList  : pPropList ;
 Contador   : Integer   ;
 lTypeInfo  : pTypeInfo ;
 lPropValue : Variant   ;
 lName      : String    ;
begin

 Result := Self ;

 if pJS <> Self then
 begin

  try

   Lock ;
   vAttribing := True ;

   try

    lPropCount := GetPropList( pJS.ClassInfo,
                               lPropList ) ;

    for Contador := 0 to lPropCount - 1 do
    begin

     lName                := lPropList[ Contador ].Name ;

     if GetPropInfo( ClassInfo, lName ) <> nil then
     begin

      lTypeInfo            := lPropList[ Contador ].PropType^ ;
      lPropValue           := GetPropValue( pJS, lName ) ;

      if lTypeInfo.Kind <> tkClass then
      begin
       if lPropList[ Contador ].SetProc <> nil then
        SetPropValue( Self, lName, lPropValue )
      end
      else
      begin

       if lPropValue <> '0' then
       begin

        // CheckExistance( lName, lTypeInfo.TypeData.ClassType ) ;

        CheckExistance( lName, tJS( NativeInt( lPropValue ) ).ClassType ) ;

        if tObject( NativeInt( GetPropValue( Self, lName ) ) ) is tJS then
         try
          tJS( NativeInt( GetPropValue( Self, lName ) ) ).Assign( tJS( NativeInt( lPropValue ) ) ) ;
         except
          on e: exception do
           raise Exception.Create( 'Erro de Assign (' + lName + ')' ) ;
         end;

        if tObject( NativeInt( GetPropValue( Self, lName ) ) ) is tStringList then
         tStringList( NativeInt( GetPropValue( Self, lName ) ) ).Assign( tStringList( NativeInt( lPropValue ) ) ) ;

       end ;

      end ;

     end ;

    end ;

    FreeMem( lPropList ) ;

   finally

    vAttribing := False ;

   end ;

   Result := Self ;

  finally

   Unlock ;

  end ;

 end ;

end ;

class function tListaJS.JSClass: tJSClass;
begin
 Result := tJS ;
end;

function tListaJS.Last: tJS;
begin

 if Count <> 0 then
  Result := Items[ Count - 1 ]
 else
  Result := nil ;

end ;

function tListaJS.Reduce( const pProcReduc : tProcReduc ): Double ;
var
 Contador : Integer ;
begin

 Result := 0 ;

 for Contador := 0 to Count - 1 do
  pProcReduc( Result, Items[ Contador] ) ;

end;

procedure SetPropValue2(Instance: TObject; const PropName: string;
  const Value: Variant);
begin
 try
  SetPropValue( Instance, PropName, Value ) ;
 except
  on e: exception do
   raise exception.Create( E.Message + ' (' + PropName + ')' ) ;
 end ;
end ;

function tJS.GetJSCalc : tJSCalc ;
begin
 vJSCalc.JS := Self ;
 Result     := vJSCalc ;
end ;

function tJS.GetJsonText: String;
begin

 SetFormatSettings ;

 try
 
  Lock ;
  if JsonParserEventHandler <> nil then
  begin

   if Assigned( JsonParserEventHandler.OnGetTextFromJs ) then
    Result := JsonParserEventHandler.OnGetTextFromJs( Self )
   else
    raise exception.Create('tJS.GetJsonText: JsonParserEventHandler.OnGetTextFromJs não atribuído');

  end
  else
   raise exception.Create('tJS.GetJsonText: JsonParserEventHandler não instanciado');

 finally
  Unlock ;
 end ;
 
end;

procedure tJS.Init ;
begin
 // Nada aqui
end ;

procedure tJS.Resset( const pAlsoInit : Boolean = False ) ;
var
 lPropList  : pPropList ;
 Contador   : Integer   ;
 lTypeInfo  : pTypeInfo ;
// lPropValue : Variant   ;
 lName      : String    ;
begin

 try
 
  Lock ;
  
  vPropCount := GetPropList( ClassInfo,
                             lPropList ) ;

  for Contador := 0 to vPropCount - 1 do
  begin

   lName                := lPropList[ Contador ].Name ;
   lTypeInfo            := lPropList[ Contador ].PropType^ ;
 //  lPropValue           := GetPropValue( Self, lName ) ;

   if lPropList[ Contador ].SetProc <> nil then
   begin

    case lTypeInfo.Kind of
     tkUnknown      : ;
     tkInteger      : SetPropValue2( Self, lPropList[ Contador ].Name, 0 ) ;
     tkChar,
     tkWChar        : SetPropValue2( Self, lPropList[ Contador ].Name, 32 ) ;
     tkEnumeration  : if lowercase( lTypeInfo.Name ) = 'boolean' then
                       SetPropValue2( Self, lPropList[ Contador ].Name, 'False' )
                      else
                       SetPropValue2( Self, lPropList[ Contador ].Name, 0 ) ;

     tkFloat        : SetPropValue2( Self, lPropList[ Contador ].Name, 0 ) ;
     tkString
     ,tkUString     : SetPropValue2( Self, lPropList[ Contador ].Name, '' ) ;
     tkSet          : ;
     tkClass        : begin
                       if GetPropValue( Self, lPropList[ Contador ].Name ) <> '0' then
                       begin

                        if tObject( NativeInt( GetPropValue( Self, lPropList[ Contador ].Name ) ) ) is tJS then
                         tJS( NativeInt( GetPropValue( Self, lPropList[ Contador ].Name ) ) ).Resset ;

                        if tObject( NativeInt( GetPropValue( Self, lPropList[ Contador ].Name ) ) ) is tStringList then
                         tStringList( NativeInt( GetPropValue( Self, lPropList[ Contador ].Name ) ) ).Clear ;

                       end ;

                      end ;
     tkMethod       : ;
     tkLString      : SetPropValue2( Self, lPropList[ Contador ].Name, '' ) ;
     tkWString      : SetPropValue2( Self, lPropList[ Contador ].Name, '' ) ;
     tkVariant      : ;
     tkArray        : ;
     tkRecord       : ;
     tkInterface    : ;
     tkInt64        : SetPropValue2( Self, lPropList[ Contador ].Name, 0 ) ;
     tkDynArray     : ;

    end ;

   end ;

  end ;

  FreeMem( lPropList ) ;

 finally
  Unlock ;
 end;

 if pAlsoInit then
  Init ;

end ;

function tJS.IsFirst: Boolean;
begin

 if ( Owner <> nil      ) and
    ( Owner is tListaJS ) then
 begin

  with Owner as tListaJS do
   Result := Self.Index = 0

 end
 else
  raise exception.Create(ClassName+'.IsFirst: Owner não é tListaJS' ) ;

end;

function tJS.IsLast: Boolean;
begin

 if ( Owner <> nil      ) and
    ( Owner is tListaJS ) then
 begin

  with Owner as tListaJS do
   Result := Self.Index = Count - 1

 end
 else
  raise exception.Create(ClassName+'.IsLast: Owner não é tListaJS' ) ;

end;

procedure EmptyRepeatedLines( const pStringList : tStringList ) ;
var
 Contador : Integer ;
begin


 for Contador := 0 to pStringList.Count - 2 do
 begin

  if pStringList[ Contador ] = pStringList[ Contador + 1 ] then
   pStringList[ Contador ] := '' ;

 end ;

end ;

function tListaJS.LoadFromCSVFile( const pFileName    : String          ;
                                   const pUniqueLines : Boolean = False ): tListaJS ;
var
 lStringList : tStringList ;
begin

 try
  Lock ;
  lStringList      := tStringList.Create ;
  lStringList.LoadFromFile( pFileName ) ;

  if pUniqueLines then
   EmptyRepeatedLines( lStringList ) ;

  CSV := lStringList.Text ;
  lStringList.Free ;
 finally
  Unlock ;
 end;

 Result := Self ;

end;

function tListaJS.MoveFrom( const pListaJS : tListaJS ): tListaJS;
var
 Contador : Integer ;
begin

 try

  Lock ;

  vAttribing := True ;

  for Contador := 0 to pListaJS.Count - 1 do
   Add( pListaJS[ Contador ] ).vOwner := Self ;

 finally

  Unlock ;
  vAttribing := False ;

 end ;

end;

procedure tJS.LoadFromFile( const pFileName : String ) ;
var
 lStringList : tStringList ;
begin

 try
  Lock ;
  lStringList      := tStringList.Create ;
  lStringList.LoadFromFile( pFileName ) ;
  JsonText := lStringList.Text ;
  lStringList.Free ;
 finally
  Unlock ;
 end;

end;

procedure tJS.Lock;
begin

 if Config.ThreadSafe then
  EnterCriticalSection( vCriticalSection ) ;

end;

function tJS.MySelf: tJS;
begin
 Result := Self ;
end;

function tJS.Next: tJS;
var
 lIndex : Integer ;
begin

 if vOwner <> nil then
 begin

  if vOwner is tListaJS then
  begin

   lIndex := Index ;

   with vOwner as tListaJS do
    if ( lIndex <> -1 ) and
       ( lIndex < Count - 1 ) then
     Result := Items[ lIndex + 1 ]
    else
     Result := nil ;

  end
  else
   raise exception.Create( 'Owner não é um tListaJS (tJS.Next: tJS)' ) ;

 end
 else
  raise exception.Create( 'Owner está nil (tJS.Next: tJS)' ) ;

end ;

function tJS.Previous : tJS;
var
 lIndex : Integer ;
begin

 if vOwner <> nil then
 begin

  if vOwner is tListaJS then
  begin


   lIndex := Index ;

   with vOwner as tListaJS do
    if ( lIndex <> -1 ) and
       ( lIndex > 0 ) then
     Result := Items[ lIndex - 1 ]
    else
     Result := nil ;

  end
  else
   raise exception.Create( 'Owner não é um tListaJS (tJS.Previous: tJS)' ) ;

 end
 else
  raise exception.Create( 'Owner está nil (tJS.Previous: tJS)' ) ;

end ;

class function tJS.EnabledMiliSeconds: Boolean;
begin
 Result := False ;
end;

procedure tJS.ExecuteAfterAdd;
begin
 vInList := True ;
end;

procedure tJS.ExecuteBeforeDelete;
begin
 // Nada Aqui
end;

class function tJS.DateTimeFormatSettings: tFormatSettings;
begin

 Result := SysUtils.FormatSettings ;

 if EnabledMiliSeconds then
 begin
  Result.DecimalSeparator := '.' ;
  Result.LongTimeFormat   := 'hh:nn:ss.zzz' ;
  Result.ShortTimeFormat  := 'hh:nn:ss.zzz' ;
 end ;

end;

function tJS.ClassTypeFromProp( const pPropName : String ): tClass ;
begin
 raise exception.Create( ClassName + '.ClassTypeFromProp: ' + pPropName + ' não identicado' ) ;
end ;

procedure tJS.Clear;
begin
 // Nada aqui
end;

procedure tJS.CheckExistance( const pName      : String ;
                              const pClassType : tClass ) ;
var
 lJS  : tJS ;
 lInt : LongInt ;
begin

 lJS := tJS( NativeInt( GetPropValue( Self, pName ) ) ) ;

 if lJS = nil then
 begin
  lInt := Longint( tJSClass( pClassType ).Create( Self ) ) ;
  SetOrdProp( Self, pName, lInt ) ;
 end ;

end ;

function tListaJS.ClassType: tListaJSClass;
begin
 Result := tListaJSClass( inherited ClassType ) ;
end;

function tListaJS.Append( const pListaJS : tListaJS ): tListaJS ;
var
 Contador : Integer ;
begin

 Result := Self ;

 if pListaJS <> Self then
 begin

  try

   Lock ;

   vAttribing := True ;

   for Contador := 0 to pListaJS.Count - 1 do
    tJS( Add ).Assign( pListaJS[ Contador ] ) ;

  finally

   Unlock ;
   vAttribing := False ;

  end ;

 end ;

end;

function tListaJS.Assign( const pJS : tJS ): tJS ;
begin
 Result := inherited Assign( pJS ) ;
 Clear ;
 { TODO -oEmerson -cMelhoria : Type Cast formato "as" não funciona aqui }
 Append( tListaJS( pJS ) ) ;
end;

procedure tListaJS.FeedBackwards ;
var
 Contador : Integer ;
begin

 vBackwards.Clear ;

 for Contador := Count - 1 downto 0 do
  vBackwards.Add( Items[ Contador ] ) ;

end ;

function tListaJS.Backwards: tListaJS;
begin

 if vBackwards = nil then
  vBackwards := tListaJS.Create( Self ) ;

 FeedBackwards ;

 Result := vBackwards ;

end;

function tListaJS.IndexOf( const pJS : tJS ): Integer ;
begin
 Result := vList.IndexOf( pJS ) ;
end;

function tListaJS.IndexOfProp( const pPropName : String ; const pValue : Variant ): Integer ;
var
 Contador : Integer ;
begin

 Contador := 0  ;
 Result   := -1 ;

 while ( Result = -1 ) and
       ( Contador <= Count - 1 ) do
 begin

  if Items[ Contador ].Prop[ pPropName ] = pValue then
   Result := Contador ;

  Inc( Contador ) ;

 end;

end;

function tJS.IfFirst( const pThen, pElse: Variant ): Variant ;
begin

 if IsFirst then
  Result := pThen
 else
  Result := pElse ;


end;

function tJS.IfLast( const pThen, pElse : Variant ): Variant ;
begin

 if IsLast then
  Result := pThen
 else
  Result := pElse ;

end ;

function tJS.Index : Integer ;
begin

 if vOwner is tListaJS then
 begin
  { TODO -oEmerson -cCorreção : Qdo Owner e diferente da lista, nao podemos utilizar o vTempIndex }
  // Result := ( vOwner as tListaJS ).IndexOf( Self )
  Result := vTempIndex
 end
 else
  Result := -1 ;

end;

function tJS.GetOwnerListaJS: tListaJS;
begin

 if vOwner is tListaJS then
  Result := vOwner as tListaJS
 else
  Result := nil ;

end;

function tJS.GetProp( const pProp : String ): Variant ;
var
 lPropList  : pPropList ;
 lPos       : Integer   ;
 lJS        : tJS       ;
 lProp      : String    ;
 lClassName : String    ;
begin

 lPos := Pos( '.', pProp ) ;

 lJS   := Self  ;
 lProp := pProp ;

 if lPos <> 0 then
 begin

  lClassName := Copy( pProp, 1, lPos - 1 ) ;
  lProp      := Copy( pProp, lPos + 1, Length( pProp ) ) ;

  repeat

   lJS := lJS.Owner ;

  until ( lJS = nil ) or ( LowerCase( lJS.ClassName ) = LowerCase( lClassName ) ) ;

 end ;

// vPropCount := GetPropList( lJS.ClassInfo,
//                            lPropList ) ;
 Result := GetPropValue( lJS, lProp ) ;
// FreeMem( lPropList ) ;

end;

procedure tJS.DeleteMe ;
var
 lListaJS : tListaJS ;
begin

 try
 
  Lock ;
  
  lListaJS := OwnerListaJS ;

  if lListaJS <> nil then
   lListaJS.Delete( Index )
  else
   raise exception.Create( 'Tentativa de execução do tJS.Delete sem "Owner = tListaJS"') ;

 finally
  Unlock ;
 end ;

end;

procedure tListaJS.Init ;
var
 lJS : tJS ;
begin

 inherited Init ;

 for lJS in Self do
  lJS.Init ;

end;

function tListaJS.Insert( const pIndex : Integer ; const pJS : tJS ): tJS ;
begin

 try
  Lock ;
  if pJS = nil then
   Result := CreateJS
  else
  begin
   Result     := pJS  ;

   if pJS.Owner = nil then
    pJS.Owner := Self ;

  end ;

  vList.Insert( pIndex, Result ) ;

  if Result.Owner = Self then
  begin
   Result.vTempIndex := pIndex ;
   Result.ExecuteAfterAdd ;
   RefreshTempIndex( pIndex ) ;
  end ;

 finally
  Unlock ;
 end;

end ;

{ TODO -oEmerson -cMelhoria : Transferir procedure para Unit em Comum (Antiga Tools) }
procedure BuildStringListFromString( const pStringList : tStringList ; pTexto : String ) ;
var
 lPos : Integer ;
begin

 pStringList.Clear ;
 lPos := Pos( ';', pTexto ) ;

 while lPos <> 0 do
 begin
  pStringList.Add( Copy( pTexto, 1, lPos - 1 ) ) ;
  pTexto := Trim( Copy( pTexto, Pos( ';', pTexto ) + 1, Length( pTexto ) - lPos ) ) ;
  lPos := Pos( ';', pTexto ) ;
 end;

 pStringList.Add( Trim( pTexto ) ) ;

end;

procedure BuildStringListFromStringSeparator( const pStringList : tStringList ; pTexto : String ; const pSeparator : Char ) ;
var
 lPos : Integer ;
begin

 pStringList.Clear ;
 lPos := Pos( pSeparator, pTexto ) ;

 while lPos <> 0 do
 begin
  pStringList.Add( Copy( pTexto, 1, lPos - 1 ) ) ;
  pTexto := Trim( Copy( pTexto, Pos( pSeparator, pTexto ) + 1, Length( pTexto ) - lPos ) ) ;
  lPos := Pos( pSeparator, pTexto ) ;
 end;

 pStringList.Add( Trim( pTexto ) ) ;

end;

function tJS.PropCount: Integer;
begin
 Result := vPropCount ;
end;

function tJS.PropNameList: tStringList;
var
 lCT       : Integer   ;
 lPropList : pPropList ;
begin

 Result := tStringList.Create ;

 vPropCount := GetPropList( ClassInfo,
                            lPropList ) ;

 for lCT := 0 to vPropCount - 1 do
  if LowerCase( lPropList[ lCT ].Name ) <> 'infojs' then
   Result.Add( lPropList[ lCT ].Name ) ;

 FreeMem( lPropList ) ;

end ;

{ TableNameAttribute }

constructor TableNameAttribute.Create( const pTableName : String ) ;
begin
 vTableName := pTableName ;
end;

{ NotNullAttribute }

constructor NotNullAttribute.Create(const pNotNull: Boolean);
begin
 vNotNull := pNotNull ;
end;

{ RangeAttribute }

constructor RangeAttribute.Create( const pMinValue, pMaxValue : Integer );
begin
 vMinValue := pMinValue ;
 vMaxValue := pMaxValue ;
end;

constructor RangeAttribute.Create( const pValue : Integer );
begin

 vMinValue := pValue ;
 vMaxValue := pValue ;

end ;

constructor RangeAttribute.Create(const pValue: String);
begin
 vMinValue := pValue ;
 vMaxValue := pValue ;
end;

constructor RangeAttribute.Create(const pMinValue, pMaxValue: String);
begin
 vMinValue := pMinValue ;
 vMaxValue := pMaxValue ;
end;

function RangeAttribute.Expression: String;
begin
 Result := '( [fld] between ' + MinValue + ' and ' + MaxValue + ' )' ;
end;

{ MaxLengthAttribute }

constructor MaxLengthAttribute.Create(const pMaxLength: Integer);
begin
 vMaxLength := pMaxLength ;
end;

{ IndexedAttribute }

constructor IndexedAttribute.Create(const pUnique: Integer);
begin
 vUnique := pUnique ;
end;

{ FieldNameAttribute }

constructor FieldNameAttribute.Create( const pFieldName: String ) ;
begin
 vFieldName := pFieldName ;
end;

{ EntityNameAttribute }
{
constructor EntityNameAttribute.Create( const pEntityName : String ) ;
begin
 vEntityName := pEntityName ;
end;
}
{ PrimaryKeyAttribute }

constructor PrimaryKeyAttribute.Create( const pPrimaryKey : Boolean ) ;
begin
 vPrimaryKey := pPrimaryKey ;
end;

{ DisableFieldAttribute }

constructor DisableDBFieldAttribute.Create( const pDisable : Boolean ) ;
begin
 vDisable := pDisable ;
end;

{ EnumAttribute }

constructor DomainAttribute.Create( const pTyp  : Byte   ;
                                    const pChar : Char   ;
                                    const pStr  : String ) ;
begin
 vTyp  := pTyp  ;
 vCh   := pChar ;
 vStr  := pStr  ;
end ;

{ GreaterThanAttribute }

function GreaterThanAttribute.CompOperator: String;
begin
 Result := '>' + Iif( OrEqual, '=', '' ) ;
end;

constructor GreaterThanAttribute.Create( const pValue   : Integer ;
                                         const pOrEqual : Boolean = False ) ;
begin
 inherited Create ;
 vValue   := pValue   ;
 vOrEqual := pOrEqual ;
end;

constructor GreaterThanAttribute.Create( const pValue   : String  ;
                                         const pOrEqual : Boolean ) ;
begin
 inherited Create ;
 vValue   := pValue   ;
 vOrEqual := pOrEqual ;
end;

function GreaterThanAttribute.Expression: String;
begin
 Result := '( [fld] ' + CompOperator + ' ' + VarToStr( Value ) + ' )' ;
end;

{ LesserThanAttribute }

function LesserThanAttribute.CompOperator: String;
begin
 Result := '<' + Iif( OrEqual, '=', '' ) ;
end;

constructor LesserThanAttribute.Create( const pValue   : Integer ;
                                        const pOrEqual : Boolean ) ;
begin
 inherited Create ;
 vValue   := pValue   ;
 vOrEqual := pOrEqual ;
end;

constructor LesserThanAttribute.Create( const pValue   : String  ;
                                        const pOrEqual : Boolean ) ;
begin
 inherited Create ;
 vValue   := pValue   ;
 vOrEqual := pOrEqual ;
end;

function LesserThanAttribute.Expression: String;
begin
 Result := '( [fld] ' + CompOperator + ' ' + Value + ' )' ;
end;

{ ForeignKeyAttribute }

constructor ForeignKeyAttribute.Create( const pListaJSClass   : tListaJSClass ) ;
begin
 vListaJSClass   := pListaJSClass   ;
end;

{ ParentIDFieldAttribute }

constructor IDFieldPaiAttribute.Create( const pIDFieldPai : Boolean ) ;
begin
 vIDFieldPai := pIDFieldPai ;
end;

{ tConfig }

constructor tConfig.Create( const pOwner : tJS ) ;
begin
 inherited Create ;
 vOwner := pOwner ;
end;

constructor tListaJS.CreateFromCSV( const pOwner : tJS    ;
                                    const pCSV   : String ) ;
begin
 Create( pOwner ) ;
 CSV := pCSV      ;
end;

constructor tListaJS.CreateFromCSVFile( const pOwner    : tJS    ;
                                        const pFileName : String ) ;
var
 lStringList : tStringList ;
begin

 lStringList := TStringList.Create ;
 lStringList.LoadFromFile( pFileName ) ;
 CreateFromCSV( pOwner, lStringList.Text ) ;
 lStringList.Free ;

end ;

function tListaJS.GetCSV : String;
var
 Contador,
 Contador2       : Integer   ;
 lPropList       : pPropList ;
 lTypeInfo       : pTypeInfo ;
 lPropValue      : Variant   ;
 lName           : String    ;
 lDouble         : Double    ;
 lPropCount      : Integer   ;
 lJS             : tJS       ;
 lStr            : String    ;
 lString         : String    ;
 lFormatSettings : TFormatSettings ;
begin

 SetFormatSettings ;

 lFormatSettings.DecimalSeparator  := '.' ;
 lFormatSettings.ThousandSeparator := ',' ;

 Result := '' ;

 if Count <> 0 then
 begin

  lPropCount := GetPropList( Items[ 0 ].ClassInfo,
                             lPropList ) ;

  for Contador := 0 to lPropCount - 1 do
  begin

   lName                := lPropList[ Contador ].Name ;
   lTypeInfo            := lPropList[ Contador ].PropType^ ;
   {
   if lTypeInfo.Kind = tkClass then
    raise exception.Create( 'Atributo ' + Items[ 0 ].ClassName + '.' + lName + ' é do tipo ' + lTypeInfo.Name + ' e não pode ser exportado para CSV' ) ;
   }
   if lTypeInfo.Kind <> tkClass then
    Result := Result + '"' + lName + '";'
   else
   if ( LowerCase( lName ) <> 'infojs' ) and
      ( LowerCase( lName ) <> 'id'     ) and
      ( LowerCase( lName ) <> 'tick_size_steps' ) and
      ( LowerCase( lName ) <> 'indi'   ) then { TODO -oEmerson -cCorreção : Bug de geracao de CSV (Inibido por) }
     raise exception.Create( ClassName + '.GetCSV: Coluna ' + lName + ' não é de tipo simples' ) ;

  end ;

  Result := Copy( Result, 1, Length( Result ) - 1 ) + #13#10 ;

  for Contador2 := 0 to Count - 1 do
  begin

   lJS  := Items[ Contador2 ] as tJS ;
   lStr := ''                 ;

   for Contador := 0 to lPropCount - 1 do
   begin

    lTypeInfo            := lPropList[ Contador ].PropType^ ;

    if lTypeInfo.Kind <> tkClass then
    begin

     case lTypeInfo.Kind of
      tkChar,
      tkString,
      tkWChar,
      tkLString,
      tkWString,
      tkUString : lStr := lStr + '"' + GetPropValue( lJS, lPropList[ Contador ].Name ) + '";' ;
      tkFloat   : begin

                   if lTypeInfo.Name = 'TDateTime' then
                   begin

                    try
                     lStr := lStr + DateTimeToStr( StrToFloat( GetPropValue( lJS, lPropList[ Contador ].Name ) ), lJS.DateTimeFormatSettings ) + ';' ;
                    except

                     on e: exception do
                      raise exception.Create( e.Message + ' - ' + lName + ' = tDatTime( ' + GetPropValue( lJS, lPropList[ Contador ].Name ) + ')' ) ;

                    end ;

                   end
                   else
                   begin

                     try

                      lDouble := GetPropValue( lJS, lPropList[ Contador ].Name ) ;
                      lStr    := lStr + FloatToStr( lDouble, lFormatSettings ) + ';' ;

                     except

                      on e: exception do
                       raise exception.Create( e.Message + ' - ' + lPropList[ Contador ].Name ) ;

                     end ;

                   end ;

                  end ;
     else

      try
       lString := GetPropValue( lJS, lPropList[ Contador ].Name ) ;
       lStr    := lStr + lString + ';' ;
      except

       on e: exception do
        raise exception.Create( e.Message + ' - ' + lName + ' = ' + GetPropValue( lJS, lPropList[ Contador ].Name ) ) ;

      end ;

     end ;

    end ;

   end ;

   Result := Result + Copy( lStr, 1, Length( lStr ) - 1 ) + #13#10 ;

  end ;

  FreeMem( lPropList ) ;

 end ;

 if Result <> '' then
  Result := Copy( Result, 1, Length( Result ) - 2 ) ;

end;

function tListaJS.SaveToCSV( const pFileName : String ; const pChangeBeforeSave : tOnChangeBeforeSave = nil ): Boolean;
begin

 Result := True ;

 with TStringList.Create do
 begin

  Text := CSV ;
  SaveToFile( pFileName ) ;
  Free ;

 end ;

end;

procedure tListaJS.SetCSV( const pCSV : String ) ;
begin
 SetFormatSettings ;
 Clear ;
 AppendCSV( pCSV ) ;
end ;

procedure tListaJS.AppendCSV( const pCSV : String ) ;
var
 lStringList     : tStringList     ;
 lFields         : tStringList     ;
 lJS             : tJS             ;
 Contador        : Integer         ;
 lCursor         : Integer         ;
 lStr            : String          ;
 lPos            : Integer         ;
 lFieldValue     : String          ;
 lAspas          : Boolean         ;
 lPropList       : pPropList       ;
 lPropList2      : TPropList       ;
 lCount          : Integer         ;
 lIndex          : Integer         ;
 lTypeInfo       : pTypeInfo       ;
 lFormatSettings : tFormatSettings ;
 
 function IndexOfField( const pStr : String ): Integer ;
 var
  I : Integer ;
 begin
 
  I      := 0 ;
  Result := -1 ;
 
  while ( I <= lCount - 1 ) and ( Result = -1 ) do
  begin
  
   if LowerCase( lPropList[ I ].Name ) = LowerCase( pStr ) then
    Result := I ;
   
   Inc( I ) ;
   
  end ;
 
 end ;
 
begin

 lFormatSettings.DecimalSeparator  := '.' ;
 lFormatSettings.ThousandSeparator := ',' ;

 lStringList      := tStringList.Create ;
 lStringList.Text := pCSV               ;

 if lStringList.Count <> 0 then
 begin

  lCount := GetPropList( JSClass.ClassInfo,
                         lPropList ) ;
                             
  lFields := tStringList.Create ;

  BuildStringListFromString( lFields, lStringList[ 0 ] ) ;

  for Contador := 0 to lFields.Count - 1 do
  begin

   if ( Copy( lFields[ Contador ], 1, 1 ) = '"' ) and
      ( Copy( lFields[ Contador ], Length( lFields[ Contador ] ), 1 ) = '"' ) then
   begin

    lStr := Copy( lFields[ Contador ], 2, Length( lFields[ Contador ] ) - 2 ) ;
    lFields[ Contador ]    := lStr ;

   end
   else
    lStr := lFields[ Contador ] ;

   lIndex                 := IndexOfField( lStr ) ;

   if lIndex <> -1 then
    lPropList2[ Contador ] := lPropList[ lIndex ]
   else
    lPropList2[ Contador ] := 0 ;

  end ;

  for Contador := 1 to lStringList.Count - 1 do
  begin

   lStr    := lStringList[ Contador ] ;

   if lStr <> '' then
   begin

    lJS     := Add as tJS ;
    lCursor := 0 ;

    while lStr <> '' do
    begin

     lAspas := False ;

     if Copy( lStr, 1, 1 ) = '"' then
     begin

      lStr   := Copy( lStr, 2, Length( lStr ) - 1 ) ;
      lPos   := Pos( '"', lStr ) ;
      lAspas := True ;

     end
     else
      lPos    := Pos( ';', lStr ) ;

     if lPos <> 0 then
     begin

      lFieldValue := Copy( lStr, 1, lPos - 1 ) ;
      lStr        := Copy( lStr, lPos + Iif( lAspas, 2, 1 ), Length( lStr ) ) ;

     end
     else
     begin
      lFieldValue := lStr ;
      lStr        := ''   ;
     end ;

     try

      if NativeInt( lPropList2[ lCursor ] ) <> 0 then
      begin

       if lPropList2[ lCursor ].SetProc <> nil then
       begin

        lTypeInfo := lPropList2[ lCursor ].PropType^ ;

        if lTypeInfo.Name = 'TDateTime' then
         SetPropValue( lJS, lFields[ lCursor ], StrToDateTime( lFieldValue ) )
        else
        if lTypeInfo.Kind = tkFloat then
         SetPropValue( lJS, lFields[ lCursor ], StrToFloat( lFieldValue, lFormatSettings ) )
        else
         SetPropValue( lJS, lFields[ lCursor ], lFieldValue ) ;

       end
       else
       { TODO -oEmerson -cVerificação :
 Verificar questao de ordem das colunas
 (deveria continar funcionando) }
       if ( LowerCase( lPropList2[ lCursor ].Name ) = 'id' ) and
          ( LowerCase( lFields[ lCursor ] ) = 'id' ) then
        lJS.SetID( StrToInt( lFieldValue ) );

      end ;

     except

      on e: exception do
       raise Exception.Create( e.Message + ' - ' + lFields[ lCursor ] + ':' + lFieldValue ) ;

     end;

     Inc( lCursor ) ;

    end ;

   end ;

  end ;

  FreeMem( lPropList ) ;

  lFields.Free ;

 end ;

 lStringList.Free ;

end;

procedure tConfig.SetThreadSafe( const pThreadSafe : Boolean ) ;
begin

 vThreadSafe := pThreadSafe ;

 if vThreadSafe then
  InitializeCriticalSection( vOwner.vCriticalSection ) ;

end;

constructor tJS.CreateFromFile( const pFileName : String ) ;
begin
 CreateFromFile( nil, pFileName ) ;
end ;

constructor tJS.CreateFromText( const pText : String ) ;
begin
 CreateFromText( nil, pText ) ;
end ;

{ CommentAttribute }

constructor CommentAttribute.Create(const pComment: String);
begin
 vComment := pComment ;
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

