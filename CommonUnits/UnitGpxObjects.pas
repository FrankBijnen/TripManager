unit UnitGPXObjects;

interface

uses
  System.Classes,
  UnitVerySimpleXml,
{$IFDEF KML}
  kml_helper,
{$ENDIF}
{$IFDEF MAPUTILS}
  UnitMapUtils,
{$ENDIF}
{$IFDEF TRIPOBJECTS}
  UnitTripDefs, UnitTripObjects,
{$ENDIF}
{$IFDEF GEOCODE}
  UnitGeoCode,
{$ENDIF}
{$IFDEF GPI}
  UnitGPI,
{$ENDIF}
  UnitGpxDefs,
  UnitProcessOptions
{$IFDEF FRAMEWORK_VCL}
  , UFrmSelectGpx
{$ELSE}
  , UnitLogCat
{$ENDIF}
  ;

type
  TGPXFiles = array of string;

  TGPXFile = class
  private
    FWayPointList: TXmlVSNodeList;          // All Original way point
    FWayPointFromRouteList: TXmlVSNodeList; // Used in CreateWaypoints and CreatePoi. Has Categories. Only private
    FRouteViaPointList: TXmlVSNodeList;     // Used in CreateOSM(Points), CreateKml, CreatePoly. Exposed public
    FTrackList: TXmlVSNodeList;             // All tracks. Can be created from calculated routes
    FWayPointsProcessedList: TStringList;   // To prevent duplicate Way points

    PrevTrackCoords: TCoords;
    CurrentTrack: TXmlVSNode;
    CurrentViaPointRoute: TXmlVSNode;
    CurrentWayPointFromRoute: TXmlVSNode;
    CurrentRouteTrackName: string;
    ShapingPointCnt: integer;               // Counter of all <trp:ShapingPoint>. Seqnr of name
    LegCnt: integer;

    CurrentCoord: TCoords;
    TotalDistance: double;
    CurrentDistance: double;
    MinTrackDistKms: double;
    PrevCoord: TCoords;

    FXmlDocument: TXmlVSDocument;
    FOutDir: string;
    FOnFunctionPrefs: TNotifyEvent;
    FOnSavePrefs: TNotifyEvent;
    FOutStringList: TStringList;
    FSubClassList: TStringList;
    FBaseFile: string;
    FGPXFile: string;
{$IFDEF TRIPOBJECTS}
    FSeqNo: cardinal;
    FTripList: TTripList;
{$ENDIF}
    FProcessOptions: TProcessOptions;
    function DistanceFormat(Distance: double): string;
    function DebugCoords(Coords: TXmlVSAttributeList): string;
    function TrackSelectedColor(GPXName, GPXType: string): string;
    function GetTrackColor(ANExtension: TXmlVsNode): string;
{$IFDEF FRAMEWORK_VCL}
    function GetFirstSubClass(const ExtensionNode: TXmlVSNode): string;
    function MapSegFromSubClass(const CalculatedSubclass: string): integer;
{$ENDIF}
    function WayPointNotProcessed(WayPoint: TXmlVSNode): boolean;
{$IFDEF GPI}
    function GPXWayPoint(ACatId, ABmpId, AMediaId, AMp3Id: integer; AWayPoint: TXmlVSNode): TGPXWayPoint;
    function GetSpeedFromName(WptName: string): integer;
    function GPXBitMap(WayPoint: TXmlVSNode): TGPXBitmap;
    function GPXCategory(Category: string): TGPXCategory;
{$ENDIF}
    procedure FreeGlobals;
    procedure CreateGlobals;
    procedure ClearGlobals;
    procedure ProcessGPX(GPXFiles: TGPXFiles);

    procedure ComputeDistance(RptNode: TXmlVSNode);
    procedure ClearSubClass(ANode: TXmlVSNode);
    procedure UnglitchNode(RtePtNode, ExtensionNode: TXmlVSNode; ViaPtName: string);
    procedure EnsureSubNodeAfter(ANode: TXmlVSNode; ChildNode: string; const AfterNodes: array of string);
    procedure RenameSubNode(RtePtNode: TXmlVSNode; const NodeName:string; const NewName: string);
    procedure LookUpAddrRtePt(RtePtNode: TXmlVSNode);
    procedure RenameNode(RtePtNode: TXmlVSNode; const NewName: string = '');
    procedure AddRouteCategory(const ExtensionsNode: TXmlVsNode;
                               const NS, Symbol, Route: string);
    procedure ReplaceAutoName(const ExtensionsNode: TXmlVsNode; const AutoName: string);
    procedure ReplaceCategory(const ExtensionsNode: TXmlVsNode; const NS, Category: string);
    procedure ReplaceAddrWayPt(ExtensionsNode: TXmlVSNode; const NS: string);
    procedure AddWptPoint(const ChildNode: TXmlVsNode;
                          const RtePtNode: TXmlVsNode;
                          const WayPointName: string;
                          const ProcessPointType: TProcessPointType;
                          const Symbol: string = '';
                          const Description: string = '');
    procedure AddRouteExtensions(const RtePtNode, ExtensionsNode: TXmlVsNode;
                                 const ProcessPointType: TProcessPointType);

    procedure AddWayPointFromRoute(const RtePtNode: TXmlVsNode;
                                   const WayPointName: string;
                                   const ProcessPointType: TProcessPointType;
                                   const Symbol: string;
                                   const Category: string;
                                   const Route: string);
    procedure AddViaOrShapePoint(const RtePtNode: TXmlVsNode;
                                 const ViaOrShapingPointName: string;
                                 const Symbol: string;
                                 const ProcessPointType: TProcessPointType;
                                 const Category: string);

    procedure AddBeginPoint(const RtePtNode: TXmlVsNode;
                            const ViaPointName: string;
                            const Symbol: string);
    procedure AddEndPoint(const RtePtNode: TXmlVsNode;
                          const ViaPointName: string;
                          const Symbol: string);
    procedure AddViaPoint(const RtePtNode: TXmlVsNode;
                          const ViaPointName: string;
                          const Symbol: string);
    procedure AddShapingPoint(const RtePtNode: TXmlVsNode;
                              const ShapingPointName: string;
                              const Symbol: string);
    procedure AddWayPoint(const RtePtNode: TXmlVsNode;
                          const WayPointName: string);
    procedure AddTrackPoint(const RptNode: TXmlVsNode; const ExtensionNode: TXmlVsNode = nil);
    procedure ProcessRtePt(const RtePtNode: TXmlVsNode;
                           const RouteName: string;
                           const Cnt, LastCnt: integer);
    procedure ProcessRte(const RteNode: TXmlVSNode);
    procedure ProcessTrk(const TrkNode: TXmlVSNode);
    procedure ProcessWpt(const WptNode: TXmlVSNode);
    procedure ProcessGPXNode(GpxNode: TXmlVSNode);
    procedure ProcessRootNode(RootNode: TXmlVSNode);
    procedure StripRtePt(const RtePtNode: TXmlVSNode);
    procedure StripRte(const RteNode: TXmlVSNode);
{$IFDEF TRIPOBJECTS}
    procedure ProcessGeometry(const GeometryNode: TXmlVSNode);
    function BuildSubClassesList(const RtePts: TXmlVSNodeList): boolean;
    procedure CreateLocations(Locations: TmLocations; RtePts: TXmlVSNodeList);
    procedure UpdateTemplate(const TripName: string; RouteCnt, ParentTripId: cardinal; RtePts: TXmlVSNodeList);
{$ENDIF}
  protected
    function MapSegRoadExclBit(const ASubClass: string): string;
    procedure BuildSubClasses(const ARtePt: TXmlVSNode;
                              const DistOKMeters: double;
                              const SCType: TSubClassType);
    procedure CloneAttributes(FromNode, ToNode: TXmlVsNode);
    procedure CloneSubNodes(FromNodes, ToNodes: TXmlVsNodeList);
    procedure CloneNode(FromNode, ToNode: TXmlVsNode);
    function GetSelected(const Preferred: string): TXmlVSNodeList;
    function GetSelectedTracks: TXmlVSNodeList;
    function GetSelectedRoutes: TXmlVSNodeList;
    function GetSelectedWayPts: boolean;
    procedure Track2OSMTrackPoints(Track: TXmlVSNode;
                                   var TrackId: integer;
                                   TrackStringList: TStringList);
    procedure Track2FITTrackPoints(Track: TXmlVSNode;
                                   var TrackId: integer;
                                   TrackStringList: TStringList);
    property XmlDocument: TXmlVSDocument read FXmlDocument;
  public
{$IFDEF FRAMEWORK_VCL}
    var FrmSelectGpx: TFrmSelectGPX;
{$ENDIF}
    constructor Create(const GPXFile:string;
                       const FunctionPrefs, SavePrefs: TNotifyEvent); overload;
    constructor Create(const GPXFile:string;
                       const OutDir: string;
                       const FunctionPrefs, SavePrefs: TNotifyEvent;
                       const OutStringList: TStringList = nil;
                       const SeqNo: cardinal = 0); overload;
    destructor Destroy; override;
    procedure AddSelectTracks(const TagsToShow: TTagsToShow);
    function ShowSelectTracks(const TagsToShow: TTagsToShow;
                              const Caption, SubCaption, CheckMask: string;
                              const AGetPreviewInfo: TOnGetPreviewInfo): boolean;
    procedure DoPostProcess;
    procedure WriteTrack2XML(TracksRoot, Track: TXmlVSNode; DisplayColor: string);
    function SaveSelectionAsXML(const OutFile: string): integer;
    procedure DoCreateTracks;
    procedure DoCreateWayPoints;
    procedure DoCreatePOI;
    procedure DoCreateKML;
    procedure DoCreateCalc(const RouteName, TransportMode, CalculationMode, OutFile: string;
                           const IncludeRoute, AutoShapingPoints: boolean;
                           const GeoApifyRecords: TGeoApifyRecords);
    procedure DoCreateHTML;
    procedure DoCreateKurviger;
    procedure DoCreateOSMPoints;
    procedure DoCreatePOLY;
    procedure DoCreateFITPoints;
    procedure DoCreateRoutes;
    procedure DoCreateCompleteRoutes;
    procedure DoCreateTrips;
{$IFDEF TRIPOBJECTS}
    procedure ProcessTrip(const RteNode: TXmlVSNode; RouteCnt, ParentTripId: Cardinal);
{$ENDIF}
    procedure FixCurrentGPX;
    procedure AnalyzeGpx(AllGPXFiles: TGPXFiles = []);
    function ProcessTrackLogs(const TempFiles: TGPXFiles;
                              const OutDir: string;
                              const AStatusBar: TObject = nil): string;
    property SubClassList: TStringList read FSubClassList;
    property WayPointList: TXmlVSNodeList read FWayPointList;
    property RouteViaPointList: TXmlVSNodeList read FRouteViaPointList;
    property TrackList: TXmlVSNodeList read FTrackList;
    property WayPointFromRouteList: TXmlVSNodeList read FWayPointFromRouteList;
    property ProcessOptions: TProcessOptions read FProcessOptions write FProcessOptions;
    class procedure PerformFunctions(const AllFuncs: array of TGPXFunc;
                                     const GPXFile:string;
                                     const FunctionPrefs, SavePrefs: TNotifyEvent;
                                     const ForceOutDir: string = '';
                                     const OutStringList: TStringList = nil;
                                     const SeqNo: cardinal = 0);
    class function CmdLinePostProcess(SetPrefsEvent: TNotifyEvent): boolean;
end;

implementation

uses
  System.SysUtils, System.TypInfo, System.DateUtils, System.StrUtils, System.IOUtils, System.UITypes,
  System.Math,
  System.Generics.Defaults, System.Generics.Collections,
  Xml.VerySimple,
  Xml.XMLIntf,
{$IFDEF OSMMAP}
  UnitOSMMap,
{$ENDIF}

{$IFDEF FRAMEWORK_VCL}
  Winapi.Windows,
  Vcl.ComCtrls,
  Vcl.Dialogs,
{$IFDEF TRIPOBJECTS}
  UnitModelConv,
{$ENDIF}
  UnitRedirect,
{$ENDIF}
  UnitStringUtils;

type
  TTimedXmlVSNode = class(TObject)
    FDateTime: string;
    FXmlNode: TXmlVSNode;
    constructor Create(AnXmlNode: TXmlVSNode);
  end;
  TDayList = TObjectList<TTimedXmlVSNode>;


// Not configurable
const
  DebugComments: string = 'False';
  UniqueTracks: boolean = true;
  DeleteWayPtsInRoute: boolean = true;    // Remove Waypoints from stripped routes
  DeleteTracksInRoute: boolean = true;    // Remove Tracks from stripped routes
  UnglitchTreshold: double = 0.0005;      // In Km. ==> 50 Cm

var
  FormatSettings: TFormatSettings;

constructor TTimedXmlVSNode.Create(AnXmlNode: TXmlVSNode);
begin
  FXmlNode := AnXmlNode;
  FDateTime := FindSubNodeValue(AnXmlNode, 'time');
end;

function TGPXfile.DistanceFormat(Distance: double): string;
begin
  if (Distance < 100) then
    result := '%4.1f'
  else if (Distance < 1000) then
    result := '%3.0f'
  else
    result := '%4.0f';
  result := result + ' ' + ProcessOptions.DistanceStr;
end;

function TGPXfile.DebugCoords(Coords: TXmlVSAttributeList): string;
var
  LastSub, Hex, LatLon: string;
  Coord: TCoords;
begin
  Coord.FromAttributes(Coords);
  Hex := IntToHex(Float2Coord(Coord.Lat), 8);
  LatLon := Hex + ' = ' + Debug_Coord2Float(Float2Coord(Coord.Lat));
  LastSub := Copy(Hex, 5, 2) + Copy(Hex, 3, 2);
  result := Copy(Hex, 1, 2);
  Hex := IntToHex(Float2Coord(Coord.Lon),8);
  LatLon := LatLon + ' ' + Hex + ' = ' + Debug_Coord2Float(Float2Coord(Coord.Lon));
  LastSub := LastSub + Copy(Hex, 5, 2) + Copy(Hex, 3, 2);
  result := result + Copy(Hex, 1, 2) + 'xx';
  result := result + LastSub + ' ' + LatLon;
end;

procedure TGPXfile.FreeGlobals;
begin
{$IFDEF FRAMEWORK_VCL}
  FrmSelectGpx.Free;
{$ENDIF}
  FProcessOptions.Free;
  FreeAndNil(FRouteViaPointList);
  FreeAndNil(FWayPointFromRouteList);
  FreeAndNil(FWayPointList);
  FreeAndNil(FTrackList);
  FreeAndNil(FWayPointsProcessedList);
  FSubClassList.Free;
  FreeAndNil(FXmlDocument);
end;

procedure TGPXfile.CreateGlobals;
begin
  FProcessOptions := TProcessOptions.Create(FOnFunctionPrefs, FOnSavePrefs);
  MinTrackDistKms := ProcessOptions.GetMinTrackDistKms;
  FRouteViaPointList := TXmlVSNodeList.Create;
  FWayPointFromRouteList := TXmlVSNodeList.Create;
  FWayPointList := TXmlVSNodeList.Create;
  FTrackList := TXmlVSNodeList.Create;
  FWayPointsProcessedList := TStringList.Create;
  FSubClassList := TStringList.Create;
  FXmlDocument := TXmlVSDocument.Create;
{$IFDEF FRAMEWORK_VCL}
  FrmSelectGpx := TFrmSelectGPX.Create(nil);
{$ENDIF}
end;

procedure TGPXfile.ClearGlobals;
begin
  FXmlDocument.Clear;
  FRouteViaPointList.Clear;
  FWayPointFromRouteList.Clear;
  FWayPointList.Clear;
  FTrackList.Clear;
  FWayPointsProcessedList.Clear;
end;

function TGPXfile.MapSegRoadExclBit(const ASubClass: string): string;
var
  RoadIdHex: Cardinal;
begin
  // It is believed that the RoadId contains Flags. Mask them out
  RoadIdHex := StrToIntDef('$' + Copy(ASubClass, 13, 8), 0) and MapSegRoadMask;
  result := UpperCase(Copy(ASubClass, 5, 8) + IntToHex(RoadIdHex, 8));
end;

procedure TGPXfile.BuildSubClasses(const ARtePt: TXmlVSNode;
                                   const DistOKMeters: double;
                                   const SCType: TSubClassType);

  procedure AddSubClass(const GpxxRptNode: TXmlVSNode; const CurType: TSubClassType = [scCompare]);
  var
    CMapSegRoad: string;
    KeepBegin: boolean;
    KeepEnd: boolean;
  begin
    CMapSegRoad := FindSubNodeValue(GpxxRptNode, 'gpxx:Subclass');
    if (CMapSegRoad <> '') then
    begin
      if (scCompare in SCType) then
        CMapSegRoad := MapSegRoadExclBit(CMapSegRoad) // For compare only mapsegment and roadid
      else
      begin
        if (Copy(CMapSegRoad, 21, 4) = LeaveRoutePoint) then   // Complete subclass
        begin
          KeepBegin := ((scFirst in SCType) and
                        (scFirst in CurType));
          if not KeepBegin then
            exit;
        end;

        if (Copy(CMapSegRoad, 21, 4) = ApproachRoutePoint) then
        begin
          KeepEnd :=  ((ScLast in SCType) and
                       (ScLast in CurType));
          if not KeepEnd then
            exit;
        end;

      end;
      FSubClassList.AddObject(CMapSegRoad, GpxxRptNode);
    end;
  end;

  //Add subclasses from previous segment with Distance < DistOK from this Rtept
  procedure AddPreviousSegment;
  var
    ScanGpxxRptNode: TXmlVSNode;
    RtePtCoord, GpxxRptCoord: TCoords;
    PrevRtePt: TXmlVSNode;
    ThisDist: double;
  begin
    PrevRtePt := ARtePt.PreviousSibling;
    if (PrevRtePt = nil) then
      exit;

    RtePtCoord.FromAttributes(ARtePt.AttributeList);
    ScanGpxxRptNode := GetLastGpxxRptNode(PrevRtePt);
    while (ScanGpxxRptNode <> nil) do
    begin
      GpxxRptCoord.FromAttributes(ScanGpxxRptNode.AttributeList);
      ThisDist := CoordDistance(RtePtCoord, GpxxRptCoord, TDistanceUnit.duKm);
      if (ThisDist > DistOKMeters) then
        break;
      AddSubClass(ScanGpxxRptNode);

      ScanGpxxRptNode := ScanGpxxRptNode.PreviousSibling;
    end;
  end;

  // Add subclasses from this segment
  procedure AddCurrentSegment;
  var
    ScanGpxxRptNode: TXmlVSNode;
    SegmentCnt: integer;
    CurType: TSubClassType;
  begin
    ScanGpxxRptNode := GetFirstGpxxRptNode(ARtePt);
    SegmentCnt := 0;
    while (ScanGpxxRptNode <> nil) do
    begin
      CurType := [];
      if (SegmentCnt = 0) then
        Include(CurType, scFirst);
      if (ScanGpxxRptNode.NextSibling = nil) then
        Include(CurType, ScLast);
      Inc(SegmentCnt);

      AddSubClass(ScanGpxxRptNode, CurType);

      ScanGpxxRptNode := ScanGpxxRptNode.NextSibling;
    end;
  end;

  //Add subclasses from next segment with Distance < DistOK from next Rtept
  procedure AddNextSegment;
  var
    ScanGpxxRptNode: TXmlVSNode;
    RtePtCoord, GpxxRptCoord: TCoords;
    NextRtePt: TXmlVSNode;
    ThisDist: double;
  begin
    NextRtePt := ARtePt.NextSibling;
    if (NextRtePt = nil) then
      exit;

    RtePtCoord.FromAttributes(NextRtePt.AttributeList);
    ScanGpxxRptNode := GetFirstGpxxRptNode(NextRtePt);
    while (ScanGpxxRptNode <> nil) do
    begin
      GpxxRptCoord.FromAttributes(ScanGpxxRptNode.AttributeList);
      ThisDist := CoordDistance(RtePtCoord, GpxxRptCoord, TDistanceUnit.duKm);
      if (ThisDist > DistOKMeters) then
        break;

      AddSubClass(ScanGpxxRptNode);

      ScanGpxxRptNode := ScanGpxxRptNode.NextSibling;
    end;
  end;

begin
  if (scCompare in SCType) then
  begin
    FSubClassList.Clear;

    AddPreviousSegment;

    AddCurrentSegment;

    AddNextSegment;
  end
  else
    AddCurrentSegment;
end;

procedure TGPXfile.CloneAttributes(FromNode, ToNode: TXmlVsNode);
var
  Attribute: TXmlVSAttribute;
begin
  for Attribute in FromNode.AttributeList do
    ToNode.SetAttribute(Attribute.Name, Attribute.Value);
end;

procedure TGPXfile.CloneSubNodes(FromNodes, ToNodes: TXmlVsNodeList);
var
  SubNode, ToSubNode: TXmlVsNode;
begin
  for SubNode in FromNodes do
  begin
    ToSubNode := ToNodes.Add(SubNode.Name);
    ToSubNode.NodeType := SubNode.NodeType;
    ToSubNode.NodeValue := SubNode.NodeValue;
    CloneAttributes(SubNode, ToSubNode);
    CloneSubNodes(SubNode.ChildNodes, ToSubNode.ChildNodes);
  end;
end;

procedure TGPXfile.CloneNode(FromNode, ToNode: TXmlVsNode);
begin
  ToNode.NodeType := FromNode.NodeType;
  CloneAttributes(FromNode, ToNode);
  CloneSubNodes(FromNode.ChildNodes, ToNode.ChildNodes);
end;

procedure TGPXfile.EnsureSubNodeAfter(ANode: TXmlVSNode; ChildNode: string; const AfterNodes: array of string);
var
  Pos: integer;
  AfterNode: string;
begin
  if (ANode.Find(ChildNode) = nil) then
  begin
    for AfterNode in AfterNodes do
    begin
      Pos := ANode.FindPos(AfterNode);
      if (Pos <> -1) then
      begin
        ANode.InsertChild(ChildNode, Pos +1);
        exit;
      end;
    end;
    ANode.InsertChild(ChildNode, 0); // Add first
  end;
end;

function TGPXfile.TrackSelectedColor(GPXName, GPXType: string): string;
begin
{$IFDEF FRAMEWORK_VCL}
  result := FrmSelectGPX.TrackSelectedColor(GPXName, GPXType);
{$ELSE}
  result := ProcessOptions.TrackColor;
{$ENDIF}
end;

function TGPXfile.GetTrackColor(ANExtension: TXmlVsNode): string;
begin
  result := '';
  if (ANExtension <> nil) then
    result := FindSubNodeValue(ANExtension, 'gpxx:DisplayColor');
  if (result = '') then
    result := ProcessOptions.DefTrackColor;
end;

{$IFDEF FRAMEWORK_VCL}
function TGPXfile.GetFirstSubClass(const ExtensionNode: TXmlVSNode): string;
var
  GpxxRptNode: TXmlVSNode;
begin
  for GpxxRptNode in ExtensionNode.ChildNodes do
  begin
    if (GpxxRptNode.NodeName <> 'gpxx:rpt') then
      Continue;
    result := FindSubNodeValue(GpxxRptNode, 'gpxx:Subclass');
    if (Length(Result) < 14) then
      Continue;
    result := Copy(result, 5, 8);
    if (result = '00000000') then
      continue;
    break;
  end;
end;

function TGPXfile.MapSegFromSubClass(const CalculatedSubclass: string): integer;
var
  Reversed: string;
begin
  Reversed := '$' + Copy(CalculatedSubclass, 7, 2) +
                    Copy(CalculatedSubclass, 5, 2) +
                    Copy(CalculatedSubclass, 3, 2) +
                    Copy(CalculatedSubclass, 1, 2);
  result := StrToIntDef(Reversed, 0);
end;
{$ENDIF}

procedure TGPXfile.ComputeDistance(RptNode: TXmlVSNode);
begin
  CurrentCoord.FromAttributes(RptNode.AttributeList);
  CurrentDistance := CoordDistance(PrevCoord, CurrentCoord, ProcessOptions.DistanceUnit);
  TotalDistance := TotalDistance + CurrentDistance;
  PrevCoord := CurrentCoord;
end;

procedure TGPXfile.ClearSubClass(ANode: TXmlVSNode);
var
  SubClassNode: TXmlVSNode;
begin
  if (ANode = nil) then
    exit;
  SubClassNode := ANode.Find('gpxx:Subclass');
  if (SubClassNode <> nil) and
     (SubClassNode.NodeValue <> DirectRoutingClass)  then
  begin
    if (DebugComments = 'True') then
      SubClassNode.ChildNodes.Add(TXmlVSNodeType.ntComment).Text := SubClassNode.NodeValue;
    SubClassNode.NodeValue := DirectRoutingClass;
  end;
end;

procedure TGPXfile.UnglitchNode(RtePtNode, ExtensionNode: TXmlVSNode; ViaPtName: string);
var
  RptNode, DebugNode: TXmlVSNode;
  ViaPtCoord, NextCoord: TCoords;
  Distance: Double;
begin
  if (RtePtNode = nil) or
     (ExtensionNode = nil) then
    exit;

  RptNode := ExtensionNode.Find('gpxx:rpt');
  if (RptNode = nil) then
     exit;

// We could compare Lat and Lon values, but instead we compute the distance.
// Slower, but nicer.
  ViaPtCoord.FromAttributes(RptNode.AttributeList);
  NextCoord.FromAttributes(RtePtNode.AttributeList);
  Distance := CoordDistance(ViaPtCoord, NextCoord, ProcessOptions.DistanceUnit);

  if (Abs(Distance) > UnglitchTreshold) then
  begin
    if (DebugComments = 'True') then
    begin
      DebugNode := TXmlVSNode.Create(TXmlVSNodeType.ntComment);
      DebugNode.Text := 'Old Values: ' + RtePtNode.AttributeList.AsString;
      RtePtNode.ChildNodes.Insert(0, DebugNode);
    end;
    // Copy Lat and Lon from next 'Ghost point' to 'Route Point'
    CloneAttributes(RptNode, RtePtNode);
  end;

  if (DebugComments = 'True') then
    RptNode.ChildNodes.Add(TXmlVSNodeType.ntComment).Text := DebugCoords(RptNode.AttributeList);
end;

procedure TGPXfile.RenameSubNode(RtePtNode: TXmlVSNode; const NodeName:string; const NewName: string);
var
  SubNode: TXmlVSNode;
begin
  SubNode := RtePtNode.Find(NodeName);
  if (SubNode = nil) then
      exit;
  SubNode.NodeValue := NewName;
end;

procedure TGPXfile.LookUpAddrRtePt(RtePtNode: TXmlVSNode);
{$IFDEF GEOCODE}
var
  Lat, Lon: string;
  Place: TPlace;
{$ENDIF}
begin
{$IFDEF GEOCODE}
  Lat := RtePtNode.AttributeList.Find('lat').Value;
  Lon := RtePtNode.AttributeList.Find('lon').Value;
  AdjustLatLon(Lat, Lon, OSM_Place_Decimals);

  EnsureSubNodeAfter(RtePtNode, 'cmt', ['name']);
  RenameSubNode(RtePtNode, 'cmt',  Format('%s, %s', [Lat, Lon], FormatSettings));
  Place := GetPlaceOfCoords(Lat, Lon, ProcessOptions.LookUpWindow, ProcessOptions.LookUpMessage);
  if (Place <> nil) then
    RenameSubNode(RtePtNode, 'cmt',  Place.RoutePlace);
{$ENDIF}
end;

procedure TGPXfile.RenameNode(RtePtNode: TXmlVSNode; const NewName: string = '');
begin
  RenameSubNode(RtePtNode, 'name', NewName);
end;

procedure TGPXfile.AddRouteCategory(const ExtensionsNode: TXmlVsNode;
                                    const NS, Symbol, Route: string);
var
  AnExtensionsNode: TXmlVsNode;
begin
  AnExtensionsNode := ExtensionsNode.AddChild(NS + 'WaypointExtension');
  AnExtensionsNode := AnExtensionsNode.AddChild(NS + 'Categories');
  AnExtensionsNode.AddChild(NS + 'Category').NodeValue := ProcessOptions.CatSymbol + Symbol;
  AnExtensionsNode.AddChild(NS + 'Category').NodeValue := ProcessOptions.CatRoute + Route;
end;

procedure TGPXfile.ReplaceAutoName(const ExtensionsNode: TXmlVsNode; const AutoName: string);
var
  RouteExtensionsNode, AutoNameNode: TXmlVsNode;
begin
  RouteExtensionsNode := ExtensionsNode.Find('gpxx:RouteExtension');
  if (RouteExtensionsNode = nil) then
    exit;
  AutoNameNode := RouteExtensionsNode.find('gpxx:IsAutoNamed');
  if (AutoNameNode = nil) then
    exit;
  AutoNameNode.NodeValue := AutoName;
end;

procedure TGPXfile.ReplaceCategory(const ExtensionsNode: TXmlVsNode; const NS, Category: string);
var
  AnExtensionsNode, CategoriesNode: TXmlVsNode;
  CatPos: integer;
begin
  if (ExtensionsNode = nil) then
    exit;

  AnExtensionsNode := ExtensionsNode.Find(NS + 'WaypointExtension');
  if (AnExtensionsNode = nil) then   // Extensions node must exist. (Saved by Basecamp!)
    exit;

  // Find or Create Categories node. Must be after Displaymode
  EnsureSubNodeAfter(AnExtensionsNode, NS + 'Categories', [NS + 'DisplayMode']);
  CategoriesNode := AnExtensionsNode.find(NS + 'Categories');

  // Always delete these categories
  for CatPos := CategoriesNode.ChildNodes.Count -1 downto 0 do
  begin
    if (StartsText(ProcessOptions.CatSymbol, CategoriesNode.ChildNodes[CatPos].NodeValue)) or
       (StartsText(ProcessOptions.CatGPX, CategoriesNode.ChildNodes[CatPos].NodeValue)) then
      CategoriesNode.ChildNodes.Delete(CatPos);
  end;
  // And add them if requested
  if (pcSymbol in ProcessOptions.ProcessCategory) then
    CategoriesNode.AddChild(NS + 'Category').NodeValue := ProcessOptions.CatSymbol + Category;
  if (pcGPX in ProcessOptions.ProcessCategory) then
    CategoriesNode.AddChild(NS + 'Category').NodeValue := ProcessOptions.CatGPX + FBaseFile;

  // Mapsource and BaseCamp dont like <Categories/>
  if (CategoriesNode.ChildNodes.Count = 0) then
  begin
    CatPos := AnExtensionsNode.findPos(NS + 'Categories');
    AnExtensionsNode.ChildNodes.Delete(CatPos);
  end;
end;

procedure TGPXFile.ReplaceAddrWayPt(ExtensionsNode: TXmlVSNode; const NS: string);
{$IFDEF GEOCODE}
var
  WptNode: TXmlVsNode;
  Lat, Lon: string;
  Place: TPlace;
  AnExtensionsNode, AddressNode: TXmlVsNode;
{$ENDIF}
begin
{$IFDEF GEOCODE}
  WptNode := ExtensionsNode.Parent;
  Lat := WptNode.AttributeList.Find('lat').Value;
  Lon := WptNode.AttributeList.Find('lon').Value;
  AdjustLatLon(Lat, Lon, OSM_Place_Decimals);
  Place := GetPlaceOfCoords(Lat, Lon, ProcessOptions.LookUpWindow, ProcessOptions.LookUpMessage);
  if (Place <> nil) then
  begin
    EnsureSubNodeAfter(WptNode, 'cmt', ['name']);
    RenameSubNode(WptNode, 'cmt', Place.FormattedAddress);

    AnExtensionsNode := ExtensionsNode.Find(NS + 'WaypointExtension');
    // Extensions node must exist. (Saved by Basecamp!)
    if (AnExtensionsNode = nil) then
      exit;

    // Find or create Address node, after Categories, or DisplayMode
    EnsureSubNodeAfter(AnExtensionsNode, NS + 'Address', [NS + 'Categories', NS + 'DisplayMode']);
    AddressNode := AnExtensionsNode.find(NS + 'Address');
    // Delete existinfg address
    AddressNode.ChildNodes.DeleteRange(0, AddressNode.ChildNodes.Count);

    AddressNode.AddChild(NS + 'StreetAddress').NodeValue := Place.Road;
    AddressNode.AddChild(NS + 'City').NodeValue := Place.City;
    AddressNode.AddChild(NS + 'State').NodeValue := Place.State;
    AddressNode.AddChild(NS + 'Country').NodeValue := Place.Country;
    AddressNode.AddChild(NS + 'PostalCode').NodeValue := Place.PostalCode;
  end;
{$ENDIF}
end;

procedure TGpxFile.AddWptPoint(const ChildNode: TXmlVsNode;
                               const RtePtNode: TXmlVsNode;
                               const WayPointName: string;
                               const ProcessPointType: TProcessPointType;
                               const Symbol: string = '';
                               const Description: string = '');
var
  LinkNodes: TXmlVSNodeList;
  ExtensionsNode, NewLink: TXmlVsNode;
  NewSymbol, WptTime, WptDesc, WptCmt: string;
begin
  with ChildNode do
  begin
    CloneAttributes(RtePtNode, ChildNode);
    WptTime := FindSubNodeValue(RtePtNode, 'time');
    if (WptTime <> '') then
      AddChild('time').NodeValue := WptTime;
    AddChild('name').NodeValue := WayPointName;
    WptCmt := FindSubNodeValue(RtePtNode, 'cmt');
    if (WptCmt <> '') then
      AddChild('cmt').NodeValue := WptCmt;

    if (Description <> '') then
      WptDesc := Description
    else
      WptDesc := FindSubNodeValue(RtePtNode, 'desc');
    if (WptDesc <> '') then
      AddChild('desc').NodeValue := WptDesc;

    NewSymbol := Symbol;
    if (NewSymbol = '') then
      NewSymbol := FindSubNodeValue(RtePtNode, 'sym');
    if (NewSymbol = '') then
      NewSymbol := ProcessOptions.DefWayPointSymbol;
    AddChild('sym').NodeValue := NewSymbol;

    // Add link for TourGuide
    LinkNodes := RtePtNode.FindNodes('link');
    try
      for NewLink in LinkNodes do
      begin
        if (NewLink.HasAttribute('href')) then
          AddChild('link').SetAttribute('href', NewLink.Attributes['href']);
      end;
    finally
      LinkNodes.Free;
    end;
  end;

  if (ProcessOptions.ProcessWpt) and
     (ProcessPointType in [pptWayPt]) then
  begin
    ExtensionsNode := RtePtNode.find('extensions');
    if (ExtensionsNode <> nil) then
    begin
      ReplaceCategory(ExtensionsNode, 'gpxx:', NewSymbol);
      ReplaceCategory(ExtensionsNode, 'wptx1:', NewSymbol);
      if (ProcessOptions.ProcessAddrWayPt) then
      begin
        ReplaceAddrWayPt(ExtensionsNode, 'gpxx:');
        ReplaceAddrWayPt(ExtensionsNode, 'wptx1:');
      end;
    end;
  end;
end;

procedure TGPXFile.AddRouteExtensions(const RtePtNode, ExtensionsNode: TXmlVsNode;
                                      const ProcessPointType: TProcessPointType);
var
  ToVia, FromExtensions, FromVia, FromTm: TXmlVsNode;
begin
  case (ProcessPointType) of
    TProcessPointType.pptViaPt:
      begin
        ToVia := ExtensionsNode.AddChild('trp:ViaPoint');
        FromExtensions := RtePtNode.Find('extensions');
        if (FromExtensions = nil) then
          exit;
        FromVia := FromExtensions.Find('trp:ViaPoint');
        if (FromVia = nil) then
          exit;
        CloneNode(FromVia, ToVia);

        // Add TM extension?
        FromTm := FromExtensions.Find('tm:AdventurousLevel');
        if (FromTm = nil) then
          exit;
        ExtensionsNode.AddChild('tm:AdventurousLevel').NodeValue := FromTm.NodeValue;
      end;
    TProcessPointType.pptShapePt:
      ExtensionsNode.AddChild('trp:ShapingPoint');
  end;
end;

procedure TGPXFile.AddWayPointFromRoute(const RtePtNode: TXmlVsNode;
                                        const WayPointName: string;
                                        const ProcessPointType: TProcessPointType;
                                        const Symbol: string;
                                        const Category: string;
                                        const Route: string);
var
  NewNode, ExtensionsNode: TXmlVsNode;
begin
  NewNode := CurrentWayPointFromRoute.AddChild('wpt');
  AddWptPoint(NewNode,
              RtePtNode,
              WayPointName,
              ProcessPointType,
              Symbol);
  ExtensionsNode := NewNode.AddChild('extensions');
  AddRouteCategory(ExtensionsNode, 'gpxx:', Category, Route);
  AddRouteCategory(ExtensionsNode, 'wptx1:', Category, Route);
end;

procedure TGPXFile.AddViaOrShapePoint(const RtePtNode: TXmlVsNode;
                                      const ViaOrShapingPointName: string;
                                      const Symbol: string;
                                      const ProcessPointType: TProcessPointType;
                                      const Category: string);
var
  NewNode, ExtensionsNode: TXmlVsNode;
  DefinedSymbol, Distance: string;
begin
  // If there is a symbol defined, other than Waypoint, take that.
  DefinedSymbol := FindSubNodeValue(RtePtNode, 'sym');
  if (DefinedSymbol = '') or
     (DefinedSymbol = ProcessOptions.DefRtePtSymbol) then
    DefinedSymbol := Symbol;

  NewNode := CurrentViaPointRoute.AddChild('wpt');
  Distance := '';
  if (ProcessOptions.ProcessDistance) then
    Distance := Format(DistanceFormat(TotalDistance),
                       [TotalDistance], FormatSettings);
  AddWptPoint(NewNode,
              RtePtNode,
              ViaOrShapingPointName,
              ProcessPointType,
              DefinedSymbol,
              Distance);

  // Add Extensions?
  ExtensionsNode := NewNode.AddChild('extensions');
  AddRouteExtensions(RtePtNode, ExtensionsNode, ProcessPointType);
end;

procedure TGPXFile.AddBeginPoint(const RtePtNode: TXmlVsNode;
                                const ViaPointName: string;
                                const Symbol: string);
begin
  AddViaOrShapePoint(RtePtNode, ViaPointName, Symbol, TProcessPointType.pptViaPt, ProcessOptions.Beginstr);
end;

procedure TGPXFile.AddEndPoint(const RtePtNode: TXmlVsNode;
                              const ViaPointName: string;
                              const Symbol: string);
begin
  AddViaOrShapePoint(RtePtNode, ViaPointName, Symbol, TProcessPointType.pptViaPt, ProcessOptions.EndStr);
end;

procedure TGPXFile.AddViaPoint(const RtePtNode: TXmlVsNode;
                              const ViaPointName: string;
                              const Symbol: string);
begin
  AddViaOrShapePoint(RtePtNode, ViaPointName, Symbol, TProcessPointType.pptViaPt, ProcessOptions.ViaPointCategory);
end;

procedure TGPXFile.AddShapingPoint(const RtePtNode: TXmlVsNode;
                                   const ShapingPointName: string;
                                   const Symbol: string);
begin
  AddViaOrShapePoint(RtePtNode, ShapingPointName, Symbol, TProcessPointType.pptShapePt, ProcessOptions.ShapingPointCategory);
end;

procedure TGPXFile.AddWayPoint(const RtePtNode: TXmlVsNode;
                               const WayPointName: string);
var
  ExtensionsNode: TXmlVsNode;
  NewNode: TXmlVsNode;
begin
  NewNode := WayPointList.Add('wpt');
  AddWptPoint(NewNode,
              RtePtNode,
              WayPointName,
              TProcessPointType.pptWayPt);

  ExtensionsNode := RtePtNode.Find('extensions');
  if (ExtensionsNode = nil) then
    exit;
  CloneNode(ExtensionsNode, NewNode.AddChild('extensions'));
end;

procedure TGPXFile.AddTrackPoint(const RptNode: TXmlVsNode; const ExtensionNode: TXmlVsNode = nil);
var
  TrackPoint, RtePtViaPoint: TXmlVsNode;
  CurCoords: TCoords;
  CurDist: Double;
  SubNodeValue: string;
begin
  CurCoords.FromAttributes(RptNode.AttributeList);
  if (MinTrackDistKms > 0) then
  begin
    CurDist := CoordDistance(CurCoords, PrevTrackCoords, TDistanceUnit.duKm);
    if (CurDist < MinTrackDistKms) then
      exit
    else
      PrevTrackCoords := CurCoords;
  end;

  TrackPoint := CurrentTrack.AddChild('trkpt');
  CloneAttributes(RptNode, TrackPoint);

  // If the source is a track, copy all items
  if (RptNode.Name = 'trkpt') then
    CloneNode(RptNode, TrackPoint)
  else
  begin
    // Use Departure from (Start) point as time for route points
    if (ExtensionNode = nil) then
      exit;
    RtePtViaPoint := ExtensionNode.Find('trp:ViaPoint');
    if (RtePtViaPoint = nil) then
      exit;
    SubNodeValue := FindSubNodeValue(RtePtViaPoint,'trp:DepartureTime');
    if (SubNodeValue <> '') then
      TrackPoint.AddChild('time').NodeValue := SubNodeValue;
  end;
end;

procedure TGPXFile.ProcessRtePt(const RtePtNode: TXmlVsNode;
                                const RouteName: string;
                                const Cnt, LastCnt: integer);
var
  RtePtExtension: TXmlVSNode;
  RptNode, ExtensionsNode, RtePtShapingPoint, RtePtViaPoint: TXmlVSNode;
  WptName, Symbol, ViaPtName, ShapePtName: string;
  IsShapePt: boolean;
{$IFDEF FRAMEWORK_VCL}
  CalculatedSubClass, MapName, MapSegName: string;
  MapSeg: integer;
{$ENDIF}
begin
  Symbol := FindSubNodeValue(RtePtNode, 'sym');
  ExtensionsNode := RtePtNode.Find('extensions');
  if (ExtensionsNode = nil) then
    exit;
  RtePtExtension := ExtensionsNode.Find('gpxx:RoutePointExtension');
  RtePtShapingPoint := ExtensionsNode.Find('trp:ShapingPoint');
  RtePtViaPoint := ExtensionsNode.Find('trp:ViaPoint');
  IsShapePt := (RtePtShapingPoint <> nil) or                          // BaseCamp, or other planner using Via and Shaping points
               ((RtePtShapingPoint = nil) and (RtePtViaPoint = nil)); // Mapsource, or other planner not using Via and Shaping points

  // Fill Mapsegment
  if (RtePtExtension <> nil) then
  begin
    // Delete old comments
    while (RtePtExtension.ChildNodes <> nil) and
          (RtePtExtension.ChildNodes.Count > 0) and
          (RtePtExtension.ChildNodes[0].NodeType = TXmlVSNodeType.ntComment) do
      RtePtExtension.ChildNodes.Delete(0);

{$IFDEF MAPUTILS}
    CalculatedSubClass := GetFirstSubClass(RtePtExtension);
    MapSeg := MapSegFromSubClass(CalculatedSubClass);
    if (MapSeg <> 0) then
    begin
      MapSegName := LookupMap(MapSeg);
      if (MapSegName <> '') then
      begin
        MapName := NextField(MapSegName, #9);
        RtePtExtension.InsertChild('', 0, TXmlVSNodeType.ntComment).NodeValue := MapSegName;
        RtePtExtension.InsertChild('', 0, TXmlVSNodeType.ntComment).NodeValue := MapName;
      end
      else
        RtePtExtension.InsertChild('', 0, TXmlVSNodeType.ntComment).NodeValue :='Map segment: '+ IntToStr(MapSeg);
    end;
{$ENDIF}
  end;

  // Begin
  if (ProcessOptions.ProcessDistance) and
     (Cnt = 1) then
  begin
    TotalDistance := 0;
    PrevCoord.FromAttributes(RtePtNode.AttributeList);
  end;

  if (Cnt = 1) then
  begin
    WptName := FindSubNodeValue(RtePtNode, 'name');
    if (Symbol = '') or
       (Symbol = ProcessOptions.DefRtePtSymbol) then
      Symbol := ProcessOptions.BeginSymbol;

    if (ProcessOptions.ProcessSubClass) then
      ClearSubClass(RtePtExtension);

    if (ProcessOptions.ProcessBegin) then
    begin
      WptName := ProcessOptions.BeginStr + ' ' + RouteName;
      Symbol := ProcessOptions.BeginSymbol;
      RenameNode(RtePtNode, WptName);

      if (ProcessOptions.ProcessAddrBegin) then
        LookUpAddrRtePt(RtePtNode);

      if (ProcessOptions.ProcessFlags) then
        RenameSubNode(RtePtNode, 'sym', Symbol);
    end;

    if (ProcessOptions.ProcessWayPtsFromRoute) then
      AddWayPointFromRoute(RtePtNode, WptName, TProcessPointType.pptViaPt,
                           Symbol, ProcessOptions.BeginStr, RouteName);

    if (ProcessOptions.ProcessCreateRoutePoints) then
      AddBeginPoint(RtePtNode, WptName, Symbol);
  end;

  // End
  if (Cnt = LastCnt) then
  begin
    WptName := FindSubNodeValue(RtePtNode, 'name');
    if (Symbol = '') or
       (Symbol = ProcessOptions.DefRtePtSymbol) then
      Symbol := ProcessOptions.EndSymbol;

    if (ProcessOptions.ProcessSubClass) then
      ClearSubClass(RtePtExtension);

    if (ProcessOptions.ProcessEnd) then
    begin
      WptName := ProcessOptions.EndStr + ' ' + RouteName;
      Symbol := ProcessOptions.EndSymbol;
      RenameNode(RtePtNode, WptName);

      if (ProcessOptions.ProcessAddrEnd) then
        LookUpAddrRtePt(RtePtNode);

      if (ProcessOptions.ProcessFlags) then
        RenameSubNode(RtePtNode, 'sym', Symbol);
    end;

    if (ProcessOptions.ProcessWayPtsFromRoute) then
      AddWayPointFromRoute(RtePtNode, WptName, TProcessPointType.pptViaPt,
                           Symbol, ProcessOptions.EndStr, RouteName);

    if (ProcessOptions.ProcessCreateRoutePoints) then
    begin
      if (ProcessOptions.ProcessDistance) then
        ComputeDistance(RtePtNode);
      AddEndPoint(RtePtNode, WptName, Symbol);
    end;
  end;

  // Shaping point
  if (Cnt <> 1) and
     (Cnt <> LastCnt) and
     (IsShapePt) then
  begin
    if (ProcessOptions.ProcessDistance) then
      ComputeDistance(RtePtNode);
    inc(ShapingPointCnt);

    ShapePtName := FindSubNodeValue(RtePtNode, 'name');

    if (Symbol = '') or
       (Symbol = ProcessOptions.DefRtePtSymbol) then
      Symbol := ProcessOptions.DefShapingPointSymbol;

    if (ProcessOptions.ProcessSubClass) then
      ClearSubClass(RtePtExtension);

    if (ProcessOptions.ProcessShape) then
    begin

      case ProcessOptions.ShapingPointName of
        TShapingPointName.Route_Sequence:
          ShapePtName := Format('%s_%3.3d', [RouteName, ShapingPointCnt]);
        TShapingPointName.Route_Distance:
          ShapePtName := Format('%s_%3.3d %s', [RouteName, Round(TotalDistance), Processoptions.DistanceStr]);
        TShapingPointName.Sequence_Route:
          ShapePtName := Format('%3.3d_%s', [ShapingPointCnt, RouteName]);
        TShapingPointName.Distance_Route:
          ShapePtName := Format('%3.3d %s_%s', [Round(TotalDistance), Processoptions.DistanceStr, RouteName]);
      end;

      UnglitchNode(RtePtNode, RtePtExtension, ShapePtName);

      RenameNode(RtePtNode, ShapePtName);

      if (ProcessOptions.ProcessAddrShape) then
        LookUpAddrRtePt(RtePtNode);

      Symbol := ProcessOptions.DefRtePtSymbol;
      if (ProcessOptions.ProcessFlags) then
        RenameSubNode(RtePtNode, 'sym', Symbol); // Symbol for shaping and via points.

    end;
    if (ProcessOptions.ProcessCreateRoutePoints) then
      AddShapingPoint(RtePtNode, ShapePtName, Symbol);

    if (ProcessOptions.ProcessWayPtsFromRoute) then
      AddWayPointFromRoute(RtePtNode, ShapePtName, TProcessPointType.pptShapePt,
                           Symbol, ProcessOptions.ShapingPointCategory, RouteName);
  end;

  // Via point
  if (Cnt <> 1) and
     (Cnt <> LastCnt) and
     (IsShapePt = false) then
  begin
    if (Symbol = '') or
       (Symbol = ProcessOptions.DefRtePtSymbol) then
      Symbol := ProcessOptions.DefViaPointSymbol;

    if (ProcessOptions.ProcessSubClass) then
      ClearSubClass(RtePtExtension);

    ViaPtName := FindSubNodeValue(RtePtNode, 'name');
    if (ProcessOptions.ProcessVia) then
    begin
      if (ProcessOptions.ProcessAddrVia) then
        LookUpAddrRtePt(RtePtNode);
    end;

    if (ProcessOptions.ProcessCreateRoutePoints) then
      AddViaPoint(RtePtNode, ViaPtName, Symbol);

    if (ProcessOptions.ProcessWayPtsFromRoute) then
      AddWayPointFromRoute(RtePtNode, ViaPtName, TProcessPointType.pptViaPt,
                           Symbol, ProcessOptions.ViaPointCategory, RouteName);
  end;

  if (ProcessOptions.ProcessDistance) and
     (RtePtExtension <> nil) then
  begin
    for RptNode in RtePtExtension.ChildNodes do
    begin
      if (RptNode.Name = 'gpxx:rpt') then
        ComputeDistance(RptNode);
    end;
  end;

  if (ProcessOptions.ProcessTracks) and
     (RtePtExtension <> nil) then
  begin
    AddTrackPoint(RtePtNode, ExtensionsNode);  // Add the <rtept> as a trackpoint. Will draw straight lines. In line with BC
    for RptNode in RtePtExtension.ChildNodes do
    begin
      if (RptNode.Name = 'gpxx:rpt') then
      begin
        if (RptNode = RtePtExtension.LastChild) then
          PrevTrackCoords := Default(TCoords);
        AddTrackPoint(RptNode);
      end;
    end;
  end;
end;

procedure TGPXFile.ProcessRte(const RteNode: TXmlVSNode);
var
  RtePtNode, RteNameNode, NumberNode: TXmlVSNode;
  ExtensionsNode, RouteExtension: TXmlVSNode;
  RtePts: TXmlVSNodeList;
  Cnt: integer;
begin
  CurrentRouteTrackName := 'UnNamed';
  RteNameNode := RteNode.Find('name');
  if (RteNameNode <> nil) then
    CurrentRouteTrackName := RteNameNode.NodeValue;
  ExtensionsNode := RteNode.Find('extensions');

  ShapingPointCnt := 0;

  if (ProcessOptions.ProcessWayPtsFromRoute) then
  begin
    CurrentWayPointFromRoute := WayPointFromRouteList.Add(CurrentRouteTrackName);
    CurrentWayPointFromRoute.Text := RteOrigin;
  end;

  if (ProcessOptions.ProcessCreateRoutePoints) then
  begin
    CurrentViaPointRoute := RouteViaPointList.Add(CurrentRouteTrackName);
    CurrentViaPointRoute.Text := RteOrigin;
  end;

  NumberNode := nil;
  if (ProcessOptions.ProcessTracks) then
  begin
    PrevTrackCoords := Default(TCoords);
    CurrentTrack := TrackList.Add(CurrentRouteTrackName);
    CurrentTrack.Text := RteOrigin;
    NumberNode := CurrentTrack.AddChild('number');
    if (ExtensionsNode <> nil) then
    begin
      RouteExtension := ExtensionsNode.Find('gpxx:RouteExtension');
      if (RouteExtension <> nil) then
        CurrentTrack.AddChild('extensions').
                     AddChild('gpxx:TrackExtension').
                     AddChild('gpxx:DisplayColor').NodeValue := GetTrackColor(RouteExtension);
    end;
  end;

  if (ProcessOptions.ProcessBegin) or
     (ProcessOptions.ProcessEnd) or
     (ProcessOptions.ProcessShape) then
  begin
    if (ExtensionsNode <> nil) then
      ReplaceAutoName(ExtensionsNode, 'false');
  end;

  RtePts := RteNode.FindNodes('rtept');
  if (RtePts <> nil) then
  begin
    Cnt := 0;
    for RtePtNode in RtePts do
    begin
      inc(Cnt);
      ProcessRtePt(RtePtNode, CurrentRouteTrackName, Cnt, RtePts.Count);
    end;
  end;
  if (Assigned(NumberNode)) then
    NumberNode.NodeValue := Format('%f', [TotalDistance * 1000]);

  RtePts.Free;
end;

procedure TGPXFile.ProcessTrk(const TrkNode: TXmlVSNode);
var
  TrackNameNode, ExtensionsNode, TrackExtension: TXmlVSNode;
  TrkSegNode, TrkPtNode: TXmlVSNode;
  FirstTrkPtNode, LastTrkPtNode: TXmlVSNode;
  WptName, Symbol: string;
  TrackDistance: Double;
begin
  CurrentRouteTrackName := 'UnNamed';
  TrackNameNode := TrkNode.Find('name');
  if (TrackNameNode <> nil) then
    CurrentRouteTrackName := TrackNameNode.NodeValue;

  ExtensionsNode := TrkNode.Find('extensions');

  if (ProcessOptions.ProcessCreateRoutePoints) then
  begin
    CurrentViaPointRoute := RouteViaPointList.Add(CurrentRouteTrackName);
    CurrentViaPointRoute.Text := TrkOrigin;
  end;

  if (ProcessOptions.ProcessTracks) then
  begin
    PrevTrackCoords := Default(TCoords);
    CurrentTrack := TrackList.Add(CurrentRouteTrackName);
    CurrentTrack.Text := TrkOrigin;
    if (ExtensionsNode <> nil) then
    begin
      TrackExtension := ExtensionsNode.Find('gpxx:TrackExtension');
      if (TrackExtension <> nil) then
        CurrentTrack.AddChild('extensions').
                     AddChild('gpxx:TrackExtension').
                     AddChild('gpxx:DisplayColor').NodeValue := GetTrackColor(TrackExtension);
    end;

    FirstTrkPtNode := nil;
    LastTrkPtNode := nil;

    for TrkSegNode in TrkNode.ChildNodes do
    begin
      for TrkPtNode in TrkSegNode.ChildNodes do
      begin
        if (TrkPtNode.Name = 'trkpt') then
        begin
          if (TrkPtNode = TrkSegNode.LastChild) then
            PrevTrackCoords := Default(TCoords);
          AddTrackPoint(TrkPtNode);
          if (FirstTrkPtNode = nil) then
          begin
            FirstTrkPtNode := TrkPtNode;
            if (ProcessOptions.ProcessDistance) then
            begin
              TotalDistance := 0;
              PrevCoord.FromAttributes(TrkPtNode.AttributeList);
            end;
          end;
          LastTrkPtNode := TrkPtNode;
          if (ProcessOptions.ProcessDistance) then
            ComputeDistance(TrkPtNode);
        end;
      end;
    end;

    if (ProcessOptions.ProcessCreateRoutePoints) then
    begin
      TrackDistance := TotalDistance;
      TotalDistance := 0; // Showing Distance for Begin seems silly

      if (FirstTrkPtNode <> nil) then
      begin
        WptName := ProcessOptions.BeginStr + ' ' + CurrentRouteTrackName;
        Symbol := ProcessOptions.BeginSymbol;
        AddViaPoint(FirstTrkPtNode, WptName, Symbol);
      end;

      // Restore computed distance
      TotalDistance := TrackDistance;

      if (LastTrkPtNode <> nil) then
      begin
        WptName := ProcessOptions.EndStr + ' ' + CurrentRouteTrackName;
        Symbol := ProcessOptions.EndSymbol;
        AddViaPoint(LastTrkPtNode, WptName, Symbol);
      end;

    end;
  end;
end;

//Waypoint not part of route
procedure TGPXfile.ProcessWpt(const WptNode: TXmlVSNode);
var
  WptNameNode: TXmlVSNode;
  Name: string;
begin
  Name := '';
  WptNameNode := WptNode.Find('name');
  if (WptNameNode <> nil) then
    Name := WptNameNode.NodeValue;

  AddWayPoint(WptNode, Name);
end;

procedure TGPXfile.ProcessGPXNode(GpxNode: TXmlVSNode);
var
  MainNode, RtePtNode: TXmlVSNode;
begin
  for MainNode in GpxNode.ChildNodes do
  begin
    TotalDistance := 0;
    if (MainNode.Name = 'wpt') then
      ProcessWpt(MainNode)
    else if (MainNode.Name = 'rte') then
    begin
      if (FOutStringList <> nil) then
      begin
        RtePtNode := MainNode.Find('rtept');
        if (RtePtNode = nil) then
        begin
          FOutStringList.Add(Format('Incomplete route detected %s', [FindSubNodeValue(MainNode, 'name')]));
          FOutStringList.Add(Format('Only the first error is reported', []));
        end;
      end;
      ProcessRte(MainNode);
    end
    else if (MainNode.Name = 'trk') then
      ProcessTrk(MainNode);
  end;
end;

{$IFDEF TRIPOBJECTS}
procedure TGPXFile.ProcessGeometry(const GeometryNode: TXmlVSNode);
var
  GeoSubNode: TXmlVSNode;
  TrkPtNode: TXmlVSNode;
  Lat, Lon: string;
begin
  Lat := '';
  Lon := '';
  for GeoSubNode in GeometryNode.ChildNodes do
  begin
    if (GeoSubNode.Name = 'lon') and
       (Lon = '') then
      Lon := GeoSubNode.NodeValue
    else if (GeoSubNode.Name = 'lat') and
            (Lat = '') then
      Lat := GeoSubNode.NodeValue;

    if (Lon <> '') and
       (Lat <> '') then
    begin
      TrkPtNode := CurrentTrack.AddChild('trkpt');
      TrkPtNode.SetAttribute('lon', Lon);
      TrkPtNode.SetAttribute('lat', Lat);
      Lat := '';
      Lon := '';
    end;
  end;
end;
{$ENDIF}

// Parse output from GeoAPify
procedure TGPXfile.ProcessRootNode(RootNode: TXmlVSNode);
{$IFDEF TRIPOBJECTS}
var
  MainNode, ResultsNode, LegsNode: TXmlVSNode;
  BetterDist, TrkPtDist, LastDist, DiffDist: double;
  CurTrackPtIndex, FromTrackPtIndex, ToTrackPtIndex, BetterTrackPtIndex: integer;
  GeometryCnt, SkipTrkPts: integer;
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
  if not (ProcessOptions.ProcessTracks) then
    exit;
  if not (ProcessOptions.ProcessCreateRoutePoints) then
    exit;

  // Scan Geometry
  // Convert <lon></lon><lat></lat> to <trkpt lat="" lon="">
  GeometryCnt := LegCnt;
  for MainNode in RootNode.ChildNodes do
  begin
    if (MainNode.Name <> 'results') then
      continue;
    for ResultsNode in MainNode.ChildNodes do
    begin
      if (ResultsNode.Name = 'geometry') then
      begin
        // Create new track for every leg
        CurrentRouteTrackName := Format('GeoApify %3d', [GeometryCnt]);
        CurrentTrack := TrackList.Add(CurrentRouteTrackName);
        CurrentTrack.Text := TrkOrigin;

        ProcessGeometry(ResultsNode);
        Inc(GeometryCnt);
      end;
    end;
  end;

  // Have a track?
  if (CurrentTrack.ChildNodes.Count = 0) then
    exit;

  // Add Shaping points from the turns (steps), looking up the coordinates from the track[to_index]
  for MainNode in RootNode.ChildNodes do
  begin
    if (MainNode.Name <> 'results') then
      continue;
    for ResultsNode in MainNode.ChildNodes do
    begin
      if (ResultsNode.Name <> 'legs') then
        continue;

      CurrentTrack := TrackList[LegCnt];
      CurrentViaPointRoute := RouteViaPointList.Add(CurrentTrack.Name);
      CurrentViaPointRoute.Text := RteOrigin;
      LastDist := TotalDistance;

      // Skip non trkpt nodes
      SkipTrkPts := 0;
      while (CurrentTrack.ChildNodes[SkipTrkPts].Name <> 'trkpt') do
        Inc(SkipTrkPts);

      CurTrackPtIndex := 0;
      for LegsNode in ResultsNode.ChildNodes do
      begin
        if (LegsNode.Name <> 'steps') then
          continue;
        FromTrackPtIndex := StrToIntDef(FindSubNodeValue(LegsNode, 'from_index'), -1);
        ToTrackPtIndex := StrToIntDef(FindSubNodeValue(LegsNode, 'to_index'), -1);
        if (ToTrackPtIndex = FromTrackPtIndex) then // arrived at dest. Dest is already a via/shaping point
          continue;

        // Advance forward in track, to find the trackpoint that matches the turn.
        PrevTrackCoords.FromAttributes(CurrentTrack.ChildNodes[CurTrackPtIndex + SkipTrkPts].AttributeList);
        while (CurTrackPtIndex < ToTrackPtIndex) and
              ((CurTrackPtIndex + SkipTrkPts) < (CurrentTrack.ChildNodes.Count -1)) do
        begin
          Inc(CurTrackPtIndex);
          CurrentCoord.FromAttributes(CurrentTrack.ChildNodes[CurTrackPtIndex + SkipTrkPts].AttributeList);
          TrkPtDist := CoordDistance(CurrentCoord, PrevTrackCoords, TDistanceUnit.duKm);
          PrevTrackCoords := CurrentCoord;
          TotalDistance := TotalDistance + TrkPtDist;
        end;

        // Advance forward in track, to place a shaping point 'ProcessOptions.GetMinDistAfterTurn' AFTER the turn.
        BetterDist := 0;
        BetterTrackPtIndex := CurTrackPtIndex;
        PrevTrackCoords.FromAttributes(CurrentTrack.ChildNodes[BetterTrackPtIndex].AttributeList);
        while (BetterTrackPtIndex < CurrentTrack.ChildNodes.Count -1) and
              (BetterDist < ProcessOptions.GetGeoApifyMinDistTurn) do
        begin
          Inc(BetterTrackPtIndex);
          if (CurrentTrack.ChildNodes[BetterTrackPtIndex].Name = 'trkpt') then
          begin
            CurrentCoord.FromAttributes(CurrentTrack.ChildNodes[BetterTrackPtIndex].AttributeList);
            BetterDist := BetterDist + CoordDistance(CurrentCoord, PrevTrackCoords, TDistanceUnit.duKm);
            PrevTrackCoords := CurrentCoord;
          end;
        end;

        // Only add a shapingpoint if the distance is at least 'ProcessOptions.GetMinShapeDistKms' from the last added.
        // EG Roundabout at 'Enter' and 'Exit' very close.
        DiffDist := (TotalDistance + BetterDist) - LastDist;
        if (DiffDist > ProcessOptions.GetMinShapeDistKms) and
           (BetterTrackPtIndex < CurrentTrack.ChildNodes.Count) then
        begin
          AddShapingPoint(CurrentTrack.ChildNodes[BetterTrackPtIndex],
                                                  Format('%f Km', [TotalDistance + BetterDist]),
                                                  ProcessOptions.DefRtePtSymbol);
          LastDist := TotalDistance + BetterDist;
        end;
      end;
      Inc(LegCnt);
    end;
  end;
{$ENDIF}
end;

procedure TGPXfile.FixCurrentGPX;
var
  AllXml: string;
begin
  AllXml := TFile.ReadAllText(FGPXFile, TEncoding.UTF8);
  AllXml := ReplaceAll(AllXml,
    ['</extensions><rte>', '</extensions></gpx>'],
    ['</extensions><rtept lat="0" lon="0"><name>Begin</name></rtept><rtept lat="0" lon="0"><name>End</name></rtept></rte><rte>',
     '</extensions><rtept lat="0" lon="0"><name>Begin</name></rtept><rtept lat="0" lon="0"><name>End</name></rtept></rte></gpx>']);
  TFile.WriteAllText(FGPXFile, AllXml);
end;

procedure TGPXfile.ProcessGPX(GPXFiles: TGPXFiles);
var
  MainNode: TXmlVSNode;
  GPXFile: string;
begin
  LegCnt := 0;
  TotalDistance := 0;
  MinTrackDistKms := ProcessOptions.GetMinTrackDistKms;
  ClearGlobals;
  try
    for GPXFile in GPXFiles do
    begin
      XmlDocument.LoadFromFile(GPXFile);
      for MainNode in XmlDocument.ChildNodes do
      begin
        if (MainNode.Name = 'gpx') then
          ProcessGPXNode(MainNode)
        else if (MainNode.Name = 'root') then
          ProcessRootNode(MainNode);
      end;
    end;
  finally
  { Future use }
  end;
end;

function HTMLColor(GPXColor: string): string;
begin
  result := 'ff00ff';
  if SameText(GPXColor, 'Black')       then exit('000000');
  if SameText(GPXColor, 'DarkRed')     then exit('8b0000');
  if SameText(GPXColor, 'DarkGreen')   then exit('006400');
  if SameText(GPXColor, 'DarkYellow')  then exit('b5b820');
  if SameText(GPXColor, 'DarkBlue')    then exit('00008b');
  if SameText(GPXColor, 'DarkMagenta') then exit('8b008b');
  if SameText(GPXColor, 'DarkCyan')    then exit('008b8b');
  if SameText(GPXColor, 'LightGray')   then exit('cccccc');
  if SameText(GPXColor, 'DarkGray')    then exit('444444');
  if SameText(GPXColor, 'Red')         then exit('ff0000');
  if SameText(GPXColor, 'Green')       then exit('00ff00');
  if SameText(GPXColor, 'Yellow')      then exit('ffff00');
  if SameText(GPXColor, 'Blue')        then exit('0000ff');
  if SameText(GPXColor, 'Magenta')     then exit('ff00ff');
  if SameText(GPXColor, 'Cyan')        then exit('00ffff');
  if SameText(GPXColor, 'White')       then exit('ffffff');
  if SameText(GPXColor, 'Transparent') then exit('ffffff');
end;

function TGPXfile.WayPointNotProcessed(WayPoint: TXmlVSNode): boolean;
const
  MaxTries = 500;
var
  WayPointName: string;
  WayPointNode: TXmlVSNode;
  SeqNo: integer;
begin
  result := false;

  // Need a name node
  WayPointNode := WayPoint.Find('name');
  if (WayPointNode = nil) then
    exit;

  // Temp name to scan with
  WayPointName := WayPointNode.NodeValue;
  SeqNo := 0;
  while (FWayPointsProcessedList.IndexOf(WayPointName) > -1) and
        (SeqNo < MaxTries) do
  begin
    Inc(SeqNo);
    WayPointName := Format('%s_%d', [WayPointNode.NodeValue, SeqNo]);
  end;

  // Already MaxTries names
  if (SeqNo >= MaxTries) then
    exit;

  // Add to list
  FWayPointsProcessedList.Add(WayPointName);

  // Change Name in node
  if (SeqNo > 0) then
    WayPointNode.NodeValue := WayPointName;

  result := true;
end;

{$IFDEF GPI}
function TGPXfile.GetSpeedFromName(WptName: string): integer;
var
  SpeedStr: string;
  SpeedPos: integer;
begin
  result := 0;
  SpeedPos := LastDelimiter('@', WptName);
  if (SpeedPos > 0) then
  begin
    SpeedStr := Copy(WptName, SpeedPos +1);
    if (TryStrToInt(SpeedStr, Integer(SpeedPos))) then
      result := SpeedPos;
  end;
end;

function TGPXfile.GPXWayPoint(ACatId, ABmpId, AMediaId, AMp3Id: integer; AWayPoint: TXmlVSNode): TGPXWayPoint;
var
  ExtensionsNode, AddressNode: TXmlVSNode;
  ProximityStr: TGPXString;
  ProximityFloat: single;
begin
  result := TGPXWayPoint.Create;
  with result do
  begin
    Name        := TGPXString(FindSubNodeValue(AWayPoint, 'name'));
    Comment     := TGPXString(FindSubNodeValue(AWayPoint, 'cmt'));
    Description := TGPXString(FindSubNodeValue(AWayPoint, 'desc'));
    Lat         := TGPXString(AWayPoint.AttributeList.Find('lat').Value);
    Lon         := TGPXString(AWayPoint.AttributeList.Find('lon').Value);
    Proximity   := 0;
    if (ProcessOptions.DefaultProximityStr <> '') then
      Proximity := StrToInt(ProcessOptions.DefaultProximityStr);
    Speed       := GetSpeedFromName(string(result.Name));
    if (Speed > 0) then
      AlertType := 1
    else
      AlertType := 0;

    ExtensionsNode := AWayPoint.Find('extensions');
    if (ExtensionsNode <> nil) then
    begin
      if (ExtensionsNode.Find('trp:ShapingPoint') <> nil) then
        AlertType := 1;
      ExtensionsNode := ExtensionsNode.Find('gpxx:WaypointExtension');
    end;

    if (ExtensionsNode <> nil) then
    begin
      Phone         := TGPXString(FindSubNodeValue(ExtensionsNode, 'gpxx:PhoneNumber'));
      ProximityStr  := TGPXString(FindSubNodeValue(ExtensionsNode, 'gpxx:Proximity'));
      if (ProximityStr <> '') and
         (TryStrToFloat(string(ProximityStr), ProximityFloat, FormatSettings)) then
        Proximity := Trunc(ProximityFloat);
      AddressNode := ExtensionsNode.Find('gpxx:Address');
      if (AddressNode <> nil) then
      begin
        Country     := TGPXString(FindSubNodeValue(AddressNode, 'gpxx:Country'));
        State       := TGPXString(FindSubNodeValue(AddressNode, 'gpxx:State'));
        PostalCode  := TGPXString(FindSubNodeValue(AddressNode, 'gpxx:PostalCode'));
        City        := TGPXString(FindSubNodeValue(AddressNode, 'gpxx:City'));
        Street      := TGPXString(FindSubNodeValue(AddressNode, 'gpxx:StreetAddress'));  // Has HouseNbr
      end;
    end;

    if (Speed > 0) then
      SoundNbr := 5       // Double plung
    else if (Proximity > 0) then
      SoundNbr := 4;      // Plung

    CategoryId := ACatId;
    BitmapId := ABmpId;
    AudioAlert := $10;
    MediaId := AMediaId;

    // TourGuide?
    if (AMediaId > -1) and
       (AMp3Id > -1)  then
    begin
      AudioAlert := $20;        // Custom Audio
      AlertType  := $02;        // Tour Guide
      SoundNbr   := AMp3Id;     // Media Id
    end;
  end;
end;

function TGPXfile.GPXBitMap(WayPoint: TXmlVSNode): TGPXBitmap;
begin
  result := TGPXBitmap.Create(TGPXString(ProcessOptions.GPISymbolsDir));
  result.Bitmap := TGPXString(FindSubNodeValue(WayPoint, 'sym'));
end;

function TGPXfile.GPXCategory(Category: string): TGPXCategory;
begin
  result := TGPXCategory.Create;
  result.Category := TGPXString(Category);
end;
{$ENDIF}

constructor TGPXFile.Create(const GPXFile:string;
                            const OutDir: string;
                            const FunctionPrefs, SavePrefs: TNotifyEvent;
                            const OutStringList: TStringList = nil;
                            const SeqNo: cardinal = 0);

begin
  inherited Create;

  FGPXFile := GPXFile;
  FBaseFile := ChangeFileExt(ExtractFileName(FGPXFile), '');
  if (OutDir <> '') then
    FOutDir := OutDir
  else
    FOutDir := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(ExtractFilePath(FGPXFile) + FBaseFile));
  FOnFunctionPrefs := FunctionPrefs;
  FOnSavePrefs := SavePrefs;
  FOutStringList := OutStringList;
{$IFDEF TRIPOBJECTS}
  FSeqNo := SeqNo;
{$ENDIF}
  CreateGlobals;
end;

constructor TGPXfile.Create(const GPXFile:string;
                            const FunctionPrefs, SavePrefs: TNotifyEvent);
begin
  Create(GPXFile, '', FunctionPrefs, SavePrefs, nil, 0);
end;

destructor TGPXfile.Destroy;
begin
  FreeGlobals;
  inherited Destroy;
end;

procedure TGPXfile.AnalyzeGpx(AllGPXFiles: TGPXFiles = []);
begin
  if (Length(AllGPXFiles) = 0) then
    ProcessGPX([FGPXFile])
  else
    ProcessGPX(AllGPXFiles);
end;

function GPSLocalTime(const Iso: string): string;
begin
  result := FormatDateTime('yyyy-mm-dd hh:nn:ss', ISO8601ToDate(Iso, false));
end;

function TGPXfile.ProcessTrackLogs(const TempFiles: TGPXFiles;
                                   const OutDir: string;
                                   const AStatusBar: TObject = nil): string;

procedure UpdateStatus(const Text0: string; const Text1: string = '');
begin
{$IFDEF FRAMEWORK_VCL}
  if Assigned(AStatusBar) then
    with TStatusBar(AStatusBar) do
    begin
      Panels[0].Text := Text0;
      if (Text1 <> '') then
        Panels[1].Text := Text1;
      Update;
    end;
{$ELSE}
  LogDebug(Text0, Text1);
{$ENDIF}
end;

{$IFDEF TRIPOBJECTS}
var
  CurrentDayList: TDayList;
  DayList: TObjectDictionary<string, TDayList>;
  TracksProcessed: TXmlVSNodeList;
  Track, TrackPoint,
  OutTrack, OutTrackSeg, OutTrackPoint, OutWpt: TXmlVSNode;
  TrackDate, DisplayColor: string;
  PrevDateTime, ThisDateTime: TDateTime;
  Index: integer;
  MinTimeAutoStop: integer;
  TracksXml: TXmlVSDocument;
  TracksRoot: TXmlVSNode;
  OutFile: string;
{$IFDEF FRAMEWORK_VCL}
  CurCursor: HCURSOR;
{$ENDIF}
  Comparison: TComparison<TTimedXmlVSNode>;
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
{$IFDEF FRAMEWORK_VCL}
  CurCursor := GetCursor;
{$ENDIF}
  result := '';
  MinTimeAutoStop := TProcessOptions.GetMinTimeTrackPoints;
  Comparison :=
    function(const Left, Right: TTimedXmlVSNode): Integer
    begin
      result := CompareStr(Left.FDateTime, Right.FDateTime);
    end;

  UpdateStatus('Analyzing', Format('%d GPX Files', [Length(Tempfiles)]));
{$IFDEF FRAMEWORK_VCL}
  SetCursor(CurCursor);
{$ENDIF}
  AnalyzeGpx(TempFiles);

  if not ShowSelectTracks(
    TTagsToShow.WptTrk,
    Format('%s (+ %d more)', [ExtractFileName(Tempfiles[0]), Length(TempFiles) -1] ),
    'Use the Checkboxes to select tracks',
     '*', nil) then
    exit('No track(s) selected');

{$IFDEF FRAMEWORK_VCL}
  SetCursor(CurCursor);
{$ENDIF}
  DayList := TObjectDictionary<string, TDayList>.Create([doOwnsValues]);
  try
    TracksProcessed := GetSelectedTracks;
    try
      for Track in TracksProcessed do
      begin
        UpdateStatus('Reading track', Track.Name);
        DisplayColor := TrackSelectedColor(Track.Name, Track.Text);
        for TrackPoint in Track.ChildNodes do
        begin
          if (TrackPoint.Name <> 'trkpt') then
            continue;
          TrackDate := FindSubNodeValue(TrackPoint, 'time');
          if (TrackDate = '') then
            continue;
          TrackDate := LeftStr(GPSLocalTime(TrackDate), 10);
          if (DayList.ContainsKey(TrackDate)) then
            CurrentDayList := DayList[TrackDate]
          else
          begin
            CurrentDayList := TDayList.Create(True);
            DayList.Add(TrackDate, CurrentDayList)
          end;
          CurrentDayList.Add(TTimedXmlVSNode.Create(TrackPoint));
        end;
      end;
    finally
      TracksProcessed.Free;
    end;

    if (DayList.Count = 0) then
      exit('Selected GPX file(s) have no date/time');

    for TrackDate in DayList.Keys do
    begin
      UpdateStatus('Sorting track log for date', TrackDate);

      CurrentDayList := DayList[TrackDate];
      CurrentDayList.Sort(TComparer<TTimedXmlVSNode>.Construct(Comparison));

      UpdateStatus('Writing track log for date', TrackDate);

      TracksXml := TXmlVSDocument.Create;
      TracksXml.Options := [];
      TracksXml.Encoding := 'utf-8';
      try
        TracksRoot := InitGarminGpx(TracksXml);
        OutTrack := TracksRoot.AddChild('trk');
        OutTrack.AddChild('name').NodeValue := TrackDate;
        OutTrack.AddChild('extensions').
                 AddChild('gpxx:TrackExtension').
                 AddChild('gpxx:DisplayColor').NodeValue := DisplayColor;

        OutTrackSeg := OutTrack.AddChild('trkseg');
        PrevDateTime := 0;
        for Index := 0 to CurrentDayList.Count -1 do
        begin
          ThisDateTime := ISO8601ToDate(CurrentDayList[Index].FDateTime);
          if (SecondsBetween(ThisDateTime, PrevDateTime) < 1) then
            continue;

          if (PrevDateTime <> 0) and
             (SecondsBetween(ThisDateTime, PrevDateTime) > MinTimeAutoStop) then
          begin
            OutWpt := TracksRoot.InsertChild('wpt', 0);
            CloneAttributes(CurrentDayList[Index].FXmlNode, OutWpt);
            OutWpt.AddChild('name').NodeValue :=
              Format('Stop %s-%s',
                 [ GPSLocalTime(CurrentDayList[Index-1].FDateTime),
                   RightStr(GPSLocalTime(CurrentDayList[Index].FDateTime), 8)
                 ]);
          end;

          PrevDateTime := ThisDateTime;
          OutTrackPoint := OutTrackSeg.AddChild('trkpt');
          CloneNode(CurrentDayList[Index].FXmlNode, OutTrackPoint);
        end;

        OutFile := FOutDir +
                   'TrackLog_' +
                   TrackDate + '.gpx';
        TracksXml.SaveToFile(OutFile);
      finally
        TracksXml.Free;
      end;

    end;
    UpdateStatus('Processing track logs finished.', ' ');
  finally
    DayList.Free;
  end;
{$ENDIF}
end;

// Add AllTracks to FrmSelectGpx
procedure TGPXfile.AddSelectTracks(const TagsToShow: TTagsToShow);
{$IFDEF FRAMEWORK_VCL}
var
  Track: TXmlVSNode;
  DisplayColor, RteTrk: string;
  RouteIndex: integer;
  ChildNodeCount: string;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  FrmSelectGPX.AllTracks.Clear;

  // Add Wpt line
  case TagsToShow of
    TTagsToShow.WptRte,
    TTagsToShow.WptTrk,
    TTagsToShow.WptRteTrk:
      begin
        if (WayPointList.Count > 0) then
          FrmSelectGPX.AllTracks.Add('-' + #9 +
                                     IntToStr(WayPointList.Count) + #9 +
                                     'Waypoints' + #9 +
                                     'Wpt');
      end;
  end;

  // Add Rte or Trk lines
  for Track in TrackList do
  begin
    RteTrk := Track.Text;
    case TagsToShow of
      TTagsToShow.WptRte,
      TTagsToShow.Rte:
        if not SameText(RteTrk, 'rte') then
          continue;
      TTagsToShow.WptTrk,
      TTagsToShow.Trk:
        if not SameText(RteTrk, 'trk') then
          continue;
    end;

    if SameText(RteTrk, 'rte') then
    begin
      RouteIndex := RouteViaPointList.FindPos(Track.Name, RteOrigin);
      if (RouteIndex > -1) then
        ChildNodeCount := IntToStr(RouteViaPointList[RouteIndex].ChildNodes.Count);
    end
    else
      ChildNodeCount := IntToStr(Track.ChildNodes.Count);

    if (Track.Find('extensions') <> nil) then
      DisplayColor := GetTrackColor(Track.Find('extensions').Find('gpxx:TrackExtension'))
    else
      DisplayColor := ProcessOptions.DefTrackColor;

    FrmSelectGPX.AllTracks.Add(DisplayColor + #9 +
                               ChildNodeCount + #9 +
                               Track.Name + #9 +
                               RteTrk);
  end;
{$ENDIF}
end;

// Display the Track selection dialog
function TGPXfile.ShowSelectTracks(const TagsToShow: TTagsToShow;
                                   const Caption, SubCaption, CheckMask: string;
                                   const AGetPreviewInfo: TOnGetPreviewInfo): boolean;
{$IFDEF FRAMEWORK_VCL}
var
  TrackColor: string;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  AddSelectTracks(TagsToShow);
  TrackColor := '';
  if (ProcessOptions.SkipTrackDialog = false) then
    TrackColor := ProcessOptions.TrackColor;

  FrmSelectGPX.LoadTracks(TagsToShow, TrackColor, CheckMask, Self, AGetPreviewInfo);
  FrmSelectGPX.Caption := Caption;
  FrmSelectGPX.PnlTop.Caption := SubCaption;
  result := ProcessOptions.HasConsole or
            ProcessOptions.SkipTrackDialog;
  if not result then
    result := (FrmSelectGPX.ShowModal = ID_OK);

  if (result) and
     (ProcessOptions.SkipTrackDialog = false) then
  begin
    if (FrmSelectGPX.CmbOverruleColor.ItemIndex = 0) then
      ProcessOptions.TrackColor := ''
    else
      ProcessOptions.TrackColor := FrmSelectGPX.CmbOverruleColor.Text;
    ProcessOptions.DoPrefSaved;
  end;
{$ELSE}
  result := true;
{$ENDIF}
end;

procedure TGPXfile.DoPostProcess;
begin
  XmlDocument.Encoding := 'utf-8';
  XmlDocument.SaveToFile(FGPXFile);
end;

procedure TGPXfile.WriteTrack2XML(TracksRoot, Track: TXmlVSNode; DisplayColor: string);
var
  OutTrack: TXmlVSNode;
  OutTrackSeg: TXmlVSNode;
  OutTrackPoint: TXmlVSNode;
  InTrackPoint: TXmlVSNode;
  SubNodeValue: string;
begin
  OutTrack := TracksRoot.AddChild('trk');
  OutTrack.AddChild('name').NodeValue := Track.Name;

  OutTrack.AddChild('extensions').
           AddChild('gpxx:TrackExtension').
           AddChild('gpxx:DisplayColor').NodeValue := DisplayColor;

  OutTrackSeg := OutTrack.AddChild('trkseg');
  for InTrackPoint in Track.ChildNodes do
  begin
    if (InTrackPoint.Name <> 'trkpt') then
      continue;
    OutTrackPoint := OutTrackSeg.AddChild('trkpt');
    CloneAttributes(InTrackPoint, OutTrackPoint);

    // Write ele and time. If avail
    SubNodeValue := FindSubNodeValue(InTrackPoint, 'ele');
    if (SubNodeValue <> '') then
      OutTrackPoint.AddChild('ele').NodeValue := SubNodeValue;
    SubNodeValue := FindSubNodeValue(InTrackPoint, 'time');
    if (SubNodeValue <> '') then
      OutTrackPoint.AddChild('time').NodeValue := SubNodeValue;
  end;
end;

function TGPXfile.SaveSelectionAsXML(const OutFile: string): integer;
{$IFDEF FRAMEWORK_VCL}
var
  GPXNode, GpxSubNode, XMLRoot: TXmlVSNode;
  XML: TXmlVSDocument;
  AnItem: TListItem;
  SelectedItem: Char;
{$ENDIF}
begin
  result := 0;
{$IFDEF FRAMEWORK_VCL}
  GpxNode := XmlDocument.ChildNodes.Find('gpx');
  if (GpxNode = nil) then
    exit;
  XML := TXmlVSDocument.Create;
  try
    XMLRoot := InitGarminGpx(XML);
    for AnItem in FrmSelectGPX.LvTracks.Items do
    begin
      if not (AnItem.Checked) then
        continue;
      SelectedItem := UpperCase(AnItem.SubItems[0] + ' ')[1];
      case SelectedItem of
      'W':
        begin
          for GpxSubNode in GPXNode.ChildNodes do
          begin
            if (GpxSubNode.Name = 'wpt') then
            begin
              CloneNode(GpxSubNode, XMLRoot.AddChild('wpt'));
              Inc(result);
            end;
          end;
        end;
      'R':
        begin
          for GpxSubNode in GPXNode.ChildNodes do
          begin
            if (GpxSubNode.Name = 'rte') and
               (FindSubNodeValue(GpxSubNode, 'name') = AnItem.Caption) then
            begin
              CloneNode(GpxSubNode, XMLRoot.AddChild('rte'));
              Inc(result);
            end;
          end;
        end;
      'T':
        begin
          for GpxSubNode in GPXNode.ChildNodes do
          begin
            if (GpxSubNode.Name = 'trk') and
               (FindSubNodeValue(GpxSubNode, 'name') = AnItem.Caption) then
            begin
              CloneNode(GpxSubNode, XMLRoot.AddChild('trk'));
              Inc(result);
            end;
          end;
        end;
      end;
    end;
    Xml.SaveToFile(OutFile);
  finally
    XML.Free;
  end;
{$ENDIF}
end;

procedure TGPXfile.DoCreateTracks;
var
  TracksXml: TXmlVSDocument;
  TracksRoot: TXmlVSNode;
  Track : TXmlVSNode;
  OutFile, DisplayColor: string;
  TracksProcessed: TXmlVSNodeList;
begin
  TracksProcessed := GetSelectedTracks;
  TracksXml := TXmlVSDocument.Create;
  try
    TracksRoot := InitGarminGpx(TracksXml);

    for Track in TracksProcessed do
    begin
      DisplayColor := TrackSelectedColor(Track.Name, Track.Text);
      WriteTrack2XML(TracksRoot, Track, DisplayColor);
    end;

    OutFile := FOutDir +
               'Tracks_' +
               FBaseFile +
               ExtractFileExt(FGPXFile);
    TracksXml.SaveToFile(OutFile);
  finally
    TracksXml.Free;
    TracksProcessed.Free;
  end;
end;

procedure TGPXfile.DoCreateWayPoints;
var
  WptXml: TXmlVSDocument;
  WptRoot: TXmlVSNode;
  RouteWayPoints, WayPoint: TXmlVSNode;
  ExtensionsNode: TXmlVSNode;
  OutFile: string;
  IsViaPt: boolean;
begin

  WptXml := TXmlVSDocument.Create;
  try
    WptRoot := InitGarminGpx(WptXml);

  // Create Way points, from Way points
    if (ProcessOptions.ProcessWayPtsInWayPts) then
    begin
      for WayPoint in WayPointList do
      begin
        if (WayPointNotProcessed(WayPoint)) then
          CloneNode(WayPoint, WptRoot.AddChild(WayPoint.Name));
      end;
      if (WptRoot.ChildNodes.Count > 0) then
      begin
        OutFile := FOutDir +
             'WayPoints_' +
             FBaseFile +
             ExtractFileExt(FGPXFile);
        WptXml.SaveToFile(OutFile);
      end;
    end;

  // Create Way points, from Via, or Shaping points in routes.
  // Create a file per route/track
    if ((ProcessOptions.ProcessViaPtsInWayPts) or (ProcessOptions.ProcessShapePtsInWayPts)) and
       (ProcessOptions.ProcessWayPtsFromRoute) then
    begin
      for RouteWayPoints in WayPointFromRouteList do
      begin
        WptXml.Clear;
        WptRoot := InitGarminGpx(WptXml);

        for WayPoint in RouteWayPoints.ChildNodes do
        begin
          if (WayPointNotProcessed(WayPoint)) then
          begin
            IsViaPt := false;
            ExtensionsNode := WayPoint.find('extensions');
            if (ExtensionsNode <> nil) then
              IsViaPt := (ExtensionsNode.Find('trp:ViaPoint') <> nil);

            if ((IsViaPt) and (ProcessOptions.ProcessViaPtsInWayPts)) or
               ((IsViaPt = false) and (ProcessOptions.ProcessShapePtsInWayPts)) then
              CloneNode(WayPoint, WptRoot.AddChild(WayPoint.Name));
          end;
        end;

        if (WptRoot.ChildNodes.Count > 0) then
        begin
          OutFile := FOutDir +
                     'WayPoints_' +
                     EscapeFileName(RouteWayPoints.Name) +
                     ExtractFileExt(FGPXFile);
          WptXml.SaveToFile(OutFile);
        end;
      end;
    end;
  finally
    WptXml.Free;
  end;
end;

procedure TGPXFile.DoCreatePOI;
{$IFDEF GPI}
var
  OutFile: string;
  TourGuidePath: string;
  RouteWayPoints, WayPoint: TXmlVSNode;
  GPIFile: TGPI;
  POIGroup: TPOIGroup;
  S: TBufferedFileStream;
  CatId: integer;
  BmpId: integer;
  Mp3Id: integer;
  MediaId: smallint;
  IsViaPt: boolean;
  ExtensionsNode: TXmlVSNode;
  LinkNode: TXmlVSNode;
  RoutesProcessed: TXmlVSNodeList;
  LinkNodes: TXmlVsNodeList;
{$ENDIF}
begin
{$IFDEF GPI}
  OutFile := ChangeFileExt(FOutDir + FBaseFile, '.gpi');
  try
    S := TBufferedFileStream.Create(OutFile, fmCreate);
    try
      GPIFile := TGPI.Create(GPIVersion);
      GPIFile.WriteHeader(S);
      PoiGroup := GPIFile.CreatePOIGroup(TGPXString(ProcessOptions.CatGPX + FBaseFile));

      if (ProcessOptions.ProcessWayPtsInGpi) then
      begin
        for WayPoint in WayPointList do
        begin
          if (WayPointNotProcessed(WayPoint)) then
          begin
            CatId := PoiGroup.AddCat(GPXCategory(ProcessOptions.CatSymbol + FindSubNodeValue(WayPoint, 'sym'))); // Symbol

            // MediaId for TourGuide.
            // Use either fully qualified names, or subdir of GPX
            LinkNodes := WayPoint.FindNodes('link');
            try
              MediaId := -1;
              for LinkNode in LinkNodes do
              begin
                TourGuidePath := ReplaceAll(LinkNode.Attributes['href'], ['/', '%20'], ['\', ' ']);
                if (MediaId < 0) then
                  MediaId := PoiGroup.AddGPXMedia;
                PoiGroup.AddMedia(MediaId, ExtractFilePath(FGPXFile), TourGuidePath);
              end;
            finally
              LinkNodes.Free;
            end;

            // Check media.
            // Returns BmpId to use if not specified. EG from <sym>
            // Returns Mp3Id. Usually MediaId, but if duplicate found uses original
            POIGroup.CheckTourGuideMedia(MediaId, BmpId, Mp3Id);

            // If no Media requested, or no Bmp in Media, use the symbol as bitmap
            if (BmpId < 0) then
              BmpId := PoiGroup.AddBmp(GPXBitMap(WayPoint));

            // Add WPt
            PoiGroup.AddWpt(GPXWayPoint(CatId, BmpId, MediaId, Mp3Id, WayPoint));
          end;
        end;
      end;

      // Create Way points, from Via, or Shaping points in routes.
      // Create a file per route/track
      RoutesProcessed := GetSelectedRoutes;
      try
        if ((ProcessOptions.ProcessViaPtsInGpi) or (ProcessOptions.ProcessShapePtsInGpi)) and
           (ProcessOptions.ProcessWayPtsFromRoute) then
        begin
          for RouteWayPoints in WayPointFromRouteList do
          begin
            if (RoutesProcessed.Find(RouteWayPoints.Name) = nil) then
              continue;
            CatId := PoiGroup.AddCat(GPXCategory(ProcessOptions.CatRoute + RouteWayPoints.Name)); // RouteName

            for WayPoint in RouteWayPoints.ChildNodes do
            begin
              if (WayPointNotProcessed(WayPoint)) then
              begin
                IsViaPt := false;
                ExtensionsNode := WayPoint.find('extensions');
                if (ExtensionsNode <> nil) then
                  IsViaPt := (ExtensionsNode.Find('trp:ViaPoint') <> nil);

                if ((IsViaPt) and (ProcessOptions.ProcessViaPtsInGpi)) or
                   ((IsViaPt = false) and (ProcessOptions.ProcessShapePtsInGpi)) then
                begin
                  BmpId := PoiGroup.AddBmp(GPXBitMap(WayPoint));
                  PoiGroup.AddWpt(GPXWayPoint(CatId, BmpId, -1, -1, WayPoint));
                end;
              end;
            end;

          end;
        end;
      finally
        RoutesProcessed.Free;
      end;

      POIGroup.Write(S);
      GPIFile.WriteEnd(S);
    finally
      S.Free;
    end;

  //On Windows show the error and continue with next file. On Adroid just raise the error.
  except on E:Exception do
{$IFDEF FRAMEWORK_VCL}
      MessageDlg(E.Message, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0);
{$ELSE}
      raise;
{$ENDIF}
  end;
{$ENDIF}
end;

procedure TGPXFile.DoCreateKML;
{$IFDEF KML}
var
  OutFile, Lat, Lon, DisplayColor, Description: string;
  TracksProcessed: TXmlVSNodeList;
  RouteWayPoint, WayPoint: TXmlVSNode;
  Track : TXmlVSNode;
  Folder: IXMLNode;
  TrackPoint: TXmlVSNode;
  Helper: TKMLHelper;
  PrevCoords, KmlCoords: TCoords;
  CoordDist, MinKmlDistKms: double;
{$ENDIF}
begin
{$IFDEF KML}
  MinKmlDistKms := ProcessOptions.GetMinKmlDistKms;
  OutFile := FOutDir + ChangeFileExt(ExtractFileName(FGPXFile), '.kml');
  Helper := TKMLHelper.Create(OutFile);
  Helper.FormatSettings := GetLocaleSetting;

  try
    Helper.WriteHeader;

    if (ProcessOptions.ProcessTracks) then
    begin
      Helper.UseFolder := (FrmSelectGpx.CheckedCount > 1); // Trk2RT compatibility
      TracksProcessed := GetSelectedTracks;
      try
        for Track in TracksProcessed do
        begin
          DisplayColor := FrmSelectGPX.TrackSelectedColor(Track.Name, Track.Text);
          Helper.WritePointsStart(Track.Name, DisplayColor);
          PrevCoords := Default(TCoords);
          for TrackPoint in Track.ChildNodes do
          begin
            if (TrackPoint.Name <> 'trkpt') then
              continue;
            KmlCoords.FromAttributes(TrackPoint.AttributeList);

            // Filter KML points to keep line on the ground while flying
            if (MinKmlDistKms > 0) and
                (TrackPoint <> Track.LastChild) then
            begin
              CoordDist := CoordDistance(PrevCoords, KmlCoords, TDistanceUnit.duKm);
              if (CoordDist < MinKmlDistKms) then
                continue;
              PrevCoords := KmlCoords;
            end;

            KmlCoords.FormatLatLon(Lat, Lon);
            Helper.WritePoint(Lon, Lat, '0');
          end;
          Folder := Helper.WritePointsEnd;

          if (ProcessOptions.ProcessCreateRoutePoints) then
          begin
            for RouteWayPoint in RouteViaPointList do
            begin
              if (RouteWayPoint.Text <> Track.Text) or
                 (RouteWayPoint.Name <> Track.Name) then
                continue;
              for WayPoint in RouteWayPoint.ChildNodes do
              begin
                KmlCoords.FromAttributes(WayPoint.AttributeList);
                KmlCoords.FormatLatLon(Lat, Lon);

                Description := ReplaceAll(FindSubNodeValue(WayPoint, 'cmt'), [#13#10, #13, #10], [', ', ', ', ', ']);
                if (Description <> '') then
                  Description := Description + ', ';
                Description := Description + FindSubNodeValue(WayPoint, 'desc');

                Helper.WritePlace( Folder,
                                   Format('%s,%s,%s ', [lon, lat, '0']),
                                   FindSubNodeValue(WayPoint, 'name'),
                                   Description);
              end;
            end;
            Helper.WritePlacesEnd;
          end;
        end;
      finally
        TracksProcessed.Free;
      end;
    end;
    Helper.WriteFooter;
    Helper.WriteKml;
  finally
    Helper.Free;
  end;
{$ENDIF}
end;

procedure TGPXFile.DoCreateCalc(const RouteName, TransportMode, CalculationMode, OutFile: string;
                                const IncludeRoute, AutoShapingPoints: boolean;
                                const GeoApifyRecords: TGeoApifyRecords);
{$IFDEF TRIPOBJECTS}
var
  Lat, Lon: string;
  OutExtensions, OutPointType, CalcRoot, RouteWayPoint, WayPoint: TXmlVSNode;
  Track : TXmlVSNode;
  OutRte, OutRtePt, OutName: TXmlVSNode;
  OutTrack, OutTrackSeg, OutTrackPt, TrackPoint: TXmlVSNode;
  RoutePtDist: double;
  AddedRoutePtCoords, PrevRoutePtCoords, NextRoutePtCoords: TCoords;
  CalcXml: TXmlVSDocument;
  RoutePtCnt, AddedCnt: integer;

  procedure AddOrgRoutePoint;
  begin
    OutRtePt := OutRte.AddChild('rtept');
    OutRtePt.AttributeList.Add('lon').Value := GeoApifyRecords[RoutePtCnt].Lon;
    OutRtePt.AttributeList.Add('lat').Value := GeoApifyRecords[RoutePtCnt].Lat;
    OutRtePt.AddChild('name').NodeValue := GeoApifyRecords[RoutePtCnt].Name;
    OutRtePt.AddChild('cmt').NodeValue := GeoApifyRecords[RoutePtCnt].Address;
    OutRtePt.AddChild('desc').NodeValue := GeoApifyRecords[RoutePtCnt].Address;

    // Add Symbol
    if (RoutePtCnt = Low(GeoApifyRecords)) then
      OutRtePt.AddChild('sym').NodeValue := ProcessOptions.BeginSymbol
    else if (RoutePtCnt = High(GeoApifyRecords)) then
      OutRtePt.AddChild('sym').NodeValue := ProcessOptions.EndSymbol
    else
      OutRtePt.AddChild('sym').NodeValue := ProcessOptions.DefRtePtSymbol;

    if (GeoApifyRecords[RoutePtCnt].Via) then
    begin
      OutPointType := OutRtePt.AddChild('extensions').AddChild('trp:ViaPoint');
      OutPointType.AddChild('trp:CalculationMode').NodeValue := CalculationMode;
    end
    else
      OutRtePt.AddChild('extensions').AddChild('trp:ShapingPoint');
  end;
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
  CalcXml := TXmlVSDocument.Create;
  try
    CalcRoot := InitGarminGpx(CalcXml);

    if (IncludeRoute) and
       (ProcessOptions.ProcessCreateRoutePoints) and
       (High(GeoApifyRecords) = RouteViaPointList.Count) then // intermediate_waypoint_mode=pass_through not supported for routes.
    begin
      RoutePtCnt := 0;
      OutRte := CalcRoot.AddChild('rte');
      OutRte.AddChild('name').NodeValue := RouteName;
      OutExtensions := OutRte.AddChild('extensions');
      OutExtensions.AddChild('gpxx:RouteExtension').AddChild('gpxx:IsAutoNamed').NodeValue := 'false';
      OutExtensions.AddChild('trp:Trip').AddChild('trp:TransportationMode').NodeValue := TransportMode;

      for RouteWayPoint in RouteViaPointList do
      begin
        AddOrgRoutePoint;

        if (AutoShapingPoints) then
        begin
          PrevRoutePtCoords.Lat := StrToFloat(GeoApifyRecords[RoutePtCnt].Lat, FormatSettings);;
          PrevRoutePtCoords.Lon := StrToFloat(GeoApifyRecords[RoutePtCnt].Lon, FormatSettings);;
          NextRoutePtCoords.Lat := StrToFloat(GeoApifyRecords[RoutePtCnt +1].Lat, FormatSettings);;
          NextRoutePtCoords.Lon := StrToFloat(GeoApifyRecords[RoutePtCnt +1].Lon, FormatSettings);;
          AddedCnt := 0;
          for WayPoint in RouteWayPoint.ChildNodes do
          begin
            AddedRoutePtCoords.FromAttributes(WayPoint.AttributeList);
            // Check not too close to existing route points
            RoutePtDist := CoordDistance(PrevRoutePtCoords, AddedRoutePtCoords, TDistanceUnit.duKm);
            if (RoutePtDist < ProcessOptions.MinShapeDistKms) then
              continue;
            RoutePtDist := CoordDistance(NextRoutePtCoords, AddedRoutePtCoords, TDistanceUnit.duKm);
            if (RoutePtDist < ProcessOptions.MinShapeDistKms) then
              continue;

            AddedRoutePtCoords.FormatLatLon(Lat, Lon);
            OutRtePt := OutRte.AddChild('rtept');
            CloneNode(WayPoint, OutRtePt);
            Inc(AddedCnt);
            OutName := OutRtePt.Find('name');
            if (Assigned(OutName)) then
              OutName.NodeValue := Format('%s_%d (%s)', [GeoApifyRecords[RoutePtCnt].Name, AddedCnt, OutName.NodeValue]);
          end;
        end;

        Inc(RoutePtCnt);
      end;
      AddOrgRoutePoint;
    end;

    if (ProcessOptions.ProcessTracks) then
    begin
      OutTrack := CalcRoot.AddChild('trk');
      OutTrack.AddChild('name').NodeValue := RouteName;
      OutTrack.AddChild('extensions').
               AddChild('gpxx:TrackExtension').
               AddChild('gpxx:DisplayColor').NodeValue := ProcessOptions.GeoApifyColor;

      OutTrackSeg := OutTrack.AddChild('trkseg');
      for Track in TrackList do
      begin
        for TrackPoint in Track.ChildNodes do
        begin
          if (TrackPoint.Name <> 'trkpt') then
            continue;
          OutTrackPt := OutTrackSeg.AddChild('trkpt');
          CloneNode(TrackPoint, OutTrackPt);
        end;
      end;
    end;
    CalcXml.SaveToFile(OutFile);

  finally
    CalcXml.Free;
  end;
{$ENDIF}
end;

function TGPXFile.GetSelected(const Preferred: string): TXmlVSNodeList;
var
  Track: TXmlVSNode;
  DisplayColor: string;
begin
  result := TXmlVSNodeList.Create(false);

  // First add the preferred (trk, or rte)
  for Track in TrackList do
  begin
    DisplayColor := TrackSelectedColor(Track.Name, Track.Text);
    if (DisplayColor = '') then
      continue;
    if (Track.Text <> Preferred) then
      continue;

    result.Add(Track);
  end;

  // Now add not preferred only if not exists
  for Track in TrackList do
  begin
    DisplayColor := TrackSelectedColor(Track.Name, Track.Text);
    if (DisplayColor = '') then
      continue;

    if (UniqueTracks) and
       (result.FindPos(Track.Name) > -1) then
        continue;

     result.Add(Track);
  end;

end;

// Get unique list of selected tracks.
// Prefer origin <trk>
function TGPXFile.GetSelectedTracks: TXmlVSNodeList;
begin
  result := GetSelected(TrkOrigin);
end;

// Prefer origin <rte>
function TGPXFile.GetSelectedRoutes: TXmlVSNodeList;
begin
  result := GetSelected(RteOrigin);
end;

// Waypoints selected. (all or none)
function TGPXFile.GetSelectedWayPts: boolean;
begin
{$IFDEF FRAMEWORK_VCL}
  result := FrmSelectGpx.WayPtsSelected;
{$ELSE}
  result := false;
{$ENDIF}
end;

procedure TGPXFile.Track2OSMTrackPoints(Track: TXmlVSNode;
                                        var TrackId: integer;
                                        TrackStringList: TStringList);
{$IFDEF OSMMAP}
var
  Lon, Lat, DisplayColor, Color, LayerName, RoutePointName: string;
  RouteWayPoint, WayPoint: TXmlVSNode;
  TrackPoint: TXmlVSNode;
  RtePtExtensions: TXmlVSNode;
  LayerId: integer;
  HasTrackPts: boolean;
  TrackCoords: TCoords;
{$ENDIF}
begin
{$IFDEF OSMMAP}
  TrackStringList.Clear;
{$IFDEF FRAMEWORK_VCL}
  DisplayColor := FrmSelectGpx.TrackSelectedColor(Track.Name, Track.Text);
{$ELSE}
  DisplayColor := ProcessOptions.TrackColor;
{$ENDIF}
  if (DisplayColor = '') then
    exit;

  HasTrackPts := false;
  for TrackPoint in Track.ChildNodes do
  begin
    if (TrackPoint.Name <> 'trkpt') then
      continue;

    HasTrackPts := true;
    TrackCoords.FromAttributes(TrackPoint.AttributeList);
    TrackCoords.FormatLatLon(Lat, Lon);
    TrackStringList.Add(Format('  AddTrkPoint(%s,%s);', [ Lat, Lon]));
  end;

  if (ProcessOptions.ProcessCreateRoutePoints) then
  begin
    for RouteWayPoint in RouteViaPointList do
    begin
      if (RouteWayPoint.Text <> Track.Text) or
         (RouteWayPoint.Name <> Track.Name) then
        continue;

      for WayPoint in RouteWayPoint.ChildNodes do
      begin
        TrackCoords.FromAttributes(WayPoint.AttributeList);
        TrackCoords.FormatLatLon(Lat, Lon);
        RoutePointName := EscapeDQuote(FindSubNodeValue(WayPoint, 'name'));
        LayerId := TrackId + 1;
        LayerName := Format('Shape: %s', [EscapeDQuote(Track.Name)]);
        Color := 'blue';

        RtePtExtensions := WayPoint.Find('extensions');
        if (RtePtExtensions <> nil) and
           (RtePtExtensions.Find('trp:ViaPoint') <> nil) then
        begin
          LayerId := TrackId;
          LayerName := Format('Via: %s', [EscapeDQuote(Track.name)]);
          Color := 'red';
        end;
        if (HasTrackPts = false) then // Draw straight lines between route points if no track avail.
          TrackStringList.Add(Format('  AddTrkPoint(%s,%s);', [ Lat, Lon]));
        TrackStringList.Add(Format('  AddRoutePoint(%d, "%s", "%s", %s, %s, "%s");',
                                   [LayerId,
                                    LayerName,
                                    RoutePointName,
                                    Lat,
                                    Lon,
                                    Color]));
      end;
      Inc(TrackId, 2);
    end;
  end;
  TrackStringList.Add(Format('  CreateTrack("%s", "%s");', [EscapeDQuote(Track.Name), OSMColor(DisplayColor)]));
{$ENDIF}
end;

procedure TGPXFile.Track2FITTrackPoints(Track: TXmlVSNode;
                                        var TrackId: integer;
                                        TrackStringList: TStringList);
{$IFDEF TRIPOBJECTS}
var
  TrackPoint: TXmlVSNode;
  Rte, RtePt: TXmlVSNode;
  Coords: TCoords;
  PrevCoords: TCoords;
  UnixTime: cardinal;
  WinDateTime: TDateTime;
  GpxTime: string;
  Ele: string;
  CurrentDist: double;
  BikeSpeed: double; // in 100 meters / sec

  function CoordAsInt(CoordDec: double): integer;
  begin
    result := Round(SimpleRoundTo(CoordDec, -10) * 4294967296 / 360);
  end;
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
  BikeSpeed := (ProcessOptions.DefRoadSpeed * 100000) / 3600;
  TrackStringList.Clear;
  UnixTime := 0;

  TrackStringList.Add(Format('%s', [EscapeFileName(Track.Name)]));

  for TrackPoint in Track.ChildNodes do
  begin
    if (TrackPoint.Name = 'trkpt') then
    begin
      PrevCoords.FromAttributes(TrackPoint.AttributeList);

      GpxTime := FindSubNodeValue(TrackPoint, 'time');
      if (GpxTime <> '') and
        TryISO8601ToDate(GpxTime, WinDateTime, false) then
        UnixTime := TUnixDateConv.DateTimeAsCardinal(WinDateTime)
      else
        UnixTime := TUnixDateConv.DateTimeAsCardinal(Now);
      UnixTime := UnixTime + Cardinal(TrackId);  // Time needs to be unique.

      break;
    end;
  end;

  for Rte in RouteViaPointList do
  begin
    if (Rte.Name <> Track.Name) then
      continue;
    for RtePt in Rte.ChildNodes do
    begin
      Coords.FromAttributes(RtePt.AttributeList);
      TrackStringList.Add(Format('0,%u,%u,%u,%1.0f,%s,%s',
                                [UnixTime,
                                 CoordAsInt(Coords.Lat),
                                 CoordAsInt(Coords.Lon),
                                 0.0,
                                 '0',
                                 ReplaceAll(FindSubNodeValue(RtePt, 'name'), [' ', #9], ['_', '_'])
                                ]));

    end;
  end;

  for TrackPoint in Track.ChildNodes do
  begin
    if (TrackPoint.Name <> 'trkpt') then
      continue;

    Coords.FromAttributes(TrackPoint.AttributeList);
    CurrentDist := (CoordDistance(Coords, PrevCoords, TDistanceUnit.duKm) * 100000); // * 100m
    PrevCoords := Coords;
    if (CurrentDist = 0) then
      continue;

    // speed?
    UnixTime := UnixTime + Round((CurrentDist / BikeSpeed));

    Ele := FindSubNodeValue(TrackPoint, 'ele');
    if (Ele = '') then
      Ele := '0';
    TrackStringList.Add(Format('1,%u,%u,%u,%1.0f,%s',
                              [UnixTime,
                               CoordAsInt(Coords.Lat),
                               CoordAsInt(Coords.Lon),
                               CurrentDist,
                               Ele]));
  end;
  TrackStringList.Add(Chr(26)); // EOF for Stdin
{$ENDIF}
end;

procedure TGPXFile.DoCreateHTML;
{$IFDEF OSMMAP}
var
  TracksProcessed: TXmlVSNodeList;
  OutFile: string;
  Track: TXmlVSNode;
  TrackId: integer;
  TrackPointList: TStringList;
{$ENDIF}
begin
{$IFDEF OSMMAP}
  if (ProcessOptions.HtmlOutput = THtmlOutput.Kurviger) then
    exit;

  TrackPointList := TStringList.Create;
  TracksProcessed := GetSelectedTracks;
  try
    for Track in TracksProcessed do
    begin
      TrackId := 0; // We get a new HTML file for every track/route
      Track2OSMTrackPoints(Track, TrackId, TrackPointList);
      OutFile := FOutDir + ChangeFileExt(EscapeFileName(Track.Name), '.html');
      CreateOSMMapHtml(OutFile, TrackPointList);
    end;
  finally
    TrackPointList.Free;
    TracksProcessed.Free;
  end;
{$ENDIF}
end;

procedure TGPXFile.DoCreateKurviger;
{$IFDEF TRIPOBJECTS}
{$IFDEF OSMMAP}
var
  RoutesProcessed: TXmlVSNodeList;
  Route, Rte: TXmlVSNode;
  KurvUrl, HTML: string;
  OutFile: string;
{$ENDIF}
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
{$IFDEF OSMMAP}
  if (ProcessOptions.KurvigerUrl = '') then
    exit;

  RoutesProcessed := GetSelectedRoutes;
  try
    for Route in RoutesProcessed do
    begin
      for Rte in WayPointFromRouteList do
      begin
        // Get Route Via points of this route
        if (Rte.Name <> Route.Name) then
          continue;

        KurvUrl := ProcessOptions.GetKurvigerUrl(Rte);
        if (Assigned(FOutStringList)) then
          FOutStringList.Add(KurvUrl)
        else
        begin
          if (ProcessOptions.HtmlOutput <> THtmlOutput.OSM) then
          begin
            OutFile := FOutDir + ChangeFileExt(EscapeFileName(Rte.Name), '_kurviger.html');
            HTML := Format('<html><head><meta http-equiv="refresh" content="3;url=%s" /></head><body>', [KurvUrl]);
            HTML := HTML + '<h1>If not redirected in 3 Seconds.<br><br>';
            HTML := HTML + Format('<a href="%s">Click here to open %s in <b>Kurviger</b></a></h1></body></html>', [KurvUrl, Rte.Name]);
            TFile.WriteAllText(OutFile, HTML);
          end;
        end;
      end;
    end;
  finally
    RoutesProcessed.Free;
  end;
{$ENDIF}
{$ENDIF}
end;

procedure TGPXFile.DoCreateOSMPoints;
var
  TracksProcessed: TXmlVSNodeList;
  WayPoint, Track : TXmlVSNode;
  TrackId: integer;
  WptCoords: TCoords;
  Lat, Lon: string;
  TrackPointList: TStringList;
begin
  FOutStringList.Clear;
  TracksProcessed := GetSelectedTracks;
  TrackPointList := TStringList.Create;
  try
    TrackId := 0;
    for Track in TracksProcessed do
    begin
      Track2OSMTrackPoints(Track, TrackId, TrackPointList);
      FOutStringList.AddStrings(TrackPointList);
    end;

    if (GetSelectedWayPts) then
    begin
      for WayPoint in WayPointList do
      begin
          WptCoords.FromAttributes(WayPoint.AttributeList);
          WptCoords.FormatLatLon(Lat, Lon);

          FOutStringList.Add(Format('  AddRoutePoint(%d, "%s", "%s", %s, %s, "%s");',
                                 [TrackId,
                                  'Wpt',
                                  FindSubNodeValue(WayPoint, 'name'),
                                  Lat,
                                  Lon,
                                  ProcessOptions.DefWayPointColor]));
      end;
    end;
  finally
    TrackPointList.Free;
    TracksProcessed.Free;
  end;
end;

procedure TGPXFile.DoCreatePOLY;
var
  RouteViaPoints, ViaPoint: TXmlVSNode;
  OutFile: string;
  F: TextFile;
  Coords: TCoords;
begin
  for RouteViaPoints in RouteViaPointList do
  begin
    OutFile := FOutDir +
               EscapeFileName(RouteViaPoints.Name) +
               '.poly';
    AssignFile(F, OutFile);
    Rewrite(F);
    Writeln(F, EscapeFileName(RouteViaPoints.Name) );
    Writeln(F, '1');
    for ViaPoint in RouteViaPoints.ChildNodes do
    begin
      Coords.FromAttributes(ViaPoint.AttributeList);
      Writeln(F, ' ',
              FormatFloat('  0.00000000;  -0.00000000;  0.00', Coords.Lon, FormatSettings),
              ' ',
              FormatFloat('  0.00000000;  -0.00000000;  0.00', Coords.Lat, FormatSettings));
    end;
    Writeln(F, 'END');
    Writeln(F, 'END');
    CloseFile(F);
  end;
end;

procedure TGPXFile.DoCreateFITPoints;
{$IFDEF FRAMEWORK_VCL}
var
  TracksProcessed: TXmlVSNodeList;
  Track : TXmlVSNode;
  TrackId: integer;
  TrackPointList: TStringList;
  ResOut, ResErr: string;
  ResExit: DWord;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  TracksProcessed := GetSelectedTracks;
  TrackPointList := TStringList.Create;
  try
    TrackId := 0;
    for Track in TracksProcessed do
    begin
      Track2FITTrackPoints(Track, TrackId, TrackPointList);
      Inc(TrackId);
      Sto_RedirectedExecute('trk2fit.exe', FOutDir, ResOut, ResErr, ResExit, TrackPointList.Text);
      if (ResExit <> 0) then
        raise Exception.Create(Track.NodeValue + #10 + ResOut + #10 + ResErr);
    end;
  finally
    TrackPointList.Free;
    TracksProcessed.Free;
  end;
{$ENDIF}
end;

procedure TGPXFile.StripRtePt(const RtePtNode: TXmlVSNode);
var
  ExtensionNode: TXmlVSNode;
  ViaPointNode: TXmlVSNode;
  CalculationModeNode: TXmlVSNode;
  RtePtExtensions: TXmlVSNode;
begin
  RtePtExtensions := RtePtNode.Find('extensions');
  if (RtePtExtensions = nil) then
    exit;

  // Override CalculationMode
  if (ProcessOptions.DefCalculationMode <> TRoutePreference.rmNA) then
  begin
    ViaPointNode := RtePtExtensions.Find('trp:ViaPoint');
    if (ViaPointNode <> nil) then
    begin
      CalculationModeNode := ViaPointNode.Find('trp:CalculationMode');
      if (CalculationModeNode <> nil) then
        CalculationModeNode.NodeValue := TTripFuncs.RoutePref2Desc(ProcessOptions.DefCalculationMode, ProcessOptions.TripModel);
    end;
  end;

  ExtensionNode := RtePtExtensions.Find('gpxx:RoutePointExtension');
  if (ExtensionNode <> nil) then
    ExtensionNode.ChildNodes.DeleteRange(0, ExtensionNode.ChildNodes.Count);
end;

procedure TGPXFile.StripRte(const RteNode: TXmlVSNode);
var
  RtePtNode: TXmlVSNode;
  ExtensionsNode: TXmlVSNode;
  TripNode: TXmlVSNode;
  TransportationModeNode: TXmlVSNode;
  TransportMode: string;
  RtePts: TXmlVSNodeList;
begin
  // Override TransportationMode
  if (ProcessOptions.DefTransportMode <> TTransportMode.tmNa) then
  begin
    IntToIdent(Ord(ProcessOptions.DefTransportMode), TransportMode, TransportModeMap);
    ExtensionsNode := RteNode.Find('extensions');
    if (ExtensionsNode <> nil) then
    begin
      TripNode := ExtensionsNode.Find('trp:Trip');
      if (TripNode <> nil) then
      begin
        TransportationModeNode := TripNode.Find('trp:TransportationMode');
        if (TransportationModeNode <> nil) then
          TransportationModeNode.NodeValue := TransportMode;
      end;
    end;
  end;

  RtePts := RteNode.FindNodes('rtept');
  if (RtePts = nil) then
    exit;
  try
    for RtePtNode in RtePts do
      StripRtePt(RtePtNode)
  finally
    RtePts.Free;
  end;
end;

procedure TGPXFile.DoCreateRoutes;
var
  OutFile: string;
  RteNode, GpxNode: TXmlVSNode;
  Node2Delete: TXmlVSNode;
  Node2DeletePos: integer;
  RoutesProcessed: TXmlVSNodeList;
begin
  RoutesProcessed := GetSelectedRoutes;
  try
    GpxNode := FXmlDocument.ChildNodes.find('gpx');  // Look for <gpx> node
    if (GpxNode = nil) or
     (GpxNode.Name <> 'gpx') then
      exit;

    // Remove WayPt and Trk from GPX
    for Node2DeletePos := GpxNode.ChildNodes.Count -1 downto 0 do
    begin
      Node2Delete := GpxNode.ChildNodes[Node2DeletePos];

      if (DeleteWayPtsInRoute) and
         (Node2Delete.Name = 'wpt') then
      begin
        GpxNode.ChildNodes.Delete(Node2DeletePos);
        continue;
      end;

      if (DeleteTracksInRoute) and
         (Node2Delete.Name = 'trk') then
      begin
        GpxNode.ChildNodes.Delete(Node2DeletePos);
        continue;
      end;

      if (Node2Delete.Name = 'rte') and
         (RoutesProcessed.Find(FindSubNodeValue(Node2Delete, 'name')) = nil) then // Delete routes not selected
      begin
        GpxNode.ChildNodes.Delete(Node2DeletePos);
        continue;
      end;

    end;

    for RteNode in GpxNode.ChildNodes do
    begin
      if (RteNode.Name = 'rte') then // Only want <rte> nodes. No <trk> or <wpt>
        StripRte(RteNode);
    end;

  finally
    RoutesProcessed.Free;
  end;

  OutFile := FOutDir +
             'Routes_' +
             FBaseFile +
             ExtractFileExt(FGPXFile);
  XmlDocument.Encoding := 'utf-8';
  XmlDocument.SaveToFile(OutFile);
end;

procedure TGPXFile.DoCreateCompleteRoutes;
{$IFDEF FRAMEWORK_VCL}
var
  OutFile: string;
{$ENDIF}
begin
{$IFDEF FRAMEWORK_VCL}
  OutFile := FOutDir + ExtractFilename(FGPXFile);
  if not CopyFile(PWideChar(FGPXFile), PWideChar(OutFile), false) then
    raise Exception.Create(Format(GPX_ERR_CouldNotCopy, [FGPXFile, #10, FOutDir]))
{$ENDIF}
end;

{$IFDEF TRIPOBJECTS}
function TGPXFile.BuildSubClassesList(const RtePts: TXmlVSNodeList): boolean;
var
  ARtePt: TXmlVSNode;
  FirstRtePt, LastRtePt: TXmlVSNode;
  ScType: TSubClassType;
begin
  SubClassList.Clear;

  // From to segment
  FirstRtePt := RtePts.First;
  LastRtePt := RtePts.Last;
  if (LastRtePt <> nil) then
    LastRtePt := LastRtePt.PreviousSibling;

  // Build SubClass list.
  for ARtePt in RtePts do
  begin
    ScType := [];
    if (ProcessOptions.TripOption in [TTripOption.ttTripTrack]) then // Need to drop intermediate route points
    begin
      if (ARtePt = FirstRtePt) then
        Include(ScType, scFirst);
      if (ARtePt = LastRtePt) then
        Include(ScType, ScLast);
    end;
    BuildSubClasses(ARtePt, 0, ScType);
  end;

  result := (SubClassList.Count > 2); // Need more than a start and end
end;

procedure TGPXFile.CreateLocations(Locations: TmLocations; RtePts: TXmlVSNodeList);
var
  RtePtNode: TXmlVSNode;
  Coords: TCoords;
  RtePtExtensions: TXmlVSNode;
  RtePtViaPoint: TXmlVSNode;
  RtePtCalculationMode: TXmlVSNode;
  RtePtAdvLevel: TXmlVSNode;
  DepartureDateString: string;
  PointCnt: integer;
  Location2Add: TLocation2Add;
begin
  PointCnt := 0;
  for RtePtNode in RtePts do
  begin
    Location2Add := Default(TLocation2Add); // RoutePref and AdvLevel are sensible defaults
    Inc(PointCnt);
    Location2Add.AdvLevel := TAdvlevel.advNA;
    if (ProcessOptions.TripOption in [TTripOption.ttTripTrack]) then
    begin
      if (PointCnt <> 1) and
         (PointCnt <> RtePts.Count) then
        continue;
    end;
    // Get Data from RtePt
    Location2Add.Name := FindSubNodeValue(RtePtNode, 'name');
    // Coords
    Coords.FromAttributes(RtePtNode.AttributeList);
    Location2Add.Lat := Coords.Lat;
    Location2Add.Lon := Coords.Lon;
    // Via/Shape
    if (PointCnt = 1) or
       (PointCnt = RtePts.Count) then
      Location2Add.RoutePoint := TRoutePoint.rpVia
    else
      Location2Add.RoutePoint := TRoutePoint.rpShaping;

    RtePtViaPoint := nil;
    RtePtExtensions := RtePtNode.Find('extensions');
    if (RtePtExtensions <> nil) then
      RtePtViaPoint := RtePtExtensions.Find('trp:ViaPoint');
    if (RtePtViaPoint <> nil) then
    begin
      Location2Add.RoutePoint := TRoutePoint.rpVia;

      // RoutePref
      if (ProcessOptions.TripOption in [TTripOption.ttTripTrack, TTripOption.ttTripTrackLoc]) then
      begin
        Location2Add.RoutePref := TRoutePreference.rmTripTrack;
        Location2Add.AdvLevel := TAdvlevel.advNA;
      end
      else
      begin
        if (ProcessOptions.DefCalculationMode <> TRoutePreference.rmNA) then
          Location2Add.RoutePref := ProcessOptions.DefCalculationMode
        else
        begin
          RtePtCalculationMode := RtePtViaPoint.Find('trp:CalculationMode');
          if (RtePtCalculationMode <> nil) then
            Location2Add.RoutePref := TRoutePrefFuncs.RoutePreference(RtePtCalculationMode.NodeValue, ProcessOptions.TripModel);
        end;
        if (Location2Add.RoutePref in [TRoutePreference.rmAdventurous]) then
        begin
          Location2Add.AdvLevel := TAdvlevel.advNA;
          RtePtAdvLevel := RtePtExtensions.Find('tm:AdventurousLevel');
          if (RtePtAdvLevel <> nil) then
            Location2Add.AdvLevel := TRoutePrefFuncs.AdvLevel(RtePtAdvLevel.NodeValue)
          else
          begin
            RtePtAdvLevel := RtePtViaPoint.Find('trp:AdventurousLevel');
            if (RtePtAdvLevel <> nil) then
              Location2Add.AdvLevel := TRoutePrefFuncs.AdvLevel(RtePtAdvLevel.NodeValue);
          end;
        end;
      end;
    end;

    // Address
    Location2Add.Address := FindSubNodeValue(RtePtNode, 'cmt');
    if (Location2Add.Address = '') then
      Location2Add.Address := Format('%s, %s', [FormatFloat('##0.00000', Coords.Lat, FormatSettings),
                                                FormatFloat('##0.00000', Coords.Lon, FormatSettings)]
                                    );
    // Departure
    DepartureDateString := '';
    if (RtePtViaPoint <> nil) then
      DepartureDateString := FindSubNodeValue(RtePtViaPoint,'trp:DepartureTime');
    if (DepartureDateString <> '') and
      TryISO8601ToDate(DepartureDateString, Location2Add.DepartureDate, false) then
    else
      Location2Add.DepartureDate := 0;

    // Have all we need. Create location
    FTripList.AddLocation(Locations, Location2Add);
  end;
end;

procedure TGPXFile.UpdateTemplate(const TripName: string; RouteCnt, ParentTripId: cardinal; RtePts: TXmlVSNodeList);
var
  HasSubClasses:    boolean;
  Locations:        TmLocations;
  mParentTripId:    TmParentTripId;
  mParentTripName:  TmParentTripName;
  GpxDistance:      double;
  mExploreUuid:     TmExploreUuid;
  KnownExploreUuid: string;
  RouteIndex:       integer;
begin
  if (SupportsGrouping[ProcessOptions.TripModel]) and
     (ProcessOptions.AllowGrouping) then
  begin
    mParentTripId := FTripList.GetItem(TmParentTripId.GetKey) as TmParentTripId;
    if (Assigned(mParentTripId)) then
      mParentTripId.AsCardinal := ParentTripId;
  end;

  mParentTripName := FTripList.GetItem(TmParentTripName.GetKey) as TmParentTripName;
  if (Assigned(mParentTripName)) then
    mParentTripName.AsString := FBaseFile;

  Locations := FTripList.GetItem(TmLocations.GetKey) as TmLocations;
  CreateLocations(Locations, RtePts);

  if (Assigned(ProcessOptions.ExploreUUIDList)) and
     (ProcessOptions.ExploreUUIDList.Count > 0) then
  begin
    KnownExploreUuid := ProcessOptions.ExploreUUIDList.Values[TripName];
    if (KnownExploreUuid <> '') then
    begin
      mExploreUuid := FTripList.GetItem(TmExploreUuid.GetKey) as TmExploreUuid;
      if (Assigned(mExploreUuid)) then
        mExploreUuid.AsString := KnownExploreUuid;
    end;
  end;

  HasSubClasses := BuildSubClassesList(RtePts);

  if (HasSubClasses = false) or
     (ProcessOptions.TripOption in [TTripOption.ttCalc]) then
    // Create Dummy AllRoutes, to force recalc on the Zumo. Just an entry for every Via.
    FTripList.ForceRecalc(FTripList.TripModel)
  else
  begin
    if (ProcessOptions.TripOption in [TTripOption.ttTripTrack]) then
    begin
      // Get distance from GPX, the subclasses are not accurate enough
      GpxDistance := 0;
      RouteIndex := TrackList.FindPos(TripName, RteOrigin);
      if (RouteIndex > -1) then
        TryStrToFloat(FindSubNodeValue(TrackList[RouteIndex], 'number'), GpxDistance);

      // Create TripTrack from BC calculation
      FTripList.TripTrack(FTripList.TripModel, RtePts, SubClassList, GpxDistance);
    end
    else
      // Create AllRoutes from BC calculation
      FTripList.SaveCalculated(FTripList.TripModel, RtePts)
  end;
end;

procedure TGPXFile.ProcessTrip(const RteNode: TXmlVSNode; RouteCnt, ParentTripId: Cardinal);
var
  RtePts: TXmlVSNodeList;
  TripName, OutFile: string;
  CalculationMode, TransportMode: string;
  RteExtensions, RteTrpPoint, RtePtExtensions, RtePtNode, RtePtViaPoint: TXmlVSNode;
  KnownExploreIndex: integer;
begin
  RtePts := RteNode.FindNodes('rtept');
  if (RtePts = nil) then // No route points, no trip
    exit;

  FTripList := TTripList.Create(ProcessOptions.TripModel);
  try
    FTripList.RouteCnt := RouteCnt;
    TripName := FindSubNodeValue(RteNode, 'name');
    OutFile := Format('%s%s%s', [FOutDir, EscapeFileName(TripName), '.trip']);

    if (Assigned(ProcessOptions.ExploreUUIDList)) and
       (ProcessOptions.ExploreUUIDList.Count > 0) then
    begin
      KnownExploreIndex := ProcessOptions.ExploreUUIDList.IndexOfName(TripName);
      if (KnownExploreIndex > -1) and
         (ProcessOptions.ExploreUUIDList.Objects[KnownExploreIndex] <> nil) and
         (ProcessOptions.ExploreUUIDList.Objects[KnownExploreIndex] is TStringObject) then
        OutFile := Format('%s%s', [FOutDir, TStringObject(ProcessOptions.ExploreUUIDList.Objects[KnownExploreIndex]).Value]);
    end;

    // Get TransportationMode
    TransportMode := '';
    if (ProcessOptions.DefTransportMode <> TTransportMode.tmNa) then // Override?
      IntToIdent(Ord(ProcessOptions.DefTransportMode), TransportMode, TransportModeMap)
    else
    begin
      RteExtensions := RteNode.Find('extensions');
      if (Assigned(RteExtensions)) then
      begin
        RteTrpPoint := RteExtensions.Find('trp:Trip');
        if (Assigned(RteTrpPoint)) then
          TransportMode := FindSubNodeValue(RteTrpPoint,'trp:TransportationMode');
      end;
    end;

    // Scan for CalculationMode
    CalculationMode := '';
    if (ProcessOptions.DefCalculationMode <> TRoutePreference.rmNa) then  // Override?
      CalculationMode := TTripFuncs.RoutePref2Desc(ProcessOptions.DefCalculationMode, ProcessOptions.TripModel)
    else
    begin
      for RtePtNode in RtePts do
      begin
        RtePtExtensions := RtePtNode.Find('extensions');
        if (RtePtExtensions = nil) then
          continue;
        RtePtViaPoint := RtePtExtensions.Find('trp:ViaPoint');
        if (RtePtViaPoint <> nil) then
        begin
          CalculationMode := FindSubNodeValue(RtePtViaPoint,'trp:CalculationMode');
          if (CalculationMode <> '') then
            break;
        end;
      end;
    end;

    FTripList.CreateTemplate(TripName, CalculationMode, TransportMode);

    UpdateTemplate(TripName, RouteCnt, ParentTripId, RtePts);

    // Write to File
    FTripList.SaveToFile(OutFile);

    // Create CSV
    if (ProcessOptions.TripOption <> TTripOption.ttTripTrack) and
       (ProcessOptions.EnableTripOverview) then
      FTripList.ExportTripInfo(ChangeFileExt(OutFile, '.csv'));

  finally
    RtePts.Free;
    FTripList.Free;
  end;
end;
{$ENDIF}

procedure TGPXFile.DoCreateTrips;
{$IFDEF TRIPOBJECTS}
var
  ParentTripId: Cardinal;
  RteNode, GpxNode: TXmlVSNode;
  DisplayColor: string;
  RouteCnt: integer;
{$ENDIF}
begin
{$IFDEF TRIPOBJECTS}
  GpxNode := XmlDocument.ChildNodes.find('gpx');  // Look for <gpx> node
  if (GpxNode = nil) or
     (GpxNode.Name <> 'gpx') then
    exit;

  ParentTripId := TUnixDateConv.DateTimeAsCardinal(Now) + FSeqNo;
  RouteCnt := 0;
  for RteNode in GpxNode.ChildNodes do
  begin
    if (RteNode.Name <> 'rte') then // Only want <rte> nodes. No <trk> or <wpt>
      continue;
    DisplayColor := TrackSelectedColor(FindSubNodeValue(RteNode, 'name'), RteNode.Name);
    if (DisplayColor = '') then
      continue;

    ProcessTrip(RteNode, RouteCnt, ParentTripId);
    Inc(RouteCnt);
  end;
{$ENDIF}
end;

class procedure TGPXFile.PerformFunctions(const AllFuncs: array of TGPXFunc;
                                          const GPXFile: string;
                                          const FunctionPrefs, SavePrefs: TNotifyEvent;
                                          const ForceOutDir: string = '';
                                          const OutStringList: TStringList = nil;
                                          const SeqNo: cardinal = 0);
var
  Func: TGPXFunc;
  TagsToShow: TTagsToShow;
  GpxFileObj: TGPXFile;
  SubCaption: string;

{$IFDEF FRAMEWORK_VCL}
  CrWait, CrNormal: HCURSOR;
{$ENDIF}

  function AddSubCaption(const SubCaption, Element: string): string;
  begin
    result := SubCaption;
    if (result <> '') then
      result := result + ', ';
    result := result + Element;
  end;

begin

  GpxFileObj := TGPXFile.Create(GPXFile, ForceOutDir, FunctionPrefs, SavePrefs, OutStringList, SeqNo);
{$IFDEF FRAMEWORK_VCL}
  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);
{$ENDIF}
  try

    for Func in AllFuncs do
    begin
      case Func of
        CreateTracks,
        CreateWayPoints,
        CreatePOI,
        CreateKML,
        CreateHTML,
        CreateKurviger,
        CreatePOLY,
        CreateRoutes,
        CreateCompleteRoutes,
        CreateTrips,
        CreateFITPoints:
          begin
            if not Assigned(OutStringList) then
              ForceDirectories(GpxFileObj.FOutDir);
            break;
          end;
      end;
    end;

{$IFDEF FRAMEWORK_VCL}
    SetCursor(CrWait);
{$ELSE}
    LogDebug('PerformFunctions', 'AnalyzeGpx start');
{$ENDIF}
    GpxFileObj.AnalyzeGpx;

    SubCaption := '';
    TagsToShow := TTagsToShow.RteTrk;
    for Func in AllFuncs do
    begin
      case Func of
        CreateRoutes:
          SubCaption := AddSubCaption(SubCaption, 'Routes');
        CreateTracks:
          SubCaption := AddSubCaption(SubCaption, 'Tracks');
        CreatePOI:
          if (GpxFileObj.ProcessOptions.ProcessViaPtsInGpi) or
             (GpxFileObj.ProcessOptions.ProcessShapePtsInGpi) then
            SubCaption := AddSubCaption(SubCaption, 'POI');
        CreateKML:
          SubCaption := AddSubCaption(SubCaption, 'Kml');
        CreateHTML:
          SubCaption := AddSubCaption(SubCaption, 'Html');
        CreateKurviger:
          SubCaption := AddSubCaption(SubCaption, 'Kurviger');
        CreateOSMPoints:
          begin
            SubCaption := AddSubCaption(SubCaption, 'Map');
            TagsToShow := TTagsToShow.WptRteTrk;
          end;
        CreateFITPoints:
          SubCaption := AddSubCaption(SubCaption, 'Fit');
        CreateTrips:
          SubCaption := AddSubCaption(SubCaption, 'Trip');
      end;
    end;
    if (SubCaption <> '') then
    begin
      if (not GpxFileObj.ShowSelectTracks(TagsToShow,
                                          ExtractFileName(GPXFile),
                                          Format('Use the Checkboxes to select Routes/Tracks to add to %s', [SubCaption]),
                                          '*', nil)) then
        exit;
{$IFDEF FRAMEWORK_VCL}
      SetCursor(CrWait);
{$ENDIF}
    end;

{$IFNDEF FRAMEWORK_VCL}
    LogDebug('PerformFunctions', 'AllFuncs start');
{$ENDIF}
    for Func in AllFuncs  do
    begin
      GpxFileObj.FWayPointsProcessedList.Clear;
      case Func of
        PostProcess:
          GpxFileObj.DoPostProcess;
        CreateTracks:
          GpxFileObj.DoCreateTracks;
        CreateWayPoints:
          GpxFileObj.DoCreateWayPoints;
        CreatePOI:
          GpxFileObj.DoCreatePOI;
        CreateKML:
          GpxFileObj.DoCreateKML;
        CreateHTML:
          GpxFileObj.DoCreateHTML;
        CreateKurviger:
          GpxFileObj.DoCreateKurviger;
        CreateOSMPoints:
          GpxFileObj.DoCreateOSMPoints;
        CreateFITPoints:
          GpxFileObj.DoCreateFITPoints;
        CreatePOLY:
          GpxFileObj.DoCreatePOLY;
        CreateTrips:
          GpxFileObj.DoCreateTrips;
        CreateCompleteRoutes:
          GpxFileObj.DoCreateCompleteRoutes;
      end;
    end;

{$IFNDEF FRAMEWORK_VCL}
    LogDebug('PerformFunctions', 'CreateRoutes start');
{$ENDIF}
    // Process always last, removes a lot of nodes.
    for Func in AllFuncs  do
    begin
      case Func of
        TGPXFunc.CreateRoutes:
          GpxFileObj.DoCreateRoutes;
      end;
    end;
  finally
    GpxFileObj.Free;
{$IFDEF FRAMEWORK_VCL}
    SetCursor(CrNormal);
{$ELSE}
    LogDebug('PerformFunctions', 'End');
{$ENDIF}
  end;
end;

class function TGPXFile.CmdLinePostProcess(SetPrefsEvent: TNotifyEvent): boolean;
{$IFDEF FRAMEWORK_VCL}
var
  Fs: TSearchRec;
  Rc, Cnt: integer;
  HasConsole: boolean;
  GPXDir: string;
  GPXMask: string;
  AGPX: string;
  Funcs: TGPXFuncArray;
  AFunc: TGPXFunc;

  procedure ShowUsage;
  begin
    if HasConsole then
    begin
      Writeln;
      Writeln;
      Writeln('Usage: ', paramstr(0) + ' /Options GPX files Mask');
      Writeln;
      Writeln('Options:');
      Writeln(#9, '/PP or /PostProcess = Postprocess');
      Writeln(#9, '/Trips              = Create .trip Zumo Trips');
      Writeln(#9, '/Routes             = Create GPX Stripped Routes');
      Writeln(#9, '/Tracks             = Create GPX Tracks');
      Writeln(#9, '/Wpts or /WayPoints = Create GPX WayPoints');
      Writeln(#9, '/Poi or /Gpi        = Create Points Of Interest');
      Writeln(#9, '/Kml                = Create KML Google Earth');
      Writeln(#9, '/Html               = Create HTML');
      Writeln(#9, '/Kurviger           = Create Kurviger');
      Writeln(#9, '/Poly               = Create POLY');
      Writeln;
      Writeln('Example: ', paramstr(0), ' /PP /Tracks /Trips *.gpx');
      Writeln;
    end;
  end;
{$ENDIF}
begin
  result := false;
 {$IFDEF FRAMEWORK_VCL}
  Cnt := 0;
  SetLength(Funcs, 0);
  HasConsole := AttachConsole(ATTACH_PARENT_PROCESS);
  try
    if FindCmdLineSwitch('?', true) then
    begin
      ShowUsage;
      exit(true);
    end;
    if FindCmdLineSwitch('PP', true) or
       FindCmdLineSwitch('PostProcess', true) then
      Funcs := Funcs + [TGPXFunc.PostProcess];
    if FindCmdLineSwitch('TRACKS', true) then
      Funcs := Funcs + [TGPXFunc.CreateTracks];
    if FindCmdLineSwitch('WPTS', true) or
       FindCmdLineSwitch('WAYPOINTS', true) then
      Funcs := Funcs + [TGPXFunc.CreateWayPoints];
    if FindCmdLineSwitch('POI', true) or
       FindCmdLineSwitch('GPI', true) then
      Funcs := Funcs + [TGPXFunc.CreatePOI];
    if FindCmdLineSwitch('KML', true) then
      Funcs := Funcs + [TGPXFunc.CreateKML];
    if FindCmdLineSwitch('HTML', true) then
      Funcs := Funcs + [TGPXFunc.CreateHTML];
    if FindCmdLineSwitch('KURVIGER', true) then
      Funcs := Funcs + [TGPXFunc.CreateKurviger];
    if FindCmdLineSwitch('POLY', true) then
      Funcs := Funcs + [TGPXFunc.CreatePoly];
    if FindCmdLineSwitch('ROUTES', true) then
      Funcs := Funcs + [TGPXFunc.CreateRoutes];
    if FindCmdLineSwitch('TRIPS', true) then
      Funcs := Funcs + [TGPXFunc.CreateTrips];

    if (Length(Funcs) > 0) and
       (ParamCount > 1) then
    begin
      result := true;
      GPXMask := ParamStr(ParamCount);
      GPXDir := ExtractFilePath(TPath.GetFullPath(GPXMask));
      if (HasConsole) then
      begin
        Writeln;
        Writeln;
        Writeln('Processing started for: ', GPXMask);
{$IFDEF TRIPOBJECTS}
        Writeln('Selected model: ', TModelConv.GetDefaultDevice(TModelConv.GetCurrentDevice));
{$ENDIF}
        Write('Selected functions:');
        for AFunc in Funcs do
        begin
          Write(' ', GetEnumName(TypeInfo(TGPXFunc), Ord(AFunc)));
        end;
        Writeln;
      end;
      Rc := System.SysUtils.FindFirst(GPXmask, faAnyFile - faDirectory, Fs);
      while (Rc = 0) do
      begin
        Inc(Cnt);
        AGPX := TPath.Combine(GPXDir, Fs.Name);
        if (HasConsole) then
          Writeln('Processing: ', AGPX);
        TGPXFile.PerformFunctions(Funcs, AGPX, SetPrefsEvent, nil);
        Rc := System.SysUtils.FindNext(Fs);
      end;
      System.SysUtils.FindClose(Fs);
      if (HasConsole) then
        Writeln('Processing ended. ', Cnt, ' Files processed');
    end;
  finally
    FreeConsole;
  end;
{$ENDIF}
end;

initialization
begin
  FormatSettings := GetLocaleSetting;
end;

end.
