unit utstIT;

interface

uses
  FastMM4,
  ucAux,
  Classes,
  SysUtils,
  DUnitX.TestFramework,
  ucModelIT ;

type
  [TestFixture]
  tTestIT = class
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
  public
    [Test]
    procedure Test_IT_Creation          ;
    [Test]
    procedure Test_IT_JsonBinded        ;
    [Test]
    procedure Test_IT_Lock              ;
    [Test]
    procedure Test_IT_Resset            ;
  public
    [Test]
    procedure Test_ListIT_Oper          ;
  public
    [Test]
    procedure Test_ListITID_Oper        ;
    [Test]
    procedure Test_ListITID_Inc         ;
    [Test]
    procedure Test_ListITID_Delete      ;
    [Test]
    procedure Test_ListITID_Index       ;
    [Test]
    procedure Test_ListITID_Duplicate   ;
    [Test]
    procedure Test_IsEqual              ;
    [Test]
    procedure Test_JsonHandling         ;
    //[Test]
    //procedure Test_Json_DateTimeFormat  ;
    //[Test]
    //procedure Test_IDS_DateTimeFormat   ;
  private
    procedure TestITRessetInteger       ;
    procedure TestITRessetChar          ;
    procedure TestITRessetInt64         ;
    procedure TestITRessetEnum          ;
    procedure TestITRessetBool          ;
    procedure TestITRessetString        ;
    procedure TestITRessetByte          ;
    procedure TestITRessetCustomClass   ;
  private
    procedure TestListITIDIncInteger ;
    procedure TestListITIDIncInt64   ;
    procedure TestListITIDIncChar    ;
    procedure TestListITIDIncByte    ;
    procedure TestListITIDIncEnum    ;
    procedure TestListITIDIncBool    ;
    procedure TestListITIDIncString  ;
  private
    procedure LogSubMethod( const pSubMethod : String ) ;
    function EncodeDecodeJson( const pIT : tIT ): Boolean ;
  public

  end;

implementation

type

 tEnumExample = ( eeOne, eeTwo, eeThree ) ;
 tITIDEnum   = tITID<tEnumExample> ;

 tListITIDExampleInteger = tListITID<Integer,tITID<Integer>>           ;
 tListITIDExampleInt64   = tListITID<Int64,tITID<Int64>>               ;
 tListITIDExampleChar    = tListITID<Char,tITID<Char>>                 ;
 tListITIDExampleByte    = tListITID<Byte,tITID<Byte>>                 ;
 tListITIDExampleBoolean = tListITID<Boolean,tITID<Boolean>>           ;
 tListITIDExampleEnum    = tListITID<tEnumExample,tITID<tEnumExample>> ;
 tListITIDExampleString  = tListITID<String,tITID<String>>             ;

 tNestedIT = class( tIT )
 private
  vTesteInt    : Integer ;
  vTesteString : String  ;
 public
  procedure Init ; override ;
 published
  property TesteInt    : Integer read vTesteInt    write vTesteInt    ;
  property TesteString : String  read vTesteString write vTesteString ;
 end ;

 tITCustomClass = class( tIT )
 private
  vChar       : Char         ;
  vEnum       : tEnumExample ;
  vString     : String       ;
  vDateTime   : tDateTime    ;
  vBool       : Boolean      ;
  vInt        : Integer      ;
  vInt64      : Int64        ;
  vByte2      : Byte         ;
  vDouble     : Double       ;
  vNestedIT   : tNestedIT    ;
  vStringList : tStringList  ;
 public
  constructor Create( const pOwner : tIT = nil ) ; override ;
  destructor Destroy ; override ;
 published
  property PropChar     : Char         read vChar        write vChar       ;
  property PropEnum     : tEnumExample read vEnum        write vEnum       ;
  property PropString   : String       read vString      write vString     ;
  property PropDateTime : tDateTime    read vDateTime    write vDateTime   ;
  property PropBool     : Boolean      read vBool        write vBool       ;
  property PropInt      : Integer      read vInt         write vInt        ;
  property PropInt64    : Int64        read vInt64       write vInt64      ;
  property PropByte2    : Byte         read vByte2       write vByte2      ;
  property PropDouble   : Double       read vDouble      write vDouble     ;
  property NestedIT     : tNestedIT    read vNestedIT    write vNestedIT   ;
  property StringList   : tStringList  read vStringList  write vStringList ;
 end ;

 tListITCustomClass = tListIT<tITCustomClass> ;

 tITIDCustomClass = class( tITID<Int64> )
 private
  vChar       : Char         ;
  vEnum       : tEnumExample ;
  vString     : String       ;
  vDateTime   : tDateTime    ;
  vBool       : Boolean      ;
  vInt        : Integer      ;
  vInt64      : Int64        ;
  vByte2      : Byte         ;
  vDouble     : Double       ;
  vNestedIT   : tNestedIT    ;
  vStringList : tStringList  ;
 public
  procedure Init ; override ;
  constructor Create( const pOwner : tIT = nil ) ; override ;
  destructor Destroy ; override ;
 published
  property PropChar     : Char         read vChar        write vChar       ;
  property PropEnum     : tEnumExample read vEnum        write vEnum       ;
  property PropString   : String       read vString      write vString     ;
  property PropDateTime : tDateTime    read vDateTime    write vDateTime   ;
  property PropBool     : Boolean      read vBool        write vBool       ;
  property PropInt      : Integer      read vInt         write vInt        ;
  property PropInt64    : Int64        read vInt64       write vInt64      ;
  property PropByte2    : Byte         read vByte2       write vByte2      ;
  property PropDouble   : Double       read vDouble      write vDouble     ;
  property NestedIT     : tNestedIT    read vNestedIT    write vNestedIT   ;
  property StringList   : tStringList  read vStringList  write vStringList ;
 end ;

 tListITIDCustomClass = class( tListITID<Int64,tITIDCustomClass> )
 private
  vInt    : Integer ;
  vInt64  : Int64   ;
  vString : String  ;
 published
  property prp_Int    : Integer read vInt    write vInt    ;
  property prp_Int64  : Int64   read vInt64  write vInt64  ;
  property prp_String : String  read vString write vString ;
 end ;



procedure tTestIT.Setup;
begin


end;

procedure tTestIT.TearDown;
begin

end;

procedure tTestIT.Test_ListITID_Oper ;
var
 lListITIDCustomClass : tListITIDCustomClass ;
 lITIDCustomClass     : tITIDCustomClass     ;
begin

 try

  lListITIDCustomClass := tListITIDCustomClass.Create ;
  lListITIDCustomClass.UniqueName := False ;

  for var Contador := 0 to 9 do
   lListITIDCustomClass.Add ;

  Assert.AreEqual(10,lListITIDCustomClass.Count) ;

  Assert.AreEqual(5,lListITIDCustomClass.IndexOf(lListITIDCustomClass[5])) ;

  for var Contador := 0 to 7 do
   lListITIDCustomClass.Delete( 0 ) ;

  Assert.AreEqual(2,lListITIDCustomClass.Count) ;

  Assert.IsNull( lListITIDCustomClass[ 0 ].Previous ) ;
  lITIDCustomClass := lListITIDCustomClass[ 0 ] ;
  Assert.IsNotNull( lITIDCustomClass ) ;
  lITIDCustomClass := lITIDCustomClass.Next as tITIDCustomClass;
  Assert.IsNotNull( lITIDCustomClass ) ;
  lITIDCustomClass := lITIDCustomClass.Next as tITIDCustomClass ;
  Assert.IsNull( lITIDCustomClass ) ;

  lListITIDCustomClass.Delete(0) ;
  Assert.AreEqual(1,lListITIDCustomClass.Count) ;
  Assert.IsNull( lListITIDCustomClass[ 0 ].Previous ) ;
  Assert.IsNull( lListITIDCustomClass[ 0 ].Next ) ;

  lListITIDCustomClass.Clear ;
  Assert.AreEqual(0,lListITIDCustomClass.Count) ;

 finally

  lListITIDCustomClass.Free ;

 end ;

end ;

procedure tTestIT.Test_ListITID_Delete;
begin
 // desenvolver
end;

procedure tTestIT.Test_ListITID_Duplicate;
var
 lListITIDInt : tListITIDExampleInteger ;
begin

 try

  lListITIDInt := tListITIDExampleInteger.Create ;

  lListITIDInt.Add.ID := 1 ;

  Assert.WillRaise( procedure begin lListITIDInt.Add.ID := 1 ; end ) ;

  lListITIDInt.Add.Name := 'EMERSON' ;

  Assert.WillRaise( procedure begin lListITIDInt.Add.Name := 'EMERSON' ; end ) ;

 finally

  lListITIDInt.Free ;

 end;

end;

procedure tTestIT.TestListITIDIncInteger     ;
var
 lListITIDInt : tListITIDExampleInteger ;
begin

 lListITIDInt := tListITIDExampleInteger.Create ;

 try

  lListITIDInt.AutoIncrement := True ;

  for var Contador := 1 to 100 do
   lListITIDInt.Add ;


  for var Contador := 1 to 100 do
   Assert.IsNotNull( lListITIDInt.ByID( Contador ) ) ;

 finally

  lListITIDInt.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncInt64     ;
var
 lListITIDInt : tListITIDExampleInt64 ;
begin

 lListITIDInt := tListITIDExampleInt64.Create ;

 try

  lListITIDInt.AutoIncrement := True ;

  for var Contador := 1 to 100 do
   lListITIDInt.Add ;


  for var Contador := 1 to 100 do
   Assert.IsNotNull( lListITIDInt.ByID( Contador ) ) ;

 finally

  lListITIDInt.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncChar ;
var
 lListITIDChar : tListITIDExampleChar ;
begin

 lListITIDChar := tListITIDExampleChar.Create ;

 try

  lListITIDChar.AutoIncrement := True ;

  for var Contador := 1 to 255 do
   lListITIDChar.Add ;

  Assert.WillRaise( procedure begin lListITIDChar.Add end ) ;

  for var Contador := 1 to 255 do
   Assert.IsNotNull( lListITIDChar.ByID( Chr( Contador ) ) ) ;

 finally

  lListITIDChar.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncByte ;
var
 lListITIDByte : tListITIDExampleByte ;
begin

 lListITIDByte := tListITIDExampleByte.Create ;

 try

  lListITIDByte.AutoIncrement := True ;

  for var Contador := 1 to 255 do
   lListITIDByte.Add ;

  Assert.WillRaise( procedure begin lListITIDByte.Add end ) ;

  for var Contador := 1 to 255 do
   Assert.IsNotNull( lListITIDByte.ByID( Contador ) ) ;

 finally

  lListITIDByte.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncEnum ;
var
 lListITIDEnum : tListITIDExampleEnum ;
begin

 lListITIDEnum := tListITIDExampleEnum.Create ;

 try

  lListITIDEnum.AutoIncrement := True ;

  Assert.WillRaise( procedure begin lListITIDEnum.Add end ) ;

 finally

  lListITIDEnum.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncString ;
var
 lListITIDString : tListITIDExampleString ;
begin

 lListITIDString := tListITIDExampleString.Create ;

 try

  lListITIDString.AutoIncrement := True ;

  Assert.WillRaise( procedure begin lListITIDString.Add end ) ;

 finally

  lListITIDString.Free ;

 end ;

end ;

procedure tTestIT.TestListITIDIncBool ;
var
 lListITIDBool : tListITIDExampleBoolean ;
begin

 lListITIDBool := tListITIDExampleBoolean.Create ;

 try

  lListITIDBool.AutoIncrement := True ;

  Assert.WillRaise( procedure begin lListITIDBool.Add end ) ;

 finally

  lListITIDBool.Free ;

 end ;

end ;

procedure tTestIT.Test_ListITID_Inc;
begin

 TestListITIDIncInteger     ;
 TestListITIDIncInt64       ;
 TestListITIDIncChar        ;
 TestListITIDIncEnum        ;
 (*

 TestListITIDIncBool        ;
 TestListITIDIncString      ;
 TestListITIDIncByte        ;
 { TODO -oEmerson -cImprovment : Should return exceptions }
 *)
end;

function CheckIndex( const pListITIDExample : tListITIDExampleInteger ): Boolean ;
begin

 Result := True ;

 for var Contador := 0 to pListITIDExample.Count - 1 do
 begin

  if Contador <> pListITIDExample[ Contador ].Index then
   Exit( False ) ;

 end ;

end ;

procedure tTestIT.Test_ListITID_Index;
var
 lListITIDInt : tListITIDExampleInteger ;
begin

 try

  lListITIDInt := tListITIDExampleInteger.Create ;

  for var Contador := 1 to 1000 do
   lListITIDInt.Add.ID := Contador ;

  Assert.AreEqual( 1000, lListITIDInt.Count ) ;
  Assert.IsTrue( CheckIndex( lListITIDInt ) ) ;

  Assert.WillNotRaise( lListITIDInt[0].DeleteSelf ) ;

  Assert.IsNull( lListITIDInt.ByID( 1 ) ) ;
  Assert.AreEqual( 999, lListITIDInt.Count ) ;
  Assert.IsTrue( CheckIndex( lListITIDInt ) ) ;

  Assert.IsNotNull( lListITIDInt.ByID( 100 ) ) ;
  lListITIDInt.Delete( 98 ) ;
  Assert.IsNull( lListITIDInt.ByID( 100 ) ) ;

  Assert.AreEqual( 998, lListITIDInt.Count ) ;
  Assert.IsTrue( CheckIndex( lListITIDInt ) ) ;

 finally

  lListITIDInt.Free ;

 end ;

end;

procedure tTestIT.Test_ListIT_Oper;
var
 lListITCustomClass : tListITCustomClass ;
 lITCustomClass     : tITCustomClass     ;
begin

 try

  lListITCustomClass := tListITCustomClass.Create ;

  for var Contador := 0 to 9 do
   lListITCustomClass.Add ;

  Assert.AreEqual(10,lListITCustomClass.Count) ;

  Assert.AreEqual(5,lListITCustomClass.IndexOf(lListITCustomClass[5])) ;

  for var Contador := 0 to 7 do
   lListITCustomClass.Delete( 0 ) ;

  Assert.AreEqual(2,lListITCustomClass.Count) ;

  Assert.IsNull( lListITCustomClass[ 0 ].Previous ) ;
  lITCustomClass := lListITCustomClass[ 0 ] ;
  Assert.IsNotNull( lITCustomClass ) ;
  lITCustomClass := lITCustomClass.Next as tITCustomClass ;
  Assert.IsNotNull( lITCustomClass ) ;
  lITCustomClass := lITCustomClass.Next as tITCustomClass ;
  Assert.IsNull( lITCustomClass ) ;

  lListITCustomClass.Delete(0) ;
  Assert.AreEqual(1,lListITCustomClass.Count) ;
  Assert.IsNull( lListITCustomClass[ 0 ].Previous ) ;
  Assert.IsNull( lListITCustomClass[ 0 ].Next ) ;

  lListITCustomClass.Clear ;
  Assert.AreEqual(0,lListITCustomClass.Count) ;

 finally

  lListITCustomClass.Free ;

 end ;

end ;

procedure tTestIT.Test_IsEqual;
var
 lListITIDCustomClass1,
 lListITIDCustomClass2 : tListITIDCustomClass ;
 lITIDCustomClass      : tITIDCustomClass     ;
 lNow                  : tDateTime            ;
begin

 try

  lListITIDCustomClass1 := tListITIDCustomClass.Create ;
  lListITIDCustomClass2 := tListITIDCustomClass.Create ;

  lITIDCustomClass := lListITIDCustomClass1.Add ;
  lNow             := Now                       ;

  with lITIDCustomClass do
  begin

   PropChar             := 'A'        ;
   PropEnum             := eeOne      ;
   PropString           := 'EMERSON'  ;
   PropDateTime         := lNow       ;
   PropBool             := True       ;
   PropInt              := 1          ;
   PropInt64            := 2          ;
   PropByte2            := 3          ;
   PropDouble           := 11.11      ;
   NestedIT.TesteInt    := 4          ;
   NestedIT.TesteString := 'EMERSON2' ;
   StringList.Text      := 'TESTE STRING LIST' ;

  end;

  lListITIDCustomClass1.prp_Int    := 1 ;
  lListITIDCustomClass1.prp_Int64  := 1 ;
  lListITIDCustomClass1.prp_String := 'EMERSON' ;

  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'Init' ) ;
  lListITIDCustomClass2.Assign( lListITIDCustomClass1 ) ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'Init' ) ;

  lListITIDCustomClass1.prp_Int    := 2 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_Int' ) ;
  lListITIDCustomClass1.prp_Int    := 1 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_Int' ) ;

  lListITIDCustomClass1.prp_Int64  := 2 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_Int64' ) ;
  lListITIDCustomClass1.prp_Int64  := 1 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_Int64' ) ;

  lListITIDCustomClass1.prp_String  := 'DANIELA' ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_String' ) ;
  lListITIDCustomClass1.prp_String  := 'EMERSON' ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'prp_String' ) ;

  lListITIDCustomClass2.Delete( 0 ) ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'Different Length' ) ;
  lListITIDCustomClass2.Assign( lListITIDCustomClass1 ) ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'Different Length' ) ;

  lITIDCustomClass.PropChar := 'B' ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropChar' ) ;
  lITIDCustomClass.PropChar := 'A' ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropChar' ) ;

  lITIDCustomClass.PropEnum := eeTwo ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropEnum' ) ;
  lITIDCustomClass.PropEnum := eeOne ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropEnum' ) ;

  lITIDCustomClass.PropString := 'DANIELA' ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropString' ) ;
  lITIDCustomClass.PropString := 'EMERSON' ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropString' ) ;

  lITIDCustomClass.PropDateTime := Now - 1 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropDateTime' ) ;
  lITIDCustomClass.PropDateTime := lNow ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropDateTime' ) ;

  lITIDCustomClass.PropBool := False ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropBool' ) ;
  lITIDCustomClass.PropBool := True ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropBool' ) ;

  lITIDCustomClass.PropInt := 0 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropInt' ) ;
  lITIDCustomClass.PropInt := 1 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropInt' ) ;

  lITIDCustomClass.PropInt64 := 0 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropInt64' ) ;
  lITIDCustomClass.PropInt64 := 2 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropInt64' ) ;

  lITIDCustomClass.PropByte2 := 0 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropByte' ) ;
  lITIDCustomClass.PropByte2 := 3 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropByte' ) ;

  lITIDCustomClass.PropDouble := 22.22 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropDouble' ) ;
  lITIDCustomClass.PropDouble := 11.11 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'PropDouble' ) ;

  lITIDCustomClass.NestedIT.TesteInt := 0 ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'NestedIT.TesteInt' ) ;
  lITIDCustomClass.NestedIT.TesteInt := 4 ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'NestedIT.TesteInt' ) ;

  lITIDCustomClass.NestedIT.TesteString := 'DANIELA' ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'NestedIT.TesteString' ) ;
  lITIDCustomClass.NestedIT.TesteString := 'EMERSON2' ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'NestedIT.TesteString' ) ;

  lITIDCustomClass.StringList.Text := 'DANIELA' ;
  Assert.IsFalse( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'StringList' ) ;
  lITIDCustomClass.StringList.Text := 'TESTE STRING LIST' ;
  Assert.IsTrue( lListITIDCustomClass1.IsEqual( lListITIDCustomClass2 ), 'StringList' ) ;

 finally

  lListITIDCustomClass2.Free ;
  lListITIDCustomClass1.Free ;

 end ;

end ;

procedure tTestIT.Test_IT_Creation ;
var
 lIT : tIT ;
begin

 try

  lIT := tIT.Create ;
  Assert.IsNotNull(lIT,'Instance is nil') ;
  Assert.IsNull(lIT.Owner,'Instance is not nil') ;
  Assert.AreEqual( lIT.Index, -1, 'Index should be -1') ;

 finally

  lIT.Free ;

 end ;

end;

procedure tTestIT.Test_IT_JsonBinded ;
var
 lIT : tIT ;

begin

 lIT := tIT.Create ;

 try

  Assert.WillNotRaise( procedure
                       begin
                        lIT.JsonText ;
                       end
                     ) ;

 finally

  lIT.Free ;

 end ;

end ;

procedure tTestIT.Test_IT_Lock;
begin
 // Desenvolver
end;

procedure tTestIT.TestITRessetChar;
var
 lITID : tITIDChar ;
begin

 LogSubMethod( 'TestITRessetChar' ) ;

 try
  lITID    := tITIDChar.Create ;
  Assert.AreEqual(#0,lITID.ID, 'TestITRessetChar' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetChar' ) ;
  lITID.ID := 'A' ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual('A',lITID.ID, 'TestITRessetChar') ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetChar') ;
  lITID.Resset ;
  Assert.AreEqual(#0,lITID.ID, 'TestITRessetChar') ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetChar') ;
 finally
  lITID.Free ;
 end;

end;

procedure tTestIT.TestITRessetCustomClass;
var
 lITID : tITIDCustomClass ;
begin

 LogSubMethod( 'TestITRessetCustomClass' ) ;

 try

  lITID := tITIDCustomClass.Create ;

  Assert.AreEqual( Int64(-1)     , lITID.ID,                   'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'EMERSON INIT', lITID.Name,                 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'I'           , lITID.PropChar,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( eeOne         , lITID.PropEnum,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''            , lITID.PropString,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( tDateTime(0)  , lITID.PropDateTime,         'TestITRessetCustomClass' ) ;
  Assert.AreEqual( False         , lITID.PropBool,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 0             , lITID.PropInt,              'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Int64(0)      , lITID.PropInt64,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Byte(0)       , lITID.PropByte2,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Double(0)     , lITID.PropDouble,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'INIT 1'      , lITID.NestedIT.TesteString, 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 1             , lITID.NestedIT.TesteInt,    'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''            , lITID.StringList.Text,      'TestITRessetCustomClass' ) ;

  lITID.ID                   := 1          ;
  lITID.Name                 := 'EMERSON'  ;
  lITID.PropChar             := 'A'        ;
  lITID.PropEnum             := eeTwo      ;
  lITID.PropString           := 'EXAMPLE'  ;
  lITID.PropDateTime         := Date       ;
  lITID.PropBool             := True       ;
  lITID.PropInt              := 2          ;
  lITID.PropInt64            := 3          ;
  lITID.PropByte2            := 4          ;
  lITID.PropDouble           := 22.22      ;
  lITID.NestedIT.TesteInt    := 2          ;
  lITID.NestedIT.TesteString := 'INIT 2'   ;
  lITID.StringList.Text      := 'TESTE STRING LIST' ;

  Assert.AreEqual( Int64(1)            , lITID.ID,                   'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'EMERSON'           , lITID.Name,                 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'A'                 , lITID.PropChar,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( eeTwo               , lITID.PropEnum,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'EXAMPLE'           , lITID.PropString,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( tDateTime(Date)     , lITID.PropDateTime,         'TestITRessetCustomClass' ) ;
  Assert.AreEqual( True                , lITID.PropBool,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 2                   , lITID.PropInt,              'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Int64(3)            , lITID.PropInt64,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Byte(4)             , lITID.PropByte2,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Double(22.22)       , lITID.PropDouble,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'INIT 2'            , lITID.NestedIT.TesteString, 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 2                   , lITID.NestedIT.TesteInt,    'TestITRessetCustomClass' ) ;
  Assert.AreEqual( TrimEnter( 'TESTE STRING LIST' ) , TrimEnter( lITID.StringList.Text ),      'TestITRessetCustomClass' ) ;

  lITID.Resset ;

  Assert.AreEqual( Int64(-1)    , lITID.ID,                   'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''           , lITID.Name,                 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( #0           , lITID.PropChar,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( eeOne        , lITID.PropEnum,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''           , lITID.PropString,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( tDateTime(0) , lITID.PropDateTime,         'TestITRessetCustomClass' ) ;
  Assert.AreEqual( False        , lITID.PropBool,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 0            , lITID.PropInt,              'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Int64(0)     , lITID.PropInt64,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Byte(0)      , lITID.PropByte2,            'TestITRessetCustomClass' ) ;
  Assert.AreEqual( Double(0)    , lITID.PropDouble,           'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''           , lITID.NestedIT.TesteString, 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 0            , lITID.NestedIT.TesteInt,    'TestITRessetCustomClass' ) ;
  Assert.AreEqual( ''           , lITID.StringList.Text,      'TestITRessetCustomClass' ) ;

  lITID.ID           := 1          ;
  lITID.PropChar     := 'I'        ;
  lITID.Name         := 'EMERSON'  ;

  lITID.Init ;

  Assert.AreEqual( Int64(-1)       , lITID.ID,                   'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'EMERSON INIT'  , lITID.Name,                 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'I'             , lITID.PropChar,             'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 'INIT 1'        , lITID.NestedIT.TesteString, 'TestITRessetCustomClass' ) ;
  Assert.AreEqual( 1               , lITID.NestedIT.TesteInt,    'TestITRessetCustomClass' ) ;

 finally

  lITID.Free ;

 end ;

end;

procedure tTestIT.TestITRessetEnum;
var
 lITID : tITIDEnum ;
begin

 LogSubMethod( 'TestITRessetEnum' ) ;

 lITID    := tITIDEnum.Create ;
 Assert.AreEqual(eeOne,lITID.ID, 'TestITRessetEnum' ) ;
 Assert.AreEqual('',lITID.Name, 'TestITRessetEnum' ) ;
 lITID.ID := eeTwo ;
 lITID.Name := 'EMERSON' ;
 Assert.AreEqual(eeTwo,lITID.ID, 'TestITRessetEnum' ) ;
 Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetEnum' ) ;
 lITID.Resset ;
 Assert.AreEqual(eeOne,lITID.ID, 'TestITRessetEnum' ) ;
 Assert.AreEqual('',lITID.Name, 'TestITRessetEnum' ) ;
 lITID.Free ;

end;

procedure tTestIT.LogSubMethod( const pSubMethod : String ) ;
begin
 Log( tLogLevel.Information, pSubMethod ) ;
end ;

procedure tTestIT.TestITRessetInteger ;
var
 lITID : tITIDInt ;
 lInt  : Integer ;
begin

 LogSubMethod( 'TestITRessetInteger' ) ;

 try
  lITID    := tITIDInt.Create ;
  Assert.AreEqual(-1,lITID.ID, 'TestITRessetInteger' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetInteger' ) ;
  lITID.ID := 1 ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual(1,lITID.ID, 'TestITRessetInteger' ) ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetInteger' ) ;
  lITID.Resset ;
  Assert.AreEqual(-1,lITID.ID, 'TestITRessetInteger' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetInteger' ) ;
 finally
  lITID.Free ;
 end;


end;

procedure tTestIT.TestITRessetInt64 ;
var
 lITID : tITIDInt64 ;
begin

 LogSubMethod( 'TestITRessetInt64' ) ;

 try
  lITID    := tITIDInt64.Create ;
  Assert.AreEqual(Int64( -1 ),lITID.ID, 'TestITRessetInt64' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetInt64' ) ;
  lITID.ID := 1 ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual( Int64( 1 ) ,lITID.ID, 'TestITRessetInt64' ) ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetInt64' ) ;
  lITID.Resset ;
  Assert.AreEqual( Int64( -1 ),lITID.ID, 'TestITRessetInt64' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetInt64' ) ;
 finally
  lITID.Free ;
 end ;

end;

procedure tTestIT.TestITRessetBool ;
var
 lITID : tITIDBool ;
begin

 LogSubMethod( 'TestITRessetBool' ) ;

 try
  lITID    := tITIDBool.Create ;
  Assert.AreEqual(false,lITID.ID, 'TestITRessetBool' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetBool' ) ;
  lITID.ID := true ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual( true,lITID.ID, 'TestITRessetBool' ) ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetBool' ) ;
  lITID.Resset ;
  Assert.AreEqual( false,lITID.ID, 'TestITRessetBool' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetBool' ) ;
 finally
  lITID.Free ;
 end;

end;

procedure tTestIT.TestITRessetString ;
var
 lITID : tITIDString ;
begin

 LogSubMethod( 'TestITRessetString' ) ;

 try ;
  lITID    := tITIDString.Create ;
  Assert.AreEqual('',lITID.ID, 'TestITRessetString' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetString' ) ;
  lITID.ID := 'ID1' ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual( 'ID1',lITID.ID, 'TestITRessetString' ) ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetString' ) ;
  lITID.Resset ;
  Assert.AreEqual( '',lITID.ID, 'TestITRessetString' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetString' ) ;
 finally
  lITID.Free ;
 end ;

end;

procedure tTestIT.TestITRessetByte ;
var
 lITID : tITIDByte ;
begin

 LogSubMethod( 'TestITRessetByte' ) ;

 try
 lITID    := tITIDByte.Create ;
  Assert.AreEqual(Byte(-1),lITID.ID, 'TestITRessetByte' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetByte' ) ;
  lITID.ID := 1 ;
  lITID.Name := 'EMERSON' ;
  Assert.AreEqual( Byte(1),lITID.ID, 'TestITRessetByte' ) ;
  Assert.AreEqual('EMERSON',lITID.Name, 'TestITRessetByte' ) ;
  lITID.Resset ;
  Assert.AreEqual( Byte(-1),lITID.ID, 'TestITRessetByte' ) ;
  Assert.AreEqual('',lITID.Name, 'TestITRessetByte' ) ;
 finally
  lITID.Free ;
 end;

end;

procedure tTestIT.Test_IT_Resset;
begin

 TestITRessetInteger     ;
 TestITRessetInt64       ;
 TestITRessetChar        ;
 TestITRessetEnum        ;
 TestITRessetBool        ;
 TestITRessetString      ;
 TestITRessetByte        ;
 TestITRessetCustomClass ;

end;


function tTestIT.EncodeDecodeJson( const pIT : tIT ): Boolean ;
var
 lIT   : tIT    ;
 lText : String ;
begin

 try

  lIT          := pIT.ITClass.Create as tIT ;
  lText        := pIT.JsonText ;
  lIT.JsonText := lText ;
  Result       := pIT.IsEqual( lIT ) ;
 finally

  lIT.Free ;

 end;

end ;

procedure tTestIT.Test_JsonHandling;
var
 lListITIDCustomClass1 : tListITIDCustomClass ;
 lITIDCustomClass      : tITIDCustomClass     ;
 lNow                  : tDateTime            ;
begin

 try

  lListITIDCustomClass1 := tListITIDCustomClass.Create ;

  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ), 'Init' ) ;

  lITIDCustomClass := lListITIDCustomClass1.Add ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ), 'Init' ) ;

  lNow             := Now                       ;

  with lITIDCustomClass do
  begin

   PropChar             := 'A'        ;
   PropEnum             := eeOne      ;
   PropString           := 'EMERSON'  ;
   PropDateTime         := lNow       ;
   PropBool             := True       ;
   PropInt              := 1          ;
   PropInt64            := 2          ;
   PropByte2            := 3          ;
   PropDouble           := 11.11      ;
   NestedIT.TesteInt    := 4          ;
   NestedIT.TesteString := 'EMERSON2' ;
   StringList.Text      := 'TESTE STRING LIST' ;

  end;

  lListITIDCustomClass1.prp_Int    := 1 ;
  lListITIDCustomClass1.prp_Int64  := 1 ;
  lListITIDCustomClass1.prp_String := 'EMERSON' ;

  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ), 'Init' ) ;

  lListITIDCustomClass1.prp_Int    := 2 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ), 'prp_Int' ) ;
  lListITIDCustomClass1.prp_Int    := 1 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ), 'prp_Int' ) ;

  lListITIDCustomClass1.prp_Int64  := 2 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'prp_Int64' ) ;
  lListITIDCustomClass1.prp_Int64  := 1 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'prp_Int64' ) ;

  lListITIDCustomClass1.prp_String  := 'DANIELA' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'prp_String' ) ;
  lListITIDCustomClass1.prp_String  := 'EMERSON' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'prp_String' ) ;

  lITIDCustomClass.PropChar := 'B' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropChar' ) ;
  lITIDCustomClass.PropChar := 'A' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropChar' ) ;

  lITIDCustomClass.PropEnum := eeTwo ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropEnum' ) ;
  lITIDCustomClass.PropEnum := eeOne ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropEnum' ) ;

  lITIDCustomClass.PropString := 'DANIELA' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropString' ) ;
  lITIDCustomClass.PropString := 'EMERSON' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropString' ) ;

  lITIDCustomClass.PropDateTime := Now - 1 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropDateTime' ) ;
  lITIDCustomClass.PropDateTime := lNow ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropDateTime' ) ;

  lITIDCustomClass.PropBool := False ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropBool' ) ;
  lITIDCustomClass.PropBool := True ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropBool' ) ;

  lITIDCustomClass.PropInt := 0 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropInt' ) ;
  lITIDCustomClass.PropInt := 1 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropInt' ) ;

  lITIDCustomClass.PropInt64 := 0 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropInt64' ) ;
  lITIDCustomClass.PropInt64 := 2 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropInt64' ) ;

  lITIDCustomClass.PropByte2 := 0 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropByte' ) ;
  lITIDCustomClass.PropByte2 := 3 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropByte' ) ;

  lITIDCustomClass.PropDouble := 22.22 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropByte' ) ;
  lITIDCustomClass.PropDouble := 11.11 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'PropByte' ) ;

  lITIDCustomClass.NestedIT.TesteInt := 0 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'NestedIT.TesteInt' ) ;
  lITIDCustomClass.NestedIT.TesteInt := 4 ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'NestedIT.TesteInt' ) ;

  lITIDCustomClass.NestedIT.TesteString := 'DANIELA' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'NestedIT.TesteString' ) ;
  lITIDCustomClass.NestedIT.TesteString := 'EMERSON2' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'NestedIT.TesteString' ) ;

  lITIDCustomClass.StringList.Text := 'DANIELA' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'StringList' ) ;
  lITIDCustomClass.StringList.Text := 'TESTE STRING LIST' ;
  Assert.IsTrue( EncodeDecodeJson( lListITIDCustomClass1 ),  'StringList' ) ;

 finally

  lListITIDCustomClass1.Free ;

 end ;

end ;

{ tITIDCutomClass }

constructor tITIDCustomClass.Create(const pOwner: tIT);
begin

 inherited ;

 vNestedIT   := tNestedIT.Create( Self ) ;
 vStringList := tStringList.Create ;

end ;

destructor tITIDCustomClass.Destroy;
begin

 vStringList.Free ;
 inherited ;

end ;

procedure tITIDCustomClass.Init ;
begin

 inherited ;

 Name     := 'EMERSON INIT'  ;
 PropChar := 'I'  ;

end;

{ tITCustomClass }

constructor tITCustomClass.Create(const pOwner: tIT);
begin

 inherited ;
 vNestedIT   := tNestedIT.Create( Self ) ;
 vStringList := TStringList.Create       ;

end ;

destructor tITCustomClass.Destroy;
begin

 vStringList.Free ;
 inherited ;

end;

{ tNestedIT }

procedure tNestedIT.Init;
begin

 inherited ;

 vTesteInt    := 1 ;
 vTesteString := 'INIT 1'  ;

end;

initialization

  TDUnitX.RegisterTestFixture(tTestIT);

end.
