unit AOCSolutions;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, RTTI,
  Generics.Defaults, System.Generics.Collections,
  System.Diagnostics, AOCBase, RegularExpressions, System.DateUtils,
  System.StrUtils,
  System.Math, uAOCUtils, System.Types, PriorityQueues, System.Json,
  AocLetterReader, uAOCTimer, uAocGrid,
  System.Threading, System.SyncObjs, system.Hash,
  Vcl.Imaging.pngimage, Vcl.Graphics;

type
  IntegerArray = Array Of Integer;

  TAdventOfCodeDay1 = class(TAdventOfCode)
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay = class(TAdventOfCode)
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;


implementation

{$REGION 'TAdventOfCodeDay1'}
procedure TAdventOfCodeDay1.AfterSolve;
begin
//
end;

procedure TAdventOfCodeDay1.BeforeSolve;
begin
//
end;

function TAdventOfCodeDay1.SolveA: Variant;
var
  s: string;
  Split: TStringDynArray;
begin
  for s in FInput do
  begin
    Split := SplitString(s, ' ');
  end;
end;

function TAdventOfCodeDay1.SolveB: Variant;
begin
   Result := null;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay'}
procedure TAdventOfCodeDay.AfterSolve;
begin
//
end;

procedure TAdventOfCodeDay.BeforeSolve;
begin
//
end;

function TAdventOfCodeDay.SolveA: Variant;
var
  s: string;
  Split: TStringDynArray;
begin
  for s in FInput do
  begin
    Split := SplitString(s, ' ');
  end;
end;

function TAdventOfCodeDay.SolveB: Variant;
begin
   Result := null;
end;
{$ENDREGION}

initialization

RegisterClasses([
  TAdventOfCodeDay1]);

end.
