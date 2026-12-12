unit time;
interface

function clockTime: LongInt;
function elapsedSince(previous, current: LongInt): LongInt;
procedure waitForInterrupt;

implementation
uses dos;

{ DOS wall clock in hundredths of a second. }
function clockTime: LongInt;
var h, m, s, cs: word;
begin
  getTime(h, m, s, cs);
  clockTime := ((LongInt(h) * 60 + m) * 60 + s) * 100 + cs;
end;

function elapsedSince(previous, current: LongInt): LongInt;
begin
  if current < previous then current := current + 8640000;
  elapsedSince := current - previous;
end;

{ Yield the DOS CPU until the next timer or keyboard interrupt. }
procedure waitForInterrupt; assembler;
asm
  hlt
end;

end.
