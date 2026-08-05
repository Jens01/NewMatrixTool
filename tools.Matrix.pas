unit tools.Matrix;

interface

uses
  System.SysUtils, System.Types, System.Math, System.Generics.Collections, Matrix;

type
  TMatrixArray = TDoubleDynArray;
  TMatrixTArray = TArray<Double>;

type
  EBaseMatrixException = class(Exception);
  ELinEQSingularException = class(EBaseMatrixException);

  TMatrix = record
  strict private
    FMatrix: IMatrix;
    function GetItem(X, Y: Integer): Double;
    procedure SetItem(X, Y: Integer; const Value: Double);
    function GetHeight: Integer;
    function GetWidth: Integer;
    procedure SetWidth(const Value: Integer);
    function GetRow(Indx: Integer): TMatrixArray;
    function GetItemPos(P: TPoint): Double;
    procedure SetItemPos(P: TPoint; const Value: Double);
    function GetDeterminant: Double;
  public
    class function Create: TMatrix; overload; static;
    constructor Create(C: Integer); overload;
    constructor CreateSquare(M: TMatrixArray); overload;
    constructor CreateSquare(M: TMatrixTArray); overload;
    constructor CreateEye(C: Integer);
    constructor Create(X, Y: Integer); overload;
    constructor Create(X, Y: Integer; M: TMatrixArray); overload;
    constructor Create(X, Y: Integer; M: TMatrixTArray); overload;
    constructor CreateVector(M: TMatrixArray); overload;
    constructor CreateVector(M: TMatrixTArray); overload;
    constructor Create(M: IMatrix); overload;
    procedure Clear(const Value: Double = 0);
    procedure Assign(M: IMatrix);

    function Transpose: TMatrix;
    function SubMatrix(Pos: TPoint; W, H: Integer): TMatrix;
    function Solve(M: TMatrix; var IsSingular: Boolean): TMatrixArray; overload;
    function Solve(M: TMatrixArray; var IsSingular: Boolean): TMatrixArray; overload;
    function Solve(M: TMatrixTArray; var IsSingular: Boolean): TMatrixTArray; overload;
    function SolveMM(M: TMatrix; var IsSingular: Boolean): TMatrix;
    function AddAtPos(M: TMatrix; Pos: TPoint): TMatrix;
    function SubAtPos(M: TMatrix; Pos: TPoint): TMatrix;
    function MultiElementweise(M: TMatrix): TMatrix;
    function ToSymMatrix: TMatrix;
    function IsSymmetric(eps: Double = 0): Boolean;

    procedure AddCol(const Value: Double = 0);
    procedure AddRow(const Value: Double = 0);
    procedure AddColRow(const Value: Double = 0);
    procedure InsertCol(Col: Integer; const Value: Double = 0); overload;
    procedure InsertCol(Cols: array of Integer; const Value: Double = 0); overload;
    procedure InsertRow(Row: Integer; const Value: Double = 0); overload;
    procedure InsertRow(Rows: array of Integer; const Value: Double = 0); overload;
    procedure DeleteCol(Col: Integer);
    procedure DeleteRow(Row: Integer);
    procedure SetRow(Row: Integer; const Value: Double); overload;
    procedure SetRow(Row: Integer; const Value: TMatrixArray); overload;
    procedure SetRow(Row: Integer; const Value: TMatrixTArray); overload;
    procedure SetRowArray(Row: Integer; const Value: TMatrixArray);
    procedure SetCol(Col: Integer; const Value: Double); overload;
    procedure SetCol(Col: Integer; const Value: TMatrixArray); overload;
    procedure SetCol(Col: Integer; const Value: TMatrixTArray); overload;

    function ToArray: TMatrixArray;
    function ToString(Kommata: Integer = 0): string;

    property Item[X, Y: Integer]: Double read GetItem write SetItem; default;
    property ItemPos[P: TPoint]: Double read GetItemPos write SetItemPos;
    property Width: Integer read GetWidth write SetWidth;
    property Height: Integer read GetHeight;
    property Row[Indx: Integer]: TMatrixArray read GetRow;

    property Determinant: Double read GetDeterminant;
  public
    class operator Add(const M1, M2: TMatrix): TMatrix; inline;
    class operator Multiply(const M1, M2: TMatrix): TMatrix; inline;
    class operator Multiply(const M1: TMatrix; M2: IMatrix): TMatrix; inline;
    class operator Multiply(const M1: TMatrix; M2: TMatrixArray): TMatrix; inline;
    class operator Multiply(const M1: TMatrix; M2: TMatrixTArray): TMatrix; inline;
    class operator Multiply(const M: TMatrix; const F: Double): TMatrix; inline;
    class operator Multiply(const F: Double; const M: TMatrix): TMatrix; inline;
    class operator Divide(const M: TMatrix; const F: Double): TMatrix; inline;
    class operator Negative(const M: TMatrix): TMatrix; inline;
    class operator Implicit(const M: TMatrixArray): TMatrix; inline;
    class operator Implicit(const M: TMatrix): IMatrix; inline;
    class operator Implicit(const M: TMatrix): TMatrixArray; inline;
    class operator Implicit(const M: TMatrix): TMatrixTArray;  inline;
  end;

function MatrixToString(Matrix: IMatrix; Kommata: Integer = 0): string;
function MakeSquareMatrixfromArray(AArray: TMatrixArray): TMatrix;

implementation

function MatrixToString(Matrix: IMatrix; Kommata: Integer = 0): string;
var
  x, y: Integer;
  sb: TStringBuilder;
begin
  sb := TStringBuilder.Create;
  try
    sb.Append('[');
    for y := 0 to Matrix.Height - 1 do
    begin
      sb.Append('[');
      for x := 0 to Matrix.Width - 1 do
      begin
        sb.Append(RoundTo(Matrix[x, y], -Kommata).ToString).Append(',');
      end;
      sb.Remove(sb.Length - 1, 1);
      sb.Append(']');
      sb.Append(',');
    end;
    sb.Remove(sb.Length - 1, 1);
    sb.Append(']');
    Result := sb.ToString;
  finally
    sb.Free;
  end;
end;

function MakeSquareMatrixfromArray(AArray: TMatrixArray): TMatrix;
var
  c: Double;
begin
  c := Sqrt(Length(AArray));
  if IsZero(Frac(c)) then
    Result := TMatrix.Create(Round(c), Round(c), AArray)
  else
    raise Exception.Create('Fehler: MakeQuadMatrixfromArray = nicht quadratisch');
end;

{ TMatrix }

class function TMatrix.Create: TMatrix;
begin
  Result.FMatrix := TDoubleMatrix.Create;
end;

constructor TMatrix.Create(C: Integer);
begin
  FMatrix := TDoubleMatrix.Create(C, C);
end;

constructor TMatrix.Create(X, Y: Integer);
begin
  FMatrix := TDoubleMatrix.Create(X, Y);
end;

constructor TMatrix.Create(X, Y: Integer; M: TMatrixArray);
begin
  FMatrix := TDoubleMatrix.Create(M, X, Y);
end;

constructor TMatrix.Create(X, Y: Integer; M: TMatrixTArray);
begin
  FMatrix := TDoubleMatrix.Create(TDoubleDynArray(M), X, Y);
end;

constructor TMatrix.CreateVector(M: TMatrixArray);
begin
  FMatrix := TDoubleMatrix.Create(M, 1, Length(M));
end;

constructor TMatrix.Create(M: IMatrix);
begin
  FMatrix := M;
end;

constructor TMatrix.CreateEye(C: Integer);
begin
  FMatrix := TDoubleMatrix.CreateEye(C);
end;

constructor TMatrix.CreateSquare(M: TMatrixTArray);
begin
  FMatrix := TMatrix.CreateSquare(TDoubleDynArray(M));
end;

constructor TMatrix.CreateSquare(M: TMatrixArray);
var
  c: Integer;
  d: Double;
begin
  d := Sqrt(Length(M));
  if IsZero(Frac(d)) then
  begin
    c := Round(d);
    Create(c, c, M);
  end
  else
    raise Exception.Create('Fehler: not a SquareMatrix');
end;

constructor TMatrix.CreateVector(M: TMatrixTArray);
begin
  CreateVector(TMatrixArray(M));
end;

function TMatrix.AddAtPos(M: TMatrix; Pos: TPoint): TMatrix;
var
  c, r: Integer;
  c1, r1: Integer;
  FW, FH: Integer;
begin
  Result := TMatrix.Create(FMatrix.Clone);
  FW := M.Width;
  FH := M.Height;

  c1    := 0;
  for c := Pos.X to Pos.X + FW - 1 do
  begin
    r1    := 0;
    for r := Pos.Y to Pos.Y + FH - 1 do
    begin
      Result[c, r] := Result[c, r] + M[c1, r1];
      Inc(r1);
    end;
    Inc(c1);
  end;
end;

function TMatrix.SubAtPos(M: TMatrix; Pos: TPoint): TMatrix;
var
  c, r: Integer;
  c1, r1: Integer;
  FW, FH: Integer;
begin
  Result := TMatrix.Create(FMatrix.Clone);
  FW := M.Width;
  FH := M.Height;

  c1    := 0;
  for c := Pos.X to Pos.X + FW - 1 do
  begin
    r1    := 0;
    for r := Pos.Y to Pos.Y + FH - 1 do
    begin
      Result[c, r] := Result[c, r] - M[c1, r1];
      Inc(r1);
    end;
    Inc(c1);
  end;
end;

procedure TMatrix.AddCol(const Value: Double);
var
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width + 1, M.Height, Value);
    FMatrix.AssignSubMatrix(M);
  finally
    M := nil;
  end;
end;

procedure TMatrix.AddColRow(const Value: Double);
var
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width + 1, M.Height + 1, Value);
    FMatrix.AssignSubMatrix(M);
  finally
    M := nil;
  end;
end;

procedure TMatrix.AddRow(const Value: Double);
var
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width, M.Height + 1, Value);
    FMatrix.AssignSubMatrix(M);
  finally
    M := nil;
  end;
end;

procedure TMatrix.Assign(M: IMatrix);
begin
  FMatrix.Assign(M);
end;

procedure TMatrix.Clear(const Value: Double = 0);
begin
  FMatrix.SetValue(Value);
end;

function TMatrix.GetWidth: Integer;
begin
  Result := FMatrix.Width;
end;

class operator TMatrix.Implicit(const M: TMatrixArray): TMatrix;
begin
  Result := TMatrix.CreateVector(M);
end;

class operator TMatrix.Implicit(const M: TMatrix): IMatrix;
begin
  Result := M.FMatrix;
end;

procedure TMatrix.DeleteCol(Col: Integer);
var
  c, r: Integer;
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width - 1, M.Height);

    for c             := 0 to Col - 1 do
      for r           := 0 to FMatrix.Height - 1 do
        FMatrix[c, r] := M[c, r];

    for c             := Col to FMatrix.Width - 1 do
      for r           := 0 to FMatrix.Height - 1 do
        FMatrix[c, r] := M[c + 1, r];
  finally
    M := nil;
  end;
end;

procedure TMatrix.DeleteRow(Row: Integer);
var
  c, r: Integer;
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width, M.Height - 1);

    for c             := 0 to FMatrix.Width - 1 do
      for r           := 0 to Row - 1 do
        FMatrix[c, r] := M[c, r];

    for c             := 0 to FMatrix.Width - 1 do
      for r           := Row to FMatrix.Height - 1 do
        FMatrix[c, r] := M[c, r + 1];
  finally
    M := nil;
  end;
end;

procedure TMatrix.InsertCol(Col: Integer; const Value: Double);
var
  c, r: Integer;
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width + 1, M.Height);

    for c             := 0 to Col - 1 do
      for r           := 0 to FMatrix.Height - 1 do
        FMatrix[c, r] := M[c, r];

    for c := FMatrix.Width - 1 downto Col do
      if c > 0 then
        for r           := 0 to FMatrix.Height - 1 do
          FMatrix[c, r] := M[c - 1, r];

    SetCol(Col, Value);
  finally
    M := nil;
  end;
end;

procedure TMatrix.InsertCol(Cols: array of Integer; const Value: Double);
var
  L: TList<Integer>;
  c: Integer;
begin
  L := TList<Integer>.Create;
  try
    L.AddRange(Cols);
    L.Sort;
    L.Reverse;
    for c in L do
      InsertCol(c, Value);
  finally
    L.Free
  end;
end;

procedure TMatrix.InsertRow(Rows: array of Integer; const Value: Double);
var
  L: TList<Integer>;
  r: Integer;
begin
  L := TList<Integer>.Create;
  try
    L.AddRange(Rows);
    L.Sort;
    L.Reverse;
    for r in L do
      InsertRow(r, Value);
  finally
    L.Free
  end;
end;

function TMatrix.IsSymmetric(eps: Double = 0): Boolean;
// https://de.wikipedia.org/wiki/Symmetrische_Matrix
var
  c, r: Integer;
begin
  if (FMatrix.Width = 0) or (FMatrix.Height = 0) or (FMatrix.Width <> FMatrix.Height) then
    Result := False
  else if (FMatrix.Width = 1) and (FMatrix.Height = 1) then
    Result := True
  else
  begin
    for c   := 0 to FMatrix.Width - 1 do
      for r := 0 to FMatrix.Height - 1 do
        if (c > r) and not SameValue(FMatrix[r, c], FMatrix[c, r], eps) then
          Exit(False);
    Result := True;
  end;
end;

procedure TMatrix.InsertRow(Row: Integer; const Value: Double);
var
  c, r: Integer;
  M: IMatrix;
begin
  M := FMatrix.Clone;
  try
    FMatrix := TDoubleMatrix.Create(M.Width, M.Height + 1);

    for c             := 0 to FMatrix.Width - 1 do
      for r           := 0 to Row - 1 do
        FMatrix[c, r] := M[c, r];

    for c   := 0 to FMatrix.Width - 1 do
      for r := FMatrix.Height - 1 downto Row do
        if r > 0 then
          FMatrix[c, r] := M[c, r - 1];
    SetRow(Row, Value);
  finally
    M := nil;
  end;
end;

function TMatrix.GetDeterminant: Double;
begin
  Result := FMatrix.Determinant;
end;

function TMatrix.GetHeight: Integer;
begin
  Result := FMatrix.height;
end;

function TMatrix.GetItem(X, Y: Integer): Double;
begin
  Result := FMatrix[X, Y];
end;

function TMatrix.GetItemPos(P: TPoint): Double;
begin
  Result := FMatrix[P.X, P.Y];
end;

function TMatrix.GetRow(Indx: Integer): TMatrixArray;
var
  c: Integer;
begin
  SetLength(Result, FMatrix.Width);
  for c       := 0 to FMatrix.Width - 1 do
    Result[c] := FMatrix[c, Indx];
end;

procedure TMatrix.SetRow(Row: Integer; const Value: TMatrixTArray);
begin
  SetRow(Row, TDoubleDynArray(Value));
end;

procedure TMatrix.SetRowArray(Row: Integer; const Value: TMatrixArray);
var
  c: Integer;
begin
  for c             := 0 to FMatrix.Width - 1 do
    FMatrix[c, Row] := Value[c];
end;

procedure TMatrix.SetRow(Row: Integer; const Value: TMatrixArray);
var
  c: Integer;
begin
  for c             := 0 to FMatrix.Width - 1 do
    FMatrix[c, Row] := Value[c];
end;

class operator TMatrix.Add(const M1, M2: TMatrix): TMatrix;
begin
  Result.FMatrix := M1.FMatrix.Add(M2.FMatrix);
end;

class operator TMatrix.Multiply(const M1, M2: TMatrix): TMatrix;
begin
  Result.FMatrix := M1.FMatrix.Mult(M2.FMatrix);
end;

function TMatrix.MultiElementweise(M: TMatrix): TMatrix;
begin
  Result := TMatrix.Create(FMatrix.ElementWiseMult(M));
end;

class operator TMatrix.Multiply(const F: Double; const M: TMatrix): TMatrix;
begin
  Result := M * F;
end;

class operator TMatrix.Negative(const M: TMatrix): TMatrix;
begin
  Result := M * -1;
end;

class operator TMatrix.Multiply(const M: TMatrix; const F: Double): TMatrix;
begin
  Result.FMatrix := TDoubleMatrix.Create;
  Result.FMatrix.Assign(M.FMatrix);
  Result.FMatrix.ScaleInPlace(F);
end;

class operator TMatrix.Multiply(const M1: TMatrix; M2: TMatrixArray): TMatrix;
var
  M: TMatrix;
begin
  M      := TMatrix.CreateVector(M2);
  Result := M1 * M;
end;

class operator TMatrix.Multiply(const M1: TMatrix; M2: TMatrixTArray): TMatrix;
var
  M: TMatrix;
begin
  M      := TMatrix.CreateVector(TMatrixArray(M2));
  Result := M1 * M;
end;

class operator TMatrix.Multiply(const M1: TMatrix; M2: IMatrix): TMatrix;
begin
  Result.FMatrix := M1.FMatrix.Mult(M2);
end;

class operator TMatrix.Divide(const M: TMatrix; const F: Double): TMatrix;
begin
  Result.FMatrix := TDoubleMatrix.Create;
  Result.FMatrix.Assign(M.FMatrix);
  Result.FMatrix.ScaleInPlace(1 / F);
end;

procedure TMatrix.SetWidth(const Value: Integer);
begin
  if FMatrix.Width <> Value then
  begin
    FMatrix.Width := Value;
    Clear;
  end;
end;

function TMatrix.ToSymMatrix: TMatrix;
var
  c, r: Integer;
begin
  Result := TMatrix.Create(Self.FMatrix.Clone);
  for c   := 0 to FMatrix.Width - 1 do
    for r := 0 to FMatrix.Height - 1 do
      if c > r then
        Result[r, c] := FMatrix[c, r];
end;

function TMatrix.SubMatrix(Pos: TPoint; W, H: Integer): TMatrix;
var
  x, y: Integer;
begin
  W      := Min(W, FMatrix.Width - Pos.X);
  H      := Min(H, FMatrix.Height - Pos.Y);
  Result := TMatrix.Create(W, H);

  for x                            := Pos.X to Pos.X + Result.Width - 1 do
    for y                          := Pos.Y to Pos.Y + Result.Height - 1 do
      Result[x - Pos.X, y - Pos.Y] := FMatrix[x, y];
end;

function TMatrix.Solve(M: TMatrix; var IsSingular: Boolean): TMatrixArray;
var
  R: IMatrix;
  x, y, i: Integer;
begin
  R := SolveMM(M, IsSingular);

  if not IsSingular then
  begin
    Setlength(Result, R.Width * R.Height);

    i       := 0;
    for x   := 0 to R.Width - 1 do
      for y := 0 to R.Height - 1 do
      begin
        Result[i] := R[x, y];
        Inc(i);
      end;
  end
  else
    Setlength(Result, 0);
end;

function TMatrix.Solve(M: TMatrixArray; var IsSingular: Boolean): TMatrixArray;
var
  V: TMatrix;
begin
  V      := TMatrix.CreateVector(M);
  Result := Solve(V, IsSingular);
end;

function TMatrix.Solve(M: TMatrixTArray; var IsSingular: Boolean): TMatrixTArray;
begin
  Result := TArray<Double>(Solve(TMatrixArray(M), IsSingular));
end;

function TMatrix.SolveMM(M: TMatrix; var IsSingular: Boolean): TMatrix;
begin
  IsSingular := False;
  try
    Result.FMatrix := FMatrix.SolveLinEQ(M.FMatrix);
  except
    on E: ELinEQSingularException do
      IsSingular := True;
    on Exception do
      raise;
  end;
end;

procedure TMatrix.SetItem(X, Y: Integer; const Value: Double);
begin
  FMatrix[X, Y] := Value;
end;

procedure TMatrix.SetItemPos(P: TPoint; const Value: Double);
begin
  FMatrix[P.X, P.Y] := Value;
end;

procedure TMatrix.SetRow(Row: Integer; const Value: Double);
var
  i: Integer;
begin
  for i             := 0 to FMatrix.Width - 1 do
    FMatrix[i, Row] := Value;
end;

procedure TMatrix.SetCol(Col: Integer; const Value: Double);
var
  i: Integer;
begin
  for i             := 0 to FMatrix.Height - 1 do
    FMatrix[Col, i] := Value;
end;

procedure TMatrix.SetCol(Col: Integer; const Value: TMatrixArray);
var
  r: Integer;
begin
  for r             := 0 to FMatrix.Height - 1 do
    FMatrix[Col, r] := Value[r];
end;

procedure TMatrix.SetCol(Col: Integer; const Value: TMatrixTArray);
begin
  SetCol(Col, TMatrixArray(Value));
end;

function TMatrix.ToArray: TMatrixArray;
var
  x, y, i: Integer;
begin
  SetLength(Result, FMatrix.Width * FMatrix.Height);
  i       := 0;
  for x   := 0 to FMatrix.Width - 1 do
    for y := 0 to FMatrix.Height - 1 do
    begin
      Result[i] := FMatrix[x, y];
      Inc(i);
    end;
end;

function TMatrix.ToString(Kommata: Integer): string;
var
  x, y: Integer;
  sb: TStringBuilder;
begin
  sb := TStringBuilder.Create;
  try
    sb.Append('[');
    for y := 0 to FMatrix.Height - 1 do
    begin
      sb.Append('[');
      for x := 0 to FMatrix.Width - 1 do
      begin
        sb.Append(RoundTo(FMatrix[x, y], -Kommata).ToString).Append(',');
      end;
      sb.Remove(sb.Length - 1, 1);
      sb.Append(']');
      sb.Append(',');
    end;
    sb.Remove(sb.Length - 1, 1);
    sb.Append(']');
    Result := sb.ToString;
  finally
    sb.Free;
  end;
end;

function TMatrix.Transpose: TMatrix;
begin
  Result.FMatrix := FMatrix.Transpose;
end;

class operator TMatrix.Implicit(const M: TMatrix): TMatrixArray;
begin
  Result := M.ToArray;
end;

class operator TMatrix.Implicit(const M: TMatrix): TMatrixTArray;
begin
  Result := TMatrixTArray(M.ToArray);
end;

end.
