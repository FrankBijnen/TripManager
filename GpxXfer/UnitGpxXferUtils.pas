unit UnitGpxXferUtils;

interface

uses
  Androidapi.JNI.GraphicsContentViewText, Androidapi.JNI.Net;

function NextField(var AString: string; const ADelimiter: string): string;
function MkGuid(const HexGuid: string): string;
procedure CreateEmptyDirectory(const DirPath: string);
procedure CheckPermissions;
function MimeTypeFromFile(const ASourcePath: string): string;
procedure OpenFileWithDefaultApp(const ASourcePath: string; const AMimeType: string = '');
procedure ShareFile(const ASourcePath: string; const AMimeType: string = '');
function GetIncomingFileName(const Uri: Jnet_Uri): string;

const
  Booleans: array[boolean] of string = ('False', 'True');
  Ok_NOK:   array[boolean] of string = ('Not OK', 'OK');
  No_Yes:   array[boolean] of string = ('No', 'Yes');

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.Permissions,
  System.Masks,
  FMX.Dialogs,
  Androidapi.Helpers,
  Androidapi.JNI.Os,
  Androidapi.JNI.Support,
  Androidapi.JNI.Provider,
  Androidapi.JNI.App,
  Androidapi.JNI.JavaTypes,
  UnitLogCat;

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

function HasExternalStorageAccess: boolean;
begin
  if TJBuild_VERSION.JavaClass.SDK_INT >= 30 then
    Result := TJEnvironment.JavaClass.isExternalStorageManager
  else
    // On Android 10 (API 29) and below, check standard storage permission
    Result := PermissionsService.IsPermissionGranted('android.permission.WRITE_EXTERNAL_STORAGE');
end;

procedure RequestAccess;
var
  Intent: JIntent;
  PackageUri: Jnet_Uri;
begin
  if (TJBuild_VERSION.JavaClass.SDK_INT >= 30) then
  begin
    if not TJEnvironment.JavaClass.isExternalStorageManager then
    begin
      PackageUri := TJnet_Uri.JavaClass.parse(StringToJString('package:' + JStringToString(TAndroidHelper.Context.getPackageName)));
      try
        Intent := TJIntent.JavaClass.init(TJSettings.JavaClass.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, PackageUri);
        TAndroidHelper.Context.startActivity(Intent);
      except
        // Fallback if a custom Android ROM blocks the app-specific settings screen
        Intent := TJIntent.JavaClass.init(TJSettings.JavaClass.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION);
        TAndroidHelper.Context.startActivity(Intent);
      end;
    end;
  end
  else
  begin
    // Fallback for Android 10 and older
    PermissionsService.RequestPermissions(['android.permission.WRITE_EXTERNAL_STORAGE'], nil);
  end;
end;

function MimeTypeFromFile(const ASourcePath: string): string;
begin
  if (MatchesMask(ASourcePath, '*.html')) then
    result := 'text/html'
  else if (MatchesMask(ASourcePath, '*.gpx')) then
    result := 'application/gpx+xml';
end;

procedure OpenFileWithDefaultApp(const ASourcePath: string; const AMimeType: string = '');
var
  Intent: JIntent;
  InFile: JFile;
  InUri: Jnet_Uri;
  MimeType: string;
begin
  Intent := TJIntent.Create;
  Intent.setAction(TJIntent.JavaClass.ACTION_VIEW);
  InFile := TJFile.JavaClass.init(StringToJString(ASourcePath));
  InUri := TAndroidHelper.JFileToJURI(InFile);
  if (AMimeType <> '') then
    MimeType := AMimeType
  else
    MimeType := MimeTypeFromFile(ASourcePath);
  Intent.setDataAndType(InUri, StringToJString(MimeType));
  Intent.addFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
  TAndroidHelper.Activity.startActivity(Intent);
end;

procedure ShareFile(const ASourcePath: string; const AMimeType: string = '');
var
  Intent: JIntent;
  InFile: JFile;
  InUri: Jnet_Uri;
  Chooser: JIntent;
  MimeType: string;
begin
  Intent := TJIntent.Create;
  Intent.setAction(TJIntent.JavaClass.ACTION_SEND);
  InFile := TJFile.JavaClass.init(StringToJString(ASourcePath));
  InUri := TAndroidHelper.JFileToJURI(InFile);
  if (AMimeType <> '') then
    MimeType := AMimeType
  else
    MimeType := MimeTypeFromFile(ASourcePath);
  Intent.setDataAndType(InUri, StringToJString(MimeType));
  Intent.setType(StringToJString(MimeType));
  Intent.putExtra(TJIntent.JavaClass.EXTRA_STREAM, TJParcelable.Wrap(InUri));
  Intent.addFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);

  Chooser := TJIntent.JavaClass.createChooser(Intent, StrToJCharSequence('Share ' + ExtractFilename(ASourcePath)));
  TAndroidHelper.Activity.startActivity(Chooser);
end;

function GetIncomingFileName(const Uri: Jnet_Uri): string;
var
  Cursor: JCursor;
  NameIdx: Integer;
begin
  result := 'Temp.Gpx';
  if (Uri = nil) then
    exit;

  Cursor := TAndroidHelper.ContentResolver.query(Uri, nil, nil, nil, nil);
  if Cursor <> nil then
  try
    if Cursor.moveToFirst then
    begin
      NameIdx := Cursor.getColumnIndex(TJOpenableColumns.JavaClass.DISPLAY_NAME);
      if (NameIdx <> -1) and (not Cursor.isNull(NameIdx)) then
        result := JStringToString(Cursor.getString(NameIdx));
    end;
  finally
    Cursor.close;
  end;
end;


procedure CreateEmptyDirectory(const DirPath: string);
begin
  try
    if TDirectory.Exists(DirPath) then
      TDirectory.Delete(DirPath, True); // Can raise exception
    ForceDirectories(DirPath);
  except
    LogDebug('CreateEmptyDirectory failed', DirPath);
  end;
end;

procedure CheckPermissions;
begin
  if not HasExternalStorageAccess then
    RequestAccess;
end;

function MkGuid(const HexGuid: string): string;
begin
  result := LowerCase(HexGuid);
  insert('-', result, 9);
  insert('-', result, 14);
  insert('-', result, 19);
  insert('-', result, 24);
end;

end.
