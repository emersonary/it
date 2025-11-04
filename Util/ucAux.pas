unit ucAux ;

interface

uses
 SysUtils,
 Variants,
 RegularExpressions,
 Tlhelp32,
 PsAPI,
 Math,
 Winapi.Messages,
 Classes,
 Windows,
 StrUtils,
 vcl.Graphics,
 IdCoder,
 IdCoderMime,
 IdHttp,
 IdHashMessageDigest ;

type

 tChars = set of Char ;

 TPointDouble = record
                 X : Double ;
                 Y : Double ;
                end ;

 TRectDouble = record
                case Integer of
                  0: (Left, Top, Right, Bottom: double);
                  1: (TopLeft, BottomRight: TPointDouble);
               end ;

const
 RAW = 255 ;
 K0  = 254 ;
 K1  = 253 ;
 K2  = 252 ;

function AAAAMMDDHHMMSS( const pDateTime : tDateTime ): String ;

function HTTPWithTimeOut( const pConnectTimeOut : Integer = 15000 ;
                          const pReadTimeOut    : Integer = 30000 ): tIdHTTP ;

function IsAlmostEqual( const pValue1, pValue2, pPercTolerance : Double ): Boolean ;

function CeilDecimal( const pValue    : Double  ;
                      const pDecimals : Integer ): Double ;
function FloorDecimal  ( const pValue    : Double  ;
                         const pDecimals : Integer ): Double ;

function NewPackage( var pReceivedText : String ;
                     var pPackage      : String ): Boolean ;

function TrimEnter( const pStr : String ): String ;
function TiraAcento( const pStr : String ): String ;
function ValidEmail( const pEmail : String ): Boolean ;
function SemAcento(l_String:String):String;
function ValidEmails( const pEmails       : String ;
                      var   pInvalidEmail : String ): Boolean ;
function DigitoVerificador( const pInt, pLargura : Integer ): Byte ;
function TestaDigitoVerificador( const pStr : String ): Boolean ;
function Palavra( const pStr     : String  ;
                  const pPalavra : Integer ): String ;

function FormatSettingsDDMMAA              : tFormatSettings ;
function FormatSettingsAmericanFloat       : tFormatSettings ;
function FormatSettingsDDMMAAMiliSeconds   : tFormatSettings ;
function FormatSettingsDDMMAAAAMiliSeconds : tFormatSettings ;

function Darker(Color: TColor; Percent: Byte): TColor;
function Lighter(Color: TColor; Percent: Byte): TColor;

function NullIf( const pValueStr : String ;
                 const pIfValue  : Double ): String ;
function ToGray( const pColor : tColor ): tColor ;
function NotFailChar( const pStr : String ): Char ;
function RoundDateTime5S( const pDateTime : tDateTime ): tDateTime ;
function MiliSecondFormat: tFormatSettings;
function KeyNumber( var pKey : Char ): Boolean ;
function KeyChars( var pKey : Char ; const pCharSet : tChars ; const pNumbers : Boolean = False ): Boolean ;
function FirstCapitalLetter( const pStr : String ): Char ;
function BoolToTrueFalse( const pBool : Boolean ): String ;
function BackwardsPos( const pSubStr,
                             pString : String ): Integer ;
function EncodeBase64( const pStr : String ) : String ;
function IntValueFromParams( const pParamName : String ): Integer ;
function StrValueFromParams( const pParamName : String ): String  ;
function ParamsFromCommandLine : String ;
function BoolToSql( const pBool : Boolean ): String ;
function ProcessID( const pProcessName : String ): tHandle ;
function Sanitize( const pStr : String ): String ;
function TerminateProcessByID( ProcessID : Cardinal ): Boolean ;
function DecodeBase64( const pStr : String ): String ;
function RoundDecimal( const pDouble   : Double  ;
                       const pDecimals : Integer ): Double ;

function RoundDecimalStr( const pDouble   : Double  ;
                          const pDecimals : Integer ): String ;

procedure IncDouble( var   pDouble : Double ;
                     const pValue  : Double ) ;
function Between( const pDouble,
                        pFrom,
                        pTo     : Double ) : Boolean ;
function BiggerValue ( const pDoubleArray : array of double ): Double ;
function SmallerValue( const pDoubleArray : array of double ): Double ;
function getvalue(valor:string):Double;
function AcrescentaPerc( const pNumber, pPerc : Double ): Double ;
function MenosUmToBranco( const pInteger : Integer ): String  ;
function BrancoToMenosUm( const pString  : String  ): Integer ;
procedure TerminateThisApp ;
function MinToMinSec( const pValue : Double ): String ;
function SecToMinSec( const pSec : Integer ): String ;
function MenosUmToNull( const pInteger : Integer ): String ;
function MD5String ( const Value : string ): string ;
function formtext(valor:Double;largura,CasasDecimais:integer;preenchedor:char):string;
function MD5Arquivo( const Value : string ): string ;
function Pad( const pStr : String ; const pLen : Integer ): String ;
function LeftPad(value: string; length:integer; pad:char='0'): string; overload;
function LeftPad(value: integer; length:integer; pad:char='0'): string; overload;
function Filler( const pLength : Integer ): String ;
function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: String): String; overload ;
function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Integer): Integer; overload ;
function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Double): Double; overload ;
function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Variant): Variant; overload ;
function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Pointer): Pointer; overload ;
function LowerCaseExceptAspas( const pStr : String ): String ;
function DayDirectory(l_DateTime:tDateTime;l_Root:String):String;
function MonthDirectory(l_DateTime:tDateTime;l_Root:String):String;
function AllowOnlyNumbers( const pStr : String ): String ;
function OnlyNumbers( const pStr : String ): Boolean ;
function BetweenPoint( const pTarget, pP1, pP2 : Double ): Boolean ;
function PercDiff( const pValor1, pValor2 : Double ): Double ;
function StrToFlt( const pStr : String ): Double ;
function PutBarra(l_String:String):String;
function SoNumero(l_Texto:string):boolean;
function SoNumeroAndPonto(l_Texto:string):boolean;
function BuildStringListFromString( const pStr : String ; const pDelimiter : String = ';' ): tStringList ;
function FltToStr( const pValue    : Double     ;
                   const pDecimals : Byte = RAW ): String ;
function ClausulaInFromStringListNOT( const pClausulaWhere : String   ;
                                      const pFieldName     : String   ;
                                      const pStrings       : tStrings ;
                                      const pValueAsString : Boolean  ;
                                      Const pQuantidade    : Integer = 300;
                                      const pNot           : Boolean = False ): String;

function SqlData        ( const pData     : tDateTime ): String ; overload ;
function SqlDataHora    ( const pDateTime : tDateTime ): String ; overload ;
function SqlData        ( const pData     : String    ): String ; overload ;
function SqlDataHora    ( const pDateTime : String    ): String ; overload ;
function SqlDataHoraMSec( const pDateTime : tDateTime ): String ;

// Get ProcessID By ProgramName (Include Path or Not Include)
//function GetPIDByProgramName(const APName: string): THandle;

// Get Window Handle By ProgramName (Include Path or Not Include)
//function GetHWndByProgramName(const APName: string): THandle;

// Get Window Handle By ProcessID
function GetHWndByPID(const hPID: THandle): THandle;

// Get ProcessID By Window Handle
function GetPIDByHWnd(const hWnd: THandle): THandle;

// Get Process Handle By Window Handle
function GetProcessHndByHWnd(const hWnd: THandle): THandle;

// Get Process Handle By Process ID
function GetProcessHndByPID(const hAPID: THandle): THandle;

// Activate a window by its handle
function AppActivate(WindowHandle: HWND): boolean; overload;

procedure ShutDownThisMachine ;

function IsNumber( const pNumberStr : String ): Boolean ;

procedure ActivateWindowByTitle( const pWindowsTitle : String ) ;

function HasOnlyChars( const pStr     : String  ;
                       const pCharSet : tChars  ): Boolean ;

function MenosUmToZero( const pInt : Integer ): String ;

function ZeroToMenosUm( const pStr : String ): Integer ;

function VarToSafeString( const V : Variant ): string ;

function FirstCapital( const pStr : String ): String ;

function BrancoToZero( const pStr : String ): Integer ;

function ZeroToBranco( const pDouble      : Double          ;
                       const pDecimals    : Integer = 2     ;
                       const pPorcentagem : Boolean = False ): String ;

implementation

uses
 ucCodeLog ;

type
 tLetraCase = ( lcMinuscula, lcMaiuscula ) ;

var
 LetrasAcentuadas,
 LetrasCorrespondentes : array[ tLetraCase, 1..24 ] of char ;


function HasOnlyChars( const pStr     : String  ;
                       const pCharSet : tChars  ): Boolean ;
var
 lChar : Char ;
begin

 Result := True ;

 for lChar in pStr do
  if not ( lChar in pCharSet ) then
   Exit( False ) ;

end ;

function HTTPWithTimeOut( const pConnectTimeOut : Integer = 15000 ;
                          const pReadTimeOut    : Integer = 30000 ): tIdHTTP ;
begin

 Result                := tIdHTTP.Create( nil )  ;
 Result.ConnectTimeout := pConnectTimeOut        ;
 Result.ReadTimeout    := pReadTimeOut           ;

end ;

function IsNumber( const pNumberStr : String ): Boolean ;
begin

 Result := ( Trim( pNumberStr ) <> '' ) and
           ( HasOnlyChars( pNumberStr, [ '0'..'9', ',', '.', '(', ')', '%' ] ) ) ;

end ;

function AAAAMMDDHHMMSS(const pDateTime: TDateTime): String;
begin
  Result := FormatDateTime('yyyymmddhhnnss', pDateTime);
end;

function PercDiff( const pValor1, pValor2 : Double ): Double ;
begin

 if ( pValor1 = 0 ) or ( pValor2 = 0 ) then
  Exit( 100 ) ;

 Result := Abs( pValor1 - pValor2 ) / pValor1 * 100 ;

end ;

function VarToSafeString(const V: Variant): string;
begin

 if VarIsNull(V) or VarIsEmpty(V) or VarIsClear(V) then
  Result := ''
 else
  Result := VarToStr(V) ;

end;

function IsAlmostEqual( const pValue1, pValue2, pPercTolerance : Double ): Boolean ;
begin
 Result := Abs( pValue1 - pValue2 ) / pValue1 * 100 <= pPercTolerance ;
end ;

function GetJavaWindowByTitle(const WindowTitle: string): HWND;
var
  TargetHwnd: HWND;
begin
  // Try to find the window by title
  TargetHwnd := FindWindow(nil, PChar(WindowTitle));

  // If not found, look for Java window classes (Java applications often use these)
  if TargetHwnd = 0 then
    TargetHwnd := FindWindow('SunAwtFrame', nil); // Common Java window class

  Result := TargetHwnd;
end;

function NewPackage( var pReceivedText : String ;
                     var pPackage      : String ): Boolean ;
var
 lPos : Integer ;
begin

 lPos := Pos( '#END#', pReceivedText ) ;

 Result := lPos <> 0 ;

 if Result then
 begin

  pPackage      := Copy( pReceivedText, 1, lPos - 1 ) ;
  pReceivedText := Copy( pReceivedText, lPos + 5, Length( pReceivedText ) ) ;

 end ;

end ;

procedure ActivateWindowByTitle( const pWindowsTitle : String ) ;
var
 lHWND : HWND ;
 ForegroundThreadID, TargetThreadID: HWND;
begin
  lhwnd := GetJavaWindowByTitle( pWindowsTitle ) ;

  if lhwnd <> 0 then
  begin
    if IsIconic(lhwnd) then
      ShowWindow(lhwnd, SW_RESTORE); // Restore if minimized

    // Get thread IDs
  ForegroundThreadID := GetWindowThreadProcessId(GetForegroundWindow, nil);
  TargetThreadID := GetWindowThreadProcessId(lhwnd, nil);

  // Attach input thread to force activation
  if AttachThreadInput(TargetThreadID, ForegroundThreadID, True) then
  begin
    SetForegroundWindow(lhwnd); // Try bringing to front
    BringWindowToTop(lhwnd);    // Ensure it's the top window
    SetWindowPos(lhwnd, HWND_TOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
    SetWindowPos(lhwnd, HWND_NOTOPMOST, 0, 0, 0, 0,
      SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
    AttachThreadInput(TargetThreadID, ForegroundThreadID, False);
  end
  else
  begin
    SetForegroundWindow(lhwnd);
    BringWindowToTop(lhwnd);
  end;

  end ;
end;

function TrimEnter( const pStr : String ): String ;
begin

 Result := pStr ;

 if Length( Result ) > 0 then
 begin

  while Result[ Length( Result ) ] in [ #13, #10 ] do
   Result := Copy( Result, 1, Length( Result ) - 1 ) ;

 end ;

end ;

function Darker(Color: TColor; Percent: Byte): TColor;
var
  r, g, b: Byte;
begin
  Color := ColorToRGB(Color);
  r := GetRValue(Color);
  g := GetGValue(Color);
  b := GetBValue(Color);
  r := r - muldiv(r, Percent, 100); //Percent% closer to black
  g := g - muldiv(g, Percent, 100);
  b := b - muldiv(b, Percent, 100);
  result := RGB(r, g, b);
end;

function Lighter(Color: TColor; Percent: Byte): TColor;
var
  r, g, b: Byte;
begin
  Color := ColorToRGB(Color);
  r := GetRValue(Color);
  g := GetGValue(Color);
  b := GetBValue(Color);
  r := r + muldiv(255 - r, Percent, 100); //Percent% closer to white
  g := g + muldiv(255 - g, Percent, 100);
  b := b + muldiv(255 - b, Percent, 100);
  result := RGB(r, g, b);
end;

function FirstCapital( const pStr : String ): String ;
var
 lCT   : Integer ;
begin

 Result := LowerCase( pStr ) ;

 if Result <> '' then
 begin

  for lCT := 1 to Length( pStr ) do
  begin

   if ( lCT = 1 ) or
      ( ( lCT > 1 ) and ( Result[ lCT - 1 ] = ' ' ) and ( Result[ lCT ] <> '' ) ) then
    Result[ lCT ] := Uppercase( Result[ lCT ] )[ 1 ] ;

  end ;

 end ;

end ;

function ValidEmail( const pEmail : String ): Boolean ;
begin

 with TRegex.Create('^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]*[a-zA-Z0-9]+$') do
  Result := Match( pEmail ).Success ;

end ;

function ValidEmails( const pEmails       : String ;
                      var   pInvalidEmail : String ): Boolean ;
var
 lPos   : Integer ;
begin

 lPos := Pos( ';', pEmails ) ;

 if lPos = 0 then
 begin

  Result        := ValidEmail( pEmails ) ;
  pInvalidEmail := pEmails ;

 end
 else
 begin

  Result := ( ValidEmail( Copy( pEmails, 1, lPos - 1 ) ) ) and
            ( ValidEMails( Copy( pEmails, lPos + 1, Length( pEmails ) ), pInvalidEmail ) ) ;

 end ;

end ;

function Palavra( const pStr     : String  ;
                  const pPalavra : Integer ): String ;
var
 lPos     : Integer ;
 Contador : Integer ;
begin

 Result := pStr ;
 lPos   := Pos( ' ', Result ) ;

 if lPos <> 0 then
 begin

  for Contador := 1 to pPalavra - 1 do
  begin

   Result := Trim( Copy( Result, lPos + 1, Length( Result ) ) ) ;
   lPos   := Pos( ' ', Result ) ;

  end ;

  if lPos <> 0 then
   Result := Trim( Copy( Result, 1, lPos - 1 ) ) ;

 end
 else
 begin

  if pPalavra = 1 then
   Result := Trim( Result )
  else
   Result := '' ;

 end ;

end ;

function DigitoVerificador( const pInt, pLargura : Integer ): Byte ;
var
 lStr  : String  ;
 lSum,
 lCT,
 lMod  : Integer ;
begin

 lSum := 0 ;
 lStr := FormText( pInt, pLargura, 0, '0' ) ;

 for lCT := Length( lStr ) downto 1 do
  lSum := lSum + StrToInt( lStr ) * lCT ;

 lMod := lSum mod 11 ;

 Result := Iif( lMod = 10, 0, lMod ) ;

end ;

function TestaDigitoVerificador( const pStr : String ): Boolean ;
var
 lStr, lDig : String ;
begin

 Result := False ;

 if ( Length( pStr ) >= 2 ) and
    ( OnlyNumbers( pStr ) ) then
 begin

  lStr := Copy( pStr, 1, Length( pStr ) - 1 ) ;
  lDig := pStr[ Length( pStr ) ] ;

  Result := DigitoVerificador( StrToInt( lStr ), Length( lStr ) ) = StrToInt( lDig ) ;

 end ;

end ;

function NullIf( const pValueStr : String ;
                 const pIfValue  : Double ): String ;
begin

 if GetValue( pValueStr ) = pIfValue then
  Result := ''
 else
  Result := pValueStr ;

end ;

function FormatSettingsDDMMAA : tFormatSettings ;
begin

 Result := FormatSettings ;
 Result.ShortDateFormat  := 'DD/MM/YY' ;

end ;

function FormatSettingsAmericanFloat : tFormatSettings ;
begin

 Result := FormatSettings ;
 Result.DecimalSeparator  := '.' ;
 Result.ThousandSeparator := ',' ;

end ;

function FormatSettingsDDMMAAAAMiliSeconds : tFormatSettings ;
begin

 Result := FormatSettings ;
 Result.ShortDateFormat  := 'DD/MM/YYYY' ;
 Result.LongTimeFormat   := 'hh:nn:ss.zzz' ;
 Result.ShortTimeFormat  := 'hh:nn:ss.zzz' ;

end ;

function FormatSettingsDDMMAAMiliSeconds : tFormatSettings ;
begin

 Result := FormatSettings ;
 Result.ShortDateFormat  := 'DD/MM/YY' ;
 Result.LongTimeFormat   := 'hh:nn:ss.zzz' ;
 Result.ShortTimeFormat  := 'hh:nn:ss.zzz' ;

end ;

function NotFailChar( const pStr : String ): Char ;
begin

 if Length( pStr ) > 0 then
  Result := pStr[ 1 ]
 else
  Result := ' ' ;

end ;

function RoundDateTime5S( const pDateTime : tDateTime ): tDateTime ;
var
 lYear,
 lMonth,
 lDay,
 lHour,
 lMin,
 lSec,
 lMSec   : Word ;
begin

 DecodeDate( pDateTime, lYear, lMonth, lDay ) ;
 DecodeTime( pDateTime, lHour, lMin, lSec, lMSec ) ;

 lMSec := 0 ;
 lSec  := Trunc( lSec / 5 ) * 5 ;

 Result := EncodeDate( lYear, lMonth, lDay ) +
           EncodeTime( lHour, lMin, lSec, lMSec ) ;

end ;

function MiliSecondFormat: tFormatSettings;
begin

 Result                  := SysUtils.FormatSettings ;
 Result.LongTimeFormat   := 'hh:nn:ss.zzz'          ;
 Result.DecimalSeparator := '.'                     ;

end;

function KeyChars( var pKey : Char ; const pCharSet : tChars ; const pNumbers : Boolean = False ): Boolean ;
var
 lChars : tChars ;
begin

 if pNumbers then
  lChars := [ '0'..'9' ]
 else
  lChars := [] ;

 Result := pKey in [ #8, #13, #27 ] + pCharSet + lChars ;

 if not Result then
  pKey := #0 ;

end ;

function KeyNumber( var pKey : Char ): Boolean ;
begin

 Result := pKey in [ '0'..'9', ',', '.', #8, #13, #27 ] ;

 if not Result then
  pKey := #0 ;

end ;

function ToGray( const pColor : tColor ): tColor ;
var
 lGray : Integer ;
begin

 lGray  := ( 3 * GetRValue( pColor ) +
             6 * GetGValue( pColor ) +
             GetBValue( pColor ) ) div 10 ;

 Result := RGB( lGray, lGray, lGray ) ;

end ;

function FirstCapitalLetter( const pStr : String ): Char ;
begin

 if pStr <> '' then
  Result := UpperCase( Copy( pStr, 1, 1 ) )[ 1 ]
 else
  Result := #0 ;

end ;

function BackwardsPos( const pSubStr,
                             pString : String ): Integer ;
var
 Contador : Integer ;
begin

 Contador := Length( pString ) - Length( pSubStr ) + 1 ;
 Result   := 0 ;

 while ( Contador > 0 ) and ( Result = 0 ) do
 begin

  if Copy( pString, Contador, Length( pSubStr ) ) = pSubStr then
   Result := Contador ;

  Dec( Contador ) ;

 end ;

end ;

function MenosUmToZero( const pInt : Integer ): String ;
begin

 if pInt = -1 then
  Result := '0'
 else
  Result := IntToStr( pInt ) ;

end;

function BrancoToZero( const pStr : String ): Integer ;
begin

 if pStr = '' then
  Result := 0
 else
  Result := StrToInt( pStr ) ;

end ;

function ZeroToBranco( const pDouble      : Double          ;
                       const pDecimals    : Integer = 2     ;
                       const pPorcentagem : Boolean = False ): String ;
begin

 if pDouble = 0 then
  Result := ''
 else
  Result := FormText( pDouble, 1, pDecimals, '0' ) + Iif( pPorcentagem, '%', '' ) ;

end ;

function BoolToTrueFalse( const pBool : Boolean ): String ;
begin

 if pBool then
  Result := 'True'
 else
  Result := 'False' ;

end ;

function ZeroToMenosUm( const pStr : String ): Integer ;
begin

 if pStr = '0' then
  Result := -1
 else
  Result := StrToInt( pStr ) ;

end;

function ParamsFromCommandLine : String ;
var
 Contador : Integer ;
begin

 Result := '' ;

 for Contador := 1 to ParamCount do
   Result := Result + ParamStr( Contador ) + ' ' ;

 Result := Copy( Result, 1, Length( Result ) - 1 ) ;

end ;

function StrValueFromParams( const pParamName : String ): String ;
var
 Contador    : Integer     ;
 lStr        : String      ;
 lParamName  : String      ;
 lStringList : tStringList ;
begin

 lParamName  := LowerCase( pParamName ) ;
 lStringList := tStringList.Create      ;

 for Contador := 1 to ParamCount do
  lStringList.Add( LowerCase( ParamStr( Contador ) ) ) ;

 Result := lStringList.Values[ lParamName ] ;

 lStringList.Free ;

end ;

function IntValueFromParams( const pParamName : String ): Integer ;
begin
 Result := BrancoToMenosUm( StrValueFromParams( pParamName ) ) ;
end ;

function BoolToSql( const pBool : Boolean ): String ;
begin

 if pBool then
  Result := '''T'''
 else
  Result := '''F''' ;

end ;

function Sanitize( const pStr : String ): String ;
begin
 Result := StringReplace(
            StringReplace(
             StringReplace(
              StringReplace( Trim( pStr ), #10, ' ', [ rfReplaceAll ] ),
             #13, ' ', [ rfReplaceAll ] ),
            '  ', ' ', [ rfReplaceAll ] ),
           '"', '', [ rfReplaceAll ] )  ;
end ;

function TerminateProcessByID(ProcessID: Cardinal): Boolean;
var
  hProcess : THandle;
begin
  Result := False;
  hProcess := OpenProcess(PROCESS_TERMINATE,False,ProcessID);
  if hProcess > 0 then
  try
    Result := Win32Check(TerminateProcess(hProcess,0));
  finally
    CloseHandle(hProcess);
  end;
end;

function ProcessID( const pProcessName : String ): tHandle ;
var
 lSnapShot  : tHandle         ;
 lProcEntry : TProcessEntry32 ;
 lStr       : String          ;
begin

 Result    := 0 ;
 lSnapShot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);

 if ( lSnapShot <> INVALID_HANDLE_VALUE ) then
 begin

  lProcEntry.dwSize := SizeOf(ProcessEntry32);

  if Process32First( lSnapShot, lProcEntry ) then
  begin

   repeat

    lStr:= lProcEntry.szExeFile;

    if LowerCase( lStr ) = LowerCase( pProcessName ) {'tws.exe'} then
     Result := lProcEntry.th32ProcessID ;

   until ( not Process32Next( lSnapshot, lProcEntry ) ) or ( Result <> 0 ) ;

  end ;

 end ;

 CloseHandle( lSnapShot ) ;

end ;

function EncodeBase64( const pStr : String ) : String;
var
 lStream : tStringStream ;
begin

 lStream := TStringStream.Create( pStr ) ;

 with TIdEncoderMIME.Create(Nil) do
 try
  Result := EncodeStream( lStream ) ;
 finally
  Free;
 end;

 lStream.Free ;

end;

function DecodeBase64( const pStr : String ): String ;
var
 lStream : tStringStream ;
begin

 lStream := TStringStream.Create ;

 with TIdDecoderMIME.Create(Nil) do
 try
  DecodeStream( pStr, lStream ) ;
  Result := lStream.DataString ;
 finally
  Free;
 end;

 lStream.Free ;

end;

function BiggerValue ( const pDoubleArray : array of double ): Double ;
var
 lDouble : Double ;
begin

 Result := pDoubleArray[ 0 ] ;

 for lDouble in pDoubleArray do
  if lDouble > Result then
   Result := lDouble ;

end ;

function SmallerValue( const pDoubleArray : array of double ): Double ;
var
 lDouble : Double ;
begin

 Result := pDoubleArray[ 0 ] ;

 for lDouble in pDoubleArray do
  if lDouble < Result then
   Result := lDouble ;

end ;

function AcrescentaPerc( const pNumber, pPerc : Double ): Double ;
begin

 Result := RoundDecimal( pNumber * ( 100 + pPerc ) / 100, 2 ) ;

end ;

procedure TerminateThisApp ;
begin
 SaveLog ;
 TerminateProcess( GetCurrentProcess, 0 ) ;
end ;

function Between( const pDouble,
                        pFrom,
                        pTo     : Double ) : Boolean ;
begin
 Result := ( pDouble >= pFrom ) and
           ( pDouble <= pTo   )
end ;

procedure IncDouble( var   pDouble : Double ;
                     const pValue  : Double ) ;
begin
 pDouble := pDouble + pValue ;
end ;

function MinToMinSec( const pValue : Double ): String ;
var
 lInt : Integer ;
begin

 lInt   := Trunc( pValue ) ;

 if lInt <> -1 then
 begin

  if lInt < 60 then
   Result := IntToStr( lInt ) + ':' + FormText( ( pValue - lInt ) * 60, 2, 0, '0' )
  else
  begin

   Result := TimeToStr( pValue / 60 / 24 ) ;

   if Result[ 1 ] = '0' then
    Result := Copy( Result, 2, Length( Result ) - 1 ) ;

  end ;

 end
 else
  Result := '' ;

end ;

function SecToMinSec( const pSec : Integer ): String ;
var
 lInt : Integer ;
begin

 lInt   := Trunc( pSec / 60 ) ;

 if lInt <> -1 then
  Result := IntToStr( lInt ) + ':' + FormText( ( ( pSec / 60 ) - lInt ) * 60, 2, 0, '0' )
 else
  Result := '' ;

end ;

function getvalue(valor:string):Double;
var i:integer;
    ValorReal:Double;
    l_Negative:Boolean;
begin

 if NotFailChar( Valor ) = '$' then
  Valor := Copy( Valor, 2, Length( Valor ) - 1 ) ;

 i:=1;
 l_Negative:=False;
 Valor:=Trim(Valor);
 if Copy(Valor,1,1)='(' then
 begin
  Valor:=Copy(Valor,2,Length(Valor)-1);
  l_Negative:=True;
 end;

 if Copy(Valor,Length(Valor),1)=')' then
  Valor:=Copy(Valor,1,Length(Valor)-1);

 if Copy(Valor,Length(Valor)-1,1)=')' then
  Valor:=Copy(Valor,1,Length(Valor)-2);

 while i<=length(valor) do
 begin
  if(valor[i]='_')or(valor[i]='.')or(valor[i]='%')then
  begin
   valor:=copy(valor,1,i-1)+copy(valor,i+1,length(valor)-i);
   i:=i-1;
  end;
  i:=i+1;
 end;
 for i:=1 to length(valor) do
 begin
  if valor[i]=',' then valor:=copy(valor,1,i-1)+'.'+copy(valor,i+1,length(valor)-i);
 end;
 val(Trim(Valor),ValorReal,i);
 if l_Negative then result:=-ValorReal else result:=ValorReal;
end;

function MenosUmToBranco( const pInteger : Integer ): String ;
begin

 if pInteger = -1 then
  Result := ''
 else
  Result := IntToStr( pInteger ) ;

end ;

function BrancoToMenosUm( const pString : String ): Integer ;
begin

 if pString = '' then
  Result := -1
 else
  Result := StrToInt( pString ) ;

end ;

function MenosUmToNull( const pInteger : Integer ): String ;
begin

 if pInteger = -1 then
  Result := 'null'
 else
  Result := IntToStr( pInteger ) ;

end ;

function FormatValue( const pString        : String;
                      const pValueAsString : Boolean ): String;
begin
 if pValueAsString then
  Result := QuotedStr( pString )
 else
  Result := pString;
end;

function InClauses( const pStrings       : tStrings ;
                    const pMaxClauses    : Integer  ;
                    const pValueAsString : Boolean ): tStringList;
var
 Contador : Integer;
 lString  : String;
 lIndex   : Integer;
begin
 Result := tStringList.Create;

 if pStrings.Count <> 0 then
 begin

  lString := '(';
  lIndex  := 1;

  for Contador := 0 to pStrings.Count - 1 do
  begin

   lString := lString + FormatValue( pStrings[ Contador ], pValueAsString ) + ',';

   Inc( lIndex );

   if lIndex > pMaxClauses then
   begin
    Result.Add( Copy( lString, 1, Length( lString ) - 1 ) + ')' );

    lString := '(';
    lIndex  := 1;
   end;
  end;

  if lString <> '(' then
   Result.Add( Copy( lString, 1, Length( lString ) - 1 ) + ')' );

 end
 else
  Result.Add( '(-1)' );

end;

function NotIfTrue( const pNot : Boolean ): String ;
begin
 if pNot then
  Result := ' not'
 else
  Result := '' ;
end ;

function AndIfTrue( const pNot : Boolean ): String ;
begin
 if pNot then
  Result := 'and'
 else
  Result := 'or';
end ;

function ClausulaInFromStringListNOT( const pClausulaWhere : String   ;
                                      const pFieldName     : String   ;
                                      const pStrings       : tStrings ;
                                      const pValueAsString : Boolean  ;
                                      Const pQuantidade    : Integer = 300;
                                      const pNot           : Boolean = False ): String;
var
 lStringList  : tStringList;
 lStringList2 : tStringList;
 Contador     : Integer;
begin
 lStringList  := tStringList.Create;
 lStringList2 := InClauses( pStrings, pQuantidade, pValueAsString );

 if ( Trim( lStringList2.Text ) <> '' ) then
 begin
  lStringList.Add( pClausulaWhere + ' (' );
  for Contador := 0 to lStringList2.Count - 1 do
  begin
   lStringList.Add( pFieldName + NotIfTrue( pNot ) + ' in ' + lStringList2[ Contador ] );
   if Contador < lStringList2.Count - 1 then
    lStringList.Add( AndIfTrue( pNot ) );
  end ;
  lStringList.Add( ')' );
 end else
 begin
  if ( UpperCase( pClausulaWhere )= 'WHERE' ) then
   lStringList.Add( pClausulaWhere + '1 = 1' );
 end;

 Result := lStringList.Text;
 lStringList.Free;
 lStringList2.Free;
end;

function PutBarra(l_String:String):String;
begin
 if l_String<>'' then
 begin
  if l_String[Length(l_String)]<>'\' then Result:=l_String+'\' else Result:=l_String;
 end else Result:='';
end;

function SoNumero(l_Texto:string):boolean;
var Contador:integer;
begin
 Result:=true;
 Contador:=1;
 while(Result)and(Contador<=Length(l_Texto))do
 begin
  if(l_Texto[Contador]<'0')or(l_Texto[Contador]>'9')then Result:=false;
  Contador:=Contador+1;
 end;
end;

function SoNumeroAndPonto(l_Texto:string):boolean;
var Contador:integer;
begin
 Result:=true;
 Contador:=1;
 while(Result)and(Contador<=Length(l_Texto))do
 begin
  if( not ( l_Texto[Contador] in [ '0'..'9', '.' ] ) ) then Result:=false;
  Contador:=Contador+1;
 end;
end;

function formtext(valor:Double;largura,CasasDecimais:integer;preenchedor:char):string;
var
 ValorString : string  ;
 Diferenca,
 i,
 Ponto       : Integer ;
 ValorReal   : Double  ;
begin

 ValorReal := Valor        ;
 Valor     := Abs( Valor ) ;
 Ponto     := 0            ;

 if CasasDecimais = 0 then
  Diferenca := 1
 else
  Diferenca := 0 ;

 Str( Valor:largura+CasasDecimais+1-Diferenca:CasasDecimais,ValorString ) ;

 for i:=1 to length(ValorString) do
 begin
  if ValorString[i]=' ' then ValorString:=copy(ValorString,1,i-1)+Preenchedor+copy(ValorString,i+1,length(ValorString)-i);
  if ValorString[i]='.' then ValorSTring:=copy(ValorSTring,1,i-1)+','+copy(ValorString,i+1,length(ValorString)-i);
 end;

 for i:=length(ValorString) downto 1 do
 begin
  if ValorString[i]=',' then Ponto:=i;
 end;
 for i:=length(ValorString) downto 1 do
 begin
  if Ponto<>0 then
  begin
  if((Ponto-i+2)/3=int((Ponto-i+2)/3))and(ValorString[i]<>Preenchedor)and(i<Ponto-2)then
   begin
    ValorString:=copy(ValorString,1,i)+'.'+copy(ValorSTring,i+1,length(ValorString)-i);
   end;
  end;
 end;
 if ValorReal<0 then ValorString:='('+ValorString+')';
 result:=ValorString;
end;

function DayDirectory(l_DateTime:tDateTime;l_Root:String):String;
var l_Year,l_Month,l_Day:Word;
begin
 l_Root:=PutBarra(l_Root);
 DecodeDate(l_DateTime,l_Year,l_Month,l_Day);
 Result:=PutBarra(l_Root+'Ano'+FormText(l_Year,4,0,'0')+'\Mes'+FormText(l_Month,2,0,'0')+'\Dia'+FormText(l_Day,2,0,'0'));
end;

function MonthDirectory(l_DateTime:tDateTime;l_Root:String):String;
var l_Year,l_Month,l_Day:Word;
begin
 l_Root:=PutBarra(l_Root);
 DecodeDate(l_DateTime,l_Year,l_Month,l_Day);
 Result:=PutBarra(l_Root+'Ano'+FormText(l_Year,4,0,'0')+'\Mes'+FormText(l_Month,2,0,'0'));
end;

function StrToFlt( const pStr : String ): Double ;
begin

 if pStr = '' then
  Result := 0
 else
  Result := StrToFloat( pStr.Replace( '%', '' ), FormatSettings ) ;

end ;

function FltToStr( const pValue    : Double ;
                   const pDecimals : Byte = RAW ): String ;
begin

 if pDecimals in [ K0, K1, K2 ] then
 begin

  if pValue > 1000000000 then
   Result := FormatFloat( '0.' + StringOfChar( '0', 254 - pDecimals ), pValue / 1000000000 ).Replace( ',', 'B' ) + Iif( pDecimals = K0, 'B', '' )
  else
  if pValue > 1000000 then
   Result := FormatFloat( '0.' + StringOfChar( '0', 254 - pDecimals ), pValue / 1000000 ).Replace( ',', 'M' ) + Iif( pDecimals = K0, 'M', '' )
  else
  if pValue > 1000 then
   Result := FormatFloat( '0.' + StringOfChar( '0', 254 - pDecimals ), pValue / 1000 ).Replace( ',', 'K' ) + Iif( pDecimals = K0, 'K', '' )
  else
   Result := FormatFloat( '0.' + StringOfChar( '0', 254 - pDecimals ), pValue ) ;

 end
 else
 if pDecimals <> RAW then
  Result := FormatFloat( '0.' + StringOfChar( '0', pDecimals ), pValue )
 else
  Result := FloatToStr( pValue, FormatSettings ) ;

 if Result[ 1 ] = '-' then
  Result := '(' + Copy( Result, 2, Length( Result ) - 1 ) + ')' ;

end ;

function MD5String(const Value: string): string;
var
 xMD5 : TIdHashMessageDigest5 ;
begin
 xMD5 := TIdHashMessageDigest5.Create;
 try
  Result := xMD5.HashStringAsHex(Value);
 finally
  xMD5.Free ;
 end;
end;

function MD5Arquivo(const Value: string): string;
var
 xMD5: TIdHashMessageDigest5;
 xArquivo: TFileStream;
begin
 xMD5 := TIdHashMessageDigest5.Create;
 xArquivo := TFileStream.Create(Value, fmOpenRead OR fmShareDenyWrite);
 try
  Result := xMD5.HashStreamAsHex(xArquivo);
 finally
  xArquivo.Free;
  xMD5.Free;
 end;
end;

function AllowOnlyChars( const pStr   : String ;
                         const pChars : tChars ): String ;
var
 lChar : Char ;
begin

 Result := '' ;

 for lChar in pStr do
  if lChar in pChars then
   Result := Result + lChar ;

end ;

function OnlyChars( const pStr   : String ;
                    const pChars : tChars ): Boolean ;
var
 lChar : Char    ;
 lCT   : Integer ;
begin

 Result := pStr <> '' ;
 lCT    := 1 ;

 while ( Result ) and ( lCT <= Length( pStr ) ) do
 begin

  Result := pStr[ lCT ] in pChars ;
  Inc( lCT ) ;

 end ;


end ;

function AllowOnlyNumbers( const pStr : String ): String ;
begin
 Result := AllowOnlyChars( pStr, [ '0'..'9' ] ) ;
end ;

function OnlyNumbers( const pStr : String ): Boolean ;
begin
 Result := OnlyChars( pStr, [ '0'..'9' ] ) ;
end ;

function LowerCaseExceptAspas( const pStr : String ): String ;
var
 Contador : Integer ;
 lInAspas : Boolean ;
 lChar    : Char    ;
begin

 lInAspas := False ;
 Result   := ''    ;

 for Contador := 1 to Length( pStr ) do
 begin

  lChar  := pStr[ Contador ] ;
  Result := Result + Iif( lInAspas, lChar, LowerCase( lChar ) ) ;

  if lChar = '''' then
   lInAspas := not lInAspas ;

 end ;

end ;

function Filler( const pLength : Integer ): String ;
var
 Contador : Integer ;
begin

 Result := '' ;

 for Contador := 1 to pLength do
  Result := Result + ' '  ;

end ;

function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: String): String ;
 begin
   if Expressao then
      Result := ParteTRUE
   else
      Result := ParteFALSE;
 end;

 function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Integer ): Integer ;
 begin
   if Expressao then
      Result := ParteTRUE
   else
      Result := ParteFALSE;
 end;

 function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Double ): Double ;
 begin
   if Expressao then
      Result := ParteTRUE
   else
      Result := ParteFALSE;
 end;

 function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Variant ): Variant ;
 begin
   if Expressao then
      Result := ParteTRUE
   else
      Result := ParteFALSE;
 end;

function IIf(Expressao: Variant; ParteTRUE, ParteFALSE: Pointer): Pointer;
 begin
   if Expressao then
      Result := ParteTRUE
   else
      Result := ParteFALSE;
 end;

function Pad( const pStr : String ; const pLen : Integer ): String ;
begin

 Result := Trim( Copy( pStr, 1, pLen ) ) ;

 while Length( Result ) < pLen do
  Result := Result + ' ' ;

end ;

function LeftPad(value: string; length:integer; pad:char='0'): string; overload;
begin
  result := RightStr(StringOfChar(pad,length) + value, length );
end;

function LeftPad(value: integer; length:integer; pad:char='0'): string; overload;
begin
  result := LeftPad( IntToStr( value ), length, pad ) ;
end;

function BuildStringListFromString( const pStr : String ; const pDelimiter : String = ';' ): tStringList ;
var
 lPos : Integer ;
begin

 Result                 := tStringList.Create ;
 Result.Delimiter       := ';'  ;
 Result.StrictDelimiter := True ;
 Result.DelimitedText   := pStr ;

end ;

function RoundDecimal( const pDouble   : Double  ;
                       const pDecimals : Integer ): Double ;
var
 lTens : Integer ;
begin

 lTens  := Trunc( Power10( 1, pDecimals ) ) ;
 Result := Round( pDouble * lTens ) / lTens ;

end ;

function RoundDecimalStr( const pDouble   : Double  ;
                          const pDecimals : Integer ): String ;
begin

 Result := FormText( RoundDecimal( pDouble, pDecimals ), 1, pDecimals, ' ' );

end ;

// Get Window Handle By ProgramName (Include Path or Not Include)
//function GetHWndByProgramName(const APName: string): THandle;
//begin
//   Result := GetHWndByPID(GetPIDByProgramName(APName));
//end;

// Get Process Handle By Window Handle
function GetProcessHndByHWnd(const hWnd: THandle): THandle;
var
   PID: DWORD;
   AhProcess: THandle;
begin
   if hWnd <> 0 then
   begin
      GetWindowThreadProcessID(hWnd, @PID);
      AhProcess := OpenProcess(PROCESS_ALL_ACCESS, false, PID);
      Result := AhProcess;
      CloseHandle(AhProcess);
   end
   else
      Result := 0;
end;

// Get Process Handle By Process ID
function GetProcessHndByPID(const hAPID: THandle): THandle;
var
   AhProcess: THandle;
begin
   if hAPID <> 0 then
   begin
      AhProcess := OpenProcess(PROCESS_ALL_ACCESS, false, hAPID);
      Result := AhProcess;
      CloseHandle(AhProcess);
   end
   else
      Result := 0;
end;

// Get Window Handle By ProcessID
function GetPIDByHWnd(const hWnd: THandle): THandle;
var
   PID: DWORD;
begin
   if hWnd <> 0 then
   begin
      GetWindowThreadProcessID(hWnd, @PID);
      Result := PID;
   end
   else
      Result := 0;
end;

// Get Window Handle By ProcessID
function GetHWndByPID(const hPID: THandle): THandle;
type
   PEnumInfo = ^TEnumInfo;
   TEnumInfo = record
      ProcessID: DWORD;
      HWND: THandle;
   end;
   function EnumWindowsProc(Wnd: DWORD; var EI: TEnumInfo): Bool; stdcall;
   var
      PID: DWORD;
   begin
      GetWindowThreadProcessID(Wnd, @PID);
      Result := (PID <> EI.ProcessID) or
         (not IsWindowVisible(WND)) or
         (not IsWindowEnabled(WND));
      if not Result then EI.HWND := WND; //break on return FALSE
   end;

function FindMainWindow(PID: DWORD): DWORD;
   var
      EI: TEnumInfo;
   begin
      EI.ProcessID := PID;
      EI.HWND := 0;
      EnumWindows(@EnumWindowsProc, NativeInt(@EI));
      Result := EI.HWND;
   end;
begin
   if hPID <> 0 then
      Result := FindMainWindow(hPID)
   else
      Result := 0;
end;

// Get ProcessID By ProgramName (Include Path or Not Include)
function GetPIDByProgramName(const APName: string): THandle;
var
   isFound: boolean;
   AHandle, AhProcess: THandle;
   ProcessEntry32: TProcessEntry32;
   APath: array[0..MAX_PATH] of char;
begin
   Result := 0;
   AHandle := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
   try
      ProcessEntry32.dwSize := Sizeof(ProcessEntry32);
      isFound := Process32First(AHandle, ProcessEntry32);
      while isFound do
      begin
         AhProcess := OpenProcess(PROCESS_QUERY_INFORMATION or PROCESS_VM_READ,
            false, ProcessEntry32.th32ProcessID);
         GetModuleFileNameEx(AhProcess, 0, @APath[0], sizeof(APath));
         if (UpperCase(StrPas(APath)) = UpperCase(APName)) or
            (UpperCase(StrPas(ProcessEntry32.szExeFile)) = UpperCase(APName)) then
         begin
            Result := ProcessEntry32.th32ProcessID;
            break;
         end;
         isFound := Process32Next(AHandle, ProcessEntry32);
         CloseHandle(AhProcess);
      end;
   finally
      CloseHandle(AHandle);
   end;
end;

function GetWindowByTitle(const WindowTitle: string): HWND;
var
  TargetHwnd: HWND;

  function EnumWindowsProc(Wnd: HWND; LParam: LPARAM): BOOL; stdcall;
  var
    Title: array[0..255] of Char;
  begin
    GetWindowText(Wnd, Title, Length(Title));
    if (StrLen(Title) > 0) and (WindowTitle = string(Title)) then
    begin
      TargetHwnd := Wnd;
      Result := False; // Stop enumeration when found
    end
    else
      Result := True;  // Continue searching
  end;

begin
  TargetHwnd := 0;
  EnumWindows(@EnumWindowsProc, 0);
  Result := TargetHwnd;
end;

// Activate a window by its handle
function AppActivate(WindowHandle: HWND): boolean; overload;
begin
   try
      SendMessage(WindowHandle, WM_SYSCOMMAND, SC_HOTKEY, WindowHandle);
      SendMessage(WindowHandle, WM_SYSCOMMAND, SC_RESTORE, WindowHandle);
      result := SetForegroundWindow(WindowHandle);
   except
      on Exception do Result := false;
   end;
end;

function NTSetPrivilege(sPrivilege: string; bEnabled: Boolean): Boolean;
var
  hToken: THandle;
  TokenPriv: TOKEN_PRIVILEGES;
  PrevTokenPriv: TOKEN_PRIVILEGES;
  ReturnLength: Cardinal;
begin
  Result := True;
  // Only for Windows NT/2000/XP and later.
  if not (Win32Platform = VER_PLATFORM_WIN32_NT) then Exit;
  Result := False;

  // obtain the processes token
  if OpenProcessToken(GetCurrentProcess(),
    TOKEN_ADJUST_PRIVILEGES or TOKEN_QUERY, hToken) then
  begin
    try
      // Get the locally unique identifier (LUID) .
      if LookupPrivilegeValue(nil, PChar(sPrivilege),
        TokenPriv.Privileges[0].Luid) then
      begin
        TokenPriv.PrivilegeCount := 1; // one privilege to set

        case bEnabled of
          True: TokenPriv.Privileges[0].Attributes  := SE_PRIVILEGE_ENABLED;
          False: TokenPriv.Privileges[0].Attributes := 0;
        end;

        ReturnLength := 0; // replaces a var parameter
        PrevTokenPriv := TokenPriv;

        // enable or disable the privilege

        AdjustTokenPrivileges(hToken, False, TokenPriv, SizeOf(PrevTokenPriv),
          PrevTokenPriv, ReturnLength);
      end;
    finally
      CloseHandle(hToken);
    end;
  end;
  // test the return value of AdjustTokenPrivileges.
  Result := GetLastError = ERROR_SUCCESS;
  if not Result then
    raise Exception.Create(SysErrorMessage(GetLastError));
end;

procedure ShutDownThisMachine ;
const
 SE_SHUTDOWN_NAME = 'SeShutdownPrivilege' ;
begin

 NTSetPrivilege(SE_SHUTDOWN_NAME, True);
 ExitWindowsEx(EWX_SHUTDOWN or EWX_FORCE, 0);

end;

function SemAcento(l_String:String):String;
var Contador:tLetraCase;
    Contador2,Posicao:Integer;
begin
 for Contador2:=1 to 24 do
 begin
  for Contador:=lcMinuscula to lcMaiuscula do
  begin
   Posicao:=Pos(LetrasAcentuadas[Contador,Contador2],l_String);
   while Posicao<>0 do
   begin
    l_String:=copy(l_String,1,Posicao-1)+LetrasCorrespondentes[Contador,Contador2]+copy(l_String,Posicao+1,length(l_String)-Posicao);
    Posicao:=Pos(LetrasAcentuadas[Contador,Contador2],l_String);
   end;
  end;
 end;
 Result:=l_String;
end;

function TemAcento( const pChar: Char ; var pCorrespondChar : Char ): Boolean ;
var
  I: Integer;
  lc : tLetraCase ;
begin

 Result := False ;
 pCorrespondChar := #0 ;

 for I := 0 to 24 do
 begin

  for lc := lcMinuscula to lcMaiuscula do
  begin

   if LetrasAcentuadas[ lc, I ] = pChar then
   begin

    pCorrespondChar := LetrasCorrespondentes[ lc, I ] ;
    Exit( True ) ;

   end ;

  end ;

 end ;

end ;

function DateTimeToStr2( const pDateTime : tDateTime ): String ;
begin

 Result := DateTimeToStr( pDateTime ) ;

 Result := Copy( Result, 7, 4 ) +
           Copy( Result, 3, 3 ) +
           Copy( Result, 6, 1 ) +
           Copy( Result, 1, 2 ) +
           Copy( Result, 11, 20 ) ;

end ;

function DateToStr2( const pDateTime : tDateTime ): String ;
begin

 Result := DateTimeToStr( pDateTime ) ;

 Result := Copy( Result, 7, 4 ) +
           Copy( Result, 3, 3 ) +
           Copy( Result, 6, 1 ) +
           Copy( Result, 1, 2 ) ;

end ;

function SqlDataHora( const pDateTime : tDateTime ): String ;
begin

 if pDateTime = 0 then
  Result := 'null'
 else
  Result := QuotedStr( DateTimeToStr2( pDateTime ).Replace( '/', '-' ) ) ;

end ;

function SqlData( const pData : tDateTime ): String ;
begin

 if pData = 0 then
  Result := 'null'
 else
  Result := QuotedStr( DateToStr2( pData ).Replace( '/', '-' ) ) ;

end ;

function SqlDataHora( const pDateTime : String ): String ;
begin

 Result := SqlDataHora( StrToDateTime( pDateTime ) ) ;

end ;

function SqlData( const pData : String ): String ;
begin

 if pData = '' then
  Exit( 'null' ) ;

 Result := SqlData( StrToDate( pData ) ) ;

end ;

function SqlDataHoraMSec( const pDateTime : tDateTime ): String ;
var
 lHour,
 lMin,
 lSec,
 lMSec : Word ;
begin

 DecodeTime( pDateTime,
             lHour,
             lMin,
             lSec,
             lMSec );

 if pDateTime = 0 then
  Result := 'null'
 else
 if ( lHour = 0 ) and
    ( lMin  = 0 ) and
    ( lSec  = 0 ) and
    ( lMSec = 0 ) then
  Result := QuotedStr( DateTimeToStr2( pDateTime ) ).Replace( '/', '-' )
 else
  Result := QuotedStr( DateTimeToStr2( pDateTime ).Replace( '/', '-' ) + '.' + IntToStr( lMSec ) ) ;

end ;

function TiraAcento( const pStr : String ): String ;
var
  I: Integer;
  lCorrespontChar : Char ;
begin

 Result := pStr ;

 for I := 1 to Length( Result ) do
 begin

  if TemAcento( Result[ i ], lCorrespontChar ) then
   Result[ i ] := lCorrespontChar ;

 end ;

end;

function BetweenPoint( const pTarget, pP1, pP2 : Double ): Boolean ;
begin

 if pP1 < pP2 then
  Result := ( pTarget >= pP1 ) and
            ( pTarget <= pP2 )
 else
  Result := ( pTarget >= pP2 ) and
            ( pTarget <= pP1 ) ;

end ;

function CeilDecimal( const pValue    : Double  ;
                      const pDecimals : Integer ): Double ;
var
 lMulti : Double ;
begin
 lMulti := Power( 10, pDecimals ) ;
 Result := Ceil( pValue * lMulti ) / lMulti ;
end ;

function FloorDecimal  ( const pValue    : Double  ;
                         const pDecimals : Integer ): Double ;
var
 lMulti : Double ;
begin
 lMulti := Power( 10, pDecimals ) ;
 Result := Floor( pValue * lMulti ) / lMulti ;
end ;

initialization

 LetrasAcentuadas[lcMaiuscula,1] :='Á';LetrasAcentuadas[lcMinuscula,1]:='á';
 LetrasAcentuadas[lcMaiuscula,2] :='É';LetrasAcentuadas[lcMinuscula,2]:='é';
 LetrasAcentuadas[lcMaiuscula,3] :='Í';LetrasAcentuadas[lcMinuscula,3]:='í';
 LetrasAcentuadas[lcMaiuscula,4] :='Ó';LetrasAcentuadas[lcMinuscula,4]:='ó';
 LetrasAcentuadas[lcMaiuscula,5] :='Ú';LetrasAcentuadas[lcMinuscula,5]:='ú';
 LetrasAcentuadas[lcMaiuscula,6] :='Ã';LetrasAcentuadas[lcMinuscula,6]:='ã';
 LetrasAcentuadas[lcMaiuscula,7] :='Õ';LetrasAcentuadas[lcMinuscula,7]:='õ';
 LetrasAcentuadas[lcMaiuscula,8] :='À';LetrasAcentuadas[lcMinuscula,8]:='à';
 LetrasAcentuadas[lcMaiuscula,9] :='Ç';LetrasAcentuadas[lcMinuscula,9]:='ç';
 LetrasAcentuadas[lcMaiuscula,10]:='Ü';LetrasAcentuadas[lcMinuscula,10]:='ü';
 LetrasAcentuadas[lcMaiuscula,11]:='Ä';LetrasAcentuadas[lcMinuscula,11]:='ä';
 LetrasAcentuadas[lcMaiuscula,12]:='Â';LetrasAcentuadas[lcMinuscula,12]:='â';
 LetrasAcentuadas[lcMaiuscula,13]:='Ê';LetrasAcentuadas[lcMinuscula,13]:='ê';
 LetrasAcentuadas[lcMaiuscula,14]:='Ô';LetrasAcentuadas[lcMinuscula,14]:='ô';
 LetrasAcentuadas[lcMaiuscula,15]:='Î';LetrasAcentuadas[lcMinuscula,15]:='î';
 LetrasAcentuadas[lcMaiuscula,16]:='È';LetrasAcentuadas[lcMinuscula,16]:='è';
 LetrasAcentuadas[lcMaiuscula,17]:='Ò';LetrasAcentuadas[lcMinuscula,17]:='ò';
 LetrasAcentuadas[lcMaiuscula,18]:='Ù';LetrasAcentuadas[lcMinuscula,18]:='ù';
 LetrasAcentuadas[lcMaiuscula,19]:='Ì';LetrasAcentuadas[lcMinuscula,19]:='ì';
 LetrasAcentuadas[lcMaiuscula,20]:='Ñ';LetrasAcentuadas[lcMinuscula,20]:='ñ';
 LetrasAcentuadas[lcMaiuscula,21]:='Û';LetrasAcentuadas[lcMinuscula,21]:='û';
 LetrasAcentuadas[lcMaiuscula,22]:='Ö';LetrasAcentuadas[lcMinuscula,22]:='ö';
 LetrasAcentuadas[lcMaiuscula,23]:='Ë';LetrasAcentuadas[lcMinuscula,23]:='ë';
 LetrasAcentuadas[lcMaiuscula,24]:='Ï';LetrasAcentuadas[lcMinuscula,24]:='ï';

 LetrasCorrespondentes[lcMaiuscula,1]:='A';
 LetrasCorrespondentes[lcMaiuscula,2]:='E';
 LetrasCorrespondentes[lcMaiuscula,3]:='I';
 LetrasCorrespondentes[lcMaiuscula,4]:='O';
 LetrasCorrespondentes[lcMaiuscula,5]:='U';
 LetrasCorrespondentes[lcMaiuscula,6]:='A';
 LetrasCorrespondentes[lcMaiuscula,7]:='O';
 LetrasCorrespondentes[lcMaiuscula,8]:='A';
 LetrasCorrespondentes[lcMaiuscula,9]:='C';
 LetrasCorrespondentes[lcMaiuscula,10]:='U';
 LetrasCorrespondentes[lcMaiuscula,11]:='A';
 LetrasCorrespondentes[lcMaiuscula,12]:='A';
 LetrasCorrespondentes[lcMaiuscula,13]:='E';
 LetrasCorrespondentes[lcMaiuscula,14]:='O';
 LetrasCorrespondentes[lcMaiuscula,15]:='I';
 LetrasCorrespondentes[lcMaiuscula,16]:='E';
 LetrasCorrespondentes[lcMaiuscula,17]:='O';
 LetrasCorrespondentes[lcMaiuscula,18]:='U';
 LetrasCorrespondentes[lcMaiuscula,19]:='I';
 LetrasCorrespondentes[lcMaiuscula,20]:='N';
 LetrasCorrespondentes[lcMaiuscula,21]:='U';
 LetrasCorrespondentes[lcMaiuscula,22]:='O';
 LetrasCorrespondentes[lcMaiuscula,23]:='E';
 LetrasCorrespondentes[lcMaiuscula,24]:='I';

 LetrasCorrespondentes[lcMinuscula,1]:='a';
 LetrasCorrespondentes[lcMinuscula,2]:='e';
 LetrasCorrespondentes[lcMinuscula,3]:='i';
 LetrasCorrespondentes[lcMinuscula,4]:='o';
 LetrasCorrespondentes[lcMinuscula,5]:='u';
 LetrasCorrespondentes[lcMinuscula,6]:='a';
 LetrasCorrespondentes[lcMinuscula,7]:='o';
 LetrasCorrespondentes[lcMinuscula,8]:='a';
 LetrasCorrespondentes[lcMinuscula,9]:='c';
 LetrasCorrespondentes[lcMinuscula,10]:='u';
 LetrasCorrespondentes[lcMinuscula,11]:='a';
 LetrasCorrespondentes[lcMinuscula,12]:='a';
 LetrasCorrespondentes[lcMinuscula,13]:='e';
 LetrasCorrespondentes[lcMinuscula,14]:='o';
 LetrasCorrespondentes[lcMinuscula,15]:='i';
 LetrasCorrespondentes[lcMinuscula,16]:='e';
 LetrasCorrespondentes[lcMinuscula,17]:='o';
 LetrasCorrespondentes[lcMinuscula,18]:='u';
 LetrasCorrespondentes[lcMinuscula,19]:='i';
 LetrasCorrespondentes[lcMinuscula,20]:='n';
 LetrasCorrespondentes[lcMinuscula,21]:='u';
 LetrasCorrespondentes[lcMinuscula,22]:='o';
 LetrasCorrespondentes[lcMinuscula,23]:='e';
 LetrasCorrespondentes[lcMinuscula,24]:='i';

end.
