unit results;
interface
const MaxNameLength = 20;
type PlayerName = string[MaxNameLength];
var
  name: PlayerName;
  result: LongInt;

procedure readBestResult;
procedure writeBestResult(newName: string; newScore: LongInt);

implementation

const ResultsFile = 'WYNIKI.TXT';

function trimWhitespace(value: string): string;
var first, last: integer;
begin
  first := 1;
  last := length(value);
  while (first <= last) and ((value[first] = ' ') or (value[first] = #9)) do
    inc(first);
  while (last >= first) and ((value[last] = ' ') or (value[last] = #9)) do
    dec(last);
  trimWhitespace := copy(value, first, last - first + 1);
end;

function normalizeName(value: string): PlayerName;
var i: integer;
begin
  for i := 1 to length(value) do
    if (value[i] < ' ') or (value[i] = #127) then value[i] := ' ';
  normalizeName := trimWhitespace(copy(trimWhitespace(value), 1, MaxNameLength));
end;

function parseScore(value: string; var score: LongInt): boolean;
var i, digit: integer;
    number: LongInt;
begin
  parseScore := false;
  if length(value) = 255 then exit; { ReadLn may have truncated the line. }
  value := trimWhitespace(value);
  if value = '' then exit;
  number := 0;
  for i := 1 to length(value) do begin
    if not (value[i] in ['0'..'9']) then exit;
    digit := ord(value[i]) - ord('0');
    if number > (MaxLongInt - digit) div 10 then exit;
    number := number * 10 + digit;
  end;
  score := number;
  parseScore := true;
end;

{$I-}
procedure readBestResult;
var fileText: text;
    storedName, storedScore: string;
    readError, closeError: integer;
begin
  name := '';
  result := 0;
  Assign(fileText, ResultsFile);
  Reset(fileText);
  if IOResult <> 0 then exit;
  storedName := '';
  storedScore := '';
  ReadLn(fileText, storedName);
  ReadLn(fileText, storedScore);
  readError := IOResult;
  Close(fileText);
  closeError := IOResult;
  if (readError <> 0) or (closeError <> 0) then exit;
  if parseScore(storedScore, result) then name := normalizeName(storedName);
end;

procedure writeBestResult(newName: string; newScore: LongInt);
var fileText: text;
    cleanName: PlayerName;
    writeError, closeError: integer;
begin
  cleanName := normalizeName(newName);
  Assign(fileText, ResultsFile);
  Rewrite(fileText);
  if IOResult <> 0 then exit;
  WriteLn(fileText, cleanName);
  WriteLn(fileText, newScore);
  writeError := IOResult;
  Close(fileText);
  closeError := IOResult;
  if (writeError <> 0) or (closeError <> 0) then exit;
  name := cleanName;
  result := newScore;
end;
{$I+}

end.
