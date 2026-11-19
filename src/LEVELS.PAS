unit levels;
interface
const
  BoxCols = 26;
  BoxRows = 15;
  LevelCount = 5;
  LevelName: array[1..LevelCount] of string[16] =
    ('Archipelag', 'Piramida', 'Kosmici', 'Twierdza', 'Klasyczny mur');

function boxColor(level, x, y: integer): word;

implementation

const
  Alien: array[1..8] of string[11] = (
    '..#.....#..',
    '...#...#...',
    '..#######..',
    '.##.###.##.',
    '###########',
    '#.#######.#',
    '#.#.....#.#',
    '...##.##...');

function boxColor(level, x, y: integer): word;
var col, row, island: integer;
begin
  boxColor := 0;
  case level of
    1: begin
      { Three diamond-shaped islands, with the middle one set higher. }
      island := (x - 1) div 9;
      col := x - (5 + island * 9);
      row := y - (8 - (island mod 2) * 3);
      if abs(col) + abs(row) <= 3 then
        boxColor := 9 + island + abs(row);
    end;
    2: if (y >= 3) and (y <= 12) and (abs(2*x - 27) < 2*(y - 2)) then
         boxColor := 6 + (y mod 2) * 8;
    3: begin
      { A pair of arcade aliens with a clear flight lane between them. }
      col := (x - 1) mod 14;
      row := y - 3;
      if (col >= 1) and (col <= 11) and (row >= 1) and (row <= 8) then
        if Alien[row][col] = '#' then boxColor := 10 + (x div 15) * 3;
    end;
    4: begin
      { Crenellated towers flank a wall with an arched gateway. }
      if (x < 3) or (x > 24) then exit;
      if (x <= 7) or (x >= 20) then begin
        if ((y = 3) and odd(x)) or ((y >= 4) and (y <= 13)) then
          boxColor := 9;
      end else if (y >= 7) and (y <= 13) then
        if (y < 9) or (abs(2*x - 27) > 2*(y - 9) + 1) then
          boxColor := 3 + (y mod 2) * 8;
    end;
    LevelCount: boxColor := 1 + ((y - 1) div 3) + ((x - 1) div 3);
  end;
end;

end.
