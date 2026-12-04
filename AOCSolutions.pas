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

  TAdventOfCodeDay3 = class(TAdventOfCode)
  private
    resultA, ResultB: Variant;
  protected
    procedure BeforeSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay4 = class(TAdventOfCode)
  private
    function CalculateBarcodeCost(const aBarcode: string): integer;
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
  Result := aTo - aFrom;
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
    Inc(result, CalcDistance(CurrentColorId, TargetColorId));
    CurrentColorId := TargetColorId;
  end;
end;

function TAdventOfCodeDay2.SolveB: Variant;
var
  CharCounts: IntegerArray;

  function PickTarget(aCurrentColorId: integer): integer;
  var
    tmp, i: integer;
  begin
    result := -1 ;
    for i := 0 to 5 do
    begin
      tmp := aCurrentColorId - i;
      if tmp < 0 then
        Inc(tmp, 6);
      if CharCounts[tmp] > 0 then
        exit(tmp);
    end;
  end;

var
  target: char;
  ColorId, CurrentColorId, TargetColorId: integer;
begin
  SetLength(CharCounts, 6);
  for target in FInput[0] do
  begin
    ColorId := CharToColorId(target);
    CharCounts[ColorId] := CharCounts[ColorId] + 1;
  end;

  CurrentColorId := CharToColorId('r');;
  result := 0;

  TargetColorId := PickTarget(CurrentColorId);
  while TargetColorId >= 0 do
  begin
    inc(Result, CalcDistance(CurrentColorId, TargetColorId));
    if CharCounts[TargetColorId] > 1 then
      inc(Result, (CharCounts[TargetColorId]-1) * 6);

    CharCounts[TargetColorId] := 0;
    CurrentColorId := TargetColorId;
    TargetColorId := PickTarget(TargetColorId);
  end;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay3'}
procedure TAdventOfCodeDay3.BeforeSolve;
var
  Grid: TAocGrid<boolean>;

  function IsTree(aX, aY: integer): boolean;
  var
    Tree: boolean;
  begin
    Result := Grid.TryGetValue(aX, aY, Tree) and Tree;
  end;

var
  x, y, xDelta, yDelta, xTemp, yTemp: integer;
begin
  ResultA := 0;
  ResultB := 0;

  Grid := TAocGridHelper.CreateBooleanGrid(FInput);

  for y := 0 to Grid.MaxY -2 do
    for x := 0 to Grid.MaxX -2 do
      begin
        if not IsTree(x, y) then
          Continue;

        for yTemp := y + 1 to Grid.MaxY -1 do
          for xTemp := x to Grid.MaxX -1 do
          begin
            if IsTree(xTemp, yTemp) then
            begin
              xDelta := xTemp - x;
              yDelta := yTemp - y;

              if IsTree(x + xDelta + yDelta, y + ydelta - xDelta) and IsTree(x + yDelta, y - xDelta) then
              begin
                if (xDelta = 0) or (yDelta = 0) then
                  inc(ResultA);
                inc(ResultB);
              end;
            end;
          end;
      end;
  Grid.Free;
end;

function TAdventOfCodeDay3.SolveA: Variant;
begin
  Result := resultA;
end;

function TAdventOfCodeDay3.SolveB: Variant;
begin
  Result := ResultB;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay4'}
function TAdventOfCodeDay4.CalculateBarcodeCost(const aBarcode: string): integer;

 function CanUsePart(aPart: string): boolean;
  var
    i, partIndex: integer;
  begin
    result := true;

    for i := Length(aPart) + 1 to length(aBarcode) do
    begin
      PartIndex := ((i - 1) mod Length(aPart)) + 1;

      if aPart[PartIndex] = '?' then
        aPart[PartIndex] := aBarcode[i];

      if (aPart[PartIndex] <> aBarcode[i]) and (aBarcode[i] <> '?') then
        exit(false);
    end;
  end;

var
  Part: string;
begin
  Part := aBarcode[1] ;

  while not CanUsePart(Part) do
    Part := part + aBarcode[length(part) + 1];

   result := Length(Part);
end;

function TAdventOfCodeDay4.SolveA: Variant;
var
  s: string;
begin
  result := 0;
  for s in FInput do
    inc(result, CalculateBarcodeCost(s));
end;

function TAdventOfCodeDay4.SolveB: Variant;
var
  s, fullCode: string;
begin
  fullCode := '';
  for s in FInput do
    fullCode := fullCode + s;

  Result := CalculateBarcodeCost(fullCode);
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
  TAdventOfCodeDay1,TAdventOfCodeDay2, TAdventOfCodeDay3, TAdventOfCodeDay4 ]);

end.
