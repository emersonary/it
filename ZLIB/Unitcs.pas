unit Unitcs;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  UThreadStringList,
  Dialogs, ExtCtrls, StdCtrls;

type

  tMaisMenos = class( tThread )
  public
   constructor Create ;
   procedure Execute ; override ;
  end ;

  tClear = class( tThread )
  public
   constructor Create ;
   procedure Execute ; override ;
  end ;


  TForm1 = class(TForm)
    Button1: TButton;
    Timer1: TTimer;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1 : TForm1  ;
  CS    : TRTLCriticalSection ;
  vStringList : tStringList ;

implementation

{$R *.dfm}

{ tMaisMenos }

constructor tMaisMenos.Create;
begin
 inherited Create( True ) ;
end;

procedure tMaisMenos.Execute;
var
 lIncr    : Integer ;
 Contador : Integer ;
begin
 inherited ;

 while True do
 begin

  try

   EnterCriticalSection( CS ) ;

   lIncr := Random( 100 ) ;

   for Contador := 0 to lIncr do
    vStringList.Add( IntToStr( Contador ) ) ;

  finally ;

   LeaveCriticalSection( CS ) ;

  end ;

 end ;

end;

procedure TForm1.FormCreate(Sender: TObject);
begin
 InitializeCriticalSection( CS ) ;
 vStringList := tStringList.Create ;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
 try
  EnterCriticalSection( CS ) ;
  Label1.Caption := IntToStr( vStringList.Count ) ;
 finally
  LeaveCriticalSection( CS ) ;
 end ;

end;

procedure TForm1.Button1Click(Sender: TObject);
var
 lMaisMenos1 : tMaisMenos ;
 lMaisMenos2 : tMaisMenos ;
 lClear      : tClear     ;
begin
 lMaisMenos1 := tMaisMenos.Create ;
 lMaisMenos1.Resume ;
 lMaisMenos2 := tMaisMenos.Create ;
 lMaisMenos2.Resume ;
 lClear      := tClear.Create ;
 lClear.Resume ;
end;


{ tClear }

constructor tClear.Create;
begin
 inherited Create( True ) ;
end;

procedure tClear.Execute;
begin

 inherited ;

 while True do
 begin

  try

   EnterCriticalSection( CS ) ;

   while vStringList.Count <> 0
    do vStringList.Delete( 0 ) ;

  finally

   LeaveCriticalSection( CS ) ;

  end ;

 end ;

end;

end.
