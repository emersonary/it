unit ucDBIniFile;

interface

uses
 ucModelBase,
 SysUtils,
 Classes,
 FireDAC.Comp.Client ;

type

 tSeconds = Integer ;

 tNumeroIndexes = 0..5 ;

 tKey = class( tJS )
 private
  vKey   : String  ;
  vValue : Variant ;
 published
  property Key   : String  read vKey   write vKey   ;
  property Value : Variant read vValue write vValue ;
 end ;

 tListaKey = class( tListaJS )
 private
  function IndexOfKey( const pKey : String ): Integer ;
 public
  class function JSClass : tJSClass ; override ;
  function ByKey( const pKey      : String          ;
                  const pCreating : Boolean = False ): tKey ;
 end ;

 tSession = class( tListaKey )
 private
  vSession : String    ;
  vLoadTS  : tDateTime ;
 published
  property Session : String read vSession write vSession ;
 end ;

 tListaSession = class( tListaJS )
 private
  function IndexOfSession( const pSession : String ): Integer ;
 public
  class function JSClass : tJSClass ; override ;
  function BySession( const pSession  : String          ;
                      const pCreating : Boolean = False ): tSession ;
 end ;

 TCustomIniFile = class
 private
  vFieldName_IniFileName : string ;
  vFieldName_Session     : string ;
  vFieldName_Key         : string ;
  vFieldName_Value       : string ;
 protected
  vListaSession      : tListaSession          ;
  vQuery             : tFDQuery               ;
  vIndex             : array[1..5] of Integer ;
  vFieldName         : array[1..5] of String  ;
  vNumeroIndexes     : tNumeroIndexes         ;
  vIniFileName       : String                 ;
  vIniFileTableName  : String                 ;
  vIDSite            : Integer                ;
  vCacheDuration     : tSeconds               ;

  { Private declarations }

  {procedure}
  procedure WriteQueryValor( Const pSession : String ;
                             const pKey     : tKey   ) ;

  procedure AddWhereClause ( Const pSql                     : tStrings );
  procedure AddInsertFields( Const pSql                     : tStrings );
  procedure AddInsertValues( Const pSql                     : tStrings );
  procedure SetIndex       ( Const pIndex, pValue           : Integer );

  {functions}
  function WriteToStringListAsVariant( const pSession : String  ;
                                       const pChave   : String  ;
                                       const pValue   : Variant ;
                                       var   pKey     : tKey    ) : Boolean ;
  function ReadChaveFromSession      ( Const pSession, pKey : String ) : tKey     ;
  function LoadSessionFromDataBase   ( const pSession : tSession ): Boolean  ;
  function ReadSession               ( const pSession : String   ): tSession ;
  procedure WriteVariant             ( const pSession, pKey   : String  ;
                                       const pValue           : Variant ) ;
  procedure SetIniFileName( const pIniFileName : String ) ;
 public
  { Public declarations }

  constructor Create( const pIDSite           : Integer  ;
                      const pQuery            : tFDQuery ;
                      Const pIniFileTableName : String   ) ;

  destructor Destroy ; override ;

  property IniFileName : String read vIniFileName write SetIniFileName ;

  { Procedures }
  procedure WriteBool   ( const pSession, pKey   : String  ;
                          const pValue           : Boolean ) ;
  procedure WriteInteger( const pSession, pKey   : String  ;
                          const pValue           : Integer ) ;
  procedure WriteString ( const pSession, pKey   : String  ;
                          const pValue           : String  ) ;
  { Functions }
  function ReadBool   ( const pSession, pKey : String  ;
                        const pValueIfNull   : Boolean ): Boolean ;
  function ReadInteger( const pSession, pKey : String  ;
                        const pValueIfNull   : Integer ): Integer ;
  function ReadString ( const pSession, pKey : String  ;
                        const pValueIfNull   : String  ): String  ;
 end;

 tDBIniFile = class( tCustomIniFile )
 public
  {procedures }
  constructor Create( const pIDSite      : Integer  ;
                      const pQuery       : tFDQuery ;
                      const pIniFileName : string   ) ;
 end ;

 tMultiIndexIniFile = class( tCustomIniFile )
 public
  {Procedures}
  constructor Create( const pIDSite           : Integer     ;
                      const pQuery            : tFDQuery    ;
                      const pIniFileTableName : String      ;
                      const pIniFileName      : String = '' ;
                      const pFieldName1       : String = '' ;
                      const pFieldName2       : String = '' ;
                      const pFieldName3       : String = '' ;
                      const pFieldName4       : String = '' ;
                      const pFieldName5       : String = '' ) ;

 end ;

 tUserIniFile = class( tMultiIndexIniFile )
 protected
  {procedures}
  procedure SetIDUser( const pIDUser : Integer ) ;

  {functions}
  function GetIDUser : Integer ;

 public

  {procedures}
  constructor Create( const pIDSite           : Integer  ;
                      const pQuery            : tFDQuery ;
                      Const pIniFileTableName : String   ) ;

  property IDUser : Integer read GetIDUser write SetIDUser ;

 end ;

 tPerfilIniFile = class( tMultiIndexIniFile )
 protected
  {procedures}
  procedure SetIDPerfil( Const pIDPerfil : Integer ) ;

  {functions}
  function GetIDPerfil : Integer ;

 public

  {procedures}
  constructor Create( const pIDSite           : Integer  ;
                      const pQuery            : tFDQuery ;
                      Const pIniFileTableName : String   ) ;

  {properties}
  property IDPerfil : Integer read GetIDPerfil write SetIDPerfil;
 end;

implementation

{ tListaKey }

class function tListaKey.JSClass: tJSClass;
begin
 Result := tKey ;
end ;

{ tListaSession }

function tListaKey.ByKey( const pKey      : String          ;
                          const pCreating : Boolean = False ): tKey ;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfKey( pKey ) ;

 if lIndex <> -1 then
  Result := Items[ lIndex ] as tKey
 else
 begin

  if pCreating then
  begin

   Result     := Add as tKey ;
   Result.Key := AnsiLowerCase( pKey ) ;

  end
  else
   Result := nil ;

 end ;

end ;

function tListaKey.IndexOfKey( const pKey : String ): Integer ;
var
 Contador : Integer ;
begin

 Contador := 0  ;
 Result   := -1 ;

 while ( Contador <= Count - 1 ) and ( Result = -1 ) do
 begin

  if AnsiLowerCase( ( Items[ Contador ] as tKey ).Key ) = AnsiLowerCase( pKey ) then
   Result := Contador ;

  Inc( Contador ) ;

 end ;

end ;

function tListaSession.BySession( const pSession  : String          ;
                                  const pCreating : Boolean = False ): tSession ;
var
 lIndex : Integer ;
begin

 lIndex := IndexOfSession( pSession ) ;


 if lIndex <> -1 then
  Result := Items[ lIndex ] as tSession
 else
 begin

  if pCreating then
  begin

   Result         := Add as tSession ;
   Result.Session := AnsiLowerCase( pSession ) ;

  end
  else
   Result := nil ;

 end ;

end;

function tListaSession.IndexOfSession(const pSession: String): Integer;
var
 Contador : Integer ;
begin

 Contador := 0  ;
 Result   := -1 ;

 while ( Result = -1 ) and ( Contador <= Count - 1 ) do
 begin

  if AnsiLowerCase( ( Items[ Contador ] as tSession ).Session ) = AnsiLowerCase( pSession ) then
   Result := Contador ;

  Inc( Contador ) ;

 end ;

end;

class function tListaSession.JSClass: tJSClass;
begin
 Result := tSession ;
end;

procedure TCustomIniFile.WriteQueryValor( Const pSession : String ;
                                          const pKey     : tKey   ) ;
begin

 if vIniFileName <> '' then
 begin

  with vQuery do
  begin

   Sql.Clear ;
   Sql.Add( 'Select ' + vFieldName_Key    ) ;
   sql.Add( ', '      + vFieldName_Value       + ' from ' + vIniFileTableName );
   Sql.Add('where '   + vFieldName_IniFileName + ' = ' + QuotedStr( AnsiLowerCase( vIniFileName ) ) +
            ' and '   + vFieldName_Session     + ' = ' + QuotedStr( AnsiLowerCase( pSession     ) ) +
            ' and '   + vFieldName_Key         + ' = ' + QuotedStr( AnsiLowerCase( pKey.Key )     ) ) ;

   if vIDSite > 0 then
    Sql.Add(' and id_Site = ' + IntToStr( vIDSite ) ) ;

   AddWhereClause( Sql ) ;

   try
    Open;
   except
    on e: exception do
    begin
     raise e ;
    end ;
   end ;

   if Active then
   begin

    if IsEmpty then
    begin

     Sql.Clear;
     Sql.Add('Insert into ' + vIniFileTableName );
     sql.add( '( ' );

     Sql.Add(        vFieldName_IniFileName ) ;

     if vIDSite > 0 then
      Sql.Add( ', ' + 'id_Site'     ) ;

     Sql.Add( ', ' + vFieldName_Session ) ;
     Sql.Add( ', ' + vFieldName_Key     ) ;
     Sql.Add( ', ' + vFieldName_Value   ) ;

     AddInsertFields(Sql);

     sql.Add( ' ) ' );

     Sql.Add( 'values (' );
     Sql.Add(       QuotedStr( vIniFileName ) ) ;

     if vIDSite > 0 then
      Sql.Add( ',' + IntToStr( vIDSite       ) ) ;

     Sql.Add( ',' + QuotedStr( pSession     ) ) ;
     Sql.Add( ',' + QuotedStr( pKey.Key     ) ) ;
     Sql.Add( ',' + QuotedStr( pKey.Value   ) ) ;

     AddInsertValues(Sql);

     sql.Add( ' ) ' );

     try
      ExecSql;
     except
      on e: exception do
      begin
       raise e ;
      end;
     end;

    end
    else
    begin

     Sql.Clear;
     Sql.Add('UpDate '           + vIniFileTableName );
     Sql.Add('set  ' + vFieldName_Value + ' = ' + QuotedStr( pKey.Value ) );


     Sql.Add('where ' + vFieldName_IniFileName + ' = ' + QuotedStr( AnsiLowerCase( vIniFileName ) ) ) ;
     Sql.Add(' and  ' + vFieldName_Session     + ' = ' + QuotedStr( AnsiLowerCase( pSession     ) ) ) ;
     Sql.Add(' and  ' + vFieldName_Key         + ' = ' + QuotedStr( AnsiLowerCase( pKey.Key     ) ) ) ;

     if vIDSite > 0 then
      Sql.Add(' and id_Site = ' + IntToStr( vIDSite ) );

     AddWhereClause( Sql ) ;

     try
      ExecSql;
     except
      on e: exception do
      begin
       raise e ;
      end;
     end;

    end ;

   end ;

  end ;

 end
 else
  raise Exception.Create( 'Tabela IniFile não definida' );

end;

procedure TCustomIniFile.AddWhereClause( Const pSql : tStrings);
var
 Contador : Byte;
begin

 for Contador := 1 to vNumeroIndexes do
  pSql.Add('and ' + vFieldName[ Contador ] + '=' + IntToStr( vIndex[ Contador] ) ) ;

end;

procedure TCustomIniFile.AddInsertFields( Const pSql : tStrings );
var
 Contador : Byte;
begin

 for Contador := 1 to vNumeroIndexes do
  pSql.Add( ', ' + vFieldName[ Contador] ) ;

end ;

procedure TCustomIniFile.AddInsertValues( Const pSql : tStrings );
var
 Contador : Byte;
begin

 for Contador := 1 to vNumeroIndexes do
  pSql.Add( ', ' + IntToStr( vIndex[ Contador] ) ) ;

end;

procedure TCustomIniFile.SetIndex( Const pIndex, pValue : Integer);
begin
 vIndex[ pIndex ] := pValue ;
end;

function tCustomIniFile.WriteToStringListAsVariant( const pSession : String  ;
                                                    const pChave   : String  ;
                                                    const pValue   : Variant ;
                                                    var   pKey     : tKey    ) : Boolean ;
var
 lIndex : Integer;
begin

 pKey := vListaSession.BySession( pSession, True ).ByKey( pChave, True ) ;

 with pKey do
 begin
  Key   := AnsiLowerCase( pChave ) ;
  Value := pValue  ;
 end ;

 Result := True ;

end ;

function tCustomIniFile.ReadChaveFromSession( Const pSession, pKey : String ): tKey ;
begin

 Result := ReadSession( pSession ).ByKey( pKey ) ;

end ;

function tCustomIniFile.LoadSessionFromDataBase( const pSession : tSession ): Boolean ;
begin

 Result := False ;

 if vIniFileName <> '' then
 begin

  Result := True ;

  with vQuery do
  begin

   Sql.Clear;
   Sql.Add('Select ' + vFieldName_Key  + ',' );
   sql.Add(            vFieldName_Value  + ' from ' + vIniFileTableName );
   Sql.Add('where  ' + vFieldName_IniFileName  + '= ' + QuotedStr( AnsiLowerCase( vIniFileName ) ) +
            ' and  ' + vFieldName_Session + '= ' + QuotedStr( AnsiLowerCase( pSession.Session ) ) );

   if vIDSite > 0 then
    Sql.Add(' and id_Site = ' + IntToStr( vIDSite ) );

   AddWhereClause( Sql ) ;

   try
    Open;
   except
    on e: exception do
    begin
     raise e ;
    end;
   end;

   if Active then
   begin

    pSession.Clear ;

    while not eof do
    begin

     with pSession.Add as tKey do
     begin

      Key   := AnsiLowerCase( FieldByName( vFieldName_Key ).AsString ) ;
      Value := FieldByName( vFieldName_Value ).AsVariant               ;

     end ;

     Next ;

    end ;

    pSession.vLoadTS := Now  ;
    Result           := True ;

    Close ;

   end;
  end;

 end
 else
 begin
   raise Exception.Create( 'Tabela IniFile não definida' );

   Result := False;
 end;

end ;

function tCustomIniFile.ReadSession( const pSession : String ): tSession ;
begin

 Result := vListaSession.BySession( pSession, True ) ;

 if Now - Result.vLoadTS > vCacheDuration / 60 / 24 then
  LoadSessionFromDataBase( Result ) ;

end ;

destructor TCustomIniFile.Destroy ;
begin

 vListaSession.Free ;
 vQuery.Free        ;

end ;

constructor TCustomIniFile.Create( const pIDSite           : Integer  ;
                                   const pQuery            : tFDQuery ;
                                   const pIniFileTableName : String   ) ;
var
 Contador : Byte ;
begin

 vListaSession          := tListaSession.Create ;

 vIDSite                := pIDSite           ;

 vFieldName_IniFileName := 'str_IniFileName' ;
 vFieldName_Session     := 'str_Session'     ;
 vFieldName_Key         := 'str_Key'         ;
 vFieldName_Value       := 'str_Value'       ;

 vIniFileTableName      := pIniFileTableName ;
 vQuery                 := pQuery            ;

 for Contador := 1 to 5 do
 begin
  vIndex     [ Contador ] := -1 ;
  vFieldName [ Contador ] := '' ;
 end;

 vNumeroIndexes := 0 ;

end;

procedure TCustomIniFile.SetIniFileName( const pIniFileName : String );
begin

 vIniFileName := AnsiLowerCase( ChangeFileExt( pIniFileName, '' ) ) ;
 vListaSession.Clear ;

end ;

procedure TCustomIniFile.WriteVariant( const pSession, pKey : String  ;
                                       const pValue         : Variant ) ;
var
 lKey : tKey ;
begin

 if vIniFileName <> '' then
 begin

//  lKey := ReadSession( pSession ).ByKey( pKey, True ) ;

  if WriteToStringListAsVariant( pSession, pKey, pValue, lKey ) then
    WriteQueryValor( pSession, lKey ) ;
 end
 else
  raise Exception.Create( 'Tabela IniFile não definida' );

end;

procedure TCustomIniFile.WriteBool( const pSession, pKey : String  ;
                                    const pValue         : Boolean ) ;
begin

 WriteVariant( pSession, pKey, pValue ) ;

end;

procedure TCustomIniFile.WriteInteger( const pSession, pKey : String  ;
                                       const pValue         : Integer ) ;
begin

 WriteVariant( pSession, pKey, pValue ) ;

end;

procedure TCustomIniFile.WriteString( const pSession, pKey : String ;
                                      const pValue         : String ) ;
begin

 WriteVariant( pSession, pKey, pValue ) ;

end;

function TCustomIniFile.ReadBool( const pSession, pKey : String  ;
                                  const pValueIfNull   : Boolean ): Boolean ;
var
 lKey : tKey ;
begin

 lKey := ReadSession( pSession ).ByKey( pKey ) ;

 if lKey <> Nil then
  Result := lKey.Value
 else
  Result := pValueIfNull ;

end ;

function TCustomIniFile.ReadInteger( const pSession, pKey : String  ;
                                     const pValueIfNull   : Integer ): Integer ;
var
 lKey : tKey ;
begin

 lKey := ReadSession( pSession ).ByKey( pKey ) ;

 if lKey <> Nil then
  Result := lKey.Value
 else
  Result := pValueIfNull ;

end ;

function TCustomIniFile.ReadString( const pSession, pKey : String  ;
                                    const pValueIfNull   : String  ): String ;
var
 lKey : tKey ;
begin

 lKey := ReadSession( pSession ).ByKey( pKey ) ;

 if lKey <> Nil then
  Result := lKey.Value
 else
  Result := pValueIfNull ;

end ;

{ tDBIniFile }

constructor tDBIniFile.Create ( const pIDSite      : Integer  ;
                                const pQuery       : tFDQuery ;
                                const pIniFileName : string   ) ;
begin

  inherited Create( pIDSite,
                    pQuery,
                    'TBL_INIFILE' ) ;

  IniFileName := pIniFileName ;

end ;

constructor tMultiIndexIniFile.Create( const pIDSite           : Integer     ;
                                       const pQuery            : tFDQuery    ;
                                       const pIniFileTableName : String      ;
                                       const pIniFileName      : String = '' ;
                                       const pFieldName1       : String = '' ;
                                       const pFieldName2       : String = '' ;
                                       const pFieldName3       : String = '' ;
                                       const pFieldName4       : String = '' ;
                                       const pFieldName5       : String = '' ) ;
begin

 inherited Create( pIDSIte,
                   pQuery,
                   pIniFileTableName ) ;

 if pIniFileName <> '' then
  IniFileName := pIniFileName ;

 if pFieldName1 <> '' then
 begin

  Inc( vNumeroIndexes ) ;
  vFieldName[ vNumeroIndexes ] := pFieldName1 ;

  if pFieldName2 <> '' then
  begin

   Inc( vNumeroIndexes ) ;
   vFieldName[ vNumeroIndexes ] := pFieldName2 ;

   if pFieldName3 <>' ' then
   begin

    Inc( vNumeroIndexes ) ;
    vFieldName[ vNumeroIndexes ] := pFieldName3 ;

    if pFieldName4 <> '' then
    begin

     Inc( vNumeroIndexes ) ;
     vFieldName[ vNumeroIndexes ] := pFieldName4 ;

     if pFieldName5 <> '' then
     begin

      Inc( vNumeroIndexes ) ;
      vFieldName[ vNumeroIndexes ] := pFieldName5 ;

     end ;

    end ;

   end ;

  end ;

 end ;

end ;

function tUserIniFile.GetIDUser : Integer ;
begin
 Result := vIndex[ 1 ] ;
end;

procedure tUserIniFile.SetIDUser( Const pIDUser : Integer ) ;
begin
 SetIndex( 1, pIDUser ) ;
end;

constructor tUserIniFile.Create( const pIDSite           : Integer  ;
                                 const pQuery            : tFDQuery ;
                                 Const pIniFileTableName : String   ) ;
begin

 inherited Create( pIDSite,
                   pQuery,
                   pIniFileTableName,
                   'user',
                   'id_User ' ) ;
end ;

constructor tPerfilIniFile.Create( const pIDSite            : Integer  ;
                                   const pQuery             : tFDQuery ;
                                   const pIniFileTableName  : String   ) ;
begin

 inherited Create( pIDSite,
                   pQuery,
                   pIniFileTableName,
                   'perfil',
                   'id_File' ) ;

end ;

function tPerfilIniFile.GetIDPerfil : Integer;
begin

 Result := vIndex[ 1 ] ;

end;

procedure tPerfilIniFile.SetIDPerfil( const pIDPerfil : Integer ) ;
begin

 SetIndex( 1, pIDPerfil ) ;

end;

end.
