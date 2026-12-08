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

  TButton = class
  public
    function Apply(const aValue: integer): integer; virtual; abstract;
  end;

  TAdventOfCodeDay5 = class(TAdventOfCode)
  private
    Buttons: TList<TButton>;
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay6 = class(TAdventOfCode)
  private
    FGrid: TAocGrid<integer>;
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay7 = class(TAdventOfCode)
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay8 = class(TAdventOfCode)
  private
    ResultA, ResultB: string;
  protected
    procedure BeforeSolve; override;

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

{$REGION 'TAdventOfCodeDay5'}
type
  TAppendButton = class(TButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TMultieplieButton = class(TButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TDivideButton = class(TButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TReplaceButton = class(TButton)
    Value1, Value2: string;
  public
    constructor create(aValue1, aValue2: string);
    function Apply(const aValue: integer): integer; override;
  end;

  TOctButton = class(TButton)
  public
    function Apply(const aValue: integer): integer; override;
  end;

{ TAppendButton }

constructor TAppendButton.create(aValue: integer);
begin
  Value := aValue;
end;

function TAppendButton.Apply(const aValue: integer): integer;
begin
  Result := aValue * 10 + Value;
end;

{ TMultieplieButton }

constructor TMultieplieButton.create(aValue: integer);
begin
  Value := aValue;
end;

function TMultieplieButton.Apply(const aValue: integer): integer;
begin
  Result := aValue * Value;
end;

{ TDivideButton }

constructor TDivideButton.create(aValue: integer);
begin
  Value := aValue;
end;

function TDivideButton.Apply(const aValue: integer): integer;
begin
  Result := Trunc(aValue / Value);
end;

{ TReplaceButton }

constructor TReplaceButton.create(aValue1, aValue2: string);
begin
  Value1 := aValue1;
  Value2 := aValue2;
end;

function TReplaceButton.Apply(const aValue: integer): integer;
begin
  Result := aValue.ToString.Replace(Value1, Value2).ToInteger;
end;

{ TOctButton }

function TOctButton.Apply(const aValue: integer): integer;
var
  num, m: integer;
begin
  num := aValue;
  m := 1;
  Result := 0;

  While num > 0 do
  begin
    inc(result, (num mod 8) * m);
    m := m * 10;
    num := num div 8;
  end;
end;

procedure TAdventOfCodeDay5.AfterSolve;
begin
  Buttons.Free;
end;

procedure TAdventOfCodeDay5.BeforeSolve;
var
  split, SplitCommand: TStringDynArray;
  s, cleanCommand: string;
  i: integer;
begin
 buttons := TObjectList<TButton>.Create;

  Split := SplitString(FInput[0], ' ');
  for s in Split do
  begin
    cleanCommand := s.Replace('[', '').Replace(']', '');

    if SameText(cleanCommand, 'oct') then
      Buttons.Add(TOctButton.Create)
    else if SameText(cleanCommand, 'bksp') then
      Buttons.Add(TDivideButton.Create(10))
    else if TryStrToInt(CleanCommand, i) then
      Buttons.Add(TAppendButton.Create(i))
    else
    begin
      SplitCommand := SplitString(cleanCommand, '*/->');
      if cleanCommand[1] = '/' then
        Buttons.Add(TDivideButton.create(SplitCommand[1].ToInteger))
      else if cleanCommand[1] = '*' then
        Buttons.Add(TMultieplieButton.create(SplitCommand[1].ToInteger))
      else if Length(SplitCommand) = 3 then
        Buttons.Add(TReplaceButton.Create(SplitCommand[0], SplitCommand[2]))
      else
        Assert(False, s);
    end;
  end;
end;

function TAdventOfCodeDay5.SolveA: Variant;
var
  Seen: TDictionary<int64, boolean>;

  procedure PressButtons(aDepth: integer; aCurrentVal:int64);
  var
    Button: TButton;
    NewVal: int64;
  begin
    Seen.AddOrSetValue(aCurrentVal, true);

    if aDepth >= 3 then
      Exit;

    for Button in buttons do
    begin
       newVal := Button.Apply(aCurrentVal);
       PressButtons(aDepth + 1, newVal);
    end;
  end;

var
  res: int64;
begin
  Seen := TDictionary<int64, boolean>.Create;
  PressButtons(0, 0);

  Result := 0;
  for res in Seen.Keys do
    Result := Result + res;

  Seen.Free;
end;

function TAdventOfCodeDay5.SolveB: Variant;
var
  Seen: TDictionary<int64, boolean>;

  procedure PressButtons(aCurrentVal:int64);
  var
    Button: TButton;
  begin
    if (aCurrentVal > 9999) or Seen.ContainsKey(aCurrentVal) then
      Exit;

    Seen.AddOrSetValue(aCurrentVal, true);
    for Button in buttons do
      PressButtons(Button.Apply(aCurrentVal))
  end;

var
  res: int64;
begin
  Seen := TDictionary<int64, boolean>.Create;
  PressButtons(0);

  Result := 0;
  for res in Seen.Keys do
    Result := Result + res;

  Seen.Free;
end;

{$ENDREGION}

{$REGION 'TAdventOfCodeDay6'}
procedure TAdventOfCodeDay6.AfterSolve;
begin
  FGrid.Free;
end;

procedure TAdventOfCodeDay6.BeforeSolve;
var
  Connections: TDictionary<integer, TList<integer>>;

  procedure FillInitialRow(const aX, aY, dX, Dy: integer);
  var
    prev, c, min, ToPlace: integer;
  begin
    if (aX >= FGrid.MaxX) or (aY >= FGrid.MaxY) then
      Exit;

    prev := FGrid.GetValue(aX-Dx, aY-Dy);

    min := MaxInt;
    toPlace := -1;
    for c in Connections[prev] do
    begin
      if (Connections[c].Count < min) and (FGrid.GetValue(aX-2*Dx, aY-2*Dy) <> c) then
      begin
        min := Connections[c].Count;
        toPlace := c;
      end;
    end;

    FGrid.SetData(aX, aY, ToPlace);
    FillInitialRow(aX+dX, aY+dY, dX, dY);
  end;

  procedure AddConnection(aFrom, aTo: integer);
  var
    Connection: TList<integer>;
  begin
    if not Connections.TryGetValue(aFrom, Connection) then
    begin
      Connection := TList<Integer>.Create;
      Connection.Capacity := 4;
      Connections.Add(aFrom, Connection);
    end;

    Connection.Add(aTo);
  end;

var
  s: string;
  Split: TStringDynArray;
  i, x, y ,c, next, CurrentLight, NextLight, InitalLight, GridSize: integer;
  kvp: TPair<integer, TList<integer>>;
begin
  Connections := TObjectDictionary<integer, TList<integer>>.Create([doOwnsValues]);

  for s in FInput do
  begin
    Split := SplitString(s, '-,');
    CurrentLight := Split[0].ToInteger;

    for i := 1 to Length(split) -1 do
    begin
      NextLight := Split[i].ToInteger;
      AddConnection(CurrentLight, NextLight);
      AddConnection(NextLight, CurrentLight);
    end;
  end;

  GridSize := Trunc(Sqrt(Connections.Count));
  FGrid := TAocStaticGrid<integer>.Create(GridSize, GridSize);

  InitalLight := MaxInt;
  for kvp in Connections do
    if kvp.Value.Count = 2 then
    begin
      InitalLight := kvp.Key;
      break;
    end;

  FGrid.SetData(0, 0, InitalLight);
  FGrid.SetData(1, 0, Connections[InitalLight][0]);
  FGrid.SetData(0, 1, Connections[InitalLight][1]);

  FillInitialRow(0, 2, 0, 1);
  FillInitialRow(2, 0, 1, 0);

  for x := 1 to FGrid.MaxX -1 do
    for y := 1 to FGrid.maxY -1 do
      for c in Connections[FGrid.GetValue(x-1, y)] do
        if connections[FGrid.GetValue(x, y-1)].Contains(c) and (FGrid.GetValue(x-1, y-1) <> c) then
          FGrid.SetData(x, y, c);

  Connections.Free;
end;

function TAdventOfCodeDay6.SolveA: Variant;
begin
  result := FGrid.GetValue(FGrid.MaxX shr 1, FGrid.MaxY shr 1)
end;

function TAdventOfCodeDay6.SolveB: Variant;

  function CheckResult(aPositions: Array of TPosition): string;
  begin
    Result := '';

    if (aPositions[2].x - aPositions[1].x = 29-47) and
       (aPositions[2].y - aPositions[1].y = 59-30) and
       (aPositions[3].x - aPositions[1].x = 56-47) and
       (aPositions[3].y - aPositions[1].y = 35-30) and
       (aPositions[3].x - aPositions[2].x = 56-29) and
       (aPositions[3].y - aPositions[2].y = 35-59) then
          Result := Format('%d,%d', [aPositions[0].x+47-aPositions[1].x, aPositions[0].y+30-aPositions[1].y]);
  end;

var
  i: integer;
  kvp: TPair<TPosition, integer>;
  Positions, MirrordPositions: array[0..3] of TPosition;
begin
   for kvp in FGrid do
    begin
      if kvp.Value <= 3 then
        Positions[kvp.Value] := kvp.Key
      else if kvp.Value = 2026 then
        Positions[0] := kvp.Key;
    end;

    while true do
    begin
      Result := CheckResult(Positions);
      if Result <> '' then
        exit;

      for i := 0 to 3 do
        MirrordPositions[i] := TPosition.Create(FGrid.MaxX - Positions[i].x, Positions[i].y);

      Result := CheckResult(MirrordPositions);
      if Result <> '' then
        exit;

      for i := 0 to 3 do
        Positions[i] := TPosition.Create(Positions[i].y, -Positions[i].x)
    end;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay7'}

type
  TFormula = class

  public
    FName: string;


  end;

  TConstant = class(TFormula)
  public
    FPosition: TPosition;
  end;

  TOffset = class(TFormula)
    FOffsetFrom: string;
    FOffset: TPosition;
  end;

  TBetween = class(TFormula)
    FBetween1, FBetween2: string;
  end;

  TExtension = class(TFormula)
    FMiddle, FEdge: string;
  end;


procedure TAdventOfCodeDay7.AfterSolve;
begin
//
end;

procedure TAdventOfCodeDay7.BeforeSolve;
begin
//
end;

function TAdventOfCodeDay7.SolveA: Variant;
var
  s: string;
  Split: TStringDynArray;
  Found: TDictionary<string, TPosition>;
  p, p1, p2: TPosition;

begin
  Exit(null);

//FInput.Clear;
//FInput.Add('A is at 10606,13707');
//FInput.Add('B is +17,-161 from A');
//FInput.Add('C is -91,+60 from D');
//FInput.Add('E is at 10379,13888');
//FInput.Add('G is +0,-0 from H');
//FInput.Add('SHOVEL is between F and C');
//FInput.Add('F is at 9960,13817');
//FInput.Add('D is between E and B');

  Found := TDictionary<string, TPosition>.Create;

  while true do
  begin
    for s in FInput do
    begin
      Split := SplitString(s, ' ,');

      if Found.ContainsKey(Split[0]) then
        Continue;

      if Split[2] = 'at' then
        Found.Add(Split[0], TPosition.Create(Split[3].ToInt64, Split[4].ToInt64))
      else if (Split[4] = 'from') and Found.TryGetValue(Split[5], p) then
        Found.Add(Split[0], TPosition.Create(p.x + Split[2].Replace('+', '').ToInt64, p.y + Split[3].Replace('+', '').ToInt64))
      else if (Split[2] = 'between') and Found.TryGetValue(Split[3], p1) and Found.TryGetValue(Split[5], p2) then
        Found.Add(Split[0], TPosition.Create(p1.x + Trunc((p2.x - p1.x) / 2), p1.Y + Trunc((p2.y - p1.y) / 2)));
//      else
//        Assert(False, s);

      if (Split[0] = 'SHOVEL') and Found.TryGetValue('SHOVEL', p) then
      begin
        Result := Format('%d,%d', [p.x, p.y]);
        exit
      end;








    end;


  end;



end;

Type TOffsetRule = class
  aFrom: string;
  aOffset: TPosition;
end;


function TAdventOfCodeDay7.SolveB: Variant;
var
  Found: TDictionary<string, TPosition>;
  Bla: TDictionary<string, boolean>;



  function CalcPosition(const aTo, aCurrentLine: string; depth: integer; out aResult: TPosition): Boolean ;
  var
    s: string;
    Split: TStringDynArray;
//    Found: TDictionary<string, TPosition>;
    p, p1, p2: TPosition;
    round: integer;
  begin
    WriteLn(depth, ':',  aTo);

    // Todo Recursion proections
    Result := False;


    if Found.TryGetValue(aTo, aResult) then
      Exit(True);


    Bla.Add(aCurrentLine, true);

    try
      for s in FInput do
      begin

        if Bla.ContainsKey(s) then
        begin
//          WriteLn('Contiune');
          continue;
//
        end;

        Split := SplitString(s, ' ,');



        if (split[0] = aTo) and (Split[2] = 'at') then
        begin
          aResult := TPosition.Create(Split[3].ToInt64, Split[4].ToInt64);
          Found.Add(aTo, aResult);
          Exit(True);
        end;

        if (Split[4] = 'from') then
        begin
          if (Split[0] = aTo) and CalcPosition(Split[5], s, depth+1, p) then
          begin
            aResult := TPosition.Create(p.x + Split[2].Replace('+', '').ToInt64, p.y + Split[3].Replace('+', '').ToInt64);
            Found.Add(aTo, aResult);
            Exit(True);
          end;

          if (Split[5] = aTo) and CalcPosition(Split[0], s, depth+1, p) then
          begin
            aResult := TPosition.Create(p.x - Split[2].Replace('+', '').ToInt64, p.y - Split[3].Replace('+', '').ToInt64);
            Found.Add(aTo, aResult);
            Exit(True);
          end;
        end;


        if (Split[2] = 'between') then
        begin
          if (Split[0] = aTo) then
          begin
            if CalcPosition(Split[3], s, depth+1, p1) and CalcPosition(Split[5], s, depth+1, p2) then
            begin
              if odd(p2.x - p1.x)  then
                WriteLn('OwjeeX');
              if odd(p2.y - p1.y)  then
                WriteLn('OwjeeY');

              aResult := TPosition.Create(p1.x + Trunc((p2.x - p1.x) / 2), p1.Y + Trunc((p2.y - p1.y) / 2));
              Found.Add(aTo, aResult);
              exit(true);
            end
          end
          else if (Split[5] = aTo) then // and  Found.TryGetValue(Split[0], p1) and Found.TryGetValue(Split[3], p2) then
          begin
            if CalcPosition(Split[0], s, depth+1, p1) and CalcPosition(Split[3], s, depth+1, p2) then
            begin
              aResult := TPosition.Create( 2*p1.x - p2.x, 2*p1.y - p2.y );
              Found.Add(aTo, aResult);
              exit(true);

            end;
          end
          else if (Split[3] = aTo) then // and Found.TryGetValue(Split[0], p1) and Found.TryGetValue(Split[5], p2) then
            if CalcPosition(Split[0], s, depth+1, p1) and CalcPosition(Split[5], s, depth+1, p2) then
            begin
              aResult := TPosition.Create( 2*p1.x - p2.x, 2*p1.y - p2.y );
              Found.Add(aTo, aResult);
              exit(true);

            end;

        end;

      end;
    finally
      Bla.Remove(aCurrentLine);
    end;



  end;

 var
  s: string;
  Split: TStringDynArray;
  p, p1, p2: TPosition;
  round: integer;

  SimpleForumlas: TList<string> ;
  ComplexFormulas: TList<string>;

  Formulas: TDictionary<string, TList<TFormula>>;

//  procedure AddFormula(aFormula: TFormula);
//  var l: TList<TFormula>;
//  begin
//    if not Formulas.TryGetValue(aFormula.FName) then
//
//
//
//  end;



  DuplicateAt: TDictionary<string, boolean>;
  OffsetRules: TDictionary<string, TList<TOffsetRule>>;
  OffsetRule: TOffsetRule;
  OffsetKvp: TPair<String, TList<TOffsetRule>>;



  procedure AddOffsetRule(aName: string; aOffsetRule: TOffsetRule);
  var
    l: TList<TOffsetRule>;
  begin
    if not OffsetRules.TryGetValue(aName, l) then
    begin
      l := TList<TOffsetRule>.Create;
      OffsetRules.Add(aName, l);
    end;

    l.Add(aOffsetRule);
  end;


var
  KnownPositions: TDictionary<string, TPosition>;
  i, j: integer;
  Duplicates: TDictionary<string, string>;
  ToRemove: TList<string>;
begin
//FInput.Clear;
//FInput.Add('A is at 10606,13707');
//FInput.Add('B is +17,-161 from A');
//FInput.Add('C is -91,+60 from D');
//FInput.Add('E is at 10379,13888');
//FInput.Add('G is +0,-0 from H');
//FInput.Add('SHOVEL is between F and C');
//FInput.Add('F is at 9960,13817');
//FInput.Add('D is between E and B');


  // Static instruction
  // OffSet instruction
  // Formula


  KnownPositions := TDictionary<string, TPosition>.Create;
  OffsetRules := TDictionary<string, TList<TOffsetRule>>.Create;
  Duplicates := TDictionary<string, string>.create;
  ToRemove := TList<string>.Create;

  DuplicateAt := TDictionary<string, boolean>.Create;
  for s in FInput do
  begin
    Split := SplitString(s, ' ,');
    if Split[2] = 'at' then // We assume that there are no duplicate's with an at command
    begin
      KnownPositions.Add(Split[0], TPosition.Create(Split[3].ToInt64, Split[4].ToInt64));
    end
    else if (Split[4] = 'from') then
    begin
      OffsetRule := TOffsetRule.Create;
      OffsetRule.aFrom := Split[5];
      OffsetRule.aOffset := TPosition.Create(Split[2].Replace('+', '').ToInt64, Split[3].Replace('+', '').ToInt64);
      AddOffsetRule(Split[0], OffsetRule);

      OffsetRule := TOffsetRule.Create;
      OffsetRule.aFrom := Split[0];
      OffsetRule.aOffset := TPosition.Create(-Split[2].Replace('+', '').ToInt64, -Split[3].Replace('+', '').ToInt64);
      AddOffsetRule(Split[5], OffsetRule);


    end
    else if (Split[2] = 'between') then
    begin
      DuplicateAt.TryAdd(Split[0], true);
      DuplicateAt.TryAdd(Split[3], true);
      DuplicateAt.TryAdd(Split[5], true);

    end;



  end;


  Writeln('Know ', KnownPositions.Count);

  Duplicates.Clear;
  ToRemove.Clear;
  for OffsetKvp in OffsetRules do
  begin
    for i := 0 to OffsetKvp.Value.Count -2 do
      for j := i+1 to OffsetKvp.Value.Count -1 do
        if (OffsetKvp.Value[i].aOffset.x = OffsetKvp.Value[j].aOffset.x) and (OffsetKvp.Value[i].aOffset.y = OffsetKvp.Value[j].aOffset.y)  then
        begin
          Writeln(OffsetKvp.Value[i].aFrom , '=', OffsetKvp.Value[j].aFrom);
          // TODO moet ik iets met die ToRemove? Wat als dit ook nog samenvalt met een andere expressie? Of eerst beter om ook in die andere lijst te zoeken?
          // Of zou het beter zijn om deze een andere naam te geven om aan te geven dat dit ding verwijderd is. Kan het uberhaupt voorkomen?
//          ToRemove.Add(OffsetKvp.Key);
//          Duplicates.Add(OffsetKvp.Value[i].aFrom , OffsetKvp.Value[j].aFrom);
          if DuplicateAt.ContainsKey(OffsetKvp.Key) then
            Writeln('OWJEJEJEJE');


          if KnownPositions.ContainsKey(OffsetKvp.Value[i].aFrom) then
            WriteLn('  Know I')
            // Replace with I
          else if KnownPositions.ContainsKey(OffsetKvp.Value[j].aFrom) then
            WriteLn('  Know J')
            // Replace with J
          else if OffsetKvp.Value[i].aFrom = 'X' then
            // Replace with J
          else
            // Replace with I
        end;
  end;












  exit;


  Bla := TDictionary<string, boolean>.Create;
  Found := TDictionary<string, TPosition>.Create;

  if CalcPosition('X', '', 0, p) then
    Result := Format('%d,%d', [p.x, p.y]);

  exit;

  round := 0;


  exit;


  while true do
  begin
    WriteLn('Round: ', round, ' Found: ', Found.Count,' instructionCount: ', FInput.Count);
    inc(Round);

    for s in FInput do
    begin




      Split := SplitString(s, ' ,');

      if Found.ContainsKey(Split[0]) then
        Continue;

      if Split[2] = 'at' then
        Found.Add(Split[0], TPosition.Create(Split[3].ToInt64, Split[4].ToInt64))
      else if (Split[4] = 'from') then
      begin
        if Found.TryGetValue(Split[5], p) then
          Found.Add(Split[0], TPosition.Create(p.x + Split[2].Replace('+', '').ToInt64, p.y + Split[3].Replace('+', '').ToInt64))
        else if Found.TryGetValue(Split[0], p) then
          Found.Add(Split[5], TPosition.Create(p.x - Split[2].Replace('+', '').ToInt64, p.y - Split[3].Replace('+', '').ToInt64))


      end
      else
      if (Split[2] = 'between') then
      begin
        if Found.TryGetValue(Split[3], p1) and Found.TryGetValue(Split[5], p2) then
        begin
          if odd(p2.x - p1.x)  then
            WriteLn('OwjeeX');
          if odd(p2.y - p1.y)  then
            WriteLn('OwjeeY');


          Found.Add(Split[0], TPosition.Create(p1.x + Trunc((p2.x - p1.x) / 2), p1.Y + Trunc((p2.y - p1.y) / 2)))
        end
//        else if Split[5] = aTo then
//
//
////        Found.TryGetValue(Split[0], p1) and Found.TryGetValue(Split[3], p2) then
//          WriteLn('x')
//        else if Split[3] = aTo then
//
////        if Found.TryGetValue(Split[0], p1) and Found.TryGetValue(Split[5], p2) then
//          WriteLn('x2');



      end;




      if (Split[0] = 'X') and Found.TryGetValue('X', p) then
      begin
        Result := Format('%d,%d', [p.x, p.y]);
        exit
      end;








    end;


  end;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay8'}
procedure TAdventOfCodeDay8.BeforeSolve;
var
  Seed: string;
  SeedLength: int64;

  function GetVal(aIdx: integer): string;
  var
    Split: TStringDynArray;
  begin
    Split := SplitString(FInput[aIdx], ' ');
    Result := Split[Length(Split)-1];
  end;

  function Find(aIndex: int64): char;
  var
    n, t: int64;
  begin
    if aIndex <= SeedLength then
      exit(Seed[aIndex]);

    n := Ceil((Sqrt(8 * (aIndex - SeedLength) + 1) - 1) / 2);
    t := SeedLength + (n * (n + 1)) div 2;

    Result := Find(n - aIndex + t);
  end;

var
  start, i: int64;
begin
  Seed := GetVal(0);
  Start := GetVal(1).ToInt64;

  SeedLength := Length(Seed);

  ResultA := '';
  ResultB := '';

  for i := 0 to GetVal(2).ToInteger -1 do
  begin
    ResultA := ResultA + find(Start + i);
    ResultB := ResultB + find(start + i + 100000000000000)
  end;
end;

function TAdventOfCodeDay8.SolveA: Variant;
begin
  Result := ResultA;
end;

function TAdventOfCodeDay8.SolveB: Variant;
begin
  Result := ResultB;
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
  TAdventOfCodeDay1, TAdventOfCodeDay2, TAdventOfCodeDay3, TAdventOfCodeDay4,
  TAdventOfCodeDay5, TAdventOfCodeDay6, TAdventOfCodeDay7, TAdventOfCodeDay8 ]);

end.
