unit UnitExplore;
{$DEFINE CUSTOMJSONFORMAT}

interface

uses
  System.Classes,
  Data.DB, Datasnap.DBClient;

type
  TExpl_Object = class(TObject)
    Expl_RecNo: integer;
    Expl_Item_Id: integer;
    Expl_UUID: string;
    Expl_Type: integer;
    Expl_Name: string;
    constructor Create(const ACds: TClientDataset = nil);
    function TempFile(const Id: string): string;
  end;

  TExpl_TrackPoint = packed record
    Lat:      integer;
    Lon:      integer;
    Unknown1: array[0..7] of byte;
    DateTime: cardinal;
    Ele:      single;
  end;

const
  CRLF = #10#13;
  Expl_ItemTable        = 'Items';
  Expl_TagsTable        = 'Tags';
  Expl_CollectionsTable = 'Collections';
  Expl_MaxElevation     = 10000;
  Expl_WptType          = 1;
  Expl_TrkType          = 2;
  Expl_RteType          = 4;
  Expl_AllTypes         = '1, 2, 4';
  Expl_All              = 'All';
  Expl_Unorganised      = 'Unorganised';
  Expl_ShowOnMap        = 'Show on Map';

  Expl_Item_Query       =
    'select t.collection_id,' + CRLF +
    't.included,' + CRLF +
    '(select case' + CRLF +
    '   when %s then ''' + Expl_All + '''' + CRLF +
    '   when c.name is null then ''' + Expl_Unorganised + '''' + CRLF +
    '   else c.name' + CRLF +
    'end) as collection_name,' + CRLF +
    'c.show_on_map,' + CRLF +
    'i.*' + CRLF +
    'from ' + Expl_ItemTable + ' i' + CRLF +
    'left outer join ' + Expl_TagsTable + ' t on (t.item_id = i.id and t.included <> 0)' + CRLF +
    'left outer join ' + Expl_CollectionsTable + ' c on (c.id = t.collection_id)' + CRLF +
    'where i.type in (' + Expl_AllTypes + ')' + CRLF +
    'group by collection_name, i.type, i.name' + CRLF +
    'order by collection_name, i.type, i.name';

  // Fields to hide in Explore info tab, but needed in code.
  Expl_Hide_Item_Fields: set of byte = [1, 2, 3, 4, 5];

  Expl_Collection_Query =
    'select' + CRLF +
    '(select case' + CRLF +
    '   when c.show_on_map > 0 then concat(c.name, '' (' + Expl_ShowOnMap + ')'') ' + CRLF +
    '   else c.name' + CRLF +
    'end) as collection,' + CRLF +
    '* from ' + Expl_TagsTable + ' t' + CRLF +
    'join ' + Expl_CollectionsTable + ' c on (c.id = t.collection_id)' + CRLF +
    'where t.included > 0';

procedure Expl_ExportToGPX(const CdsExploreDb: TClientDataSet;
                           const GPXFileName: string;
                           const RecNo: integer = -1);
procedure Expl_ParseJson(const JSonString: string; const AStrings: TStrings);
function Expl_VehicleType(const CdsExploreDb: TClientDataSet;
                          const Expl_Object: TExpl_Object): byte;

implementation

uses
  System.DateUtils, System.StrUtils, System.JSON, System.SysUtils, System.Generics.Collections, System.Masks,
  System.UITypes, System.Variants, System.Math,
  Vcl.Dialogs,
  UnitGpxDefs, UnitTripDefs, UnitVerySimpleXml, UnitStringUtils,
  UnitGarminDevice, UnitModelConv;

const
  IDLen: array[TGarminModel]        of integer = (4,  // XT
                                                  4,  // XT2
                                                  8,  // XT3
                                                  8,  // Tread 2
                                                  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  RecordStart: array[TGarminModel]  of integer = (40, // XT
                                                  40, // XT2
                                                  48, // XT3
                                                  48, // Tread 2
                                                  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  RecordLen: array[TGarminModel]    of integer = (8,  // XT
                                                  57, // XT2
                                                  57, // XT3
                                                  48, // Tread 2
                                                  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  BCTransportModeMap : array[0..9] of TIdentMapEntry = (
                                                 (Value: $03;               Name: 'RV'),
                                                 (Value: $04;               Name: 'Automotive'),
                                                 (Value: $05;               Name: 'RV'),
                                                 (Value: $06;               Name: 'RV'),
                                                 (Value: $07;               Name: 'Motorcycling'),
                                                 (Value: $08;               Name: 'ATV'),
                                                 (Value: $09;               Name: 'ATV'),
                                                 (Value: $0A;               Name: 'ATV'),
                                                 (Value: $0B;               Name: 'Automotive'),
                                                 (Value: $0C;               Name: 'Automotive')
                                                );

var
  FormatSettings: TFormatSettings;

constructor TExpl_Object.Create(const ACds: TClientDataset = nil);
begin
  Expl_RecNo := -1;
  Expl_Item_Id := -1;
  if not Assigned(ACds) then
    exit;
  Expl_RecNo := ACds.RecNo;
  Expl_Item_Id := ACds.FieldByName('id').AsInteger;
  Expl_UUID := Acds.FieldByName('uuid').DisplayText;
  Expl_Type := ACds.FieldByName('type').AsInteger;
  Expl_Name := Acds.FieldByName('name').DisplayText;
end;

function TExpl_Object.TempFile(const Id: string): string;
begin
  result := GetOSMTemp + Format('\%s_%s_%s_%s', [App_Prefix, Id, Expl_Name, GpxExtension]);
end;

function Expl_VehicleType(const CdsExploreDb: TClientDataSet;
                          const Expl_Object: TExpl_Object): byte;
var
  JSONMetaValue, JSONVehicleProfileData: TJSONValue;
begin
  result := 0;

  // Find record in CDS
  if (Expl_Object.Expl_RecNo < 1) or
     (Expl_Object.Expl_RecNo > CdsExploreDb.RecordCount) then
    exit;
  CdsExploreDb.RecNo := Expl_Object.Expl_RecNo;

  // Look in VehicleProfileData
  JSONMetaValue := TJSONObject.ParseJSONValue(CdsExploreDb.FieldByName('METADATA').AsString);
  if (JSONMetaValue = nil) then
    exit;

  try
    JSONVehicleProfileData := JSONMetaValue.FindValue('VehicleProfileData') as TJSONValue;
    if (JSONVehicleProfileData <> nil) then
      JSONVehicleProfileData.TryGetValue<byte>('VehicleType', result);
  finally
    JSONMetaValue.Free;
  end;
end;

{$IFDEF CUSTOMJSONFORMAT}
procedure Custom_ParseJson(const JSonParent: TJSONAncestor;
                           const AStrings: TStrings;
                           const Level: integer = 0);
var
  JSONValue: TJSONValue;
  JSONObject: TJSONObject;
  JSONArray: TJSONArray;
  JSONPair: TJSONPair;
  Indent: string;
begin
  Indent := DupeString(' ', Level);

  if (JSonParent is TJSONObject) then
  begin
    JSONObject := JSonParent as TJSONObject;
    AStrings.AddPair(Indent + '{', '');
    for JSONPair in JSONObject do
      Custom_ParseJson(JSONPair, AStrings, Level + 2);
    AStrings.AddPair(Indent + '}', '');
    exit;
  end;

  if (JSonParent is TJSONArray) then
  begin
    JSONArray := JSonParent as TJSONArray;
    AStrings.AddPair(Indent + '[', '');
    for JSONValue in JSONArray do
      Custom_ParseJson(JSONValue, AStrings, Level + 2);
    AStrings.AddPair(Indent + ']', '');
    exit;
  end;

  if (JSonParent is TJSONPair) then
  begin
    JSONPair := JSonParent as TJSONPair;
    if (JSONPair.JsonValue is TJSONObject) or
      (JSONPair.JsonValue is TJSONArray) then
    begin
      AStrings.AddPair(Indent + JSONPair.JsonString.Value, '');
      Custom_ParseJson(JSONPair.JsonValue, AStrings, Level);
    end
    else
      AStrings.AddPair(Indent + JSONPair.JsonString.Value, JSONPair.JsonValue.Value);
    exit;
  end;

  if (JSonParent is TJSONValue) then
  begin
    JSONValue := JSonParent as TJSONValue;
    AStrings.AddPair('', JSONValue.Value);
    exit;
  end;
end;

procedure Expl_ParseJson(const JSonString: string; const AStrings: TStrings);
var
  JSONMetaValue: TJSONValue;
begin
  AStrings.Clear;
  JSONMetaValue := TJSONObject.ParseJSONValue(JSonString);
  if (JSONMetaValue = nil) then
    exit;
  try
    Custom_ParseJson(JSONMetaValue, AStrings);
  finally
    JSONMetaValue.Free;
  end;
end;

{$ELSE}

procedure Expl_ParseJson(const JSonString: string; const AStrings: TStrings);
var
  JSONMetaValue: TJSONValue;
begin
  AStrings.Clear;
  JSONMetaValue := TJSONObject.ParseJSONValue(JsonString);
  try
    if (JSONMetaValue <> nil) then
      AStrings.Text := JSONMetaValue.Format(2);
  finally
    JSONMetaValue.Free;
  end;
end;

{$ENDIF}

procedure ExportWptsRec(const GPXRoot: TXmlVsNode;
                        const CdsExploreDb: TClientDataSet);
var
  Wpt: TXmlVSNode;
begin
  Wpt := GPXRoot.AddChild('wpt');
  Wpt.SetAttribute('lat', Coord2Float(CdsExploreDb.FieldByName('lat').AsInteger));
  Wpt.SetAttribute('lon', Coord2Float(CdsExploreDb.FieldByName('lon').AsInteger));
  Wpt.AddChild('time').NodeValue := DateToISO8601(TUnixDateConv.CardinalAsDateTime(CdsExploreDb.FieldByName('Creation_date').AsInteger), false);
  Wpt.AddChild('name').NodeValue := CdsExploreDb.FieldByName('name').AsString;
  Wpt.AddChild('cmt').NodeValue := CdsExploreDb.FieldByName('UUID').DisplayText;
end;

procedure ExportWpts(const GPXRoot: TXmlVsNode;
                     const CdsExploreDb: TClientDataSet;
                     const RecNo: integer = -1);
begin
  if(RecNo > -1) then
  begin
    cdsExploreDb.RecNo := RecNo;
    if (cdsExploreDb.FieldByName('type').AsInteger = Expl_WptType) then
      ExportWptsRec(GPXRoot, CdsExploreDb);
    exit;
  end;

  cdsExploreDb.Filter := Format('Type=%d', [Expl_WptType]);
  cdsExploreDb.Filtered := true;
  CdsExploreDb.First;
  while not CdsExploreDb.Eof do
  begin
    ExportWptsRec(GPXRoot, CdsExploreDb);

    CdsExploreDb.Next;
  end;
end;

procedure ExportRtesRec(const GPXRoot: TXmlVsNode;
                        const CdsExploreDb: TClientDataSet;
                        var ShowWarning: boolean);
var
  Rte, RtePt, ExtPt, RteExtPt, ViaPt: TXmlVSNode;
  MetaData: TField;
  Route_points: TField;
  JSONRouteValue: TJSONValue;
  JSONRouteArray: TJSONArray;
  JSONRtePt: TJSonValue;
  JSONRtePtName: TJSonValue;
  JSONRtePtType: TJSonValue;
  JSONMetaValue: TJSONValue;
  TruckType: integer;
  TransportMode: string;
  JSONMetaRoutePrefArray: TJSONArray;
  JSONMetaRoutePrefAdventurousModes: TJSONArray;
  RoutePreference: TRoutePreference;
  AdventurousMode: string;
  IsVia: boolean;
  Cnt: integer;
  ViaCnt: integer;
begin
  Route_points := CdsExploreDb.FindField('Route_points');
  if (Route_points = nil) then
    exit;
  MetaData := CdsExploreDb.FindField('MetaData');
  if (MetaData = nil) then
    exit;
  JSONRouteValue := TJSONObject.ParseJSONValue(Route_points.AsString);
  JSONMetaValue := TJSONObject.ParseJSONValue(MetaData.AsString);
  try
    Rte := GPXRoot.AddChild('rte');
    Rte.AddChild('name').NodeValue := CdsExploreDb.FieldByName('name').AsString;
    Rte.AddChild('cmt').NodeValue := CdsExploreDb.FieldByName('UUID').DisplayText;
    JSONMetaValue.FindValue('VehicleProfileData').TryGetValue<integer>('TruckType', TruckType);
    JSONMetaRoutePrefArray := JSONMetaValue.FindValue('RoutePrefData').FindValue('RoutePrefUdbMethods') as TJSONArray;
    JSONMetaRoutePrefAdventurousModes := JSONMetaValue.FindValue('RoutePrefData').FindValue('RoutePrefAdventurousModes') as TJSONArray;
    if not (IntToIdent(TruckType, TransportMode, BCTransportModeMap)) then
    begin
      TransportMode := NotApplicable;
      if (ShowWarning) then
      begin
        MessageDlg(Format('TransportMode unknown.%sCheck VehicleProfileData!', [#10]), TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
        ShowWarning := false;
      end;
    end;
    ExtPt := Rte.AddChild('extensions');
    RteExtPt := ExtPt.AddChild('gpxx:RouteExtension');
    RteExtPt.AddChild('gpxx:IsAutoNamed').NodeValue := 'false';
    RteExtPt.AddChild('gpxx:DisplayColor').NodeValue := Explore2GPXColor(CdsExploreDb.FieldByName('Color').AsInteger);
    ExtPt.AddChild('trp:Trip').AddChild('trp:TransportationMode').NodeValue := TransportMode;

    Cnt := 0;
    ViaCnt := 0;
    JSONRouteArray := JSONRouteValue as TJSONArray;
    for JSONRtePt in JSONRouteArray do
    begin
      RtePt := Rte.AddChild('rtept');
      RtePt.SetAttribute('lat', JSONRtePt.FindValue('Lat').AsType<string>);
      RtePt.SetAttribute('lon', JSONRtePt.FindValue('Lon').AsType<string>);
      JSONRtePtName := JSONRtePt.FindValue('Name');
      if (JSONRtePtName <> nil) then
        RtePt.AddChild('name').NodeValue := JSONRtePtName.AsType<string>
      else
      begin
        Inc(Cnt);
        RtePt.AddChild('name').NodeValue := Format('%s_%d', [CdsExploreDb.FieldByName('name').AsString, Cnt]);
      end;
      IsVia := false;
      JSONRtePtType := JSONRtePt.FindValue('Type');
      if (JSONRtePtType <> nil) then
        IsVia := (JSONRtePtType.AsType<integer> = 1);

      if (IsVia) then
      begin
        ExtPt := RtePt.AddChild('extensions');
        ViaPt := ExtPt.AddChild('trp:ViaPoint');

        if (Assigned(JSONMetaRoutePrefArray)) and
           (JSONMetaRoutePrefArray.Count > 0) and
           (ViaCnt < JSONMetaRoutePrefArray.Count) then
        begin
          RoutePreference := TRoutePreference(JSONMetaRoutePrefArray[ViaCnt].AsType<integer>);
          ViaPt.AddChild('trp:CalculationMode').NodeValue := TTripFuncs.Expl2GpxDesc(RoutePreference);

          if (RoutePreference in [TRoutePreference.rmAdventurous]) then
          begin
            if (Assigned(JSONMetaRoutePrefAdventurousModes)) and
               (JSONMetaRoutePrefAdventurousModes.Count > 0) and
               (ViaCnt < JSONMetaRoutePrefAdventurousModes.Count) and
               (IntToIdent(JSONMetaRoutePrefAdventurousModes[ViaCnt].AsType<integer>, AdventurousMode, AdvLevelMap)) then
              ExtPt.AddChild('tm:AdventurousLevel').NodeValue := AdventurousMode;
          end;
        end;
        Inc(ViaCnt);
      end
      else
        RtePt.AddChild('extensions').AddChild('trp:ShapingPoint');
    end;
  finally
    JSONRouteValue.Free;
    JSONMetaValue.Free;
  end;
end;

procedure ExportRtes(const GPXRoot: TXmlVsNode;
                     const CdsExploreDb: TClientDataSet;
                     const RecNo: integer = -1);
var
  ShowWarning: boolean;
begin
  ShowWarning := true;
  if(RecNo > -1) then
  begin
    cdsExploreDb.RecNo := RecNo;
    if (cdsExploreDb.FieldByName('type').AsInteger = Expl_RteType) then
      ExportRtesRec(GPXRoot, CdsExploreDb, ShowWarning);
    exit;
  end;

  cdsExploreDb.Filter := Format('Type=%d', [Expl_RteType]);
  cdsExploreDb.Filtered := true;
  CdsExploreDb.First;
  while not CdsExploreDb.Eof do
  begin
    ExportRtesRec(GPXRoot, CdsExploreDb, ShowWarning);

    CdsExploreDb.Next;
  end;
end;

// Determine Model from PartNumber
function ModelFromMeta(const CdsExploreDb: TClientDataSet): TGarminModel;
var
  MetaData: TField;
  JSONValue: TJSONValue;
  JSONPartNbr: TJSONValue;
  TmpGarminDevice: TGarminDevice;
begin
  result := TGarminModel.Unknown;

  // Lookup model from part number
  MetaData := CdsExploreDb.FindField('Metadata');
  if (MetaData <> nil) then
  begin
    JSONVAlue := TJSONObject.ParseJSONValue(MetaData.AsString);
    TmpGarminDevice := TGarminDevice.Create;
    try
      JSONPartNbr := JSONVAlue.FindValue('PartNumber');
      if (JSONPartNbr <> nil) and
         (JSONPartNbr.AsType<string> <> '') then
      begin
        TmpGarminDevice.Init;
        TmpGarminDevice.PartNumber := JSONPartNbr.AsType<string>;
        result := TModelConv.GetModelFromGarminDevice(TmpGarminDevice);
      end;
    finally
      JSONValue.Free;
      TmpGarminDevice.Free;
    end;
  end;
  // Use currently selected model as fallback
  if (result = TGarminModel.Unknown) then
    result := TModelConv.Display2Garmin(TModelConv.GetCurrentDevice);
end;

procedure ShowTrkWarning(var ShowWarning: boolean);
begin
  if (ShowWarning) then
  begin
    MessageDlg('TrackPoints has unexpected format!', TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
    ShowWarning := false;
  end;
end;

procedure ExportTrksRec(const GPXRoot: TXmlVsNode;
                        const CdsExploreDb: TClientDataSet;
                        const GarminModel: TGarminModel;
                        var ShowWarning: boolean);
var
  Trk, TrkSeg, TrkPt: TXmlVSNode;
  TrackPoints: TField;
  MemoryStream: TMemoryStream;
  Cnt: integer;
  LId: cardinal;
  Id: array[0..21] of AnsiChar;
  Flags: array[0..9] of byte;
  TrkPts: word;
  Expl_TrackPoint: TExpl_TrackPoint;
  Lat, Lon: string;
  MaxRecSize: integer;
  SavePos: int64;
begin
  TrackPoints := CdsExploreDb.FindField('Track_Points');
  if (TrackPoints = nil) then
    exit;

  MemoryStream := TMemoryStream.Create;
  try
    MemoryStream.Size := Length(TrackPoints.AsBytes);
    MemoryStream.Seek(0, TSeekOrigin.soBeginning);
    MemoryStream.WriteBuffer(TrackPoints.AsBytes, Length(TrackPoints.AsBytes));

    MemoryStream.Seek(0, TSeekOrigin.soBeginning);
    MemoryStream.Read(LId, SizeOf(LId));
    if (Lid <> SizeOf(Id)) then
    begin
      ShowTrkWarning(ShowWarning);
      exit;
    end;

    case GarminModel of
      TGarminModel.XT,
      TGarminModel.XT2:;
      else
        MemoryStream.Seek(SizeOf(Cardinal), TSeekOrigin.soCurrent);
    end;
    MemoryStream.Read(Id, SizeOf(Id));
    if (Id <> 'serialization::archive') then
    begin
      ShowTrkWarning(ShowWarning);
      exit;
    end;

    MemoryStream.Read(Flags, SizeOf(Flags));
    MemoryStream.Read(TrkPts, SizeOf(TrkPts));
    MemoryStream.Seek(RecordStart[GarminModel], TSeekOrigin.soBeginning);
    if ((MemoryStream.Size - MemoryStream.Position) < (TrkPts * RecordLen[GarminModel])) then
    begin
      ShowTrkWarning(ShowWarning);
      exit;
    end;

    MaxRecSize := Min(SizeOf(Expl_TrackPoint), RecordLen[GarminModel]);

    Trk := GPXRoot.AddChild('trk');
    Trk.AddChild('name').NodeValue := CdsExploreDb.FieldByName('name').AsString;
    Trk.AddChild('cmt').NodeValue := CdsExploreDb.FieldByName('UUID').DisplayText;
    Trk.AddChild('extensions').AddChild('gpxx:TrackExtension').AddChild('gpxx:DisplayColor').NodeValue :=
      Explore2GPXColor(CdsExploreDb.FieldByName('Color').AsInteger);
    TrkSeg := Trk.AddChild('trkseg');

    for Cnt := 0 to TrkPts -1 do
    begin
      SavePos := MemoryStream.Position;
      Expl_TrackPoint := Default(TExpl_TrackPoint);
      MemoryStream.Read(Expl_TrackPoint, MaxRecSize);

      // Add Trackpoint to XML
      TrkPt := TrkSeg.AddChild('trkpt');
      Lat := Coord2Float(Expl_TrackPoint.Lat);
      Lon := Coord2Float(Expl_TrackPoint.Lon);
      if (ValidLatLon(Lat, Lon) = false) then
      begin
        ShowTrkWarning(ShowWarning);
        exit;
      end;

      Trkpt.SetAttribute('lat', Lat);
      Trkpt.SetAttribute('lon', Lon);
      if (Abs(Expl_TrackPoint.Ele) < Expl_MaxElevation) then
        Trkpt.AddChild('ele').NodeValue := FormatFloat('####0.00', Expl_TrackPoint.Ele, FormatSettings);
      if (Expl_TrackPoint.DateTime > 0) and
         (Expl_TrackPoint.DateTime < $ffffffff) then
        Trkpt.AddChild('time').NodeValue := DateToISO8601(TUnixDateConv.CardinalAsDateTime(Expl_TrackPoint.DateTime), false);

      MemoryStream.Seek(SavePos + RecordLen[GarminModel], TSeekOrigin.soBeginning);
    end;
  finally
    MemoryStream.Free;
  end;
end;

procedure ExportTrks(const GPXRoot: TXmlVsNode;
                     const CdsExploreDb: TClientDataSet;
                     const RecNo: integer = -1);
var
  GarminModel: TGarminModel;
  ShowWarning: boolean;
begin
  ShowWarning := true;
  if(RecNo > -1) then
  begin
    cdsExploreDb.RecNo := RecNo;
    if (cdsExploreDb.FieldByName('type').AsInteger = Expl_TrkType) then
    begin
      GarminModel := ModelFromMeta(CdsExploreDb);
      ExportTrksRec(GPXRoot, CdsExploreDb, GarminModel, ShowWarning);
    end;
    exit;
  end;

  cdsExploreDb.Filter := Format('Type=%d', [Expl_TrkType]);
  cdsExploreDb.Filtered := true;
  CdsExploreDb.First;
  while not CdsExploreDb.Eof do
  begin
    GarminModel := ModelFromMeta(CdsExploreDb);
    ExportTrksRec(GPXRoot, CdsExploreDb, GarminModel, ShowWarning);

    CdsExploreDb.Next;
  end;
end;

procedure Expl_ExportToGPX(const CdsExploreDb: TClientDataSet;
                           const GPXFileName: string;
                           const RecNo: integer = -1);

var
  GPXXml: TXmlVSDocument;
  GPXRoot: TXmlVSNode;
begin
  DeleteFile(GPXFileName);
  GPXXml := TXmlVSDocument.Create;
  GPXRoot := InitGarminGpx(GPXXml);
  try
    ExportWpts(GPXRoot, CdsExploreDb, RecNo);
    ExportRtes(GPXRoot, CdsExploreDb, RecNo);
    ExportTrks(GPXRoot, CdsExploreDb, RecNo);
  finally
    CdsExploreDb.Filter := '';
    CdsExploreDb.Filtered := false;
    GPXXml.SaveToFile(GPXFileName);
    GPXXml.Free;
  end;
end;

initialization
begin
  FormatSettings := GetLocaleSetting;
end;

end.
