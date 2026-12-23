unit UnitAndGarmin;

interface

uses
  System.SysUtils, System.Classes,

// A lot of units for a few queries!
  FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,
  FireDAC.Comp.UI,
  FireDAC.Phys,
  FireDAC.Phys.Intf,
  FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.Phys.SQLiteDef,
  FireDAC.Phys.SQLite,
  FireDAC.Stan.Def,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.DApt,
  FireDAC.DApt.Intf,
  FireDAC.FMXUI.Wait,
  FireDAC.UI.Intf,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Stan.ExprFuncs,
  FireDAC.Stan.Param,
  FireDAC.DatS,
  UnitGpxDefs, UnitTripDefs, UnitVehProfile;

const
  // Device file names
  SystemDb              = 'system.db'; // Not used for XT(2)(3)
  SettingsDb            = 'settings.db';
  ProfileDb             = 'vehicle_profile.db';
  ExploreDb             = 'Explore.db';
  GarminDeviceXML       = 'GarminDevice.xml';

  // Settings/Options
  SettingsVersionKey    = '#Version';
  SettingsVersionValue  = '0';
  NoChange              = 'No Change';
  PrefTripName          = 'Prefer Trip Name';
  PrefCreateDate        = 'Prefer Create Date';

  PrefGPXSDCard         = 'Prefer GPX SD Card';
  PrefTrackColor        = 'Track color';
  FuncFilterStripRoutes = 'Filter & Strip routes';
  FuncFilterTracks      = 'Filter tracks';
  FuncFilterWpts        = 'Filter waypoints';

  FuncTripCreation      = 'Trip Creation';
  PrefTransportMode     = 'Transport mode';
  PrefCalculationMode   = 'Calculation mode';
  PrefAdventurousLevel  = 'Adventurous level';

  PrefPOISDCard         = 'Prefer POI SD Card';
  PrefPOISize           = 'POI sizes';
  FuncPOIVias           = 'Include Via''s';
  FuncPOIShapes         = 'Include Shaping''s';

type
  TGarminDevice = class;

  TModelConv = class
  private
    class function Device2Display(const DeviceName: string): string;
    class function GetDevices: TStringList;
    class procedure SetupKnownDevices;
    class function ReadSettingsDB(const Garmin: TGarminModel): boolean;
    class function ReadVehicleDB(const Garmin: TGarminModel): boolean;
    class function ReadExploreDB(const Garmin: TGarminModel): boolean;
  public
    class function GetModelFromGarminDevice(const GarminDevice: TGarminDevice): TGarminModel;
    class function Display2Garmin(const CmbIndex: integer): TGarminModel;
    class function Display2Trip(const CmbIndex: integer): TTripModel;
    class function Garmin2Display(const Garmin: TGarminModel): integer;
    class function Garmin2Trip(const Garmin: TGarminModel): TTripModel;
  end;

  TGarminModel_Rec = record
    DeviceName:     string;
    PartNumber:     string;
    TripModel:      TTripModel;
    SettingsDB:     boolean;
    VehicleDB:      boolean;
    ExploreDB:      boolean;
  end;

  TGarminDevice = class(TObject)
  public
    GarminModel: TGarminModel;
    PartNumber: string;
    SoftwareVersion: string;
    ModelDescription: string;
    SerialNumber: string;
    GpxPath: string;
    POIPath: string;
    AvoidancesChanged: cardinal;
    ExploreList: TStringList;
    VehicleProfile: TVehicleProfile;
    GpxPathEnabled: boolean;
    TripsPathEnabled: boolean;
    POIPathEnabled: boolean;
    function GetDetails: string;
    constructor Create;
    destructor Destroy; override;
    procedure Init(const AGarminModel: TGarminModel); overload;
    procedure Init(const AModelDescription: string = ''); overload;
    function ReadGarminDevice(const ProductName, DevicePath: string): boolean;
    function ReadAvoidancesChanged(DevicePath: string): boolean;
    procedure ReadExploreMetaData(const JSONMetaData: string);
    function ReadExplore(DevicePath: string): boolean;
    function ReadVehicleProfile(DevicePath: string): boolean;
    property Details: string read GetDetails;
  end;

  TSetProcessOptions = class
  private
    FStorageId: string;
    FSystemId: string;
    FSettingsPath: string;
    FSettingsList: TStringList;
    FGarminDevice: TGarminDevice;
    procedure SetupSettings;
    procedure AddDefaultSetting(Item: string; Default: string = '');
    procedure SetStorageId(AStorageId: string);
    procedure SetSystemId(ASystemId: string);
    function GetCatSymbol: string;
    function GetColors: string;
    function GetTripOptions: string;
    function GetPOISizes: string;
    function GetFirstOption(AllOptions: string): string;
   public
    constructor Create(AGarminDevice: TGarminDevice);
    destructor Destroy; override;
    procedure SetAndroidProcessOptions(Sender: TObject);
    procedure SetDefaultPaths;
    procedure SaveSettings;
    function SettingEnabled(Item: string): boolean;
    function POIEnabled: boolean;
    function SystemPath: string;
    function TripsPath: string;
    function GpxPath: string;
    function POIPath: string;
    function GarminPath: string;
    function SqlLitePath: string;
    function TripOption(ATripOption: string): TTripOption;
    property TripOptions: string read GetTripOptions;
    property PoiSizes: string read GetPOISizes;
    property Colors: string read GetColors;
    property StorageId: string read FStorageId write SetStorageId;
    property SystemId: string read FSystemId write SetSystemId;
    property SettingsList: TStringList read FSettingsList;
    property CatSymbol: string read GetCatSymbol;
  end;

var
  KnownDevices: TStringList;
  SetProcessOptions: TSetProcessOptions;

implementation

uses
  System.Types,
  System.JSON,
  System.IOUtils,
  System.StrUtils,
  Androidapi.Jni.Os,
  FMX.dialogs,
  UnitVerySimpleXml,
  Xml.VerySimple,
  UnitGpxXferUtils,
  UnitStringUtils,
  UnitProcessOptions,
  UnitLogCat;

const
  CRLF = #13#10;
  VehicleProfileOrder = 'Status desc, v.vehicle_id asc';

  // Default Paths
  CardStorage                       = '*Card*';
  InternalStorage                   = '*Internal*';
  SystemPath                        = '.System';
  DefSQLitePath                     = 'SQlite';
  DefTripsPath                      = 'Trips';
  DefGPXPath                        = 'GPX';
  DefPOIPath                        = 'POI';
  DefCustomPath                     = 'Custom';
  DefGarminPath                     = 'Garmin';

  // Device recognition constants. Names and part numbers
  Zumo_Name                         = 'z' + #0363 + 'mo'; // So we dont need to save as UTF8
  Nuvi_Name                         = 'n' + #0252 + 'vi';

  // Generic Garmin & Edge & ForeRunner
  Garmin_Name                       = 'Garmin';
  Edge_Name                         = 'Edge';
  ForeRunner_Name                   = 'ForeRunner';

  // XT
  XT_Name                           = Zumo_Name + ' XT';
  XT_PartNumber                     = '006-B3484-00';

  // XT2
  XT2_Name                          = Zumo_Name + ' XT2';
  XT2_PartNumber                    = '006-B4299-00';

  // XT3
  XT3_Name                          = Zumo_Name + ' XT3';
  XT3_PartNumber                    = '006-B4782-00';

  // Tread 2 is almost an XT2
  Tread2_Name                       = 'Tread 2';
  Tread2_PartNumber                 = '006-B4557-00';

  // Older models
  Zumo396_Name                      = Zumo_Name + ' 396';
  Zumo396_PartNumber                = '006-B3033-00';     // Same as 346

  Zumo346_Name                      = Zumo_Name + ' 346';
  Zumo346_PartNumber                = '006-B3033-00';     // Same as 396

  Zumo595_Name                      = Zumo_Name + ' 595';
  Zumo595_PartNumber                = '006-B2436-00';

  Zumo345_Name                      = Zumo_Name + ' 345';
  Zumo345_PartNumber                = '006-B2435-00';     // Same as 395

  Zumo395_Name                      = Zumo_Name + ' 395';
  Zumo395_PartNumber                = '006-B2435-00';     // Same as 345

  Zumo590_Name                      = Zumo_Name + ' 590';
  Zumo590_PartNumber                = '006-B1796-00';

  Zumo3x0_Name                      = Zumo_Name + ' 3x0';
  Zumo3x0_PartNumber                = '006-B1473-00';

  Drive51_Name                      = Garmin_Name + ' Drive 51';
  Drive51_PartNumber                = '006-B2586-00';

  Drive66_Name                      = Garmin_Name + ' DriveSmart 66';
  Drive66_PartNumber                = '006-B3817-00';

  Nuvi2595_Name                     = Nuvi_Name + ' 2595';
  Nuvi2595_PartNumber               = '006-B1371-00';

  Nuvi2599_Name                     = Nuvi_Name + ' 2599';
  Nuvi2599_PartNumber               = '006-B1947-00';

  Nuvi57_Name                       = Nuvi_Name + ' 57';
  Nuvi57_PartNumber                 = '006-B2087-00';
  // Defaults vehicle profile
  DEF_VehicleProfileGuid            = '00000000-0000-0000-0000-000000000000';
  DEF_VehicleId                     = 1;
  DEF_VehicleProfileTruckType       = 7;
  DEF_VehicleProfileName            = Zumo_Name + ' Motorcycle';

  Model_Tab: array[TGarminModel] of TGarminModel_Rec =
  (
    (DeviceName: XT_Name;
        PartNumber: XT_PartNumber;
        TripModel: TTripModel.XT;
        SettingsDB: false;
        VehicleDB: false;
        ExploreDB: true),
    (DeviceName: XT2_Name;
        PartNumber: XT2_PartNumber;
        TripModel: TTripModel.XT2;
        SettingsDB: true;
        VehicleDB: true;
        ExploreDB: true),
    (DeviceName: XT3_Name;
        PartNumber: XT3_PartNumber;
        TripModel: TTripModel.XT3;
        SettingsDB: true;
        VehicleDB: true;
        ExploreDB: true),
    (DeviceName: Tread2_Name;
        PartNumber: Tread2_PartNumber;
        TripModel: TTripModel.Tread2;
        SettingsDB: true;
        VehicleDB: true;
        ExploreDB: true),
    (DeviceName: Zumo396_Name;
        PartNumber: Zumo396_PartNumber;
        TripModel: TTripModel.Zumo396_346),
    (DeviceName: Zumo346_Name;
        PartNumber: Zumo346_PartNumber;
        TripModel: TTripModel.Zumo396_346),
    (DeviceName: Zumo595_Name;
        PartNumber: Zumo595_PartNumber;
        TripModel: TTripModel.Zumo595_395_345),
    (DeviceName: Zumo345_Name;
        PartNumber: Zumo345_PartNumber),
    (DeviceName: Zumo395_Name;
        PartNumber: Zumo395_PartNumber;
        TripModel: TTripModel.Zumo595_395_345),
    (DeviceName: Zumo590_Name;
        PartNumber: Zumo590_PartNumber;
        TripModel: TTripModel.Zumo590),
    (DeviceName: Zumo3x0_Name;
        PartNumber: Zumo3x0_PartNumber;
        TripModel: TTripModel.Zumo3x0),
    (DeviceName: Drive51_Name;
        PartNumber: Drive51_PartNumber;
        TripModel: TTripModel.Drive51),
    (DeviceName: Drive66_Name;
        PartNumber: Drive66_PartNumber;
        TripModel: TTripModel.Drive66),
    (DeviceName: Nuvi2595_Name;
        PartNumber: Nuvi2595_PartNumber;
        TripModel: TTripModel.Nuvi2595),
    (DeviceName: Nuvi2599_Name;
        PartNumber: Nuvi2599_PartNumber;
        TripModel: TTripModel.Nuvi2599_57),
    (DeviceName: Nuvi57_Name;
        PartNumber: Nuvi57_PartNumber;
        TripModel: TTripModel.Nuvi2599_57),
    (DeviceName: Edge_Name;
        TripModel: TTripModel.Unknown),
    (DeviceName: ForeRunner_Name;
        TripModel: TTripModel.Unknown),
    (DeviceName: Garmin_Name;
        TripModel: TTripModel.Unknown),
    (DeviceName: Trip_StrUnknown;
        TripModel: TTripModel.Unknown)
  );

  // Only keep the last 2 words in the displayed device name
class function TModelConv.Device2Display(const DeviceName: string): string;
var
  Splitted: TStringDynArray;
begin
  result := Devicename;
  Splitted := SplitString(DeviceName, ' ');
  if (High(Splitted) > 0) then
    result := Format('%s %s', [Splitted[High(Splitted) -1], Splitted[High(Splitted)]]);
end;

class function TModelConv.GetDevices: TStringList;
var
  AGarminModel: TGarminModel;
begin
  result := TStringList.Create;
  for AGarminModel := Low(TGarminModel) to High(TGarminModel) do
  begin
    result.AddObject(Device2Display(Model_Tab[AGarminModel].DeviceName),
                     TObject(AGarminModel))
  end;
end;

class procedure TModelConv.SetupKnownDevices;
begin
  KnownDevices.Free;
  KnownDevices := GetDevices;
end;

class function TModelConv.GetModelFromGarminDevice(const GarminDevice: TGarminDevice): TGarminModel;
var
  AGarminModel: TGarminModel;
  DevIndex: integer;
  MatchPartNr, ContainsModelDesc: TGarminModel;
begin
  result := TGarminModel.Unknown;
  MatchPartNr := TGarminModel.Unknown;
  ContainsModelDesc := TGarminModel.Unknown;
  for DevIndex := 0 to KnownDevices.Count -1 do
  begin
    AGarminModel := TGarminModel(KnownDevices.Objects[DevIndex]);
    if (AGarminModel = TGarminModel.Unknown) then
      continue;

    // Overriden matches?
    if (SameText(GarminDevice.ModelDescription, KnownDevices[DevIndex])) then
      exit(AGarminModel);

    // Part Number + Model description matches?
    if (Model_Tab[AGarminModel].PartNumber <> '') and
       (SameText(GarminDevice.PartNumber, Model_Tab[AGarminModel].PartNumber))  and
       (SameText(GarminDevice.ModelDescription, Model_Tab[AGarminModel].DeviceName)) then
      exit(AGarminModel);

    if (Model_Tab[AGarminModel].PartNumber <> '') and
       (SameText(GarminDevice.PartNumber, Model_Tab[AGarminModel].PartNumber)) then
      MatchPartNr := AGarminModel;

    if (ContainsText(GarminDevice.ModelDescription, Model_Tab[AGarminModel].DeviceName)) then
      ContainsModelDesc := AGarminModel;
  end;

  // Return matching Part number
  if (MatchPartNr <> TGarminModel.Unknown) then
    exit(MatchPartNr);

  // Return containing Model description
  if (ContainsModelDesc <> TGarminModel.Unknown) then
    exit(ContainsModelDesc);

  // Return Unknown
end;

class function TModelConv.Display2Garmin(const CmbIndex: integer): TGarminModel;
begin
  if (CmbIndex < 0) or
     (CmbIndex > KnownDevices.Count -1) then
    exit(TGarminModel.Unknown);
  result := TGarminModel(KnownDevices.Objects[CmbIndex]);
end;

class function TModelConv.Display2Trip(const CmbIndex: integer): TTripModel;
begin
  result := Model_Tab[Display2Garmin(CmbIndex)].TripModel;
end;

class function TModelConv.Garmin2Display(const Garmin: TGarminModel): integer;
var
  AGarminModel: TGarminModel;
  SafeGarmin: TGarminModel;
begin
  SafeGarmin := Garmin;

  result := -1;
  for AGarminModel := Low(TGarminModel) to High(TGarminModel) do
  begin
    Inc(result);
    if (AGarminModel = SafeGarmin) then
      exit;
  end;
end;

class function TModelConv.Garmin2Trip(const Garmin: TGarminModel): TTripModel;
begin
  result := Display2Trip(Garmin2Display(Garmin));
end;

class function TModelConv.ReadSettingsDB(const Garmin: TGarminModel): boolean;
begin
  result := Model_Tab[Garmin].SettingsDB;
end;

class function TModelConv.ReadVehicleDB(const Garmin: TGarminModel): boolean;
begin
  result := Model_Tab[Garmin].VehicleDB;
end;

class function TModelConv.ReadExploreDB(const Garmin: TGarminModel): boolean;
begin
  result := Model_Tab[Garmin].ExploreDB;
end;

constructor TGarminDevice.Create;
begin
  inherited Create;
  ExploreList := TStringList.Create;
  ExploreList.NameValueSeparator := #9;
  ExploreList.Sorted := true;
  ExploreList.Duplicates := TDuplicates.dupIgnore;
  ExploreList.OwnsObjects := true;
end;

destructor TGarminDevice.Destroy;
begin
  ExploreList.Free;
  inherited Destroy;
end;

// Default paths. Will be overruled by reading GarminDevice.Xml
procedure TGarminDevice.Init(const AGarminModel: TGarminModel);
begin
  GarminModel       := AGarminModel;
  PartNumber        := NotApplicable;
  SoftwareVersion   := NotApplicable;
  SerialNumber      := NotApplicable;
  GpxPath           := DefGPXPath;
  POIPath           := DefPOIPath;
  AvoidancesChanged := 0;
  ExploreList.Clear;
  VehicleProfile    := Default(TVehicleProfile);
end;

procedure TGarminDevice.Init(const AModelDescription: string = '');
begin
  if (AModelDescription <> '') then
  begin
    ModelDescription := AModelDescription;
    Init(TModelConv.GetModelFromGarminDevice(Self));
  end
  else
  begin
    ModelDescription := Trip_StrUnknown;
    Init(TGarminModel.Unknown);
    TripsPathEnabled := false;
    GpxPathEnabled   := false;
    POIPathEnabled   := false;
  end;
end;

function TGarminDevice.ReadGarminDevice(const ProductName, DevicePath: string): boolean;
var
  XmlDoc: TXmlVSDocument;
  DeviceNode, ModelNode, MassStorageNode: TXmlVSNode;

  function GetPath(CheckNode: TXmlVSNode; AName, Direction, AExt: string): string;
  var
    NewPath: string;
    DataTypeNode, FileNode, LocationNode: TXmlVSNode;
  begin
    result := '';
    for DataTypeNode in CheckNode.ChildNodes do
    begin
      if not (SameText(FindSubNodeValue(DataTypeNode, 'Name'), AName)) then
        continue;
      for FileNode in DataTypeNode.ChildNodes do
      begin
        if (FindSubNodeValue(FileNode, 'TransferDirection') <> Direction) then
          continue;
        LocationNode := FileNode.Find('Location');
        if (Assigned(LocationNode)) and
           (SameText(FindSubNodeValue(LocationNode, 'FileExtension'), AExt)) then
        begin
          NewPath := ReplaceAll(FindSubNodeValue(LocationNode, 'Path'), ['\'], ['/']);
          exit(NewPath);
        end;
      end;
    end;
  end;

begin
  result := false;

  // Set defaults based on device description
  Init(ProductName);

  // Do we have the XML?
  if (FileExists(DevicePath)) then
  begin
    XmlDoc := TXmlVSDocument.Create;
    try
      XmlDoc.LoadFromFile(DevicePath);
      DeviceNode := XmlDoc.ChildNodes.Find('Device');
      if (DeviceNode = nil) then
        exit;
      SerialNumber := FindSubNodeValue(DeviceNode, 'Id');
      ModelNode := DeviceNode.Find('Model');
      if (ModelNode = nil) then
        exit;
      MassStorageNode := DeviceNode.Find('MassStorageMode');

      // Update model from GarminDevice.xml
      PartNumber := FindSubNodeValue(ModelNode, 'PartNumber');
      SoftwareVersion := FindSubNodeValue(ModelNode, 'SoftwareVersion');
      // In Model_Tab we always use this funny character u
      ModelDescription := ReplaceAll(FindSubNodeValue(ModelNode, 'Description'), ['zumo'], [Zumo_Name], [rfIgnoreCase]);
      GarminModel := TModelConv.GetModelFromGarminDevice(Self);

      // Get default GPX path
      if (Assigned(MassStorageNode)) then
      begin
        GpxPath := GetPath(MassStorageNode, 'GPSData', 'InputToUnit', 'gpx');
        POIPath := GetPath(MassStorageNode, 'CustomPOI', 'InputToUnit', 'gpi');
      end;
    finally
      XmlDoc.Free;
    end;
    result := true;
  end;
end;

function TGarminDevice.GetDetails: string;
begin
  result :=
  Format('%s%s%s', ['Model',              #9, ModelDescription]) + #10 +
  Format('%s%s%s', ['PartNumber',         #9, PartNumber]) + #10 +
  Format('%s%s%s', ['Version',            #9, SoftwareVersion]) + #10 +
  Format('%s%s%d', ['Android SDK',        #9, TJBuild_VERSION.JavaClass.SDK_INT]) + #10 +
  Format('%s%s%s', ['Serial',             #9, SerialNumber]) + #10 +
  Format('%s%s%s', ['Gpx path',           #9, SetProcessOptions.GpxPath]) + #10 +
  Format('%s%s%s', ['Gpx enabled',        #9, No_Yes[GpxPathEnabled]]) + #10 +
  Format('%s%s%s', ['Trips path',         #9, SetProcessOptions.TripsPath]) + #10 +
  Format('%s%s%s', ['Trips enabled',      #9, No_Yes[TripsPathEnabled]]) + #10+
  Format('%s%s%s', ['POI path',           #9, SetProcessOptions.POIPath]) + #10 +
  Format('%s%s%s', ['POI enabled',        #9, No_Yes[POIPathEnabled]]) + #10;
  if (VehicleProfile.Valid) then
    result := result +
    Format('%s%s%s', ['Profile',            #9, VehicleProfile.Name]) + #10 +
    Format('%s%s%d', ['Profile hash',       #9, VehicleProfile.Proposed_Hash]);
end;

procedure FDQuery(DevicePath, SQL: string;
                  out AFDConnection: TFDConnection;
                  out AFDQuery: TFDQuery);
begin
  AFDConnection := TFDConnection.Create(nil);
  AFDQuery := TFDQuery.Create(AFDConnection);
  AFDConnection.Params.Clear;
  AFDConnection.Params.AddPair('Database', DevicePath);
  AFDConnection.Params.AddPair('DriverID', 'SQLite');
  AFDConnection.LoginPrompt := false;
  AFDConnection.Connected := true;
  AFDQuery.Connection := AFDConnection;
  AFDQuery.Open(SQL);
end;

function TGarminDevice.ReadAvoidancesChanged(DevicePath: string): boolean;
var
  AFDConnection: TFDConnection;
  AFDQuery: TFDQuery;
begin
  result := false;

  if (TModelConv.ReadSettingsDB(GarminModel) = false) then
    exit;

  AvoidancesChanged := 0;
  FDQuery(DevicePath,
          'Select value from data_number ' + CRLF +
          'where context like ''%None%''' + CRLF +
          ' and name like ''%Avoid%''' + CRLF +
          ' and name like ''%Changed%''' + CRLF +
          ' limit 1;',
          AFDConnection, AFDQuery);
  try
    AFDQuery.First;
    AvoidancesChanged := AFDQuery.FieldByName('value').AsInteger;
    result := true;
  finally
    AFDQuery.Free;
    AFDConnection.Connected := false;
    AFDConnection.Free;
  end;
end;

// Save ProfileHashList in registry, from Explore.db
procedure TGarminDevice.ReadExploreMetaData(const JSONMetaData: string);
var
  JSONGuid: string;
  JSONProfileName: string;
  JSONModified: Cardinal;
  JSONHash: Cardinal;
  JSONProfile, JSONVAlue: TJSONValue;
begin
  JSONVAlue := TJSONObject.ParseJSONValue(JSONMetaData);
  try
    JSONProfile := JSONVAlue.FindValue('VehicleProfileData');
    if (JSONProfile = nil) then
      exit;

    JSONProfile.TryGetValue<string>('VehicleProfileGuid',JSONGuid);
    JSONProfile.TryGetValue<cardinal>('VehicleProfileHash', JSONHash);
    JSONProfile.TryGetValue<cardinal>('ModifiedDate', JSONModified);
    JSONProfile.TryGetValue<string> ('VehicleProfileName', JSONProfileName);
  finally
    JSONVAlue.Free;
  end;

  if (JSONGuid <> '') and
     (JSONHash <> 0) and
     (JSONProfileName = VehicleProfile.Name) and
     (JSONModified > VehicleProfile.Modified_Date) then
  begin
    VehicleProfile.Proposed_Hash := JSONHash;
    VehicleProfile.Modified_Date := JSONModified;
  end;
end;

function TGarminDevice.ReadExplore(DevicePath: string): boolean;
var
  AFDConnection: TFDConnection;
  AFDQuery: TFDQuery;
  FieldList: string;
  HasMetaData: boolean;
begin
  result := false;
  ExploreList.Clear;

  if (TModelConv.ReadExploreDB(GarminModel) = false) then
    exit;
  HasMetaData := TModelConv.ReadVehicleDB(GarminModel);

  FieldList := 'Name, hex(UUID) as UUID';
  if (HasMetaData) then
    FieldList := FieldList + ', MetaData';
  FDQuery(DevicePath,
          Format('Select %s from items where type = 4', [FieldList]),
          AFDConnection, AFDQuery);
  try
    AFDQuery.First;
    while (AFDQuery.Eof = false) do
    begin
      ExploreList.AddPair(AFDQuery.FieldByName('Name').AsString,
                          MkGuid(AFDQuery.FieldByName('UUID').AsString));
      if (HasMetaData) then
        ReadExploreMetaData(AFDQuery.FieldByName('MetaData').AsString);
      AFDQuery.Next;
    end;

    result := true;
  finally
    AFDQuery.Free;
    AFDConnection.Connected := false;
    AFDConnection.Free;
  end;
end;

function GetVehicleProfilesQuery(const Model: TGarminModel;
                                 const OrderBy: string): string;
begin
  case Model of
    TGarminModel.Tread2,
    TGarminModel.XT3:
      // SchemaVersion = 49
      // SchemaVersion = 52 With firmware 4.30
      result :=
        'select' + CRLF +
        '(select act."description:1" from properties_dbg act where act.value = v.vehicle_id and act."description:1" = ''active_profile'' ) as Status, ' + CRLF +
        'g.description as GUID, ' + CRLF +
        '(select e.value from properties_dbg e where e.key_id = g.key_id and e."description:1" like ''environmental%'' ) as Environmental, ' + CRLF +
        '(select a.value from properties_dbg a where a.key_id = g.key_id and a."description:1" like ''%avoidances%'' ) as Avoidances, ' + CRLF +
        '0 as Proposed_Hash,' + CRLF +
        '0 as Calculated_Hash,' + CRLF +
        'v.*' + CRLF +
        'from vehicle_profile v' + CRLF +
        'join properties_dbg g on (g.value = v.vehicle_id and g."description:1" = ''guid'') ' + CRLF +
        'order by ' + OrderBy;
    else
      // SchemaVersion = 39
      result :=
        'select' + CRLF +
        '(select ''active_profile'' from active_vehicle a where a.vehicle_id = v.vehicle_id) as Status, ' + CRLF +
        'v.Guid_Data as GUID, ' + CRLF +
        '0 as Environmental,' + CRLF +
        '0 as Proposed_Hash,' + CRLF +
        '0 as Calculated_Hash,' + CRLF +
        'v.*' + CRLF +
        'from vehicle_profile v';
  end;
end;

function TGarminDevice.ReadVehicleProfile(DevicePath: string): boolean;
var
  AFDConnection: TFDConnection;
  AFDQuery: TFDQuery;
begin
  VehicleProfile := Default(TVehicleProfile);
  result := false;
  FDQuery(DevicePath,
          GetVehicleProfilesQuery(GarminModel, VehicleProfileOrder),
          AFDConnection, AFDQuery);
  try
    AFDQuery.First;
    if (AFDQuery.Eof = false) then
    begin
      VehicleProfile.FromQuery(AFDQuery, GarminModel);
      VehicleProfile.Calculate_Proposed_Hash(GarminModel);
      result := true;
    end;
  finally
    AFDQuery.Free;
    AFDConnection.Connected := false;
    AFDConnection.Free;
  end;
end;

constructor TSetProcessOptions.Create(AGarminDevice: TGarminDevice);
begin
  inherited Create;
  FGarminDevice := AGarminDevice;
  SetDefaultPaths;
  SetupSettings;
end;

destructor TSetProcessOptions.Destroy;
begin
  FSettingsList.Free;
  inherited Destroy;
end;

procedure TSetProcessOptions.SetDefaultPaths;
begin
  FStorageId := InternalStorage;
  FSystemId := SystemId;
end;

procedure TSetProcessOptions.SetStorageId(AStorageId: string);
begin
  FStorageId := AStorageId;
end;

procedure TSetProcessOptions.SetSystemId(ASystemId: string);
begin
  FSystemId := ASystemId;
end;

function TSetProcessOptions.GetCatSymbol: string;
begin
  result := 'Symbol';
end;

function TSetProcessOptions.GetTripOptions: string;
begin
  result :=
    'Recalculation' + #10 +
    'No recalculation' + #10 +
    'Preserve track';
end;

function TSetProcessOptions.TripOption(ATripOption: string): TTripOption;
var
  TmpList: TStringList;
begin
  TmpList := TStringList.Create;
  try
    TmpList.Text := TripOptions;
    Result := TTripOption(TmpList.IndexOf(ATripOption));
  finally
    TmpList.Free;
  end;
end;

function TSetProcessOptions.GetPOISizes: string;
begin
  result :=
    'No POI''s' + #10 +
    '24x24' + #10 +
    '48x48' + #10 +
    '80x80';
end;

function TSetProcessOptions.GetFirstOption(AllOptions: string): string;
var
  Options: string;
begin
  Options := AllOptions;
  result := NextField(Options, #10);
end;

function TSetProcessOptions.GetColors: string;
begin
  result :=
    'Black' + #10 +
    'Blue' + #10 +
    'Cyan' + #10 +
    'DarkBlue' + #10 +
    'DarkCyan' + #10 +
    'DarkGray' + #10 +
    'DarkGreen' + #10 +
    'DarkMagenta' + #10 +
    'DarkRed' + #10 +
    'DarkYellow' + #10 +
    'Green' + #10 +
    'LightGray' + #10 +
    'Magenta' + #10 +
    'Red' + #10 +
    'Transparent' + #10 +
    'White' + #10 +
    'Yellow';
end;

procedure TSetProcessOptions.AddDefaultSetting(Item: string; Default: string = '');
begin
  if (FSettingsList.IndexOfName(Item) < 0) then
    FSettingsList.AddPair(Item, Default);
end;

procedure TSetProcessOptions.SetupSettings;
var
  VersionIndex: integer;
begin
  FSettingsPath := TPath.Combine([TPath.GetHomePath, 'Settings.ini'], false);
  FSettingsList := TStringList.Create;
  FSettingsList.NameValueSeparator := #9;
  if (FileExists(FSettingsPath)) then
    FSettingsList.LoadFromFile(FSettingsPath);

  // Delete version record, or clear all settings if the version does not match.
  VersionIndex := FSettingsList.IndexOfName(SettingsVersionKey);
  if (VersionIndex > -1) and
     (FSettingsList.ValueFromIndex[VersionIndex] = SettingsVersionValue) then
    FSettingsList.Delete(VersionIndex)
  else
    FSettingsList.Clear;

  AddDefaultSetting('---Display options---');
  AddDefaultSetting(PrefTripName,           'False');
  AddDefaultSetting(PrefCreateDate,         'False');

  AddDefaultSetting('#1');
  AddDefaultSetting('---GPX options---');
  AddDefaultSetting(PrefGPXSDCard,          'False');
  AddDefaultSetting(PrefTrackColor,         'DarkBlue');
  AddDefaultSetting(FuncFilterStripRoutes,  'False');
  AddDefaultSetting(FuncFilterTracks,       'False');
  AddDefaultSetting(FuncFilterWpts,         'False');

  AddDefaultSetting('#2');
  AddDefaultSetting('---Trip options---');
  AddDefaultSetting(FuncTripCreation,       GetFirstOption(TripOptions));
  AddDefaultSetting(PrefTransportMode,      NoChange);
  AddDefaultSetting(PrefCalculationMode,    NoChange);
  AddDefaultSetting(PrefAdventurousLevel,   NoChange);

  AddDefaultSetting('#3');
  AddDefaultSetting('---POI options---');
  AddDefaultSetting(PrefPOISDCard,          'False');
  AddDefaultSetting(PrefPOISize,            GetFirstOption(PoiSizes));
  AddDefaultSetting(FuncPOIVias,            'False');
  AddDefaultSetting(FuncPOIShapes,          'False');
end;

procedure TSetProcessOptions.SaveSettings;
begin
  LogDebug('TSetProcessOptions.SaveSettings', Format('%d', [FSettingsList.Count]) );
  TFile.WriteAllText(FSettingsPath, FSettingsList.Text + SettingsVersionKey + #9 + SettingsVersionValue + #10);
end;

function TSetProcessOptions.SettingEnabled(Item: string): boolean;
begin
  result := SameText(SettingsList.Values[Item], 'True');
end;

function TSetProcessOptions.POIEnabled: boolean;
begin
  result := (SettingsList.Values[PrefPOISize] <> SetProcessOptions.GetFirstOption(SetProcessOptions.PoiSizes));
end;

function TSetProcessOptions.GpxPath: string;
begin
  if (SettingEnabled(PrefGPXSDCard)) then
    result := TPath.Combine([CardStorage, DefGarminPath, DefGPXPath], false)
  else
    result := TPath.Combine([StorageId, FGarminDevice.GpxPath], false);
  LogDebug('TSetProcessOptions.GpxPath', result);
end;

function TSetProcessOptions.POIPath: string;
begin
  if (SettingEnabled(PrefPOISDCard)) then
    result := TPath.Combine([CardStorage, DefGarminPath, DefPOIPath, DefCustomPath], false)
  else
    result := TPath.Combine([StorageId, FGarminDevice.POIPath, DefCustomPath], false);
  LogDebug('TSetProcessOptions.POIPath', result);
end;

function TSetProcessOptions.SystemPath: string;
begin
  result := TPath.Combine([StorageId, SystemId], false);
  LogDebug('TSetProcessOptions.SystemPath', result);
end;

function TSetProcessOptions.TripsPath: string;
begin
  result := TPath.Combine([SystemPath, DefTripsPath], false);
  LogDebug('TSetProcessOptions.TripsPath', result);
end;

function TSetProcessOptions.GarminPath: string;
begin
  result := TPath.Combine([StorageId, DefGarminPath], false);
  LogDebug('TSetProcessOptions.GarminPath', result);
end;

function TSetProcessOptions.SqlLitePath: string;
begin
  result := TPath.Combine([SystemPath, DefSQLitePath], false);
  LogDebug('TSetProcessOptions.SqlLitePath', result);
end;

procedure TSetProcessOptions.SetAndroidProcessOptions(Sender: TObject);
begin
  with Sender as TProcessOptions do
  begin
    ProcessBegin := false;
    ProcessEnd := false;
    ProcessVia := false;
    ProcessShape := false;

    TripModel := TModelConv.Garmin2Trip(FGarminDevice.GarminModel);
    EnableTripOverview := false;
    // Trip creation mode
    TripOption := SetProcessOptions.TripOption(SettingsList.Values[FuncTripCreation]);
    // Set Track Color
    TrackColor := SettingsList.Values[PrefTrackColor];

    // XT2, XT3, Tread 2 Defaults
    VehicleProfileGuid := FGarminDevice.VehicleProfile.GUID;
    VehicleProfileHash := FGarminDevice.VehicleProfile.Proposed_Hash;
    VehicleId := FGarminDevice.VehicleProfile.Vehicle_Id;
    VehicleProfileTruckType := FGarminDevice.VehicleProfile.Truck_Type;
    VehicleProfileName := FGarminDevice.VehicleProfile.Name;
    AvoidancesChangedTimeAtSave := FGarminDevice.AvoidancesChanged;

    // Override transportation and calculation modes
    if (SettingsList.Values[PrefTransportMode] <> NoChange) then
      DefTransportMode := TTransportModeFuncs.TransPortMethod(SettingsList.Values[PrefTransportMode]);
    if (SettingsList.Values[PrefCalculationMode] <> NoChange) then
      DefCalculationMode := TRoutePrefFuncs.RoutePreference(SettingsList.Values[PrefCalculationMode], TripModel);
    if (SettingsList.Values[PrefAdventurousLevel] <> NoChange) then
      DefAdvLevel := TRoutePrefFuncs.AdvLevel(SettingsList.Values[PrefAdventurousLevel]);
    ExploreUUIDList := FGarminDevice.ExploreList;

    ProcessWayPtsFromRoute := POIEnabled;
    ProcessWayPtsInGpi := ProcessWayPtsFromRoute;
    ProcessViaPtsInGpi := ProcessWayPtsFromRoute and SettingEnabled(FuncPOIVias);
    ProcessShapePtsInGpi := ProcessWayPtsFromRoute and SettingEnabled(FuncPOIShapes);
    GPISymbolsDir := IncludeTrailingPathDelimiter(TPath.Combine(TPath.Combine([TPath.GetHomePath, 'Symbols', SettingsList.Values[PrefPOISize]], false)));
  end;
end;

initialization
begin
  TModelConv.SetupKnownDevices;
end;

end.
