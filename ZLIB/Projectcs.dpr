program Projectcs;

uses
  Forms,
  Unitcs in 'Unitcs.pas' {Form1},
  UThreadStringList in '..\..\..\temp\UThreadStringList.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
