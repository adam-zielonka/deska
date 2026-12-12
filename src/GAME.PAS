unit game;
interface

procedure gameLoop;

implementation
uses crt, keys, results, time, levels;

const
  BallInterval = 12;  { hundredths of a second }
  BoardInterval = 4;
  BoardWidth = 11;
var
  boxes: array[1..BoxCols, 1..BoxRows] of word;
  remaining, level, lives, boardX: integer;
  ballX, ballY, dx, dy: integer;
  running, steep, verticalStep: boolean;
  points: LongInt;

procedure drawAt(x, y, color: integer; value: string);
begin
  gotoXY(x, y);
  textColor(color);
  write(value);
end;

procedure renderGameArea;
var i: integer;
begin
  textColor(8);
  gotoXY(1, 1);
  for i := 1 to 80 do write('▄');
  for i := 2 to 23 do begin
    drawAt(1, i, 8, '█');
    drawAt(80, i, 8, '█');
  end;
  gotoXY(1, 24);
  for i := 1 to 80 do write('▀');
end;

procedure renderStatus;
begin
  gotoXY(1, 25); textColor(4); write(' ♥ x ', lives);
  gotoXY(11, 25); textColor(15);
  write('Poziom ', level, '/', LevelCount, '  ', LevelName[level]);
  gotoXY(44, 25);
  if running or (lives = 0) then write('                ')
  else write('Spacja - start');
  gotoXY(61, 25); write(points:19);
end;

procedure renderBox(col, row: integer);
var value: string[3];
begin
  if boxes[col, row] = 0 then value := '   '
  else if odd(col + row) then value := '▒▒▒'
  else value := '▓▓▓';
  drawAt(col * 3 - 1, row + 1, boxes[col, row], value);
end;

procedure dockBall;
begin
  running := false;
  steep := false;
  verticalStep := false;
  ballX := boardX + BoardWidth div 2;
  ballY := 22;
  dx := -1;
  dy := -1;
end;

procedure renderBoard;
begin
  drawAt(boardX, 23, 6, '▀▀▀▀▀▀▀▀▀▀▀');
end;

procedure renderBall;
begin
  drawAt(ballX, ballY, 14, '☺');
end;

procedure moveBoard(direction: integer);
var next: integer;
begin
  next := boardX + direction;
  if (next < 2) or (next + BoardWidth > 80) then exit;
  drawAt(boardX, 23, 0, '           ');
  boardX := next;
  renderBoard;
  if not running then begin
    drawAt(ballX, ballY, 0, ' ');
    dockBall;
    renderBall;
  end;
end;

function hitBox(x, y: integer): boolean;
var col, row: integer;
begin
  hitBox := false;
  if (x < 2) or (x > 79) or (y < 2) or (y > BoxRows + 1) then exit;
  col := (x + 1) div 3;
  row := y - 1;
  if boxes[col, row] = 0 then exit;
  boxes[col, row] := 0;
  dec(remaining);
  inc(points, 10);
  renderBox(col, row);
  hitBox := true;
end;

procedure stepBall;
var x, y: integer;
    blockedX, blockedY: boolean;
begin
  drawAt(ballX, ballY, 0, ' ');
  x := ballX;
  if not verticalStep then inc(x, dx);
  verticalStep := steep and not verticalStep;
  y := ballY + dy;
  blockedX := (x < 2) or (x > 79);
  if blockedX then x := ballX;

  if y = 23 then begin
    if (x < boardX) or (x >= boardX + BoardWidth) then begin
      dec(lives);
      dockBall;
      renderBall;
      exit;
    end;
    inc(points);
    if blockedX then dx := -dx;
    { Edges aim left or right. The centre gives a steeper return. }
    steep := (x >= boardX + 4) and (x < boardX + BoardWidth - 4);
    verticalStep := steep;
    if x < boardX + 4 then dx := -1
    else if x >= boardX + BoardWidth - 4 then dx := 1;
    ballX := x;
    dy := -1;
  end else begin
    blockedY := y < 2;
    if not blockedX then blockedX := hitBox(x, ballY);
    if not blockedY then blockedY := hitBox(ballX, y);
    if not (blockedX or blockedY) then
      blockedY := hitBox(x, y);
    if blockedX then dx := -dx else ballX := x;
    if blockedY then dy := -dy else ballY := y;
  end;
  renderBall;
end;

procedure setupBoxes;
var x, y: integer;
begin
  remaining := 0;
  for y := 1 to BoxRows do
    for x := 1 to BoxCols do begin
      boxes[x, y] := boxColor(level, x, y);
      if boxes[x, y] <> 0 then inc(remaining);
    end;
end;

procedure startRound;
var x, y: integer;
begin
  clrScr;
  renderGameArea;
  for y := 1 to BoxRows do
    for x := 1 to BoxCols do
      if boxes[x, y] <> 0 then renderBox(x, y);
  boardX := 35;
  dockBall;
  renderBoard;
  renderBall;
  renderStatus;
end;

procedure newBest(score: LongInt);
var newName: PlayerName;
    pressed: char;
begin
  textColor(15);
  gotoXY(23, 11); write(' Jesteś najlepszy, podaj swoje imię: ');
  gotoXY(23, 12); write('   Maks. ', MaxNameLength, ' znaków. Enter = OK   ');
  gotoXY(24, 14); write('╔════════════════════════════════╗');
  gotoXY(24, 15); write('║                                ║');
  gotoXY(24, 16); write('╚════════════════════════════════╝');
  gotoXY(25, 15);
  newName := '';
  repeat
    pressed := readKey;
    case pressed of
      #0: readKey; { Discard the second byte of an extended key. }
      #8: if length(newName) > 0 then begin
        dec(newName[0]);
        gotoXY(25 + length(newName), 15);
        write(' ');
        gotoXY(25 + length(newName), 15);
      end;
      ' '..#126, #128..#255: if length(newName) < MaxNameLength then begin
        newName := newName + pressed;
        write(pressed);
      end;
    end;
  until pressed = #13;
  writeBestResult(newName, score);
end;

function gameOver(won: boolean): boolean;
begin
  renderStatus;
  readBestResult;
  if result < points then newBest(points);
  textColor(15);
  gotoXY(23, 10);
  if won then write(' Brawo! Wszystkie poziomy ukończone! ');
  gotoXY(23, 11);
  if won then write(' Nowa gra? [Spacja]     Menu? [Esc]  ')
  else write('   Kontynuuj? [Spacja]  Menu? [Esc]  ');
  gotoXY(23, 12); write('                                     ');
  gotoXY(24, 14); write('╔════════════════════════════════╗');
  gotoXY(24, 15); write('║                                ║');
  gotoXY(24, 16); write('╚════════════════════════════════╝');
  gotoXY(25 + MaxNameLength, 15); write(result:32 - MaxNameLength);
  gotoXY(25, 15); write(name);
  keysInit;
  while true do 
  begin    
    keysClear;
    if key[KEY_ESC] then begin gameOver := true; break end;
    if key[KEY_SPACE] or key[KEY_ENTER] then begin gameOver := false; break end;
    waitForInterrupt;
  end;
  keysEnd;
end;

procedure mainLoop;
var previous, now, elapsed, ballTime, boardTime: LongInt;
    previousPoints: LongInt;
    direction, lastDirection: integer;
    launch, launchHeld: boolean;
begin
  startRound;
  keysInit;
  previous := clockTime;
  ballTime := 0;
  boardTime := 0;
  lastDirection := 0;
  launchHeld := false;
  while (lives > 0) and (remaining > 0) and not key[KEY_ESC] do begin
    if key[KEY_P] then begin
      drawAt(44, 25, 15, 'Pauza!          ');
      waitFor(KEY_P);
      renderStatus;
      previous := clockTime;
    end;
    now := clockTime;
    elapsed := elapsedSince(previous, now);
    previous := now;
    { Do not replay a long emulator stall as a burst of moves. }
    if elapsed > 2 * BallInterval then elapsed := 2 * BallInterval;

    direction := ord(key[KEY_RIGHT]) - ord(key[KEY_LEFT]);
    if direction <> lastDirection then boardTime := BoardInterval
    else inc(boardTime, elapsed);
    if direction <> 0 then
      while boardTime >= BoardInterval do begin
        moveBoard(direction);
        dec(boardTime, BoardInterval);
      end
    else boardTime := 0;
    lastDirection := direction;

    launch := key[KEY_SPACE] or key[KEY_ENTER];
    if running then inc(ballTime, elapsed)
    else begin
      ballTime := 0;
      if launch and not launchHeld then begin
        running := true;
        renderStatus;
      end;
    end;
    launchHeld := launch;
    while running and (remaining > 0) and (ballTime >= BallInterval) do begin
      dec(ballTime, BallInterval);
      previousPoints := points;
      stepBall;
      if (previousPoints <> points) or not running then renderStatus;
    end;
    if (lives > 0) and (remaining > 0) and not key[KEY_ESC] then
      waitForInterrupt;
  end;
  keysClear;
  keysEnd;
end;

procedure gameLoop;
var won: boolean;
begin
  level := 1;
  setupBoxes;
  points := 0;
  lives := 3;
  repeat
    mainLoop;
    won := (remaining = 0) and (level = LevelCount);
    if (remaining = 0) and not won then begin
      inc(level);
      setupBoxes;
    end else begin
      if gameOver(won) then exit;
      if won then begin
        level := 1;
        setupBoxes;
      end;
      points := 0;
      lives := 3;
    end;
  until false;
end;

end.
