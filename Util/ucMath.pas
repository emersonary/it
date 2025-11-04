unit ucMath;

interface

uses
 Math,
 SysUtils,
 ucAux,
 Classes ;

type

 tTSPoint = record
 private
  function GetText : String ;
  procedure SetText( const pText : String ) ;
 public
  TimeStamp : tDateTime ;
  Value     : Double    ;
  property Text : String read GetText write SetText ;
  function Time : String ;
  procedure Init ;
  function MinutesFromStart( const pTradeStartTime : String ): Integer ;
 end ;

 tTSBMPoint = record
  TimeStamp  : tDateTime ;
  StartValue : Double    ;
  TrendQty   : Integer   ;
  Direction  : ShortInt  ;
  High       : Double    ;
  Low        : Double    ;
  Close      : Double    ;
  ATRP       : Double    ;
  function RelativeHigh : Double ;
  function RelativeLow  : Double ;
  procedure Init ;
  function IsNull : Boolean ;
  function MaxGainPerc : Double ;
  function GainPerc    : Double ;
 end ;

 {
 tDayRSAction = ( daInsert,
                  daUndo ) ;

 tDayRSHist = record
  Action     : tDayRSAction ;
  TimeStamp  : tDateTime    ;
  TSRefPoint : tTSRefPoint  ;
 end ;

 tDayRSHistArray = array of tDayRSHist ;

 tDayRS = record
 private
  procedure AddHist( const pAction     : tDayRSAction ;
                     const pTSRefPoint : tTSRefPoint  ;
                     const pTimeStamp  : tDateTime    ) ;
 public
  Last       : tTSRefPoint     ;
  BeforeLast : tTSRefPoint     ;
  Hist       : tDayRSHistArray ;
  procedure Init ;
  procedure Undo( const pTimeStamp : tDateTime ) ;
  function IsNull : Boolean ;
  procedure AddNewLast( const pStopValue,
                              pStartValue : Double    ;
                        const pTimeStamp  : tDateTime ;
                        const pDirection  : ShortInt  ) ;
 end ;
 }
 tTSPointArray = array of tTSPoint ;

 tTSLine = record
 private
  AcumDiff : Double ;
  function GetText : String ;
  procedure SetText( const pText : String ) ;
  function CrossTime( const pBottomLine : tTSLine ): String ;
 public
  PointFrom : tTSPoint ;
  PointTo   : tTSPoint ;
  QtyPoints : Integer  ;
  function FC : Double ;
  function WillCrossAt( const pBottomTSLine : tTSLine      ;
                        const pLimitTime    : String = ''  ): String ;
  function Direction : ShortInt ;
  function AlmostParalel( const pTSLine : tTSLine ): Boolean ;
  function ValueAt( const pTimeStamp : tDateTime ): Double ;
  property Text : String read GetText write SetText ;
  procedure Init ;
 end ;

 tTSChannel = record
 private
  function GetText : String ;
  procedure SetText( const pText : String ) ;
  procedure DecodeExtendedRange( var pTimeStampFrom, pTimeStampTo : tDateTime );
 public
  UpperLine  : tTSLine ;
  BottomLine : tTSLine ;
  function WillCrossAt( var pValue : Double ; const pLimitTime : String = '' ): String ;
  function CandleBreakOut( const pTimeStamp    : tDateTime ;
                           const pRelativeLow ,
                                 pRelativeHigh : Double     ): Boolean ;
  function ExtendedUpperLine  : tTSLine ;
  function ExtendedBottomLine : tTSLine ;
  property Text : String read GetText write SetText ;
  function NotNull : Boolean ;
  procedure Init ;
 end ;

function BuildLine( const pTSPointArray : tTSPointArray ;
                    const pATRP         : Double        ;
                    const pUpper        : Boolean       ): tTSLine ;

function GreaterThan( const pNumber1, pNumber2 : Double          ;
                      const pOrEqual           : Boolean = False ;
                      const pPercTolerance     : Double = 0      ): Boolean ;

function LessThan   ( const pNumber1, pNumber2 : Double          ;
                      const pOrEqual           : Boolean = False ;
                      const pPercTolerance     : Double = 0      ): Boolean ;

function PontoResultante( const pPoints         : tTSPointArray ;
                          const pToleranciaPerc : Double        ;
                          var   pMinValue       : tTSPoint      ;
                          var   pMaxValue       : tTSPoint      ): tTSPoint ;

const
 cTightTolerance         = 0.01 ;
 cTightToleranceMin      = 0.20 ;
 cLooseTolerance         = 0.20 ;
 cPercToleranceFilter    = 0.05 ;
 cPercToleranceFilterMin = cTightToleranceMin ;

var
 vOneSecond                              : tDateTime ;
 vFiveSeconds                            : tDateTime ;
 vOneMinute                              : tDateTime ;
 vHalfMinute                             : tDateTime ;
 vAlmostOneMinute                        : tDateTime ;
 vOneHour                                : tDateTime ;
 vHalfHour                               : tDateTime ;
 vOneHourHalf                            : tDateTime ;


implementation

type
 tPontoMedia = record
  Index1    : Integer   ;
  Index2    : Integer   ;
  Ponto1    : tTSPoint  ;
  Ponto2    : tTSPoint  ;
  Diferenca : Double    ;
  TimeStamp : tDateTime ;
 end ;

function Segundos( pTimeStamp : tDateTime ): Integer ;
begin
 pTimeStamp := pTimeStamp - Trunc( pTimeStamp ) ;
 Result     := Trunc( Double( Round( pTimeStamp * 24 * 60 * 60 ) ) ) ;
end ;

function TSLineFromPoints( const pIndex1,
                                 pIndex2       : Integer       ;
                           const pTSPointArray : tTSPointArray ): tTSLIne ;
var
 Contador   : Integer  ;
 lFC        : Double   ;
 lValueVar  : Double   ;
 lTimeVar   : Integer  ;
 lCalcPoint : Double   ;
 lDiff      : Double   ;
begin

 Result.Init ;

 lValueVar := pTSPointArray[ pIndex1 ].Value - pTSPointArray[ pIndex2 ].Value ;
 lTimeVar  := Segundos( pTSPointArray[ pIndex1 ].TimeStamp ) - Segundos( pTSPointArray[ pIndex2 ].TimeStamp ) ;

 if lTimeVar <> 0 then
 begin

  lFC       := lValueVar / lTimeVar ;

  for Contador := 0 to Length( pTSPointArray ) - 1 do
  begin

   if ( Contador <> pIndex1 ) and
      ( Contador <> pIndex2 ) then
   begin

    if ( pTSPointArray[ Contador ].Value <> 0 ) and
       ( pTSPointArray[ pIndex1  ].Value <> 0 ) and
       ( pTSPointArray[ pIndex2  ].Value <> 0 ) then
    begin

     // Calcular ponto da reta no mesmo timestamp do ponto coletado
     lCalcPoint := pTSPointArray[ pIndex1 ].Value + ( lFC * ( Segundos( pTSPointArray[ Contador ].TimeStamp ) - Segundos( pTSPointArray[ pIndex1 ].TimeStamp ) ) ) ;

     // Calcular a diferença entre os 2 pontos
     lDiff := Abs( ( lCalcPoint - pTSPointArray[ Contador ].Value ) / lCalcPoint * 100 ) ;

     // Caso esta diferença seja menor do que 0.10%, considera ponto válido
     if lDiff < 0.15 then
     begin

      // Registro de diferença entre os pontos calculado e coletado
      Result.AcumDiff  := Result.AcumDiff + lDiff ;
      Inc( Result.QtyPoints ) ;

     end;

    end ;

   end ;

  end ;

  if Result.QtyPoints <> 0 then
  begin

   // Transforma diferença em média
   Result.AcumDiff  := Result.AcumDiff / Result.QtyPoints ;
   Result.PointFrom := pTSPointArray[ pIndex2 ] ;
   Result.PointTo   := pTSPointArray[ pIndex1 ] ;

   // Acresce os 2 pontos base.
   Inc( Result.QtyPoints, 2 ) ;

  end ;

 end ;

end ;

function BuildLine( const pTSPointArray : tTSPointArray ;
                    const pATRP         : Double        ;
                    const pUpper        : Boolean       ): tTSLine ;
var
 Contador1,
 Contador2     : Integer  ;
 lTSLine       : tTSLine  ;
 lTSPoint      : tTSPoint ;
 lVAlueAtPoint : Double   ;
begin


 Result.Init ;

 for Contador1 := 0 to Length( pTSPointArray ) - 1 do
 begin

  for Contador2 := Contador1 + 1 to Length( pTSPointArray ) - 1 do
  begin

   lTSLine := TSLineFromPoints( Contador1,
                                Contador2,
                                pTSPointArray ) ;

   if lTSLine.AcumDiff <> 0 then
   begin

    if ( Result.AcumDiff = 0 ) or
       ( lTSLine.AcumDiff  < Result.AcumDiff  ) or
       ( lTSLine.QtyPoints > Result.QtyPoints ) then
     Result := lTSLine ;

   end ;

  end ;

 end ;

 if Result.PointFrom.Value <> 0 then
 begin

  for Contador1 := 0 to Length( pTSPointArray ) - 1 do
  begin

   lTSPoint       := pTSPointArray[ Contador1 ] ;
   lValueAtPoint  := Result.ValueAt( lTSPoint.TimeStamp ) ;

   if ( lTSPoint.Value - lValueAtPoint ) * IIf( pUpper, 1, -1 ) / lValueAtPoint * 100 > pATRP / 2 then
   begin

    Result.Init ;
    Exit ;

   end ;

  end ;

 end ;

end ;

procedure tTSLine.Init  ;
begin

 PointFrom.Init ;
 PointTo.Init   ;
 QtyPoints := 0 ;
 AcumDiff  := 0 ;

end ;

procedure tTSPoint.Init ;
begin

 TimeStamp := 0 ;
 Value     := 0 ;

end ;

function tTSPoint.MinutesFromStart( const pTradeStartTime : String ): Integer ;
begin
 Result := Trunc( ( StrToTime( TimeToStr( TimeStamp ) ) - StrToTime( pTradeStartTime ) ) * 24 * 60 ) ;
end;

function GreaterThan( const pNumber1, pNumber2 : Double          ;
                      const pOrEqual           : Boolean = False ;
                      const pPercTolerance     : Double = 0      ): Boolean ;
var
 lNewNumber : Double ;
begin

 lNewNumber := pNumber1 - ( pNumber1 * pPercTolerance / 100 ) ;

 if pOrEqual then
  Result := lNewNumber >= pNumber2
 else
  Result := lNewNumber = pNumber2 ;

end ;

function LessThan   ( const pNumber1, pNumber2 : Double          ;
                      const pOrEqual           : Boolean = False ;
                      const pPercTolerance     : Double = 0      ): Boolean ;
begin

 Result := not GreaterThan( pNumber1, pNumber2, pOrEqual, - pPercTolerance ) ;

end ;

function TotalCombinations( const pPointsCount : Integer ): Integer ;
begin

 Result := Trunc( pPointsCount * ( pPointsCount - 1 ) / 2 ) ;

end ;

function PontoResultante( const pPoints         : tTSPointArray ;
                          const pToleranciaPerc : Double        ;
                          var   pMinValue       : tTSPoint      ;
                          var   pMaxValue       : tTSPoint      ): tTSPoint ;
var
 lPontosMedia  : array of tPontoMedia ;
 Contador1,
 Contador2     : Integer              ;
 lIndex        : Integer              ;
 lStringList   : tStringList          ;

 procedure VerifyPointIntoStringList( const pPoint : tTSPoint ) ;
 var
  lStr   : String  ;
 begin

  lStr   := FloatToStr( pPoint.Value ) ;

  if lStringList.IndexOf( lStr ) = -1 then
  begin

   lStringList.Add( lStr ) ;
   Result.Value     := Result.Value + pPoint.Value ;
   Inc( lIndex ) ;

   if ( pMinValue.Value = 0 ) or
      ( pPoint.Value < pMinValue.Value ) then
    pMinValue := pPoint ;

   if ( pMaxValue.Value = 0 ) or
      ( pPoint.Value > pMaxValue.Value ) then
    pMaxValue := pPoint ;

  end ;

 end ;

begin

 pMinValue.Value     := 0 ;
 pMinValue.TimeStamp := 0 ;
 pMaxValue.Value     := 0 ;
 pMaxValue.TimeStamp := 0 ;

 SetLength( lPontosMedia, TotalCombinations( Length( pPoints ) ) ) ;

 lIndex := 0 ;
 Result.Value     := 0 ;
 Result.TimeStamp := 0 ;

 for Contador1 := Low( pPoints ) to High( pPoints ) do
 begin

  for Contador2 := Contador1 + 1 to High( pPoints ) do
  begin

   with lPontosMedia[ lIndex ] do
   begin

//    if ( Ponto1.Value <> 0 ) and
//       ( Ponto2.Value <> 0 ) then
    begin
    
     Index1    := Contador1            ;
     Index2    := Contador2            ;
     Ponto1    := pPoints[ Contador1 ] ;
     Ponto2    := pPoints[ Contador2 ] ;
     TimeStamp := pPoints[ Contador1 ].TimeStamp ;
     Diferenca := Abs( Ponto1.Value - Ponto2.Value ) / MinValue( [ Ponto1.Value, Ponto2.Value ] ) * 100 ;

     if Diferenca = 0 then
     begin

      Result.Value     := Ponto1.Value ;
      Result.TimeStamp := MaxValue( [ pPoints[ Contador1 ].TimeStamp, pPoints[ Contador2 ].TimeStamp ] ) ;
      pMinValue        := Ponto1 ;
      pMaxValue        := Ponto2 ;
      Exit ;

     end ;

    end ;
    
   end ;

   Inc( lIndex ) ;

  end ;

 end ;

 lStringList := tStringList.Create ;
 lIndex      := 0 ;

 for Contador1 := Low( lPontosMedia ) to High( lPontosMedia ) do
 begin

  if lPontosMedia[ Contador1 ].Diferenca < pToleranciaPerc then
  begin

   VerifyPointIntoStringList( lPontosMedia[ Contador1 ].Ponto1 ) ;
   VerifyPointIntoStringList( lPontosMedia[ Contador1 ].Ponto2 ) ;

   if lPontosMedia[ Contador1 ].TimeStamp > Result.TimeStamp then
    Result.TimeStamp := lPontosMedia[ Contador1 ].TimeStamp ;

  end ;

 end ;

 if lIndex <> 0 then
  Result.Value := Result.Value / lIndex ;

 lStringList.Free   ;

end ;

{ tLine }

function tTSLine.GetText: String;
begin
 Result := '' ;
end;

function tTSLine.AlmostParalel( const pTSLine : tTSLine ): Boolean ;
var
 lFC1,
 lFC2,
 lD1,
 lD2,
 lD3,
 lD4 : Double ;
begin

 lFC1 := pTSLine.FC ;
 lFC2 := FC ;

 lD1 := Abs( pTSLine.ValueAt( PointFrom.TimeStamp ) - PointFrom.Value ) / PointFrom.Value * 100 ;
 lD2 := Abs( pTSLine.ValueAt( PointTo.TimeStamp )   - PointTo.Value   ) / PointTo.Value * 100 ;
 lD3 := Abs( ValueAt( pTSLine.PointFrom.TimeStamp ) - pTSLine.PointFrom.Value ) / pTSLine.PointFrom.Value * 100 ;
 lD4 := Abs( ValueAt( pTSLine.PointTo.TimeStamp )   - pTSLine.PointTo.Value   ) / pTSLine.PointTo.Value * 100 ;

 Result := ( ( lFC1 = 0 ) or ( lFC2 = 0 ) or ( Abs( lFC1 - lFC2 ) / lFC1 * 100 < 25 ) ) and
           ( lD1 < 1 ) and
           ( lD2 < 1 ) and
           ( lD3 < 1 ) and
           ( lD4 < 1 ) ;

end ;

function tTSLine.Direction: ShortInt;
begin

 Result := Iif( PointTo.Value >= PointFrom.Value, 1 , -1 ) ;

end ;

function tTSLine.FC : Double ;
begin

 Result := ( PointTo.Value - PointFrom.Value ) / ( Segundos( PointTo.TimeStamp ) - Segundos( PointFrom.TimeStamp ) ) ;

end;

procedure tTSLine.SetText(const pText: String);
begin

end;

function tTSLine.ValueAt( const pTimeStamp : tDateTime ): Double ;
begin

 Result := RoundDecimal( PointFrom.Value + ( Segundos( pTimeStamp ) - Segundos( PointFrom.TimeStamp ) ) * FC, 2 ) ;

end ;

function tTSLine.CrossTime( const pBottomLine : tTSLine ): String ;
begin

 Result := TimeToStr( ( pBottomLine.ValueAt( PointFrom.TimeStamp ) - PointFrom.Value ) / ( FC - pBottomLine.FC ) / 60 / 60 / 24 + PointFrom.TimeStamp ) ;

 if Result <> '' then
 begin

 end ;

end ;

function tTSLine.WillCrossAt( const pBottomTSLine : tTSLine      ;
                              const pLimitTime    : String = ''  ): String ;
var
 lWillCross : Boolean ;
 lTime      : String  ;
begin

 Result     := '' ;

 if Abs ( pBottomTSLine.FC - FC ) > 0.001 then
 begin

  lWillCross := ( pBottomTSLine.ValueAt( PointFrom.TimeStamp ) - PointFrom.Value ) < ( pBottomTSLine.ValueAt( PointTo.TimeStamp )   - PointTo.Value   ) ;

  if lWillCross then
  begin

   Result := CrossTime( pBottomTSLine ) ;

   if pLimitTime <> '' then
   begin

    lTime := TimeToStr( MaxValue( [ PointTo.TimeStamp, pBottomTSLine.PointTo.TimeStamp ] ) ) ;

    if StrToTime( Result ) - StrToTime( lTime ) > StrToTime( pLimitTime ) then
     Result := '' ;

   end ;

  end ;

 end ;

end ;

{ tTSPoint }

function tTSPoint.GetText: String;
begin
 Result := '' ;
end;

procedure tTSPoint.SetText( const pText : String ) ;
begin

end ;

function tTSPoint.Time: String;
begin

 if TimeStamp <> 0 then
  Result := TimeToStr( TimeStamp )
 else
  Result := '' ;

end;

{ tTSChannel }


function tTSChannel.CandleBreakOut( const pTimeStamp    : tDateTime ;
                                    const pRelativeLow ,
                                          pRelativeHigh : Double     ): Boolean ;
var
 lValue : Double ;
begin


 if pRelativeHigh > pRelativeLow then
 begin

  lValue := UpperLine.ValueAt( pTimeStamp ) ;
  Result := ( ( pRelativeLow < lValue ) and
               ( pRelativeHigh > lValue ) ) or
            ( ( pRelativeLow > lValue ) and
               ( pRelativeHigh > lValue ) )

 end
 else
 begin

  lValue := BottomLine.ValueAt( pTimeStamp ) ;
  Result := ( ( pRelativeLow > lValue ) and
              ( pRelativeHigh < lValue ) ) or
            ( ( pRelativeLow < lValue ) and
              ( pRelativeHigh < lValue ) ) ;

 end ;

end;

procedure tTSChannel.DecodeExtendedRange( var pTimeStampFrom, pTimeStampTo : tDateTime ) ;
begin

 pTimeStampFrom  := MinValue( [ BottomLine.PointFrom.TimeStamp, UpperLine.PointFrom.TimeStamp ] ) - vOneMinute / 4 ;
// pTimeStampTo    := MaxValue( [ BottomLine.PointTo.TimeStamp  , UpperLine.PointTo.TimeStamp   ] ) + vOneMinute / 2 ;
 pTimeStampTo    := Trunc( BottomLine.PointTo.TimeStamp ) + StrToTime( UpperLine.CrossTime( BottomLine ) ) ;

end ;

function tTSChannel.ExtendedBottomLine: tTSLine;
var
 lTimeStampFrom,
 lTimeStampTo   : tDateTime ;
begin

 DecodeExtendedRange( lTimeStampFrom, lTimeStampTo ) ;

 Result.AcumDiff  := BottomLine.AcumDiff  ;
 Result.QtyPoints := BottomLine.QtyPoints ;

 Result.PointFrom.TimeStamp := lTimeStampFrom ;
 Result.PointFrom.Value     := BottomLine.ValueAt( lTimeStampFrom ) ;
 Result.PointTo.TimeStamp   := lTimeStampTo   ;
 Result.PointTo.Value       := BottomLine.ValueAt( lTimeStampTo ) ;

end ;

function tTSChannel.ExtendedUpperLine: tTSLine;
var
 lTimeStampFrom,
 lTimeStampTo   : tDateTime ;
begin

 DecodeExtendedRange( lTimeStampFrom, lTimeStampTo ) ;

 Result.AcumDiff  := UpperLine.AcumDiff  ;
 Result.QtyPoints := UpperLine.QtyPoints ;

 Result.PointFrom.TimeStamp := lTimeStampFrom ;
 Result.PointFrom.Value     := UpperLine.ValueAt( lTimeStampFrom ) ;
 Result.PointTo.TimeStamp   := lTimeStampTo   ;
 Result.PointTo.Value       := UpperLine.ValueAt( lTimeStampTo ) ;

end ;

function tTSChannel.GetText: String;
begin
 Result := '' ;
end;

procedure tTSChannel.Init;
begin
 UpperLine.Init  ;
 BottomLine.Init ;
end ;

function tTSChannel.NotNull: Boolean;
begin
 Result := ( UpperLine.PointFrom.Value <> 0  ) and
           ( BottomLine.PointFrom.Value <> 0 ) ;
end;

procedure tTSChannel.SetText(const pText: String);
begin

end;

function tTSChannel.WillCrossAt( var pValue : Double ; const pLimitTime : String = '' ): String ;
begin

 Result := UpperLine.WillCrossAt( BottomLine, pLimitTime ) ;

 if Result <> '' then
  pValue := UpperLine.ValueAt( Trunc( UpperLine.PointFrom.TimeStamp ) + StrToTime( Result ) )
 else
  pValue := 0 ;


end;

{ tTSRefPoint }

function tTSBMPoint.GainPerc : Double ;
begin

 if Close <> 0 then
  Result := ( Close - StartValue ) / StartValue * 100 * Direction
 else
  Result := 0 ;

end;

procedure tTSBMPoint.Init ;
begin

 TimeStamp  := 0 ;
 StartValue := 0 ;
 TrendQty   := 0 ;
 Direction  := 0 ;
 High       := 0 ;
 Low        := 0 ;
 Close      := 0 ;
 ATRP       := 0 ;

end ;

function tTSBMPoint.IsNull: Boolean ;
begin

 Result := ( TimeStamp  = 0 ) and
           ( StartValue = 0 ) and
           ( TrendQty   = 0 ) and
           ( Direction  = 0 ) and
           ( High       = 0 ) and
           ( Low        = 0 ) and
           ( Close      = 0 ) and
           ( ATRP       = 0 ) ;

end ;

function tTSBMPoint.MaxGainPerc: Double;
begin
 Result := ( High - StartValue ) / StartValue * 100 * Direction ;
end;

function tTSBMPoint.RelativeHigh : Double ;
begin

 if Direction < 0 then
  Result := Low
 else
  Result := High ;

end ;

function tTSBMPoint.RelativeLow : Double ;
begin

 if Direction < 0 then
  Result := High
 else
  Result := Low ;

end ;

(*
{ tDayRS }

procedure tDayRS.AddHist( const pAction     : tDayRSAction ;
                          const pTSRefPoint : tTSRefPoint  ;
                          const pTimeStamp  : tDateTime    ) ;
var
 lLength : Integer ;
begin

 lLength := Length( Hist ) ;
 SetLength( Hist, lLength + 1 ) ;

 with Hist[ lLength ] do
 begin

  Action     := pAction     ;
  TimeStamp  := pTimeStamp  ;
  TSRefPoint := pTSRefPoint ;

 end ;

end;

procedure tDayRS.AddNewLast( const pStopValue,
                                   pStartValue : Double    ;
                             const pTimeStamp  : tDateTime ;
                             const pDirection  : ShortInt  ) ;
begin

 BeforeLast := Last ;

 with Last do
 begin

  StopValue  := pStopValue  ;
  StartValue := pStartValue ;
  TimeStamp  := pTimeStamp  ;
  Direction  := pDirection  ;

 end ;

 AddHist( daInsert, Last, pTimeStamp ) ;

end ;

procedure tDayRS.Init ;
begin

 Last.Init       ;
 BeforeLast.Init ;

end;

function tDayRS.IsNull: Boolean;
begin

 Result := Last.IsNull and BeforeLast.IsNull ;

end ;

procedure tDayRS.Undo( const pTimeStamp : tDateTime ) ;
begin

 Last := BeforeLast ;
 BeforeLast.Init    ;

 AddHist( daUndo, Last, pTimeStamp ) ;

end;
*)

initialization

 vOneSecond            := StrToTime( '00:00:01' ) ;
 vFiveSeconds          := StrToTime( '00:00:05' ) ;
 vOneMinute            := StrToTime( '00:01:00' ) ;
 vHalfMinute           := vOneMinute / 2          ;
 vAlmostOneMinute      := StrToTime( '00:00:59' ) ;
 vHalfHour             := StrToTime( '00:30:00' ) ;
 vOneHour              := StrToTime( '01:00:00' ) ;
 vOneHourHalf          := StrToTime( '01:30:00' ) ;

end.
