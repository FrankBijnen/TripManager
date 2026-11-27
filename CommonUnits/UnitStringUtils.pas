unit UnitStringUtils;
{$WARN SYMBOL_PLATFORM OFF}

interface

uses
  System.Sysutils, System.Variants, System.Classes, System.IOUtils
{$IFDEF FRAMEWORK_VCL}
  , Winapi.ShellAPI, Winapi.Windows
{$ENDIF}
  ;

type
  T4Bytes = array[0..3] of byte;
  TDynArrayType = array of integer;
  TStringObject = class
  private
    FValue: string;
  public
    constructor Create(AValue: string);
    destructor Destroy; override;
    property Value: string read FValue write FValue;
  end;


{$IFDEF FRAMEWORK_VCL}
function VerInfo(IncludeCompany: boolean = false): string;
function ShiftPressed: boolean;
function AltPressed: boolean;
function CtrlPressed: boolean;
function VKeyPressed(AKey: integer): boolean;
function SelectDirectory(const ACaption: string; var ADirectory: string): boolean;
function SelectDirectoryOrFile(const ACaption: string;
                               const ARoot: WideString;
                               var APath: string): boolean;
{$ENDIF}

procedure BreakPoint;
procedure DebugMsg(const Msg: array of variant);
function SenSize(const S: int64): string;
function Intd(const N: Integer; const D: Integer): string;
function Spc(const Cnt: integer): string;
function NextField(var AString: string; const ADelimiter: string): string;
function ReplaceAll(const AString: string;
                    const OldPatterns, NewPatterns: array of string;
                    Flags: TReplaceFlags = [rfReplaceAll]): string;
procedure SetSubString(var AString: string; const Pos: integer; SubString: string);
function Swap32(I: T4Bytes): T4Bytes; overload; inline;
function Swap32(I: Cardinal): Cardinal; overload; inline;
function Swap32(I: integer): integer; overload; inline;
function Swap32(I: single): single; overload; inline;
function ValidLatLon(const Lat, Lon: string): boolean;
procedure ParseLatLon(const LatLon: string; var Lat, Lon: string);
procedure AdjustLatLon(var Lat, Lon: string; No_Decimals: integer);
procedure CheckHRGuid(HR: Hresult);
procedure PrepStream(TmpStream: TMemoryStream; const Buffer: array of Cardinal);  overload;
procedure PrepStream(TmpStream: TMemoryStream; const Count: Cardinal; const Buffer: array of WORD); overload;
function TempFilename(const Prefix: string): string;
function GetAppData: string;
function WildCardDrive(const APath: string): string;
function EscapeHtml(const HTML: string): string;
function EscapeUrl(const URL: string): string;
function EscapeDQuote(const HTML: string): string;
function EscapeFileName(InFile: string): string;
function CombinePath(const APath, AFile: string): string;
function CreateTempPath(const Prefix: string): string;
function GetHtmlTmp: string;
function GetTracksExt: string;
function GetTracksMask: string;
function GetXMLExt: string;
function GetXMLMask: string;
function GetTracksTmp: string;
function GetOSMTemp: string;
function GetRoutesTmp: string;
function GetDeviceTmp: string;
procedure DeleteTempFiles(const ATempPath, AMask: string);
function RemovePath(const ADir: string; const Retries: integer = 3): boolean;
function GPX2HTMLColor(GPXColor: string): string;
function Explore2GPXColor(ExploreColor: integer): string;
function GetLocaleSetting: TFormatSettings;
function UserAgent: string;
function DynArray(const ConstArray: array of integer): TDynArrayType;
procedure CheckSurrogate(const AWideString: string);
function FormatHex(ACardinal: Cardinal): string;

var
  CreatedTempPath: string;
  App_Prefix: string;
  FloatFormatSettings: TFormatSettings; // for FormatFloat -see Initialization

resourcestring
  STR_ERR_ErrorCreating   = 'Error creating: %s';
  STR_ERR_Invalid_Chars   = 'Invalid characters for file name: %s';

implementation

uses
  System.Math, System.StrUtils
{$IFDEF FRAMEWORK_VCL}
  , Winapi.ShlObj, Winapi.KnownFolders, Winapi.ActiveX
  , Vcl.Forms, Vcl.Dialogs, Vcl.FileCtrl
{$ELSE}
{$IFDEF ANDROID}
  , Posix.Unistd
{$ENDIF}
{$ENDIF}
  ;


const
  LenFileSize = 11;
  B  = ' B';
  Kb = ' Kb';
  Mb = ' Mb';
  HtmlTempFileName  = '.html';
  XMLFileExt        = '.xml';
  TrackFileExt      = '.track';
  OSMDir            = 'OSM\';
  RoutesDir         = 'Routes\';
  DeviceDir         = 'Device\';

constructor TStringObject.Create(AValue: string);
begin
  inherited Create;
  FValue := AValue;
end;

destructor TStringObject.Destroy;
begin
  FValue := '';
  inherited;
end;

{$IFDEF FRAMEWORK_VCL}

function QueryItem(Buf: PByte; Item: string): PChar;
var
  Len: DWORD;
begin
  if not VerQueryValue(Buf, PChar('stringFileInfo\040904E4\' + Item), Pointer(result), Len) then
     result := '';
end;

function VerInfo(IncludeCompany: boolean = false): string;
var
  S: string;
  Buf: PByte;
  Len: DWORD;
begin
  S := Application.ExeName;
  Len := GetFileVersionInfoSize(PChar(S), Len);
  if (Len > 0) then
  begin
    Buf := AllocMem(Len);
    try
      GetFileVersionInfo(PChar(S), 0, Len, Buf);
      S := 'ProductName';
      result := QueryItem(Buf, S);
{$IFDEF WIN64}
      result := S + ': ' + #9 + result + ' (Win64)' + #10;
{$ELSE}
      result := S + ': ' + #9 + result + ' (Win32)' + #10;
{$ENDIF}
      S := 'FileDescription';
      result := result + S + ': ' + #9 + QueryItem(Buf, S) + #10;
      S := 'FileVersion';
      result := result + S + ': ' + #9 + QueryItem(Buf, S) + #10;
      S := 'CompilerVersion';
      result := result + S + ': ' + #9 + FormatFloat('#0.0', CompilerVersion, FormatSettings) +#10;
      S := 'LegalCopyRight';
      result := result + S + ': ' + #9 + QueryItem(Buf, S) +#10;
      if (IncludeCompany) then
      begin
        S := 'CompanyName';
        result := result + S + ': ' + #9 + QueryItem(Buf, S) + #10;
      end;
    finally
      FreeMem(Buf, Len);
    end;
  end
  else
    result := 'No FileVersionInfo found';
end;

function UserAgent: string;
var
  Buf: PByte;
  Len: DWORD;
begin
  result := '';
  Len := GetFileVersionInfoSize(PChar(Application.ExeName), Len);
  if (Len > 0) then
  begin
    Buf := AllocMem(Len);
    try
      GetFileVersionInfo(PChar(Application.ExeName), 0, Len, Buf);
      result := QueryItem(Buf, 'ProductName') + '/' + QueryItem(Buf, 'ProductVersion') + ' (https://github.com/)';
    finally
      FreeMem(Buf, Len);
    end;
  end
end;

function ShiftPressed: boolean;
begin
  result := (GetAsyncKeyState(VK_SHIFT) and $8000) <> 0;
end;

function AltPressed: boolean;
begin
  result := (GetAsyncKeyState(VK_MENU) and $8000) <> 0;
end;

function CtrlPressed: boolean;
begin
  result := (GetAsyncKeyState(VK_CONTROL) and $8000) <> 0;
end;

function VKeyPressed(AKey: integer): boolean;
begin
  result := (GetAsyncKeyState(AKey) and $8000) <> 0;
end;

function SelectDirectory(const ACaption: string; var ADirectory: string): boolean;
var
  ADialog: TFileOpenDialog;
begin
  ADialog := TFileOpenDialog.Create(nil);
  try
    ADialog.Title := ACaption;
    ADialog.DefaultFolder := ADirectory;
    ADialog.Options := [fdoPickFolders, fdoForceFileSystem, fdoPathMustExist, fdoNoReadOnlyReturn];
    result := ADialog.Execute(Application.Handle);
    if (result) then
      ADirectory := IncludeTrailingPathDelimiter(ADialog.FileName);
  finally
    ADialog.Free;
  end;
end;

function SelectDirectoryOrFile(const ACaption: string;
                               const ARoot: WideString;
                               var APath: string): boolean;
begin
  result := Vcl.FileCtrl.SelectDirectory(ACaption, ARoot, APath,
              [TSelectDirExtOpt.sdNewFolder, TSelectDirExtOpt.sdShowEdit, TSelectDirExtOpt.sdNewUI, TSelectDirExtOpt.sdShowFiles],
              nil);
end;

{$ELSE}

function UserAgent: string;
begin
  result := Paramstr(0) + ' (https://github.com/)';
end;

{$ENDIF}

procedure BreakPoint;
{$IFDEF MSWINDOWS}
  {$IFDEF DEBUG}
  asm int 3
  {$ELSE}
  begin
  {$ENDIF}
{$ELSE}
begin
{$ENDIF}
end;

procedure DebugMsg(const Msg: array of variant);
{$IFDEF FRAMEWORK_VCL}
var
  I: integer;
  FMsg: string;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  Fmsg := Format('%s %s %s', ['DebugMsg', Paramstr(0), IntToStr(GetCurrentThreadId)]);
  for I := 0 to High(Msg) do
    FMsg := Format('%s,%s', [FMsg, VarToStr(Msg[I])]);
  OutputDebugString(PChar(FMsg));
{$ENDIF}
end;

function SenSize(const S: int64): string;
var
  H: string;
  I: int64;
begin
  H := Spc(LenFileSize);
  if S < (1000000) then
    result := H + FormatFloat('#,##0', S) + B
  else if S < (1000000000) then
    result := H + FormatFloat('#,##0', S / 1024) + Kb
  else
    result := H + FormatFloat('#,##0', S / (1024 * 1024)) + Mb;
  I := Length(result);
  result := Copy(result, I - LenFileSize + 1, LenFileSize);
end;

function Intd(const N: Integer; const D: Integer): string;
var
  L: integer;
begin
  result := IntToStr(N);
  L := D - Length(result);
  if L >= 0 then
    result := StringOfChar(char('0'), L) + result
  else
    result := StringOfChar(char('*'), D);
end;

function Spc(const Cnt: integer): string;
begin
  result := StringOfChar(char(' '), Cnt);
end;

function NextField(var AString: string; const ADelimiter: string): string;
var
  Indx: integer;
  L: integer;
begin
  L := Length(ADelimiter);
  Indx := Pos(ADelimiter, AString);
  if Indx < 1 then
  begin
    result := AString;
    AString := '';
  end
  else
  begin
    result := Copy(AString, 1, Indx - 1);
    Delete(AString, 1, Indx + L - 1);
  end;
end;

function ReplaceAll(const AString: string;
                    const OldPatterns, NewPatterns: array of string;
                    Flags: TReplaceFlags = [rfReplaceAll]): string;
var
  PatternHigh: integer;
  Index: integer;
begin
  PatternHigh := Min(High(NewPatterns), High(OldPatterns));
  if (PatternHigh < 0) then
    exit(AString);

  result := StringReplace(AString, OldPatterns[0], NewPatterns[0], Flags);
  for Index := 1 to PatternHigh do
    result := StringReplace(result, OldPatterns[Index], NewPatterns[Index], Flags);
end;

procedure SetSubString(var AString: string; const Pos: integer; SubString: string);
var
  ActPos: integer;
begin
  ActPos := Min(Length(AString), Pos);
  Delete(Astring, ActPos, Length(SubString));
  Insert(SubString, AString, ActPos);
end;

function Swap32(I: T4Bytes): T4Bytes;
begin
  result[0] := I[3];
  result[1] := I[2];
  result[2] := I[1];
  result[3] := I[0];
end;

function Swap32(I: Cardinal): Cardinal;
begin
  result := Cardinal(Swap32(T4BYtes(I)));
end;

function Swap32(I: integer): integer;
begin
  result := Cardinal(Swap32(T4BYtes(I)));
end;

function Swap32(I: single): single;
begin
  result := Single(Swap32(T4BYtes(I)));
end;

function ValidLatLon(const Lat, Lon: string): boolean;
var
  ADouble: Double;
begin
  result := TryStrToFloat(Lat, ADouble, FloatFormatSettings);
  result := result and (Abs(ADouble) <= 90);
  result := result and TryStrToFloat(Lon, ADouble, FloatFormatSettings);
  result := result and (Abs(ADouble) <= 180);
end;

function AdjustUsingRound(const ADecimal: string; No_Decimals: integer): string;
var
  F: double;
begin
  if TryStrToFloat(ADecimal, F, FloatFormatSettings) then
  begin
    F := RoundTo(F, -No_Decimals);
    result := FloatToStr(F, FloatFormatSettings);
  end;
end;

procedure PrepStream(TmpStream: TMemoryStream; const Buffer: array of Cardinal);
begin
  TmpStream.Clear;
  TmpStream.Write(Buffer, SizeOf(Buffer));
  TmpStream.Position := 0;
end;

procedure PrepStream(TmpStream: TMemoryStream; const Count: Cardinal; const Buffer: array of WORD);
var
  SwapCount: Cardinal;
begin
  SwapCount := Swap32(Count);
  TmpStream.Clear;
  TmpStream.Write(SwapCount, SizeOf(SwapCount));
  TmpStream.Write(Buffer, SizeOf(Buffer));
  TmpStream.Position := 0;
end;

procedure CheckHRGuid(HR: Hresult);
begin
  Assert(HR = S_OK, 'Error creating GUID');
end;

procedure AdjustLatLon(var Lat, Lon: string; No_Decimals: integer);
begin
  Lat := AdjustUsingRound(Lat, No_Decimals);
  Lon := AdjustUsingRound(Lon, No_Decimals);
end;

procedure ParseLatLon(const LatLon: string; var Lat, Lon: string);
begin
  Lon := LatLon;
  Lat := Trim(NextField(Lon, ','));
  Lon := Trim(Lon);
end;

function TempPath: string;
begin
  result := TPath.GetTempPath;
end;

function TempFilename(const Prefix: string): string;
{$IFDEF FRAMEWORK_VCL}
var
  AName, ADir: array [0 .. MAX_PATH] of char;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  GetTempPath(MAX_PATH, ADir);
  GetTempFilename(ADir, PChar(Prefix), 0, AName);
  result := StrPas(AName);
{$ELSE}
  result := TPath.GetTempFileName;
{$ENDIF}
end;

function GetAppData: string;
{$IFDEF FRAMEWORK_VCL}
var
  NameBuffer: PChar;
{$ENDIF}
begin
  result := '';
{$IFDEF FRAMEWORK_VCL}
  if SUCCEEDED(SHGetKnownFolderPath(FOLDERID_RoamingAppData, 0, 0, NameBuffer)) then
  begin
    result := IncludeTrailingPathDelimiter(StrPas(NameBuffer)) + IncludeTrailingPathDelimiter(Application.Title);
    CoTaskMemFree(NameBuffer);
  end;
{$ELSE}
  result := IncludeTrailingPathDelimiter(TPath.GetDocumentsPath) + IncludeTrailingPathDelimiter(Paramstr(0));
{$ENDIF}
  if not System.Sysutils.DirectoryExists(result) then
    CreateDir(result);
end;

function WildCardDrive(const APath: string): string;
var
  P: integer;
begin
  result := APath;
  // Make drive letter a ?. Allow WildCard.
  P := Pos(':\', result);
  if (P > 1) then
    result[P -1] := '?';
end;

function CreateTempPath(const Prefix: string): string;
begin
  App_Prefix := Prefix;

  // Get a temp file name to use for temp path
  result := TempFilename(App_Prefix);
  if FileExists(result) then
    System.Sysutils.DeleteFile(result);

  // Strip .tmp from directory name, and create
  result := ChangeFileExt(result, '');
  if not System.Sysutils.ForceDirectories(result) then
    raise Exception.Create(Format(STR_ERR_ErrorCreating, [result]));

  // Save path name
  CreatedTempPath := IncludeTrailingPathDelimiter(result);

  if not System.Sysutils.ForceDirectories(GetOSMTemp) then
    raise Exception.Create(Format(STR_ERR_ErrorCreating, [GetOSMTemp]));

  if not System.Sysutils.ForceDirectories(GetRoutesTmp) then
    raise Exception.Create(Format(STR_ERR_ErrorCreating, [GetRoutesTmp]));
end;

function GetHtmlTmp: string;
begin
  result := GetOSMTemp + App_Prefix +  HtmlTempFileName;
end;

function GetTracksExt: string;
begin
  result := TrackFileExt;
end;

function GetTracksMask: string;
begin
  result := '*' + GetTracksExt;
end;

function GetXMLExt: string;
begin
  result := XMLFileExt;
end;

function GetXMLMask: string;
begin
  result := '*' + GetXMLExt;
end;

function GetTracksTmp: string;
begin
  result := GetOSMTemp + App_Prefix + GetTracksMask;
end;

function GetOSMTemp: string;
begin
  result := CreatedTempPath + OSMDir;
end;

function GetRoutesTmp: string;
begin
  result := CreatedTempPath + RoutesDir;
end;

function GetDeviceTmp: string;
begin
  result := CreatedTempPath + DeviceDir;
end;

procedure DeleteTempFiles(const ATempPath, AMask: string);
var
  Fs: TSearchRec;
  Rc: integer;
begin
  Rc := System.Sysutils.FindFirst(IncludeTrailingPathDelimiter(ATempPath) + AMask, faAnyFile - faDirectory, Fs);
  while (Rc = 0) do
  begin
    System.Sysutils.DeleteFile(IncludeTrailingPathDelimiter(ATempPath) + Fs.Name);
    Rc := FindNext(Fs);
  end;
  System.Sysutils.FindClose(Fs);
end;

function RemovePath(const ADir: string; const Retries: integer = 3): boolean;
{$IFDEF FRAMEWORK_VCL}
var
  ShOp: TSHFileOpStruct;
  ShResult: integer;
  CurrentTry: integer;
{$ENDIF}
begin
  result := false;
  if not(System.Sysutils.DirectoryExists(ADir)) then
    exit;

{$IFDEF FRAMEWORK_VCL}
  CurrentTry := Retries;
  repeat
    ShOp := Default(TSHFileOpStruct);
    ShOp.Wnd := Application.Handle;
    ShOp.wFunc := FO_DELETE;
    ShOp.pFrom := PChar(ADir + #0);
    ShOp.pTo := nil;
    ShOp.fFlags := FOF_NO_UI;
    ShResult := SHFileOperation(ShOp);
    if (ShResult = 0) then
      break;
    Dec(CurrentTry);
    Sleep(100);

  until (CurrentTry < 1);
  if (ShResult <> 0) and (ShOp.fAnyOperationsAborted = false) then
    ShowMessage(Format('Remove directory failed code %u', [ShResult]));
  result := (ShResult = 0);
{$ELSE}
  TDirectory.Delete(ADir, true);
{$ENDIF}
end;

function EscapeDQuote(const HTML: string): string;
begin
  result := ReplaceAll(HTML, ['"'], ['\"']);
end;

function EscapeHtml(const HTML: string): string;
begin
  result := ReplaceAll(HTML,
                       ['&',     '<',    '>',    '"',      '''',    ' ',      '-'],
                       ['&amp;', '&lt;', '&gt;', '&quot;', '&#39;', '&nbsp;', '&#8209;']
                      );
end;

function EscapeURL(const URL: string): string;
begin
  result := ReplaceAll(URL,
                       ['&',   '<',   '>',   ':',   '"',   '''',  ' ',   '-'],
                       ['%26', '%3C', '%3E', '%3A', '%22', '%27', '%20', '%2D']
                      );
end;

function EscapeFileName(InFile: string): string;
const
  InvalidChars = ['<', '>', ':', '"', '/', '\', '|', '?', '*'];
var
  Indx: integer;
begin
  result := InFile;

  for Indx := 1 to Length(result) do
  begin
    if (CharInSet(result[Indx], InvalidChars)) or
       (IsLeadChar(result[Indx])) then
      result[Indx] := '_';
  end;
end;

function CombinePath(const APath, AFile: string): string;
begin
  result := Format('%s%s', [IncludeTrailingPathDelimiter(APath), AFile]);
end;

function GPX2HTMLColor(GPXColor: string): string;
begin
  result := 'ff00ff';
  if (GPXColor = 'Black')       then exit('000000');
  if (GPXColor = 'DarkRed')     then exit('8b0000');
  if (GPXColor = 'DarkGreen')   then exit('006400');
  if (GPXColor = 'DarkYellow')  then exit('b5b820');
  if (GPXColor = 'DarkBlue')    then exit('00008b');
  if (GPXColor = 'DarkMagenta') then exit('8b008b');
  if (GPXColor = 'DarkCyan')    then exit('008b8b');
  if (GPXColor = 'LightGray')   then exit('cccccc');
  if (GPXColor = 'DarkGray')    then exit('444444');
  if (GPXColor = 'Red')         then exit('ff0000');
  if (GPXColor = 'Green')       then exit('00ff00');
  if (GPXColor = 'Yellow')      then exit('ffff00');
  if (GPXColor = 'Blue')        then exit('0000ff');
  if (GPXColor = 'Magenta')     then exit('ff00ff');
  if (GPXColor = 'Cyan')        then exit('00ffff');
  if (GPXColor = 'White')       then exit('ffffff');
  if (GPXColor = 'Transparent') then exit('ffffff');
end;

function Explore2GPXColor(ExploreColor: integer): string;
const
  ExploreColors: array[0..15] of string =
    ( 'Black',
      'DarkRed',
      'DarkGreen',
      'DarkYellow',
      'DarkBlue',
      'DarkMagenta',
      'DarkCyan',
      'LightGray',
      'DarkGray',
      'Red',
      'Green',
      'Yellow',
      'Blue',
      'Magenta',
      'Cyan',
      'White' );
begin
  result := 'Blue';
  if (ExploreColor >= Low(ExploreColors)) and
     (ExploreColor <= High(ExploreColors)) then
    result := ExploreColors[ExploreColor];
end;

function GetLocaleSetting: TFormatSettings;
begin
  // Get Windows settings, and modify decimal separator and negcurr
{$IFDEF FRAMEWORK_VCL}
  Result := TFormatSettings.Create(GetThreadLocale);
{$ELSE}
  Result := TFormatSettings.Invariant;
{$ENDIF}
  with Result do
  begin
    DecimalSeparator := '.'; // The decimal separator is a . PERIOD!
    NegCurrFormat := 11;
  end;
end;

function DynArray(const ConstArray: array of integer): TDynArrayType;
begin
  SetLength(result, Length(ConstArray));
  Move(ConstArray, result[0], SizeOf(ConstArray));
end;

procedure CheckSurrogate(const AWideString: string);
var
  AWideChar: Char;
begin
  for AWideChar in AWideString do
    if (IsLeadChar(AWideChar)) then
      raise Exception.Create(Format(STR_ERR_Invalid_Chars, [AWideString]));
end;

function FormatHex(ACardinal: Cardinal): string;
begin
  result := IntToHex(ACardinal, 8);
  result := Format('%s%s %s%s %s%s %s%s', [result[1], result[2], result[3], result[4], result[5], result[6], result[7], result[8]]);
end;

initialization
begin
  FloatFormatSettings.ThousandSeparator := ',';
  FloatFormatSettings.DecimalSeparator := '.';
end;

finalization
begin
  RemovePath(CreatedTempPath);
end;

end.
