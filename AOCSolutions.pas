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

  TAdventOfCodeDay2 = class(TAdventOfCode)
  private
    function CharToColorId(aChar: char): integer;
    function CalcDistance(aFrom, aTo: integer): integer;
  protected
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

{$REGION 'TAdventOfCodeDay2'}
function TAdventOfCodeDay2.CharToColorId(aChar: char): integer;
begin
  Result := IndexStr(aChar, ['r', 'o', 'y', 'g', 'b', 'v']);
end;

function TAdventOfCodeDay2.CalcDistance(aFrom, aTo: integer): integer;
begin
  Result := aFrom - aTo;
  if Result <= 0 then
    inc(Result, 6);
end;

function TAdventOfCodeDay2.SolveA: Variant;
var
  wayPoint: char;
  CurrentColorId, TargetColorId: integer;
begin
  CurrentColorId := CharToColorId('r');
  result := 0;

  for wayPoint in FInput[0] do
  begin
    TargetColorId := CharToColorId(wayPoint);
    Inc(result, CalcDistance(TargetColorId, CurrentColorId));
    CurrentColorId := TargetColorId;
  end;
end;

function TAdventOfCodeDay2.SolveB: Variant;
var
  CharCounts: IntegerArray;

  function PickTarget(aCurrentColorId: integer): integer;
  var
    BestDistance, i: integer;
  begin
    BestDistance := 0;
    result := -1 ;
    for i := 0 to 5 do
      if (CharCounts[i] > 0) and (CalcDistance(aCurrentColorId, i) > BestDistance) then
      begin
        result := i;
        BestDistance := CalcDistance(aCurrentColorId, i);
      end;
  end;

var
  target: char;
  CurrentColorId, TargetColorId: integer;
  ColorId: integer;
begin
  SetLength(CharCounts, 6);
  for target in FInput[0] do
  begin
    ColorId := CharToColorId(target);
    CharCounts[ColorId] := CharCounts[ColorId] + 1;
  end;

  CurrentColorId := CharToColorId('r');
  result := 0;

  TargetColorId := PickTarget(CurrentColorId);
  repeat
    Result := Result + CalcDistance(CurrentColorId, TargetColorId);
    if CharCounts[TargetColorId] > 1 then
      inc(Result, CharCounts[TargetColorId] * 6);

    CharCounts[TargetColorId] := 0;
    CurrentColorId := TargetColorId;
    TargetColorId := PickTarget(TargetColorId);
  until (TargetColorId = -1);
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
  TAdventOfCodeDay1,TAdventOfCodeDay2]);

end.
