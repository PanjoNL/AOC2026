unit uLinearSystemSolver;

interface

type
  TLinearSystemMatrix = TArray<TArray<Extended>>;
  TLinearSystemVector = TArray<Extended>;
  TLinearSystemResult = (lsUniqueSolution, lsInfiniteSolutions, lsNoSolution);

  TLinearSystemSolver = class
  public
    class function Solve(const aAugmentedMatrix: TLinearSystemMatrix;
      out aSolution: TLinearSystemVector;
      out aUniqueVariables: TArray<Boolean>): TLinearSystemResult; static;
  end;

implementation

uses
  System.SysUtils, System.Math;

class function TLinearSystemSolver.Solve(const aAugmentedMatrix: TLinearSystemMatrix;
  out aSolution: TLinearSystemVector;
  out aUniqueVariables: TArray<Boolean>): TLinearSystemResult;
var
  Matrix: TLinearSystemMatrix;
  PivotColumns, PivotRowForColumn: TArray<Integer>;
  ColumnScales: TArray<Extended>;
  RowCount, ColumnCount, VariableCount: Integer;
  Row, Column, PivotRow, SwapRow, Index, FreeColumn: Integer;
  PivotMagnitude, RightHandSideScale, Factor, Value, Tolerance: Extended;
  HasNonzeroCoefficient: Boolean;
begin
  RowCount := Length(aAugmentedMatrix);
  Assert(RowCount > 0, 'A linear system must contain at least one equation.');

  ColumnCount := Length(aAugmentedMatrix[0]);
  Assert(ColumnCount >= 2, 'Each equation must contain variables and a right-hand side.');

  VariableCount := ColumnCount - 1;
  SetLength(Matrix, RowCount);
  SetLength(ColumnScales, VariableCount);
  RightHandSideScale := 0;

  for Row := 0 to RowCount - 1 do
  begin
    Assert(Length(aAugmentedMatrix[Row]) = ColumnCount, 'All equations must have the same number of columns.');

    SetLength(Matrix[Row], ColumnCount);
    for Column := 0 to ColumnCount - 1 do
    begin
      Matrix[Row][Column] := aAugmentedMatrix[Row][Column];
      if Column < VariableCount then
      begin
        if Abs(Matrix[Row][Column]) > ColumnScales[Column] then
          ColumnScales[Column] := Abs(Matrix[Row][Column]);
      end
      else if Abs(Matrix[Row][Column]) > RightHandSideScale then
        RightHandSideScale := Abs(Matrix[Row][Column]);
    end;
  end;

  Tolerance := 1E-12;

  SetLength(PivotColumns, VariableCount);
  SetLength(PivotRowForColumn, VariableCount);

  for Column := 0 to VariableCount - 1 do
    PivotRowForColumn[Column] := -1;

  PivotRow := 0;
  for Column := 0 to VariableCount - 1 do
  begin
    SwapRow := PivotRow;
    PivotMagnitude := 0;
    for Row := PivotRow to RowCount - 1 do
      if Abs(Matrix[Row][Column]) > PivotMagnitude then
      begin
        PivotMagnitude := Abs(Matrix[Row][Column]);
        SwapRow := Row;
      end;

    if PivotMagnitude <= Tolerance * ColumnScales[Column] then
      Continue;

    if SwapRow <> PivotRow then
    begin
      for Index := 0 to ColumnCount - 1 do
      begin
        Factor := Matrix[PivotRow][Index];
        Matrix[PivotRow][Index] := Matrix[SwapRow][Index];
        Matrix[SwapRow][Index] := Factor;
      end;
    end;

    Factor := Matrix[PivotRow][Column];
    for Row := PivotRow + 1 to RowCount - 1 do
    begin
      if Matrix[Row][Column] = 0 then
        Continue;

      Value := Matrix[Row][Column] / Factor;
      Matrix[Row][Column] := 0;
      for Index := Column + 1 to ColumnCount - 1 do
        Matrix[Row][Index] := Matrix[Row][Index] - Value * Matrix[PivotRow][Index];
    end;

    PivotColumns[PivotRow] := Column;
    PivotRowForColumn[Column] := PivotRow;
    Inc(PivotRow);
    if PivotRow = RowCount then
      Break;
  end;

  for Row := PivotRow to RowCount - 1 do
  begin
	  HasNonzeroCoefficient := False;
	  for Column := 0 to VariableCount - 1 do
	    if Abs(Matrix[Row][Column]) > Tolerance * ColumnScales[Column] then
	    begin
		    HasNonzeroCoefficient := True;
		    Break;
	    end;

    if not HasNonzeroCoefficient and (Abs(Matrix[Row][VariableCount]) > Tolerance * RightHandSideScale) then
    begin
      SetLength(aSolution, 0);
      SetLength(aUniqueVariables, 0);
      Exit(lsNoSolution);
    end;
  end;

  SetLength(aSolution, VariableCount);
  SetLength(aUniqueVariables, VariableCount);
  if PivotRow < VariableCount then
  begin
	  for Row := PivotRow - 1 downto 0 do
    begin
      Column := PivotColumns[Row];
      Factor := Matrix[Row][Column];
      for Index := Column + 1 to ColumnCount - 1 do
        Matrix[Row][Index] := Matrix[Row][Index] / Factor;

      Matrix[Row][Column] := 1;
      for SwapRow := 0 to Row - 1 do
      begin
        Factor := Matrix[SwapRow][Column];
        if Factor = 0 then
          Continue;

        Matrix[SwapRow][Column] := 0;
        for Index := Column + 1 to ColumnCount - 1 do
          Matrix[SwapRow][Index] := Matrix[SwapRow][Index] - Factor * Matrix[Row][Index];
      end;
    end;

	  for Column := 0 to VariableCount - 1 do
	    aUniqueVariables[Column] := PivotRowForColumn[Column] <> -1;

    for Row := 0 to PivotRow - 1 do
    begin
      Column := PivotColumns[Row];
      aSolution[Column] := Matrix[Row][VariableCount];
      for FreeColumn := 0 to VariableCount - 1 do
      if (PivotRowForColumn[FreeColumn] = -1) and
         (Abs(Matrix[Row][FreeColumn]) > Tolerance) then
        aUniqueVariables[Column] := False;
    end;

	  Result := lsInfiniteSolutions;
  end
  else
  begin
    for Column := 0 to VariableCount - 1 do
      aUniqueVariables[Column] := True;

    for Row := PivotRow - 1 downto 0 do
    begin
      Column := PivotColumns[Row];
      Value := Matrix[Row][VariableCount];
      for Index := Column + 1 to VariableCount - 1 do
      Value := Value - Matrix[Row][Index] * aSolution[Index];
      aSolution[Column] := Value / Matrix[Row][Column];
    end;

	  Result := lsUniqueSolution;
  end;
end;

end.
