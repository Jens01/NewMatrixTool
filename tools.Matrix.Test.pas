unit tools.Matrix.Test;

interface

uses
  DUnitX.TestFramework,
  DUnitX.DUnitCompatibility,
  tools.DUnitX,
  System.SysUtils,
  System.Types,

  Matrix,
  tools.Matrix;

type
  TTestMatrix = class(TTestCase)
  private
    function MakeArr(const Values: array of Double): TMatrixArray;
    function MakeTArr(const Values: array of Double): TArray<Double>;
  published
    procedure Test_CreateAndBasics;
    procedure Test_CreateEye;
    procedure Test_WidthSetter;
    procedure Test_TMatrixArray;
    procedure Test_CreateSquareFromArray;
    procedure Test_Arithmetic;
    procedure Test_Transpose;
    procedure Test_Determinant;
    procedure Test_Solve;
    procedure Test_SolveSingular;
    procedure Test_IsSymmetric;
    procedure Test_ToSymMatrix;
    procedure Test_AddRowCol;
    procedure Test_InsertDeleteRowCol;
    procedure Test_SubMatrix;
    procedure Test_ToStringNotEmpty;
    procedure Test_DeleteCol;
    procedure Test_InsertColSingle;
    procedure Test_InsertColMultiple;
    procedure Test_InsertRowMultiple;
    procedure Test_AddColRow;
    procedure Test_AddAtPos;
    procedure Test_SubAtPos;
    procedure Test_AddAtPos_OriginalUnveraendert;
    procedure Test_ToSymMatrix_OriginalUnveraendert;
    procedure Test_MultiElementweise;
    procedure Test_SetRowValueAndArray;
    procedure Test_SetColValueAndArray;
    procedure Test_ItemPosProperty;
    procedure Test_RowProperty;
    procedure Test_ClearAndAssign;
    procedure Test_CreateVariants;
    procedure Test_MakeSquareMatrixfromArray;
    procedure Test_MatrixToString;
    procedure Test_MultiplyWithIMatrix;
    // -- Tests fuer TArray<Double>-Kompatibilitaetsueberladungen --
    procedure Test_SolveWithTArrayDouble;
    procedure Test_MultiplyWithTArrayDouble;
    procedure Test_ImplicitToTArrayDouble;
    // -- ergaenzte Tests fuer Methoden/Overloads --
    procedure Test_SolveMM;
    procedure Test_SolveWithMatrixRHS;
    procedure Test_CreateXY_TArrayDouble;
    procedure Test_CreateSquare_TArrayDouble;
    procedure Test_CreateVectorVariants;
    procedure Test_SetRowArrayOverloads;
    procedure Test_SetCol_TArrayDouble;
    procedure Test_ScalarMultiplyLeft;
    procedure Test_MultiplyWithTMatrixArray;
    procedure Test_ImplicitToTMatrixArray;
    procedure Test_SubMatrixClamped;
  end;

implementation

function TTestMatrix.MakeArr(const Values: array of Double): TMatrixArray;
var
  i: Integer;
begin
  SetLength(Result, Length(Values));
  for i       := 0 to High(Values) do
    Result[i] := Values[i];
end;

function TTestMatrix.MakeTArr(const Values: array of Double): TArray<Double>;
var
  i: Integer;
begin
  SetLength(Result, Length(Values));
  for i       := 0 to High(Values) do
    Result[i] := Values[i];
end;

procedure TTestMatrix.Test_CreateAndBasics;
var
  M: TMatrix;
begin
  M := TMatrix.Create(3, 2);
  CheckEquals(3, M.Width, 'Create(3,2): Width');
  CheckEquals(2, M.Height, 'Create(3,2): Height');

  M[0, 0] := 1;
  M[1, 0] := 2;
  M[2, 0] := 3;
  M[0, 1] := 4;
  M[1, 1] := 5;
  M[2, 1] := 6;

  CheckEquals(5, M[1, 1], 1E-9, 'Item[1,1] lesen');
end;

procedure TTestMatrix.Test_CreateEye;
var
  M: TMatrix;
  i: Integer;
begin
  M     := TMatrix.CreateEye(4);
  for i := 0 to 3 do
    CheckEquals(1, M[i, i], 1E-9, Format('CreateEye: Diagonale[%d,%d]', [i, i]));

  CheckEquals(0, M[0, 1], 1E-9, 'CreateEye: Off-Diagonale = 0');
end;

procedure TTestMatrix.Test_WidthSetter;
var
  M: TMatrix;
begin
  M       := TMatrix.Create(3, 4);
  M.Width := 6;

  CheckEquals(6, M.Width, 'Width-Setter: neue Breite');
  CheckEquals(4, M.Height, 'Width-Setter: Hoehe bleibt unveraendert');

  // Inhalt nach Resize muss definiert (genullt) sein, kein Speichermuell
  CheckEquals(0, M[0, 0], 1E-9, 'Width-Setter: Inhalt definiert [0,0]');
  CheckEquals(0, M[5, 3], 1E-9, 'Width-Setter: Inhalt definiert [5,3]');

  // Verkleinern testen
  M.Width := 2;
  CheckEquals(2, M.Width, 'Width-Setter: verkleinerte Breite');
  CheckEquals(4, M.Height, 'Width-Setter: Hoehe bleibt bei Verkleinerung unveraendert');
end;

procedure TTestMatrix.Test_TMatrixArray;
var
  M: TMatrix;
  Arr: TMatrixArray;
begin
  // Implizite Konvertierung TMatrixArray -> TMatrix (als Spaltenvektor)
  Arr := MakeArr([1, 2, 3, 4]);
  M   := Arr;
  CheckEquals(1, M.Width, 'Implicit Array->Vektor: Width');
  CheckEquals(4, M.Height, 'Implicit Array->Vektor: Height');

  // ToArray / implizite Konvertierung zurueck
  Arr := M.ToArray;
  CheckEquals(4, Length(Arr), 'ToArray: Laenge');
  CheckEquals(3, Arr[2], 1E-9, 'ToArray: Wert[2]');
end;

procedure TTestMatrix.Test_CreateSquareFromArray;
var
  M: TMatrix;
  Arr: TMatrixArray;
begin
  Arr := MakeArr([1, 2, 3, 4]);
  M   := TMatrix.CreateSquare(Arr);
  CheckEquals(2, M.Width, 'CreateSquare: Width');
  CheckEquals(2, M.Height, 'CreateSquare: Height');
end;

procedure TTestMatrix.Test_Arithmetic;
var
  A, B, C: TMatrix;
begin
  A       := TMatrix.CreateEye(2);
  B       := TMatrix.Create(2, 2);
  B[0, 0] := 1;
  B[1, 0] := 2;
  B[0, 1] := 3;
  B[1, 1] := 4;

  C := A + B;
  CheckEquals(2, C[0, 0], 1E-9, 'Add: [0,0]');
  CheckEquals(5, C[1, 1], 1E-9, 'Add: [1,1]');

  C := A * B; // Multiplikation mit Einheitsmatrix = B
  CheckEquals(2, C[1, 0], 1E-9, 'Mult mit Eye: [1,0]');

  C := B * 2.0;
  CheckEquals(8, C[1, 1], 1E-9, 'Skalar-Mult: [1,1]');

  C := -B;
  CheckEquals(-1, C[0, 0], 1E-9, 'Negative: [0,0]');

  C := B / 2.0;
  CheckEquals(2, C[1, 1], 1E-9, 'Division: [1,1]');
end;

procedure TTestMatrix.Test_Transpose;
var
  M, T: TMatrix;
begin
  M       := TMatrix.Create(3, 2);
  M[0, 0] := 1;
  M[1, 0] := 2;
  M[2, 0] := 3;
  M[0, 1] := 4;
  M[1, 1] := 5;
  M[2, 1] := 6;

  T := M.Transpose;
  CheckEquals(2, T.Width, 'Transpose: Width');
  CheckEquals(3, T.Height, 'Transpose: Height');
  CheckEquals(6, T[1, 2], 1E-9, 'Transpose: [1,2]');
end;

procedure TTestMatrix.Test_Determinant;
var
  M: TMatrix;
begin
  M       := TMatrix.Create(2, 2);
  M[0, 0] := 4;
  M[1, 0] := 3;
  M[0, 1] := 6;
  M[1, 1] := 3;

  CheckEquals(-6, M.Determinant, 1E-9, 'Determinant 2x2');
end;

procedure TTestMatrix.Test_Solve;
var
  M: TMatrix;
  B, X: TMatrixArray;
  IsSingular: Boolean;
begin
  // Gleichungssystem: 2x + y = 5; x + 3y = 10  ->  x=1, y=3
  M       := TMatrix.Create(2, 2);
  M[0, 0] := 2;
  M[1, 0] := 1;
  M[0, 1] := 1;
  M[1, 1] := 3;

  B := MakeArr([5, 10]);

  X := M.Solve(B, IsSingular);
  CheckFalse(IsSingular, 'Solve: nicht singulaer');
  CheckEquals(1, X[0], 1E-6, 'Solve: x');
  CheckEquals(3, X[1], 1E-6, 'Solve: y');
end;

procedure TTestMatrix.Test_SolveSingular;
var
  M: TMatrix;
  B, X: TMatrixArray;
  IsSingular: Boolean;
begin
  M       := TMatrix.Create(2, 2);
  M[0, 0] := 1;
  M[1, 0] := 2;
  M[0, 1] := 2;
  M[1, 1] := 4; // 2. Zeile = 2 * 1. Zeile -> singulaer

  B := MakeArr([1, 2]);
  X := M.Solve(B, IsSingular);

  CheckTrue(IsSingular, 'Solve: singulaere Matrix wird erkannt');
  CheckEquals(0, Length(X), 'Solve: leeres Ergebnis bei singulaerer Matrix');
end;

procedure TTestMatrix.Test_IsSymmetric;
var
  M: TMatrix;
begin
  M       := TMatrix.Create(2, 2);
  M[0, 0] := 1;
  M[1, 0] := 2;
  M[0, 1] := 2;
  M[1, 1] := 3;
  CheckTrue(M.IsSymmetric, 'IsSymmetric: symmetrische Matrix erkannt');

  M[1, 0] := 99;
  CheckFalse(M.IsSymmetric, 'IsSymmetric: unsymmetrische Matrix erkannt');
end;

procedure TTestMatrix.Test_ToSymMatrix;
var
  M, S: TMatrix;
begin
  M       := TMatrix.Create(2, 2);
  M[0, 0] := 1;
  M[1, 0] := 2;
  M[0, 1] := 99;
  M[1, 1] := 3; // oberes Dreieck wird beim Spiegeln ueberschrieben

  S := M.ToSymMatrix;
  CheckEquals(2, S[1, 0], 1E-9, 'ToSymMatrix: [1,0] vom unteren Dreieck gespiegelt');
  CheckTrue(S.IsSymmetric, 'ToSymMatrix: Ergebnis ist symmetrisch');
end;

procedure TTestMatrix.Test_AddRowCol;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  M.AddRow(9);
  CheckEquals(3, M.Height, 'AddRow: neue Hoehe');
  CheckEquals(1, M[0, 0], 1E-9, 'AddRow: alter Wert erhalten [0,0]');
  CheckEquals(9, M[0, 2], 1E-9, 'AddRow: neue Zeile = 9');

  M.AddCol(7);
  CheckEquals(3, M.Width, 'AddCol: neue Breite');
  CheckEquals(7, M[2, 0], 1E-9, 'AddCol: neue Spalte = 7');
end;

procedure TTestMatrix.Test_InsertDeleteRowCol;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  M.InsertRow(1, 99);
  CheckEquals(3, M.Height, 'InsertRow: neue Hoehe');
  CheckEquals(99, M[0, 1], 1E-9, 'InsertRow: eingefuegte Zeile');
  CheckEquals(3, M[0, 2], 1E-9, 'InsertRow: alte Zeile nach unten verschoben');

  M.DeleteRow(1);
  CheckEquals(2, M.Height, 'DeleteRow: Hoehe wiederhergestellt');
  CheckEquals(3, M[0, 1], 1E-9, 'DeleteRow: urspruengliche Daten wiederhergestellt');
end;

procedure TTestMatrix.Test_SubMatrix;
var
  M, S: TMatrix;
begin
  M := TMatrix.Create(3, 3, MakeArr([1, 2, 3, 4, 5, 6, 7, 8, 9]));
  S := M.SubMatrix(Point(1, 1), 2, 2);
  CheckEquals(2, S.Width, 'SubMatrix: Width');
  CheckEquals(2, S.Height, 'SubMatrix: Height');
  CheckEquals(5, S[0, 0], 1E-9, 'SubMatrix: [0,0]');
end;

procedure TTestMatrix.Test_ToStringNotEmpty;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  CheckNotEqualsString('', M.ToString, 'ToString liefert nicht-leeren String');
end;

procedure TTestMatrix.Test_DeleteCol;
var
  M: TMatrix;
begin
  // 3 breit, 2 hoch: Zeile0=[1,2,3], Zeile1=[4,5,6]
  M := TMatrix.Create(3, 2, MakeArr([1, 2, 3, 4, 5, 6]));
  M.DeleteCol(1); // Spalte mit Werten [2,5] entfernen

  CheckEquals(2, M.Width, 'DeleteCol: neue Breite');
  CheckEquals(2, M.Height, 'DeleteCol: Hoehe unveraendert');
  CheckEquals(1, M[0, 0], 1E-9, 'DeleteCol: [0,0] = alte Spalte 0');
  CheckEquals(3, M[1, 0], 1E-9, 'DeleteCol: [1,0] = alte Spalte 2');
  CheckEquals(4, M[0, 1], 1E-9, 'DeleteCol: [0,1] = alte Spalte 0');
  CheckEquals(6, M[1, 1], 1E-9, 'DeleteCol: [1,1] = alte Spalte 2');
end;

procedure TTestMatrix.Test_InsertColSingle;
var
  M: TMatrix;
begin
  // 2 breit, 2 hoch: Zeile0=[1,2], Zeile1=[3,4]
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  M.InsertCol(1, 99); // neue Spalte an Position 1 einfuegen

  CheckEquals(3, M.Width, 'InsertCol: neue Breite');
  CheckEquals(1, M[0, 0], 1E-9, 'InsertCol: Spalte 0 unveraendert [0,0]');
  CheckEquals(3, M[0, 1], 1E-9, 'InsertCol: Spalte 0 unveraendert [0,1]');
  CheckEquals(99, M[1, 0], 1E-9, 'InsertCol: neue Spalte = 99 [1,0]');
  CheckEquals(99, M[1, 1], 1E-9, 'InsertCol: neue Spalte = 99 [1,1]');
  CheckEquals(2, M[2, 0], 1E-9, 'InsertCol: alte Spalte 1 nach rechts verschoben [2,0]');
  CheckEquals(4, M[2, 1], 1E-9, 'InsertCol: alte Spalte 1 nach rechts verschoben [2,1]');
end;

procedure TTestMatrix.Test_InsertColMultiple;
var
  M: TMatrix;
begin
  // 3 breit, 2 hoch: Zeile0=[1,2,3], Zeile1=[4,5,6]
  M := TMatrix.Create(3, 2, MakeArr([1, 2, 3, 4, 5, 6]));
  M.InsertCol([0, 3], 99); // an Anfang UND Ende je eine Spalte einfuegen

  CheckEquals(5, M.Width, 'InsertCol(Array): neue Breite');
  CheckEquals(99, M[0, 0], 1E-9, 'InsertCol(Array): neue Spalte am Anfang [0,0]');
  CheckEquals(1, M[1, 0], 1E-9, 'InsertCol(Array): alte Spalte 0 verschoben [1,0]');
  CheckEquals(2, M[2, 0], 1E-9, 'InsertCol(Array): alte Spalte 1 verschoben [2,0]');
  CheckEquals(3, M[3, 0], 1E-9, 'InsertCol(Array): alte Spalte 2 verschoben [3,0]');
  CheckEquals(99, M[4, 0], 1E-9, 'InsertCol(Array): neue Spalte am Ende [4,0]');
end;

procedure TTestMatrix.Test_InsertRowMultiple;
var
  M: TMatrix;
begin
  // 2 breit, 3 hoch: Zeile0=[1,2], Zeile1=[3,4], Zeile2=[5,6]
  M := TMatrix.Create(2, 3, MakeArr([1, 2, 3, 4, 5, 6]));
  M.InsertRow([0, 3], 77); // an Anfang UND Ende je eine Zeile einfuegen

  CheckEquals(5, M.Height, 'InsertRow(Array): neue Hoehe');
  CheckEquals(77, M[0, 0], 1E-9, 'InsertRow(Array): neue Zeile am Anfang [0,0]');
  CheckEquals(1, M[0, 1], 1E-9, 'InsertRow(Array): alte Zeile 0 verschoben [0,1]');
  CheckEquals(3, M[0, 2], 1E-9, 'InsertRow(Array): alte Zeile 1 verschoben [0,2]');
  CheckEquals(5, M[0, 3], 1E-9, 'InsertRow(Array): alte Zeile 2 verschoben [0,3]');
  CheckEquals(77, M[0, 4], 1E-9, 'InsertRow(Array): neue Zeile am Ende [0,4]');
end;

procedure TTestMatrix.Test_AddColRow;
var
  M: TMatrix;
begin
  // 2 breit, 2 hoch: Zeile0=[1,2], Zeile1=[3,4]
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  M.AddColRow(9);

  CheckEquals(3, M.Width, 'AddColRow: neue Breite');
  CheckEquals(3, M.Height, 'AddColRow: neue Hoehe');
  CheckEquals(1, M[0, 0], 1E-9, 'AddColRow: alte Daten erhalten [0,0]');
  CheckEquals(2, M[1, 0], 1E-9, 'AddColRow: alte Daten erhalten [1,0]');
  CheckEquals(3, M[0, 1], 1E-9, 'AddColRow: alte Daten erhalten [0,1]');
  CheckEquals(4, M[1, 1], 1E-9, 'AddColRow: alte Daten erhalten [1,1]');
  CheckEquals(9, M[2, 0], 1E-9, 'AddColRow: neue Spalte = 9');
  CheckEquals(9, M[0, 2], 1E-9, 'AddColRow: neue Zeile = 9');
  CheckEquals(9, M[2, 2], 1E-9, 'AddColRow: neue Ecke = 9');
end;

procedure TTestMatrix.Test_AddAtPos;
var
  Base, Addend, R: TMatrix;
begin
  // Base: 3x3, alles 1
  Base := TMatrix.Create(3, 3, MakeArr([1, 1, 1, 1, 1, 1, 1, 1, 1]));
  // Addend: 2x2
  Addend := TMatrix.Create(2, 2, MakeArr([10, 20, 30, 40]));

  R := Base.AddAtPos(Addend, Point(1, 1));

  CheckEquals(11, R[1, 1], 1E-9, 'AddAtPos: [1,1] = 1+10');
  CheckEquals(21, R[2, 1], 1E-9, 'AddAtPos: [2,1] = 1+20');
  CheckEquals(31, R[1, 2], 1E-9, 'AddAtPos: [1,2] = 1+30');
  CheckEquals(41, R[2, 2], 1E-9, 'AddAtPos: [2,2] = 1+40');
  CheckEquals(1, R[0, 0], 1E-9, 'AddAtPos: ausserhalb Bereich unveraendert [0,0]');
end;

procedure TTestMatrix.Test_SubAtPos;
var
  Base, Subtrahend, R: TMatrix;
begin
  Base := TMatrix.Create(3, 3, MakeArr([10, 10, 10, 10, 10, 10, 10, 10, 10]));
  Subtrahend := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));

  R := Base.SubAtPos(Subtrahend, Point(1, 1));

  CheckEquals(9, R[1, 1], 1E-9, 'SubAtPos: [1,1] = 10-1');
  CheckEquals(8, R[2, 1], 1E-9, 'SubAtPos: [2,1] = 10-2');
  CheckEquals(7, R[1, 2], 1E-9, 'SubAtPos: [1,2] = 10-3');
  CheckEquals(6, R[2, 2], 1E-9, 'SubAtPos: [2,2] = 10-4');
  CheckEquals(10, R[0, 0], 1E-9, 'SubAtPos: ausserhalb Bereich unveraendert [0,0]');
end;

// Regressionstest fuer den behobenen Aliasing-Bug: AddAtPos/SubAtPos/ToSymMatrix
// duerfen die Matrix, auf der sie aufgerufen werden, NICHT veraendern.
procedure TTestMatrix.Test_AddAtPos_OriginalUnveraendert;
var
  Base, Addend, R: TMatrix;
begin
  Base := TMatrix.Create(2, 2, MakeArr([1, 1, 1, 1]));
  Addend := TMatrix.Create(2, 2, MakeArr([100, 100, 100, 100]));

  R := Base.AddAtPos(Addend, Point(0, 0));

  CheckEquals(101, R[0, 0], 1E-9, 'AddAtPos: Ergebnis korrekt berechnet');
  CheckEquals(1, Base[0, 0], 1E-9, 'AddAtPos: Original-Matrix bleibt unveraendert [0,0]');
  CheckEquals(1, Base[1, 1], 1E-9, 'AddAtPos: Original-Matrix bleibt unveraendert [1,1]');
end;

procedure TTestMatrix.Test_ToSymMatrix_OriginalUnveraendert;
var
  M, S: TMatrix;
begin
  // M[0,0]=10  M[1,0]=20
  // M[0,1]=30  M[1,1]=40
  M := TMatrix.Create(2, 2, MakeArr([10, 20, 30, 40]));

  S := M.ToSymMatrix;

  CheckEquals(20, S[0, 1], 1E-9, 'ToSymMatrix: [0,1] gespiegelt');
  CheckEquals(20, S[1, 0], 1E-9, 'ToSymMatrix: [1,0] unveraendert');
  CheckTrue(S.IsSymmetric, 'ToSymMatrix: Ergebnis ist symmetrisch');

  // Original-Matrix darf durch das Spiegeln NICHT veraendert worden sein
  CheckEquals(30, M[0, 1], 1E-9, 'ToSymMatrix: Original-Matrix bleibt unveraendert [0,1]');
  CheckEquals(20, M[1, 0], 1E-9, 'ToSymMatrix: Original-Matrix bleibt unveraendert [1,0]');
end;

procedure TTestMatrix.Test_MultiElementweise;
var
  A, B, R: TMatrix;
begin
  A := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  B := TMatrix.Create(2, 2, MakeArr([10, 10, 10, 10]));

  R := A.MultiElementweise(B);

  CheckEquals(10, R[0, 0], 1E-9, 'MultiElementweise: [0,0]');
  CheckEquals(20, R[1, 0], 1E-9, 'MultiElementweise: [1,0]');
  CheckEquals(30, R[0, 1], 1E-9, 'MultiElementweise: [0,1]');
  CheckEquals(40, R[1, 1], 1E-9, 'MultiElementweise: [1,1]');
end;

procedure TTestMatrix.Test_SetRowValueAndArray;
var
  M: TMatrix;
begin
  M := TMatrix.Create(3, 2, MakeArr([1, 2, 3, 4, 5, 6]));

  M.SetRow(0, 7); // ganze Zeile 0 auf konstanten Wert setzen
  CheckEquals(7, M[0, 0], 1E-9, 'SetRow(Double): [0,0]');
  CheckEquals(7, M[2, 0], 1E-9, 'SetRow(Double): [2,0]');
  CheckEquals(4, M[0, 1], 1E-9, 'SetRow(Double): Zeile 1 unveraendert');

  M.SetRowArray(1, MakeArr([8, 9, 10]));
  CheckEquals(8, M[0, 1], 1E-9, 'SetRowArray: [0,1]');
  CheckEquals(9, M[1, 1], 1E-9, 'SetRowArray: [1,1]');
  CheckEquals(10, M[2, 1], 1E-9, 'SetRowArray: [2,1]');
end;

procedure TTestMatrix.Test_SetColValueAndArray;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 3, MakeArr([1, 2, 3, 4, 5, 6]));

  M.SetCol(0, 7); // ganze Spalte 0 auf konstanten Wert setzen
  CheckEquals(7, M[0, 0], 1E-9, 'SetCol(Double): [0,0]');
  CheckEquals(7, M[0, 2], 1E-9, 'SetCol(Double): [0,2]');
  CheckEquals(2, M[1, 0], 1E-9, 'SetCol(Double): Spalte 1 unveraendert');

  M.SetCol(1, MakeArr([11, 12, 13]));
  CheckEquals(11, M[1, 0], 1E-9, 'SetColArray: [1,0]');
  CheckEquals(12, M[1, 1], 1E-9, 'SetColArray: [1,1]');
  CheckEquals(13, M[1, 2], 1E-9, 'SetColArray: [1,2]');
end;

procedure TTestMatrix.Test_ItemPosProperty;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));

  CheckEquals(4, M.ItemPos[Point(1, 1)], 1E-9, 'ItemPos: lesen');

  M.ItemPos[Point(0, 1)] := 99;
  CheckEquals(99, M[0, 1], 1E-9, 'ItemPos: schreiben');
end;

procedure TTestMatrix.Test_RowProperty;
var
  M: TMatrix;
  R: TMatrixArray;
begin
  M := TMatrix.Create(3, 2, MakeArr([1, 2, 3, 4, 5, 6]));

  R := M.Row[1];
  CheckEquals(3, Length(R), 'Row-Property: Laenge');
  CheckEquals(4, R[0], 1E-9, 'Row-Property: [0]');
  CheckEquals(5, R[1], 1E-9, 'Row-Property: [1]');
  CheckEquals(6, R[2], 1E-9, 'Row-Property: [2]');
end;

procedure TTestMatrix.Test_ClearAndAssign;
var
  M, N: TMatrix;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  M.Clear(5);
  CheckEquals(5, M[0, 0], 1E-9, 'Clear: [0,0]');
  CheckEquals(5, M[1, 1], 1E-9, 'Clear: [1,1]');

  N := TMatrix.Create(2, 2, MakeArr([9, 8, 7, 6]));
  M.Assign(N);
  CheckEquals(9, M[0, 0], 1E-9, 'Assign: [0,0]');
  CheckEquals(6, M[1, 1], 1E-9, 'Assign: [1,1]');
end;

procedure TTestMatrix.Test_CreateVariants;
var
  M1: TMatrix;
  M2: TMatrix;
begin
  // class function Create (parameterloser Konstruktor)
  // Hinweis: TDoubleMatrix.Create ohne Parameter liefert laut Testlauf
  // tatsaechlich eine 1x1-Matrix, keine 0x0-Matrix.
  M1 := TMatrix.Create;
  CheckEquals(1, M1.Width, 'Create() ohne Parameter: Width = 1');

  // Create(C: Integer) - quadratische Matrix per Kantenlaenge
  M2 := TMatrix.Create(3);
  CheckEquals(3, M2.Width, 'Create(C): Width');
  CheckEquals(3, M2.Height, 'Create(C): Height');
end;

procedure TTestMatrix.Test_MakeSquareMatrixfromArray;
var
  M: TMatrix;
  ExceptionRaised: Boolean;
begin
  M := MakeSquareMatrixfromArray(MakeArr([1, 2, 3, 4, 5, 6, 7, 8, 9]));
  CheckEquals(3, M.Width, 'MakeSquareMatrixfromArray: Width');
  CheckEquals(3, M.Height, 'MakeSquareMatrixfromArray: Height');
  CheckEquals(5, M[1, 1], 1E-9, 'MakeSquareMatrixfromArray: [1,1]');

  ExceptionRaised := False;
  try
    MakeSquareMatrixfromArray(MakeArr([1, 2, 3])); // Laenge 3 ist nicht quadratisch
  except
    on E: Exception do
      ExceptionRaised := True;
  end;
  CheckTrue(ExceptionRaised,
    'MakeSquareMatrixfromArray sollte bei nicht-quadratischer Laenge eine Exception werfen');
end;

procedure TTestMatrix.Test_MatrixToString;
var
  M: TMatrix;
  S: string;
begin
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  S := MatrixToString(M); // implizite Konvertierung TMatrix -> IMatrix
  CheckTrue(S <> '', 'MatrixToString liefert nicht-leeren String');
end;

procedure TTestMatrix.Test_MultiplyWithIMatrix;
var
  A, BSource, R: TMatrix;
  B: IMatrix;
begin
  A       := TMatrix.CreateEye(2);
  BSource := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  B       := BSource; // nutzt class operator Implicit(const M: TMatrix): IMatrix

  R := A * B; // class operator Multiply(const M1: TMatrix; M2: IMatrix)
  CheckEquals(2, R[1, 0], 1E-9, 'Multiply mit IMatrix: [1,0]');
  CheckEquals(4, R[1, 1], 1E-9, 'Multiply mit IMatrix: [1,1]');
end;

procedure TTestMatrix.Test_SolveWithTArrayDouble;
var
  M: TMatrix;
  B, X: TArray<Double>;
  IsSingular: Boolean;
begin
  // 2x + y = 5; x + 3y = 10  ->  x=1, y=3
  M := TMatrix.Create(2, 2);
  M[0, 0] := 2; M[1, 0] := 1;
  M[0, 1] := 1; M[1, 1] := 3;

  B := MakeTArr([5, 10]); // echte TArray<Double>-Variable, kein TMatrixArray

  X := M.Solve(B, IsSingular); // function Solve(M: TArray<Double>; ...): TArray<Double>
  CheckFalse(IsSingular, 'Solve(TArray<Double>): nicht singulaer');
  CheckEquals(2, Length(X), 'Solve(TArray<Double>): Ergebnislaenge');
  CheckEquals(1, X[0], 1E-6, 'Solve(TArray<Double>): x');
  CheckEquals(3, X[1], 1E-6, 'Solve(TArray<Double>): y');
end;

procedure TTestMatrix.Test_MultiplyWithTArrayDouble;
var
  M: TMatrix;
  V: TArray<Double>;
  R: TMatrix;
begin
  M := TMatrix.CreateEye(2);
  V := MakeTArr([7, 9]); // echte TArray<Double>-Variable

  R := M * V; // class operator Multiply(const M1: TMatrix; M2: TArray<Double>)
  CheckEquals(2, R.Height, 'Multiply(TArray<Double>): Ergebnis ist Spaltenvektor (Height)');
  CheckEquals(1, R.Width, 'Multiply(TArray<Double>): Ergebnis ist Spaltenvektor (Width)');
  CheckEquals(7, R[0, 0], 1E-9, 'Multiply(TArray<Double>): [0,0]');
  CheckEquals(9, R[0, 1], 1E-9, 'Multiply(TArray<Double>): [0,1]');
end;

procedure TTestMatrix.Test_ImplicitToTArrayDouble;
var
  M: TMatrix;
  A: TArray<Double>;
begin
  M := TMatrix.Create(1, 3, MakeArr([1, 2, 3]));

  A := M; // class operator Implicit(const M: TMatrix): TArray<Double>
  CheckEquals(3, Length(A), 'Implicit -> TArray<Double>: Laenge');
  CheckEquals(1, A[0], 1E-9, 'Implicit -> TArray<Double>: [0]');
  CheckEquals(2, A[1], 1E-9, 'Implicit -> TArray<Double>: [1]');
  CheckEquals(3, A[2], 1E-9, 'Implicit -> TArray<Double>: [2]');
end;

// --------------------------------------------------------------------------
// ergaenzte Tests fuer bisher nicht abgedeckte Methoden/Overloads
// --------------------------------------------------------------------------

procedure TTestMatrix.Test_SolveMM;
var
  A, B, X: TMatrix;
  IsSingular: Boolean;
begin
  // 2x + y = 5; x + 3y = 10  ->  x=1, y=3 ; SolveMM liefert das Ergebnis als TMatrix
  A       := TMatrix.Create(2, 2);
  A[0, 0] := 2; A[1, 0] := 1;
  A[0, 1] := 1; A[1, 1] := 3;
  B       := TMatrix.CreateVector(MakeArr([5, 10]));

  X := A.SolveMM(B, IsSingular);
  CheckFalse(IsSingular, 'SolveMM: nicht singulaer');
  CheckEquals(1, X.Width, 'SolveMM: Ergebnisbreite (Spaltenvektor)');
  CheckEquals(2, X.Height, 'SolveMM: Ergebnishoehe');
  CheckEquals(1, X[0, 0], 1E-6, 'SolveMM: x');
  CheckEquals(3, X[0, 1], 1E-6, 'SolveMM: y');
end;

procedure TTestMatrix.Test_SolveWithMatrixRHS;
var
  A, B: TMatrix;
  X: TMatrixArray;
  IsSingular: Boolean;
begin
  // deckt die Overload Solve(M: TMatrix; ...) ab (rechte Seite als TMatrix)
  A       := TMatrix.Create(2, 2);
  A[0, 0] := 2; A[1, 0] := 1;
  A[0, 1] := 1; A[1, 1] := 3;
  B       := TMatrix.CreateVector(MakeArr([5, 10]));

  X := A.Solve(B, IsSingular);
  CheckFalse(IsSingular, 'Solve(TMatrix): nicht singulaer');
  CheckEquals(2, Length(X), 'Solve(TMatrix): Ergebnislaenge');
  CheckEquals(1, X[0], 1E-6, 'Solve(TMatrix): x');
  CheckEquals(3, X[1], 1E-6, 'Solve(TMatrix): y');
end;

procedure TTestMatrix.Test_CreateXY_TArrayDouble;
var
  M: TMatrix;
  T: TArray<Double>;
begin
  // Overload Create(X, Y: Integer; M: TArray<Double>)
  T := MakeTArr([1, 2, 3, 4, 5, 6]);
  M := TMatrix.Create(3, 2, T); // Width=3, Height=2, zeilenweise befuellt
  CheckEquals(3, M.Width, 'Create(X,Y,TArray<Double>): Width');
  CheckEquals(2, M.Height, 'Create(X,Y,TArray<Double>): Height');
  CheckEquals(1, M[0, 0], 1E-9, 'Create(X,Y,TArray<Double>): [0,0]');
  CheckEquals(3, M[2, 0], 1E-9, 'Create(X,Y,TArray<Double>): [2,0]');
  CheckEquals(6, M[2, 1], 1E-9, 'Create(X,Y,TArray<Double>): [2,1]');
end;

procedure TTestMatrix.Test_CreateSquare_TArrayDouble;
var
  M: TMatrix;
  T: TArray<Double>;
begin
  // Overload CreateSquare(M: TArray<Double>)
  T := MakeTArr([1, 2, 3, 4]);
  M := TMatrix.CreateSquare(T);
  CheckEquals(2, M.Width, 'CreateSquare(TArray<Double>): Width');
  CheckEquals(2, M.Height, 'CreateSquare(TArray<Double>): Height');
  CheckEquals(1, M[0, 0], 1E-9, 'CreateSquare(TArray<Double>): [0,0]');
  CheckEquals(4, M[1, 1], 1E-9, 'CreateSquare(TArray<Double>): [1,1]');
end;

procedure TTestMatrix.Test_CreateVectorVariants;
var
  V1, V2: TMatrix;
begin
  // beide CreateVector-Overloads liefern einen Spaltenvektor (Width=1)
  V1 := TMatrix.CreateVector(MakeArr([1, 2, 3])); // TMatrixArray
  CheckEquals(1, V1.Width, 'CreateVector(TMatrixArray): Width=1');
  CheckEquals(3, V1.Height, 'CreateVector(TMatrixArray): Height=3');
  CheckEquals(2, V1[0, 1], 1E-9, 'CreateVector(TMatrixArray): [0,1]');

  V2 := TMatrix.CreateVector(MakeTArr([4, 5, 6])); // TArray<Double>
  CheckEquals(1, V2.Width, 'CreateVector(TArray<Double>): Width=1');
  CheckEquals(3, V2.Height, 'CreateVector(TArray<Double>): Height=3');
  CheckEquals(6, V2[0, 2], 1E-9, 'CreateVector(TArray<Double>): [0,2]');
end;

procedure TTestMatrix.Test_SetRowArrayOverloads;
var
  M: TMatrix;
begin
  M := TMatrix.Create(3, 2, MakeArr([1, 2, 3, 4, 5, 6]));

  M.SetRow(0, MakeArr([7, 8, 9])); // SetRow(Row; TMatrixArray)
  CheckEquals(7, M[0, 0], 1E-9, 'SetRow(TMatrixArray): [0,0]');
  CheckEquals(8, M[1, 0], 1E-9, 'SetRow(TMatrixArray): [1,0]');
  CheckEquals(9, M[2, 0], 1E-9, 'SetRow(TMatrixArray): [2,0]');

  M.SetRow(1, MakeTArr([10, 11, 12])); // SetRow(Row; TArray<Double>)
  CheckEquals(10, M[0, 1], 1E-9, 'SetRow(TArray<Double>): [0,1]');
  CheckEquals(11, M[1, 1], 1E-9, 'SetRow(TArray<Double>): [1,1]');
  CheckEquals(12, M[2, 1], 1E-9, 'SetRow(TArray<Double>): [2,1]');
end;

procedure TTestMatrix.Test_SetCol_TArrayDouble;
var
  M: TMatrix;
begin
  M := TMatrix.Create(2, 3, MakeArr([1, 2, 3, 4, 5, 6]));

  M.SetCol(1, MakeTArr([11, 12, 13])); // SetCol(Col; TArray<Double>)
  CheckEquals(11, M[1, 0], 1E-9, 'SetCol(TArray<Double>): [1,0]');
  CheckEquals(12, M[1, 1], 1E-9, 'SetCol(TArray<Double>): [1,1]');
  CheckEquals(13, M[1, 2], 1E-9, 'SetCol(TArray<Double>): [1,2]');
  CheckEquals(1, M[0, 0], 1E-9, 'SetCol(TArray<Double>): Spalte 0 unveraendert [0,0]');
end;

procedure TTestMatrix.Test_ScalarMultiplyLeft;
var
  M, R: TMatrix;
begin
  // class operator Multiply(const F: Double; const M: TMatrix) (Skalar links)
  M := TMatrix.Create(2, 2, MakeArr([1, 2, 3, 4]));
  R := 3.0 * M;
  CheckEquals(3, R[0, 0], 1E-9, 'Skalar*Matrix: [0,0]');
  CheckEquals(6, R[1, 0], 1E-9, 'Skalar*Matrix: [1,0]');
  CheckEquals(12, R[1, 1], 1E-9, 'Skalar*Matrix: [1,1]');
end;

procedure TTestMatrix.Test_MultiplyWithTMatrixArray;
var
  M, R: TMatrix;
  V: TMatrixArray;
begin
  // class operator Multiply(const M1: TMatrix; M2: TMatrixArray) -> Spaltenvektor
  M := TMatrix.CreateEye(2);
  V := MakeArr([7, 9]);

  R := M * V;
  CheckEquals(1, R.Width, 'Multiply(TMatrixArray): Width');
  CheckEquals(2, R.Height, 'Multiply(TMatrixArray): Height');
  CheckEquals(7, R[0, 0], 1E-9, 'Multiply(TMatrixArray): [0,0]');
  CheckEquals(9, R[0, 1], 1E-9, 'Multiply(TMatrixArray): [0,1]');
end;

procedure TTestMatrix.Test_ImplicitToTMatrixArray;
var
  M: TMatrix;
  A: TMatrixArray;
begin
  // class operator Implicit(const M: TMatrix): TMatrixArray (Zieltyp waehlt Overload)
  M := TMatrix.Create(1, 3, MakeArr([1, 2, 3]));

  A := M;
  CheckEquals(3, Length(A), 'Implicit -> TMatrixArray: Laenge');
  CheckEquals(1, A[0], 1E-9, 'Implicit -> TMatrixArray: [0]');
  CheckEquals(2, A[1], 1E-9, 'Implicit -> TMatrixArray: [1]');
  CheckEquals(3, A[2], 1E-9, 'Implicit -> TMatrixArray: [2]');
end;

procedure TTestMatrix.Test_SubMatrixClamped;
var
  M, S: TMatrix;
begin
  // W/H groesser als verfuegbar -> SubMatrix begrenzt auf den Rand
  M := TMatrix.Create(3, 3, MakeArr([1, 2, 3, 4, 5, 6, 7, 8, 9]));
  S := M.SubMatrix(Point(1, 1), 10, 10);

  CheckEquals(2, S.Width, 'SubMatrix clamp: Width auf 2 begrenzt');
  CheckEquals(2, S.Height, 'SubMatrix clamp: Height auf 2 begrenzt');
  CheckEquals(5, S[0, 0], 1E-9, 'SubMatrix clamp: [0,0]');
  CheckEquals(9, S[1, 1], 1E-9, 'SubMatrix clamp: [1,1]');
end;

initialization

TDUnitX.RegisterTestFixture(TTestMatrix);

end.
