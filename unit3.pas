unit unit3;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs,
  StdCtrls, ExtCtrls, ExtDlgs, Math, LCLIntf;

type
  { TForm1 }
  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    EditRadius: TEdit;
    EditAngle: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Image1: TImage;
    SavePictureDialog1: TSavePictureDialog;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private

  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

function Sgn(x: Double): Integer;
begin
  if x > 0 then Result := 1
  else if x < 0 then Result := -1
  else Result := 0;
end;

procedure cda(x1, y1, x2, y2: Double; canvas: TCanvas);
var
  i: Integer;
  l, dx, dy, x, y: Double;
begin
  if (Abs(x1 - x2) < 1e-9) and (Abs(y1 - y2) < 1e-9) then
  begin
    canvas.Pixels[Floor(x1), Floor(y1)] := canvas.Pen.Color;
    Exit;
  end;

  if Abs(x2 - x1) >= Abs(y2 - y1) then
    l := Abs(x2 - x1)
  else
    l := Abs(y2 - y1);

  dx := (x2 - x1) / l;
  dy := (y2 - y1) / l;

  x := x1 + 0.5 * Sgn(dx);
  y := y1 + 0.5 * Sgn(dy);

  for i := 1 to Round(l) + 1 do
  begin
    canvas.Pixels[Floor(x), Floor(y)] := canvas.Pen.Color;
    x := x + dx;
    y := y + dy;
  end;
end;

procedure brezf(x1, y1, x2, y2: Double; canvas: TCanvas);
var
  i, sx, sy, flag: Integer;
  e, dx, dy, x, y, t: Double;
begin
  if (Abs(x1 - x2) < 1e-9) and (Abs(y1 - y2) < 1e-9) then
  begin
    canvas.Pixels[Floor(x1), Floor(y1)] := canvas.Pen.Color;
    Exit;
  end;

  sx := Sgn(x2 - x1);
  sy := Sgn(y2 - y1);
  dx := Abs(x2 - x1);
  dy := Abs(y2 - y1);
  x := x1;
  y := y1;
  flag := 0;

  if dy > dx then
  begin
    t := dx;
    dx := dy;
    dy := t;
    flag := 1;
  end;

  e := dy / dx - 0.5;

  for i := 0 to Round(dx) do
  begin
    canvas.Pixels[Floor(x), Floor(y)] := canvas.Pen.Color;

    if e >= 0 then
    begin
      if flag = 1 then x := x + sx
      else y := y + sy;
      e := e - 1;
    end;

    if flag = 1 then y := y + sy
    else x := x + sx;

    e := e + dy / dx;
  end;
end;

procedure brezi(x1, y1, x2, y2: Integer; canvas: TCanvas);
var
  i, t, sx, sy, flag, dx, dy, x, y, e: Integer;
begin
  if (x1 = x2) and (y1 = y2) then
  begin
    canvas.Pixels[x1, y1] := canvas.Pen.Color;
    Exit;
  end;

  sx := Sgn(x2 - x1);
  sy := Sgn(y2 - y1);
  dx := Abs(x2 - x1);
  dy := Abs(y2 - y1);
  x := x1;
  y := y1;
  flag := 0;

  if dy > dx then
  begin
    t := dx;
    dx := dy;
    dy := t;
    flag := 1;
  end;

  e := 2 * dy - dx;

  for i := 0 to dx do
  begin
    canvas.Pixels[x, y] := canvas.Pen.Color;

    if e >= 0 then
    begin
      if flag = 1 then x := x + sx
      else y := y + sy;
      e := e - 2 * dx;
    end;

    if flag = 1 then y := y + sy
    else x := x + sx;

    e := e + 2 * dy;
  end;
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin

end;

procedure TForm1.Button1Click(Sender: TObject);
var
  R, cx, cy, i: Integer;
  a0, stepA, a: Double;
  vx, vy: array[0..4] of Double;
begin
  if (not Assigned(EditRadius)) or (not Assigned(EditAngle)) then
  begin
    Exit;
  end;

  R := StrToInt(EditRadius.Text);
  a0 := DegToRad(StrToFloat(EditAngle.Text));

  with Image1.Picture.Bitmap do
  begin
    Clear;
    PixelFormat := pf24bit;
    Width := 2 * R + 20;
    Height := 2 * R + 20;

    Canvas.Brush.Color := clWhite;
    Canvas.Brush.Style := bsSolid;
    Canvas.FillRect(0, 0, Width, Height);

    cx := Width div 2;
    cy := Height div 2;
    stepA := 2 * Pi / 5;

    for i := 0 to 4 do
    begin
      a := a0 + i * stepA;
      vx[i] := cx + R * Cos(a);
      vy[i] := cy - R * Sin(a);
    end;

    Canvas.Pen.Color := RGBToColor(0, 0, 255);
    for i := 0 to 4 do
      cda(vx[i], vy[i], vx[(i + 2) mod 5], vy[(i + 2) mod 5], Canvas);

    Canvas.Pen.Color := RGBToColor(255, 0, 0);
    for i := 0 to 4 do
      brezf(vx[i], vy[i], vx[(i + 2) mod 5], vy[(i + 2) mod 5], Canvas);

    Canvas.Pen.Color := RGBToColor(0, 160, 0);
    for i := 0 to 4 do
      brezi(Round(vx[i]), Round(vy[i]),
            Round(vx[(i + 2) mod 5]), Round(vy[(i + 2) mod 5]), Canvas);

    Canvas.Pen.Color := RGBToColor(128, 0, 128);
    for i := 0 to 4 do
      Canvas.Line(Round(vx[i]), Round(vy[i]),
                  Round(vx[(i + 2) mod 5]), Round(vy[(i + 2) mod 5]));
  end;
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  if SavePictureDialog1.Execute then
    Image1.Picture.SaveToFile(SavePictureDialog1.FileName);
end;

end.

