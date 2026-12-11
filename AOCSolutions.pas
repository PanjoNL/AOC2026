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
  Vcl.Imaging.pngimage, Vcl.Graphics, uLinearSystemSolver;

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

  TMicrowaveButton = class
  public
    function Apply(const aValue: integer): integer; virtual; abstract;
  end;

  TAdventOfCodeDay5 = class(TAdventOfCode)
  private
    Buttons: TList<TMicrowaveButton>;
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

  TDay7InstructionKind = (dikFixed, dikOffset, dikBetween);

  TDay7Instruction = record
    Name: string;
    Reference1: string;
    Reference2: string;
    Kind: TDay7InstructionKind;
    ValueX: Int64;
    ValueY: Int64;
  end;

  TAdventOfCodeDay7 = class(TAdventOfCode)
  private
    Instructions: TList<TDay7Instruction>;

    function Solve(aLocation: string): string;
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

  TAdventOfCodeDay9 = class(TAdventOfCode)
  protected
    procedure BeforeSolve; override;
    procedure AfterSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TAdventOfCodeDay10 = class(TAdventOfCode)
  private
    ResultA, ResultB: int64;
  protected
    procedure BeforeSolve; override;

    function SolveA: Variant; override;
    function SolveB: Variant; override;
  end;

  TEvaluation = (None, LessThen, GreaterThen);
  TProgramLine = record
    AddValue: Boolean;
    Value: int64;
    Evaluation: TEvaluation;
    EvaluationValue: int64;
  end;

  TAdventOfCodeDay11 = class(TAdventOfCode)
  private
    FProgram: TList<TProgramLine>;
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
  TAppendButton = class(TMicrowaveButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TMultieplieButton = class(TMicrowaveButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TDivideButton = class(TMicrowaveButton)
    Value: integer;
  public
    constructor create(aValue: integer);
    function Apply(const aValue: integer): integer; override;
  end;

  TReplaceButton = class(TMicrowaveButton)
    Value1, Value2: string;
  public
    constructor create(aValue1, aValue2: string);
    function Apply(const aValue: integer): integer; override;
  end;

  TOctButton = class(TMicrowaveButton)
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
 buttons := TObjectList<TMicrowaveButton>.Create;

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
    Button: TMicrowaveButton;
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
    Button: TMicrowaveButton;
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

procedure TAdventOfCodeDay7.AfterSolve;
begin
  inherited;
  Instructions.Free;
end;

procedure TAdventOfCodeDay7.BeforeSolve;
var
  Line: string;
  Split: TStringDynArray;
  Instruction: TDay7Instruction;
begin
  Instructions := TList<TDay7Instruction>.Create;

  for Line in FInput do
  begin
    Split := SplitString(Trim(Line), ' ,');

    Instruction := Default(TDay7Instruction);
    Instruction.Name := Split[0];
    if Split[2] = 'at' then
    begin
      Instruction.Kind := dikFixed;
      Instruction.ValueX := Split[3].ToInt64;
      Instruction.ValueY := Split[4].ToInt64;
    end
    else if (Split[4] = 'from') then
    begin
      Instruction.Kind := dikOffset;
      Instruction.ValueX := Split[2].ToInt64;
      Instruction.ValueY := Split[3].ToInt64;
      Instruction.Reference1 := Split[5];
    end
    else if (Split[2] = 'between') then
    begin
      Instruction.Kind := dikBetween;
      Instruction.Reference1 := Split[3];
      Instruction.Reference2 := Split[5];
    end;

    Instructions.Add(Instruction);
  end;
end;

function TAdventOfCodeDay7.Solve(aLocation: string): string;
var
  RelevantInstructions: TList<TDay7Instruction>;
  ComponentNames: TDictionary<string, Integer>;
  PendingNames: TQueue<string>;
  Instruction: TDay7Instruction;
  CurrentName: string;
  NameIndex, Row, VariableCount: Integer;
  Connected: Boolean;
  MatrixX, MatrixY: TLinearSystemMatrix;
  SolutionX, SolutionY: TLinearSystemVector;
  UniqueX, UniqueY: TArray<Boolean>;

  procedure AddComponentName(const aName: string);
  begin
    if not ComponentNames.ContainsKey(aName) then
    begin
      ComponentNames.Add(aName, ComponentNames.Count);
      PendingNames.Enqueue(aName);
    end;
  end;

begin
  RelevantInstructions := TList<TDay7Instruction>.Create;
  ComponentNames := TDictionary<string, Integer>.Create;
  PendingNames := TQueue<string>.Create;

  try
    AddComponentName(aLocation);

    while PendingNames.Count > 0 do
    begin
      CurrentName := PendingNames.Dequeue;
      for Instruction in Instructions do
      begin
        Connected := Instruction.Name = CurrentName;
        if Instruction.Kind <> dikFixed then
          Connected := Connected or (Instruction.Reference1 = CurrentName);
        if Instruction.Kind = dikBetween then
          Connected := Connected or (Instruction.Reference2 = CurrentName);

        if Connected then
        begin
          AddComponentName(Instruction.Name);
          if Instruction.Kind <> dikFixed then
            AddComponentName(Instruction.Reference1);
          if Instruction.Kind = dikBetween then
            AddComponentName(Instruction.Reference2);
        end;
      end;
    end;

    for Instruction in Instructions do
      if ComponentNames.ContainsKey(Instruction.Name) then
        RelevantInstructions.Add(Instruction);

    VariableCount := ComponentNames.Count;

    SetLength(MatrixX, RelevantInstructions.Count);
    SetLength(MatrixY, RelevantInstructions.Count);
    for Row := 0 to RelevantInstructions.Count - 1 do
    begin
      SetLength(MatrixX[Row], VariableCount + 1);
      SetLength(MatrixY[Row], VariableCount + 1);
      Instruction := RelevantInstructions[Row];

      case Instruction.Kind of
        dikFixed:
          begin
            NameIndex := ComponentNames[Instruction.Name];
            MatrixX[Row][NameIndex] := 1;
            MatrixY[Row][NameIndex] := 1;

            MatrixX[Row][VariableCount] := Instruction.ValueX;
            MatrixY[Row][VariableCount] := Instruction.ValueY;
          end;
        dikOffset:
          begin
            NameIndex := ComponentNames[Instruction.Name];
            MatrixX[Row][NameIndex] := MatrixX[Row][NameIndex] + 1;
            MatrixY[Row][NameIndex] := MatrixY[Row][NameIndex] + 1;

            NameIndex := ComponentNames[Instruction.Reference1];
            MatrixX[Row][NameIndex] := MatrixX[Row][NameIndex] - 1;
            MatrixY[Row][NameIndex] := MatrixY[Row][NameIndex] - 1;

            MatrixX[Row][VariableCount] := Instruction.ValueX;
            MatrixY[Row][VariableCount] := Instruction.ValueY;
          end;
        dikBetween:
          begin
            NameIndex := ComponentNames[Instruction.Name];
            MatrixX[Row][NameIndex] := MatrixX[Row][NameIndex] + 2;
            MatrixY[Row][NameIndex] := MatrixY[Row][NameIndex] + 2;

            NameIndex := ComponentNames[Instruction.Reference1];
            MatrixX[Row][NameIndex] := MatrixX[Row][NameIndex] - 1;
            MatrixY[Row][NameIndex] := MatrixY[Row][NameIndex] - 1;

            NameIndex := ComponentNames[Instruction.Reference2];
            MatrixX[Row][NameIndex] := MatrixX[Row][NameIndex] - 1;
            MatrixY[Row][NameIndex] := MatrixY[Row][NameIndex] - 1;
          end;
      end;
    end;

    TLinearSystemSolver.Solve(MatrixX, SolutionX, UniqueX);
    TLinearSystemSolver.Solve(MatrixY, SolutionY, UniqueY);

    NameIndex := ComponentNames[aLocation];
    Result := Format('%d,%d', [Round(SolutionX[NameIndex]), Round(SolutionY[NameIndex])]);
  finally
    PendingNames.Free;
    ComponentNames.Free;
    RelevantInstructions.Free;
  end;
end;

function TAdventOfCodeDay7.SolveA: Variant;
begin
  Result := Solve('SHOVEL');
end;

function TAdventOfCodeDay7.SolveB: Variant;
begin
  Result := Solve('X');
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

{$REGION 'TAdventOfCodeDay9'}
procedure TAdventOfCodeDay9.AfterSolve;
begin
//
end;

procedure TAdventOfCodeDay9.BeforeSolve;
begin
//
end;

type
  TTraceState = (unKwon, CanConnect, Blocked);
  TConnectionKind = (Obstruction, Empty, Vertical, Horizontal, BelowRight, BelowLeft, AboveRight, AboveLeft);
  TConnectionInfo = record
    ConnectionKind: TConnectionKind;
    tile: char;
    Cost: integer;
    SupportedConnections: TAOCDirections;
  end;



const
  ConnectionInfos: array[TConnectionKind] of TConnectionInfo =
  (
    (ConnectionKind: Empty;       tile: '#'; cost: -1; SupportedConnections: []),
    (ConnectionKind: Obstruction; tile: '.'; cost: -1; SupportedConnections: []),
    (ConnectionKind: Vertical;    tile: '|'; cost: 2;  SupportedConnections: [South, North]),
    (ConnectionKind: Horizontal;  tile: '-'; cost: 3;  SupportedConnections: [East, West]),
    (ConnectionKind: BelowRight;  tile: 'F'; cost: 5;  SupportedConnections: [South, East]),
    (ConnectionKind: BelowLeft;   tile: '7'; cost: 7;  SupportedConnections: [South, West]) ,
    (ConnectionKind: AboveRight;  tile: 'L'; cost: 11; SupportedConnections: [North, East]),
    (ConnectionKind: AboveLeft;   tile: 'J'; cost: 13; SupportedConnections: [North, West])
  );


function TAdventOfCodeDay9.SolveA: Variant;
var
  Grid: TAocGrid<Char>;

  function GetTraceState(aPosition: TPosition; aConnections, aBlockers: String): TTraceState;
  var
    CurState: char;
  begin
    if not Grid.TryGetValue(aPosition, CurState) then
      Exit(TTraceState.Blocked);

    if aBlockers.Contains(CurState) or (CurState = '#') then
      Exit(TTraceState.Blocked);

    if aConnections.Contains(CurState) then
      Exit(TTraceState.CanConnect);

    if CurState = '.' then
      Exit(TTraceState.unKwon);




    WriteLn('Wow');
    Assert(false);




  end;

var
  DidPlaceComponents: Boolean;
  Kvp: TPair<TPosition, char>;
  LeftState, UpState, RightState, DownState: TTraceState;
  Cost: int64;
begin
  Exit(null);

  Grid := TAocGridHelper.CreateCharGrid(FInput);


  DidPlaceComponents := True;
  While DidPlaceComponents do
  begin
    DidPlaceComponents := False;

    for kvp in Grid do
    begin
      if kvp.Value <> '.' then
        Continue;



      LeftState := GetTraceState(Kvp.Key.Clone.ApplyDirection(TAOCDirection.West), '-FL', '|7J');
      RightState := GetTraceState(Kvp.Key.Clone.ApplyDirection(TAOCDirection.East), '-7J', '|FL');

      UpState := GetTraceState(Kvp.Key.Clone.ApplyDirection(TAOCDirection.North), '|F7', '-LJ');
      DownState := GetTraceState(Kvp.Key.Clone.ApplyDirection(TAOCDirection.South), '|LJ', '-F7');

//      if (LeftState = Blocked) and (UpState = Blocked) and (DownState <> Blocked) and (RightState <> Blocked) then
      if ((DownState = CanConnect) and (RightState = CanConnect)) or ((UpState = Blocked) and (LeftState = blocked)) then
      begin
        Grid.SetData(kvp.Key, 'F');
        DidPlaceComponents := True;
        continue;
      end;

      if ((DownState = CanConnect) and (LeftState = CanConnect))  or ((UpState = Blocked) and (RightState = blocked)) then
      begin
        Grid.SetData(kvp.Key, '7');
        DidPlaceComponents := True;
        continue;
      end;

      if ((UpState = CanConnect) and (RightState = CanConnect))  or ((DownState = Blocked) and (LeftState = blocked)) then
      begin
        Grid.SetData(kvp.Key, 'L');
        DidPlaceComponents := True;
        continue;
      end;

//      if (LeftState <> Blocked) and {(UpState <> Blocked) and} (DownState = Blocked) and (RightState = Blocked) then
      if ((UpState = CanConnect) and (LeftState = CanConnect))  or ((DownState = Blocked) and (RightState = blocked))then
      begin
        Grid.SetData(kvp.Key, 'J');
        DidPlaceComponents := True;
        continue;
      end;

      if ((UpState = CanConnect) and (DownState = CanConnect)) or ((LeftState = Blocked) and (RightState = Blocked)) then
      begin
        Grid.SetData(kvp.Key, '|');
        DidPlaceComponents := True;
        continue;
      end;

      if ((LeftState = CanConnect) and (RightState = CanConnect)) or  ((UpState = Blocked) and (DownState = Blocked))  then
      begin
        Grid.SetData(kvp.Key, '-');
        DidPlaceComponents := True;
        continue;
      end;



    end;
  end;

  Grid.PrintToDebug;

  Result := 0;
  for kvp in Grid do
  begin
    case IndexStr(kvp.Value, ['.', '#', '|', '-', 'F', '7', 'L', 'J']) of
      0,1: cost := 0;
      2: cost := 2;
      3: cost := 3;
      4: cost := 5;
      5: cost := 7;
      6: cost := 11;
      7: cost := 13;
    else
      Assert(false, kvp.Value);
    end;

    result := result + cost * (1 + kvp.key.y + 1000 * Kvp.key.x);


  end;




end;

type TTraceStates = set of TTraceState;
function TAdventOfCodeDay9.SolveB: Variant;
var
  Grid: TAocGrid<Char>;
  PathLength: integer;

  function _TMPGetConnectionByChar(aChar: char): TConnectionInfo;
  var
    ConnectionInfo: TConnectionInfo;
  begin
    for ConnectionInfo in ConnectionInfos do
      if ConnectionInfo.tile = aChar then
        Exit(ConnectionInfo);

    Assert(False);
  end;



  function GetTraceState(aPosition: TPosition; aConnections, aBlockers: String): TTraceState;
  var
    CurState: char;
  begin
    if not Grid.TryGetValue(aPosition, CurState) then
      Exit(TTraceState.Blocked);

    if aBlockers.Contains(CurState) or (CurState = '#') then
      Exit(TTraceState.Blocked);

    if aConnections.Contains(CurState) then
      Exit(TTraceState.CanConnect);

    if CurState = '.' then
      Exit(TTraceState.unKwon);

    WriteLn('Wow');
    Assert(false);
  end;


  function GetConnectionInfoByActiveConnections(aConnections: TAOCDirections): TConnectionInfo;
   var
    ConnectionInfo: TConnectionInfo;
  begin
    for ConnectionInfo in ConnectionInfos do
      if ConnectionInfo.SupportedConnections = aConnections then
        Exit(ConnectionInfo);

    Assert(False)

  end;


  function GetActiveConnections2(aPosition: TPosition; out aCanConnectTo: TAOCDirections): integer;

    procedure _Check(aDirection: TAOCDirection);
    var
      C: char;
      ConnectionInfo: TConnectionInfo;
    begin
      if not Grid.TryGetValue(aPosition.Clone.ApplyDirection(aDirection), c) then
        Exit;

      ConnectionInfo := _TMPGetConnectionByChar(c);
      if RotateDirection(aDirection, 2) in ConnectionInfo.SupportedConnections then
      begin
        inc(Result);
        Include(aCanConnectTo, aDirection);
      end;
    end;

  begin
    Result := 0;
    aCanConnectTo := [];

    _Check(North);
    _Check(East);
    _Check(South);
    _Check(West);
  end;


  function GetActiveConnections(aPosition: TPosition): integer;
  var
    LeftState, UpState, RightState, DownState: TTraceState;
    tmp: TAocDirections;
  begin
    LeftState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.West), '-FL', '|7J');
    RightState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.East), '-7J', '|FL');

    UpState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.North), '|F7', '-LJ');
    DownState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.South), '|LJ', '-F7');


    Result := 0;
    if LeftState = CanConnect then
      inc(Result);
    if RightState = CanConnect then
      inc(Result);
    if UpState = CanConnect then
      inc(Result);
    if DownState = CanConnect then
      inc(Result);

    Assert(Result = GetActiveConnections2(aPosition, tmp))

  end;

  function HasExactlyOneBit(aInt: Integer): Boolean;
  begin
    Result := (aInt <> 0) and ((aInt and (aInt - 1)) = 0);
  end;

  function GetPossibleConnections(aPosition: TPosition; canConnectToUnkown: boolean = false): string;
  var
    LeftState, UpState, RightState, DownState: TTraceState;
    CanConnectTo: TTraceStates;
    BlockedCount: integer;
  begin
      LeftState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.West), '-FL', '|7J');
      RightState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.East), '-7J', '|FL');

      UpState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.North), '|F7', '-LJ');
      DownState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.South), '|LJ', '-F7');

      CanConnectTo := [CanConnect];
//      if canConnectToUnkown then
//        CanConnectTo := CanConnectTo + [TTraceState.unKwon];

      Result := '';

      BlockedCount := 0;
      if LeftState = Blocked then
        inc(BlockedCount);
      if RightState = Blocked then
        inc(BlockedCount);
      if UpState = Blocked then
        inc(BlockedCount);
      if DownState = Blocked then
        inc(BlockedCount);

      if BlockedCount >=3 then
        exit;

      if ((DownState in CanConnectTo) and (RightState in CanConnectTo)) or ((UpState = Blocked) and (LeftState = blocked)) then
        Result := Result + 'F';

      if ((DownState in CanConnectTo) and (LeftState in CanConnectTo)) or ((UpState = Blocked) and (RightState = blocked)) then
        Result := Result + '7';

      if ((UpState in CanConnectTo) and (RightState in CanConnectTo)) or ((DownState = Blocked) and (LeftState = blocked)) then
        Result := Result + 'L';

      if ((UpState in CanConnectTo) and (LeftState in CanConnectTo)) or ((DownState = Blocked) and (RightState = blocked))then
        Result := Result + 'J';

      if ((UpState in CanConnectTo) and (DownState in CanConnectTo)) or ((LeftState = Blocked) and (RightState = Blocked)) then
        Result := Result + '|';

      if ((LeftState in CanConnectTo) and (RightState in CanConnectTo)) or  ((UpState = Blocked) and (DownState = Blocked))  then
        Result := Result + '-';
  end;

  function GetPossibleConnections2(aPosition: TPosition; canConnectToUnkown: boolean = false): string;
  var
    LeftState, UpState, RightState, DownState: TTraceState;
    CanConnectTo: TTraceStates;
    BlockedCount: integer;
  begin
      LeftState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.West), '-FL', '|7J');
      RightState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.East), '-7J', '|FL');

      UpState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.North), '|F7', '-LJ');
      DownState := GetTraceState(aPosition.Clone.ApplyDirection(TAOCDirection.South), '|LJ', '-F7');

      CanConnectTo := [CanConnect];
      if canConnectToUnkown then
        CanConnectTo := CanConnectTo + [TTraceState.unKwon];

      Result := '';

      BlockedCount := 0;
      if LeftState = CanConnect then
        inc(BlockedCount);
      if RightState = CanConnect then
        inc(BlockedCount);
      if UpState = CanConnect then
        inc(BlockedCount);
      if DownState = CanConnect then
        inc(BlockedCount);

//      if BlockedCount >=3 then
//        exit;

      if BlockedCount = 0 then
        Exit;


      if BlockedCount <> 1 then
      begin
        WriteLn('ShoudBeForced');
        Assert(Grid.GetValue(aPosition) = '.');
        Grid.SetData(aPosition, '@');
        Grid.PrintToDebug;
        Assert(False);

      end;

      Result := '';
      if LeftState = CanConnect then
      begin
        if RightState <> Blocked then
          Result := Result + '-';
        if DownState <> Blocked then
          Result := Result + '7';
        if UpState <> Blocked then
          Result := Result + 'J';
      end;

      if RightState = CanConnect then
      begin
        if LeftState <> Blocked then
          Result := Result + '-';
        if DownState <> Blocked then
          Result := Result + 'F';
        if UpState <> Blocked then
          Result := Result + 'L';
      end;

      if UpState = CanConnect then
      begin
        if DownState <> Blocked then
          Result := Result + '|';
        if LeftState <> Blocked then
          Result := Result + 'J';
        if RightState <> Blocked then
          Result := Result + 'L';
      end;

      if DownState = CanConnect then
      begin
        if UpState <> Blocked then
          Result := Result + '|';
        if LeftState <> Blocked then
          Result := Result + '7';
        if RightState <> Blocked then
          Result := Result + 'F';

      end;

  end;

  procedure FindKnowPositions;
  var
    DidPlaceComponents: Boolean;
    Kvp: TPair<TPosition, char>;
    PossibleConnections: string;
  begin
    DidPlaceComponents := True;
    While DidPlaceComponents do
    begin
      DidPlaceComponents := False;

      for kvp in Grid do
      begin
        if kvp.Value <> '.' then
          Continue;

        PossibleConnections := GetPossibleConnections(kvp.key);
        if Length(PossibleConnections) = 1 then
        begin
          Grid.SetData(Kvp.Key, PossibleConnections[1]);
          DidPlaceComponents := True;
        end;
      end;
    end;
  end;

  function IsLoop(aStartPos: TPosition): Boolean;
  var
    Seen: TDictionary<int64, boolean>;
    CurrentPos, PrevPos, NextPos: TPosition;
    dir: TAocDirection;
    SupportedDirs: TAOCDirections;
    Segment: Char;
  begin
    // Todo rekening houden houden met een volledige loop

    Seen := TDictionary<int64, boolean>.Create;
    try
//      WriteLn('CheckLoop ', aStartPos.x, ',', aStartPos.Y);
//      Grid.PrintToDebug;


      CurrentPos := aStartPos;
      PrevPos := aStartPos.Clone;

      while true do
      begin
        if Seen.ContainsKey(CurrentPos.CacheKey) then
        begin
          if Seen.Count = PathLength then // Niet heel zeker of dit nodig is
            Exit(False);
          Exit(True);
        end;
        Seen.Add(CurrentPos.CacheKey, True);

        Segment := Grid.GetValue(CurrentPos);
        if Segment = '.' then
          Exit(False);

        case IndexStr(Segment, ['F', '7', 'L', 'J', '-', '|']) of
          0: SupportedDirs := [South, East];
          1: SupportedDirs := [South, West];
          2: SupportedDirs := [North, East];
          3: SupportedDirs := [North, West];
          4: SupportedDirs := [East, West];
          5: SupportedDirs := [South, North];
        else
          begin
            Grid.PrintToDebug;
            Assert(false, 'Segment ' + Segment + ' Was not expected');
          end;
        end;

        NextPos := CurrentPos.Clone;
        for dir in SupportedDirs do
        begin
          NextPos := CurrentPos.Clone.ApplyDirection(dir);
          if (NextPos.x <> PrevPos.x) or (NextPos.y <> PrevPos.y) then
            Break;
        end;

        Assert((NextPos.x <> CurrentPos.x) or (NextPos.y <> CurrentPos.y));

        PrevPos := CurrentPos;
        CurrentPos := NextPos;
      end;
    finally
      Seen.Free;
    end;

  end;

  procedure FindPossibleConnections(aDebug: boolean = false);
  var
    kvp: TPair<TPosition, char>;
    Calculated, Possible, Bla: string;
    c, tmpSegment: char;
    tmpDir: TPosition;
    dir: TAOCDirection ;
    SupportedDirs, Connections: TAOCDirections;
    PosToCheck: TPosition;
    ActiveConnections: integer;
  begin
    for kvp in Grid do
    begin
      if kvp.Value <> '.' then
        continue;

      ActiveConnections := GetActiveConnections2(kvp.Key, Connections);
      Assert(ActiveConnections < 3);

      if ActiveConnections = 0 then
        Continue;

      if ActiveConnections = 2 then
      begin
//        Possible := GetPossibleConnections(kvp.Key);
//        Assert(Length(Possible) = 1);
//        Grid.SetData(kvp.Key, Possible[1]);
        Grid.SetData(kvp.Key, GetConnectionInfoByActiveConnections(Connections).tile);
        Continue;
//        Exit;
      end;

      Possible := GetPossibleConnections2(kvp.Key);
      Calculated := Possible;
      for c in Possible do
      begin
        case IndexStr(c, ['F', '7', 'L', 'J', '-', '|']) of
          0: SupportedDirs := [South, East];
          1: SupportedDirs := [South, West];
          2: SupportedDirs := [North, East];
          3: SupportedDirs := [North, West];
          4: SupportedDirs := [East, West];
          5: SupportedDirs := [South, North];
        else
          Assert(false, 'Segment ' + c + ' Was not expected');
        end;

        PosToCheck := kvp.Key.Clone;
        Grid.SetData(kvp.Key, c);
        for dir in SupportedDirs do
        begin
          tmpDir := kvp.Key.Clone.ApplyDirection(dir);
          if Grid.TryGetValue(tmpDir, tmpSegment) and (tmpSegment = '.') then
          begin
            PosToCheck := tmpDir;
            break;
          end;
        end;

        Assert((PosToCheck.x <> kvp.Key.x) or (PosToCheck.y <> kvp.Key.y));

        ActiveConnections := GetActiveConnections(PosToCheck);
        if ActiveConnections >= 3 then
        begin
          Grid.SetData(PosToCheck, '!');
          Grid.PrintToDebug;
          Assert(False);
        end;

        if ActiveConnections < 2 then
        begin
//          Calculated := 'XXXXXXXXXXXX';
          Grid.SetData(kvp.Key, '.');
          Continue;
          //          break;
        end;

        Bla := GetPossibleConnections(PosToCheck);
        Assert(Length(Bla) = 1);

        Grid.SetData(PosToCheck, bla[1]);
        if IsLoop(kvp.Key) then
        begin
          Calculated := Calculated.Replace(c, '');
        end;

        Grid.SetData(PosToCheck, '.');
        Grid.SetData(kvp.Key, '.');
      end;

      if Length(Calculated) = 1 then
      begin
        Grid.SetData(kvp.Key, Calculated[1]);
        exit;
      end;



    end;

  end;


var
  DidPlaceComponents: Boolean;
  Kvp: TPair<TPosition, char>;
  PossibleConnections: string;
  Cost: int64;
  NeedsCalc: Boolean;
  Dots, prevDots: integer;
begin

  Grid := TAocGridHelper.CreateCharGrid(FInput);

  FindKnowPositions;

  PathLength := 0;
  DOts := 0;
  for kvp in Grid do
    if Kvp.Value <> '#' then
    begin
      inc(PathLength);
      if Kvp.Value = '.' then
        Inc(Dots);
    end;

  NeedsCalc := True;
  While NeedsCalc do
  begin
    FindPossibleConnections;
    FindKnowPositions;

    NeedsCalc := False;
    PrevDots := Dots;
    Dots := 0;
    for kvp in Grid do
      if kvp.Value = '.' then
      begin
        inc(dots);
        NeedsCalc := True;
      end;

    if Dots = prevDots then
    begin
      Writeln('Stuck, dots ', Dots);
      FindPossibleConnections(true);
      Grid.PrintToDebug;
      Break;
    end;
  end;







//  WriteLn('Unknown: ', UnkownCount);

  Grid.PrintToDebug;

//  Writeln('');
//  WriteLn('Filling');
//
//  if not FillGrid(TPosition.Create(0, 0), TPosition.Create(0, 0), Dots, True) then
//    Writeln('Fill failed');

//  Writeln('');
//  Grid.PrintToDebug;

  Result := 0;
  for kvp in Grid do
  begin
    case IndexStr(kvp.Value, ['.', '#', '|', '-', 'F', '7', 'L', 'J']) of
//      0: Assert(false);
      0,1: cost := 0;
      2: cost := 2;
      3: cost := 3;
      4: cost := 5;
      5: cost := 7;
      6: cost := 11;
      7: cost := 13;
    else
      Assert(false, kvp.Value);
    end;

    result := result + cost * (1 + kvp.key.y + 1000 * Kvp.key.x);


  end;




end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay10'}

type
  TLookupWork = record Position: TPosition; Steps: integer end;

  TWork2 = record
    Steps, EstimatedStepsLeft: integer;
    XPositions,
    YPositions,
    CacheKey: int64;
end;

procedure TAdventOfCodeDay10.BeforeSolve;

  procedure Solve(aLines: TStringList);
  const
    StepMask: integer = 32767;
    XOffsets: Array[TAOCDirection] of integer = (0, 1, 0, -1, 0);
    YOffsets: Array[TAOCDirection] of integer = (-1, 0, 1, 0, 0);
  var
    Grid: TAocGrid<Char>;
    Robots, Shelters: TList<TPosition>;
    kvp: TPair<TPosition, Char>;
    Work: PriorityQueue<integer, TWork2>;
    CurrentLookupValue, LookupValue, i, MaskSize, TotalSteps, CellId, GridWidth, x, y, xTmp, yTmp, BestSteps: integer;
    Robot, Shelter: TPosition;
    Mask: int64;
    CurrentWork: TWork2;
    dir: TAOCDirection;
    c: char;
    Seen: TDictionary<int64, integer>;
    Dirs: TAOCDirections;
    LookupQueue: TQueue<TLookupWork>;
    NextLookupWork, LookupWork: TLookupWork;
    LookupGrid: TAocGrid<integer>;
    CalculatedNextWork: Array[TAOCDirection] of TWork2;
  begin
    Grid := TAocGridHelper.CreateCharGrid(aLines);
    LookupGrid := TAocStaticGrid<integer>.Create(Grid.MaxX, Grid.MaxY);
    Robots := TList<TPosition>.Create;
    Shelters := TList<TPosition>.Create;
    LookupQueue := TQueue<TLookupWork>.Create;
    Seen := TDictionary<int64, integer>.Create;

    try
      for kvp in Grid do
      begin
        if kvp.Value = '@' then
          Robots.Add(kvp.Key);
        if kvp.Value = 'S' then
          Shelters.Add(kvp.key);
      end;

      GridWidth := (Grid.MaxX - 1) div (Robots.Count ) - 1;

      for Shelter in Shelters do
      begin
        LookupWork.Position := Shelter;
        LookupWork.Steps := 0;
        LookupQueue.Enqueue(LookupWork);
        CellId := 1;

        while LookupQueue.Count > 0 do
        begin
          LookupWork := LookupQueue.Dequeue;

          if LookupGrid.GetValue(LookupWork.Position) <> 0 then
            Continue;

          LookupGrid.SetData(LookupWork.Position, (CellId shl 16) + LookupWork.Steps);
          Inc(CellId);

          for dir in [north, east, south, west] do
          begin
            robot := LookupWork.Position.Clone.ApplyDirection(dir);

            if Grid.TryGetValue(robot, c) then
            begin
              if (c = '#') then
                Continue;

              NextLookupWork.Position := robot;
              NextLookupWork.Steps := LookupWork.Steps + 1;
              LookupQueue.Enqueue(NextLookupWork);
            end;
          end;
        end;
      end;


      totalSteps := 0;
      for Robot in Robots do
        inc(totalSteps, LookupGrid.GetValue(Robot) and StepMask) ;

      ResultA := ResultA * totalSteps;
      MaskSize := 64 div Robots.Count;
      Mask := (Int64(1) shl MaskSize) - 1;

      Work := PriorityQueue<integer, TWork2>.Create;

      CurrentWork.XPositions := 0;
      CurrentWork.YPositions := 0;
      for i := 0 to Robots.Count - 1 do
      begin
        CurrentWork.XPositions := (CurrentWork.XPositions shl MaskSize) + Robots[i].X - (i * (GridWidth + 1)) - 1;
        CurrentWork.YPositions := (CurrentWork.YPositions shl MaskSize) + Robots[i].Y - 1;
      end;

      CurrentWork.Steps := 0;
      CurrentWork.CacheKey:= 0;
      Work.Enqueue(0, CurrentWork);

      while Work.Count > 0 do
      begin
        CurrentWork := Work.Dequeue;

        if (Seen.TryGetValue(CurrentWork.CacheKey, BestSteps)) and (BestSteps < CurrentWork.Steps) then
          Continue;

        Dirs := [];

        for dir in [north, east, south, west] do
        begin
          CalculatedNextWork[dir].Steps := CurrentWork.Steps + 1;
          CalculatedNextWork[dir].EstimatedStepsLeft := 0;
          CalculatedNextWork[dir].XPositions := 0;
          CalculatedNextWork[dir].YPositions := 0;
          CalculatedNextWork[dir].CacheKey := 0;
        end;

        for i := 0 to Robots.Count -1 do
        begin
          x := (1 + (GridWidth + 1) * i) + (CurrentWork.XPositions shr (MaskSize * (Robots.Count - i-1))) and mask;
          y := 1 + (CurrentWork.YPositions shr (MaskSize * (Robots.Count - i-1))) and mask;
          CurrentLookupValue := LookupGrid.GetValue(x, y);

          for dir in [north, east, south, west] do
          begin
            xTmp := x + XOffsets[dir];
            yTmp := y + YOffsets[dir];

            LookupValue := LookupGrid.GetValue(xTmp, yTmp);
            if LookupValue > 0 then
            begin
              Dirs := Dirs + [dir]
            end
            else
            begin
              xTmp := x;
              yTmp := y;
              LookupValue := CurrentLookupValue;
            end;

            CalculatedNextWork[dir].EstimatedStepsLeft := Max(CalculatedNextWork[dir].EstimatedStepsLeft, LookupValue and StepMask);
            CalculatedNextWork[dir].XPositions :=(CalculatedNextWork[dir].XPositions shl MaskSize) + xTmp - (i * (GridWidth + 1)) - 1;
            CalculatedNextWork[dir].YPositions := (CalculatedNextWork[dir].YPositions shl MaskSize) + yTmp - 1;
            CalculatedNextWork[dir].CacheKey := (CalculatedNextWork[dir].CacheKey shl MaskSize) + (LookupValue shr 16);
          end;
        end;

        for dir in Dirs do
        begin
          if CalculatedNextWork[dir].EstimatedStepsLeft = 0 then
          begin
            ResultB := ResultB * CalculatedNextWork[dir].Steps;
            Exit;
          end;

          if (not Seen.TryGetValue(CalculatedNextWork[dir].CacheKey, BestSteps)) or (BestSteps > CalculatedNextWork[dir].Steps)  then
          begin
            Work.Enqueue(CalculatedNextWork[dir].Steps + CalculatedNextWork[dir].EstimatedStepsLeft, CalculatedNextWork[dir]);
            Seen.AddOrSetValue(CalculatedNextWork[dir].CacheKey, CalculatedNextWork[dir].Steps);
          end
        end
    end;
    finally
      LookupGrid.Free;
      Grid.free;
      Robots.Free;
      Shelters.Free;
      LookupQueue.Free;
      Seen.Free;
    end;
  end;

var
  i: integer;
  Lines: TStringList;
begin
  ResultA := 1;
  ResultB := 1;
  Lines := TStringList.Create;

  for i := 0 to FInput.Count-1 do
  begin
    if FInput[i] = '' then
    begin
      Solve(Lines);
      Lines.Clear;
      Continue;
    end;

    Lines.Add(FInput[i]);
  end;

  if Lines.Count > 0 then
    Solve(Lines);

  Lines.Free;
end;

function TAdventOfCodeDay10.SolveA: Variant;
begin
  result := ResultA;
end;

function TAdventOfCodeDay10.SolveB: Variant;
begin
  Result := ResultB;
end;
{$ENDREGION}

{$REGION 'TAdventOfCodeDay11'}
procedure TAdventOfCodeDay11.AfterSolve;
begin
  FProgram.Free;
end;

procedure TAdventOfCodeDay11.BeforeSolve;
var
  i: integer;
  ProgramLine: TProgramLine;
  Split: TSTringDynArray;
begin
  FProgram := TList<TProgramLine>.Create;

  for i := 0 to FInput.Count -1 do
  begin
    Split := SplitString(FInput[i], ' ');

    ProgramLine.AddValue := Split[3] = '+';
    if ProgramLine.AddValue then
      ProgramLine.Value := Split[4].ToInt64
    else
      ProgramLine.Value := Split[2].ToInt64;

    ProgramLine.Evaluation := TEvaluation.None;
    if Length(Split)  > 5 then
    begin
      ProgramLine.EvaluationValue := Split[8].ToInt64;
      if Split[7] = '>' then
        ProgramLine.Evaluation := TEvaluation.GreaterThen
      else
        ProgramLine.Evaluation := TEvaluation.LessThen;
    end;

    FProgram.Add(ProgramLine);
  end
end;

function TAdventOfCodeDay11.SolveA: Variant;
var
  acc: int64;
  programLine: TProgramLine;
begin
  acc := 2026;

  for programLine in FProgram do
  begin
    case programLine.Evaluation of
      LessThen: if acc >= programLine.EvaluationValue then continue;
      GreaterThen: if acc <= programLine.EvaluationValue then continue;
    end;

    if programLine.AddValue then
      acc := acc + programLine.Value
    else
      acc := programLine.Value - acc;
  end;

  Result := acc;
end;

type TRange = record start, stop: int64 end;
function TAdventOfCodeDay11.SolveB: Variant;

  function TransForm(aProgramLine: TProgramLine; aAcc: int64): int64;
  begin
    if aProgramLine.AddValue then
      Result := aAcc - aProgramLine.Value
    else
      Result := aProgramLine.Value - aAcc;
  end;

  procedure AppendMerged(aResultList: TList<TRange>; const aRange: TRange);
  var
    currentRange: TRange;
  begin
    if aResultList.Count = 0 then
    begin
      aResultList.Add(aRange);
      Exit;
    end;

    currentRange := aResultList.Last;
    if (aRange.start <= currentRange.stop) or (aRange.start - 1 = currentRange.stop) then
    begin
      currentRange.stop := Max(currentRange.stop, aRange.stop);
      aResultList[aResultList.Count - 1] := currentRange;
    end
    else
      aResultList.Add(aRange);
  end;

  procedure MergeRanges(aCurrentRanges, aCalculatedRanges, aResultList: TList<TRange>);
  var
    i, j: Integer;
  begin
    aResultList.Clear;
    i := 0;
    j := 0;

    if aCalculatedRanges.Count > 1 then
      if aCalculatedRanges.First.start > aCalculatedRanges.Last.start then
        aCalculatedRanges.Reverse;

    while (i < aCurrentRanges.Count) and (j < aCalculatedRanges.Count) do
    begin
      if aCurrentRanges[I].start <= aCalculatedRanges[J].start then
      begin
        AppendMerged(aResultList, aCurrentRanges[i]);
        Inc(i);
      end
      else
      begin
        AppendMerged(aResultList, aCalculatedRanges[j]);
        Inc(j);
      end;
    end;

    while i < aCurrentRanges.Count do
    begin
      AppendMerged(aResultList, aCurrentRanges[i]);
      Inc(i);
    end;

    while j < aCalculatedRanges.Count do
    begin
      AppendMerged(aResultList, aCalculatedRanges[j]);
      Inc(j);
    end;

    aCurrentRanges.Clear;
    aCalculatedRanges.Clear;
  end;

var
  i, j : integer;
  CurrentRange, Range: TRange;
  p1, p2: int64;
  ProgramLine: TProgramLine;
  RangesToCalc, CurrentRanges, CalculatedRanges: TList<TRange>;
begin
  RangesToCalc := TList<TRange>.Create;
  CurrentRanges := TList<TRange>.Create;
  CalculatedRanges := TList<TRange>.Create;

  Range.start := 2026;
  Range.stop := 2026;
  RangesToCalc.Add(Range);

  for i := FInput.Count -1 downto 0 do
  begin
    ProgramLine := FProgram[i];

    for j := 0 to RangesToCalc.Count - 1 do
    begin
      CurrentRange := RangesToCalc[j];

      if ProgramLine.Evaluation = TEvaluation.None then
      begin
        p1 := TransForm(ProgramLine, CurrentRange.start);
        p2 := TransForm(ProgramLine, CurrentRange.stop);

        Range.start := min(p1, p2);
        Range.stop := max(p1, p2);
        CalculatedRanges.Add(Range)
      end
      else if ProgramLine.Evaluation = TEvaluation.LessThen then
      begin
        if CurrentRange.start >= ProgramLine.EvaluationValue then
          CurrentRanges.Add(CurrentRange)
        else if InRange(ProgramLine.EvaluationValue, CurrentRange.start, CurrentRange.Stop) then
        begin
          Range.start := ProgramLine.EvaluationValue;
          Range.stop := CurrentRange.stop;
          CurrentRanges.Add(Range);
        end;

        p1 := TransForm(ProgramLine, CurrentRange.start);
        p2 := TransForm(ProgramLine, CurrentRange.Stop);

        Range.start := Min(p1, p2);
        Range.stop := Max(p1, p2);

        if Range.Stop < ProgramLine.EvaluationValue then
          CalculatedRanges.Add(Range)
        else if InRange(ProgramLine.EvaluationValue, Range.start, Range.Stop) then
        begin
          Range.stop := ProgramLine.EvaluationValue -1;
          CalculatedRanges.Add(Range)
        end;
      end
      else if ProgramLine.Evaluation = TEvaluation.GreaterThen then
      begin
        if CurrentRange.Stop <= ProgramLine.EvaluationValue then
          CurrentRanges.Add(CurrentRange)
        else if InRange(ProgramLine.EvaluationValue, CurrentRange.start, CurrentRange.Stop) then
        begin
          Range.start := CurrentRange.start;
          Range.stop := ProgramLine.EvaluationValue;
          CurrentRanges.Add(Range);
        end;

        p1 := TransForm(ProgramLine, CurrentRange.start);
        p2 := TransForm(ProgramLine, CurrentRange.Stop);

        Range.start := Min(p1, p2);
        Range.stop := Max(p1, p2);

        if Range.start > ProgramLine.EvaluationValue then
          CalculatedRanges.Add(Range)
        else if InRange(ProgramLine.EvaluationValue, Range.start, Range.Stop) then
        begin
          Range.start := ProgramLine.EvaluationValue +1;
          CalculatedRanges.Add(Range);
        end;
      end;
    end;

    if i >= 1 then
      MergeRanges(CurrentRanges, CalculatedRanges, RangesToCalc);
  end;

  Result := 0;
  for Range in CurrentRanges do
    Result := Result + (Range.stop - Range.start + 1);

  for Range in CalculatedRanges do
    Result := Result + (Range.stop - Range.start + 1);

  RangesToCalc.Free;
  CurrentRanges.Free;
  CalculatedRanges.Free;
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
  TAdventOfCodeDay5, TAdventOfCodeDay6, TAdventOfCodeDay7, TAdventOfCodeDay8,
  TAdventOfCodeDay9, TAdventOfCodeDay10,TAdventOfCodeDay11
  ]);

end.
