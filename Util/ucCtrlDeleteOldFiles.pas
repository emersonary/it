unit ucCtrlDeleteOldFiles ;

interface

uses
 ucAux,
 IOUtils,
 Classes,
 SysUtils ;

procedure DeleteFilesFromRootFolder( const pFolder, pFilterFolder : String ;
                                     const pPreviousThan          : tDate  ) ;

implementation

type
 tDeleteFolderFile = class( tThread )
 private
  vFolder       : String ;
  vFilterFolder : String ;
  vPreviousThan : tDate  ;
  procedure DeleteFolderFiles( const pFolder : String ) ;
 public
  procedure Execute ; override ;
  constructor Create( const pFolder,
                            pFilterFolder : String ;
                      const pPreviousThan : tDate  ) ;
 end ;

procedure DeleteFilesFromRootFolder( const pFolder, pFilterFolder : String ;
                                     const pPreviousThan          : tDate  ) ;
begin

 tDeleteFolderFile.Create( pFolder, pFilterFolder, pPreviousThan ).Start ;

end ;

{ tDeleteFolderFile }

constructor tDeleteFolderFile.Create( const pFolder,
                                            pFilterFolder : String ;
                                      const pPreviousThan : tDate  ) ;
begin

 inherited Create( True ) ;

 vFolder         := pFolder       ;
 vFilterFolder   := pFilterFolder ;
 vPreviousThan   := pPreviousThan ;

 FreeOnTerminate := True ;

end ;

function TimeStampFromFolder( pFolder : String ): tDateTime ;
var
 lDia,
 lMes,
 lAno : String  ;

 procedure DecodePosAndReadLast( var pLast : String ) ;
 var
  lPos : Integer ;
 begin

  lPos := BackwardsPos( '\', pFolder ) ;

  if lPos <> 0 then
  begin

   pLast   := Copy( pFolder, lPos + 1, Length( pFolder ) ) ;
   pFolder := Trim( Copy( pFolder, 1, lPos - 1 ) ) ;

  end ;

 end;

begin

 Result  := 0 ;

 if pFolder <> '' then
 begin

  pFolder := Trim( pFolder ) ;

  if pFolder[ Length( pFolder ) ] = '\' then
   pFolder := Copy( pFolder, 1, Length( pFolder ) - 1 ) ;

  DecodePosAndReadLast( lDia ) ;
  DecodePosAndReadLast( lMes ) ;
  DecodePosAndReadLast( lAno ) ;

  if not TryStrToDate( Copy( lDia, 4, 2 ) + '/' +
                       Copy( lMes, 4, 2 ) + '/' +
                       Copy( lAno, 4, 4 ), Result ) then
   raise exception.Create( 'Erro de conversão de String DecodePosAndReadLast' ) ;

 end ;

 if Result = 0 then
  raise exception.Create( 'conversão de String DecodePosAndReadLast não executada' ) ;

end ;

procedure tDeleteFolderFile.DeleteFolderFiles( const pFolder : String ) ;
var
 lSearchRec   : tSearchRec ;
 lIdDiaFolder : Boolean    ;
 lName,
 lName2       : String     ;

 function PassaFolder( const pFolderName  : String  ;
                       var   pIsDiaFolder : Boolean ): Boolean ;
 var
  lFolderName : String ;
  lPref       : String ;
 begin

  lFolderName     := UpperCase( pFolderName )   ;
  lPref           := Copy( lFolderName, 1, 3  ) ;
  pIsDiaFolder    := lPref = 'DIA' ;

  Result          := ( ( lPref = 'ANO' ) or
                       ( lPref = 'MES' ) or
                       ( pIsDiaFolder ) ) and ( Pos( '.', lFolderName ) = 0 ) ;

 end ;

begin

 if FindFirst( PutBarra( pFolder ) + '*', faDirectory, lSearchRec ) = 0 then
 repeat

  lName := PutBarra( pFolder ) + lSearchRec.Name ;

  if PassaFolder( lSearchRec.Name, lIdDiaFolder ) then
  begin

   if ( lIdDiaFolder ) and ( TimeStampFromFolder( lName ) < vPreviousThan ) then
   begin

    lName2 := PutBarra( lName ) + vFilterFolder ;

    if DirectoryExists( lName2 ) then
    begin

     TDirectory.Delete( lName2, True ) ;

     if ( DirectoryExists( lName ) ) and ( TDirectory.IsEmpty( lName ) ) then
      TDirectory.Delete( lName, False ) ;

    end ;

   end
   else
    DeleteFolderFiles( lName ) ;

  end ;

 until FindNext( lSearchRec ) <> 0 ;

 FindClose( lSearchRec ) ;

end ;

procedure tDeleteFolderFile.Execute ;
begin

 DeleteFolderFiles( vFolder ) ;

 Terminate ;

end ;

end.
