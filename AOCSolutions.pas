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
  private
    IdMap: TDictionary<integer, integer>;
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
procedure TAdventOfCodeDay1.BeforeSolve;
var
  s: string;
  id, count: integer;
begin
  idMap := TDictionary<integer, integer>.Create;
  for s in FInput do
  begin
    id := s.ToInteger;
    IdMap.TryGetValue(id, count);
    IdMap.AddOrSetValue(id, count + 1);
  end;
end;

procedure TAdventOfCodeDay1.AfterSolve;
begin
  idMap.Free;
end;

function TAdventOfCodeDay1.SolveA: Variant;

  function FindMax: integer;
  var
    kvp: TPair<Integer, integer>;
    BestCount: integer;
  begin
    Result := 0;
    BestCount := 0;

    for kvp in idMap do
      if kvp.Value > BestCount then
      begin
        Result := kvp.Key;
        BestCount := kvp.Value;
      end;

    idMap.Remove(Result);
  end;

begin
  Result := FindMax * FindMax * FindMax
end;

function TAdventOfCodeDay1.SolveB: Variant;

  function FindMin: integer;
  var
    kvp: TPair<Integer, integer>;
    BestCount: integer;
  begin
    Result := 0;
    BestCount := MaxInt;

    for kvp in idMap do
      if kvp.Value < BestCount then
      begin
        Result := kvp.Key;
        BestCount := kvp.Value;
      end;

    idMap.Remove(Result);
  end;

begin
  Result := FindMin * FindMin * FindMin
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
