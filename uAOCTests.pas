unit uAOCTests;

interface

uses
  System.SysUtils, Winapi.Windows, system.Classes,
  uAocUtils, AocSolutions, AOCBase, uAOCConfig, uAocTimer;

type
  AOCTest = record
    AOCClass: TAdventOfCodeRef;
    ExpectedSolutionA, ExpectedSolutionB: String;
    LoadOverridenTestData: TLoadOverridenTestData
end;

type AOCTests = class
public
  Class procedure RunTests(aConfig: TAOCConfig);
end;

Const AOCTestData: array[0..9] of AOCTest =
(
  (AOCClass: TAdventOfCodeDay1; ExpectedSolutionA: '329571312'; ExpectedSolutionB: '158870400'),
  (AOCClass: TAdventOfCodeDay2; ExpectedSolutionA: '3895'; ExpectedSolutionB: '6337'),
  (AOCClass: TAdventOfCodeDay3; ExpectedSolutionA: '306'; ExpectedSolutionB: '1254'),
  (AOCClass: TAdventOfCodeDay4; ExpectedSolutionA: '7893'; ExpectedSolutionB: '1995'),
  (AOCClass: TAdventOfCodeDay5; ExpectedSolutionA: '17676'; ExpectedSolutionB: '40180768'),
  (AOCClass: TAdventOfCodeDay6; ExpectedSolutionA: '1009'; ExpectedSolutionB: '32,40'),
  (AOCClass: TAdventOfCodeDay7; ExpectedSolutionA: '17803,19883'; ExpectedSolutionB: '15163,11709'),
  (AOCClass: TAdventOfCodeDay8; ExpectedSolutionA: 'krbknbpwkngqpwkr'; ExpectedSolutionB: 'bgqkwkrbgqpwnkrb'),

  (AOCClass: TAdventOfCodeDay10; ExpectedSolutionA: '32170844160'; ExpectedSolutionB: '730422000'),
  (AOCClass: TAdventOfCodeDay11; ExpectedSolutionA: '13651832'; ExpectedSolutionB: '142616960451768')



);

implementation
class procedure AOCTests.RunTests(aConfig: TAOCConfig);

  procedure _Check(const DisplayName, Expected, Actual: String);
  begin
    if Expected <> '' then
      if Expected <> Actual then
      begin
        WriteLn(Format('FAIL, %s Expected: %s, Actual: %s', [DisplayName, Expected, Actual]));
        Assert(False);
      end
  end;

Var
  Test: AOCTest;
  AdventOfCode: TAdventOfCode;
  TotalTime, TestTimer: AocTimer;
  SolutionA, SolutionB: string;
  Times: TStringList;
  ElapsedMicroSeconds: Integer;
  s: string;
begin
  Writeln('');

  Times := TStringList.Create;
  try
    TotalTime := AOCTimer.Start;
    for Test in AOCTestData do
    begin
      Writeln(Format('Running tests for %s', [Test.AOCClass.ClassName]));

      AdventOfCode := Test.AOCClass.Create(aConfig);

      TestTimer := AOCTimer.Start;
      AdventOfCode.Test(SolutionA, SolutionB, Test.LoadOverridenTestData);
      ElapsedMicroSeconds := TestTimer.ElapsedTime;
      Times.Add(Format('%s -> Time: %d %s', [Test.AOCClass.Classname, ElapsedMicroSeconds, TimeIndicator[MicroSeconds]]));
      AdventOfCode.Free;

      _Check('Part a', Test.ExpectedSolutionA, SolutionA);
      _Check('Part b', Test.ExpectedSolutionB, SolutionB);
      Writeln(FormAt('Total time %d %s', [ElapsedMicroSeconds, TimeIndicator[MicroSeconds]]));
      Writeln('');
    end;

    Writeln(Format('All tests done in %d %s', [TotalTime.ElapsedTime(MilliSeconds), TimeIndicator[MilliSeconds]]));
    for s in Times do
      WriteLn(s);
  finally
    Times.Free;
  end
end;

end.
