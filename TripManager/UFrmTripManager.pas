unit UFrmTripManager;

{$IFDEF DEBUG}
{.$DEFINE DEBUG_TRANSFER}  // Creates the files in temp, but does not transfer.
{$ELSE}
// Installing hooks when debugging is not a good idea.
{.$DEFINE HOOK_MOUSE}      // For detecting Left/Right mouse button when dropping
{$ENDIF}

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.WebView2, WinApi.ShlObj, System.Win.ComObj, Winapi.ActiveX,

  System.SysUtils, System.Variants, System.Classes, System.ImageList, System.Actions, System.Generics.Collections,

  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.ImgList,
  Vcl.Grids, Vcl.ValEdit, Vcl.Menus, Vcl.Mask, Vcl.Buttons, Vcl.Edge, Vcl.Shell.ShellCtrls, Vcl.ToolWin,
  Vcl.ButtonGroup, Vcl.ActnMan, Vcl.ActnCtrls, Vcl.ActnMenus, Vcl.ActnList, Vcl.PlatformDefaultStyleActnCtrls, Vcl.Themes,
  Vcl.DBGrids, Vcl.DBCtrls,
  Data.Db, Datasnap.DBClient,
  Monitor, BCHexEditor,
  TripManager_ShellTree, TripManager_ShellList, TripManager_ValEdit, TripManager_ComboBox, TripManager_DBGrid,
  UnitListViewSort, UnitBaseMTP,
  UnitTripDefs, UnitTripObjects, UnitGpxDefs, UnitGpxObjects, UnitGpi, UnitExplore,
  UnitUSBEvent, Vcl.BaseImageCollection, Vcl.ImageCollection, Vcl.VirtualImageList;

const
  SelectMTPDevice         = 'Select an MTP device';
  UpDirString             = '..';

  HtmlExtension           = '.html';
  KmlExtension            = '.kml';
  FitExtension            = '.fit';
  DBExtension             = '.db';

  FileSysTrip             = 'FileSys';
  CompareTrip             = 'Compare';
  ExploreTrip             = 'Explore';
  CurrentMapItem          = 'CurrentMapItem';

  WM_DIRCHANGED           = WM_USER + 1;
  WM_ADDRLOOKUP           = WM_USER + 2;
  WM_LISTFILES            = WM_USER + 3;
  WM_USBCONNECTEVENT      = WM_USER + 4;
  WM_PROCESSTRACKS        = WM_USER + 5;

  TripNameCol             = 5;
  TripNameColWidth        = 250;

  OnlineHelp              = 'https://frankbijnen.github.io/TripManager/';
  LocalHelp               = 'ChmDocs/TripManager.chm';
  BgExploreCaption        = 'Explore info';
  BgTripInfoCaption       = 'Trip info';
  BgPoiInfoCaption        = 'Poi(Gpi) info';
  BgFitInfoCaption        = 'Course(fit) info';

type
  TMapReq = record
    Lat: string;
    Lon: string;
    Desc: string;
    PositionMap: string;
    ZoomLevel: integer;
    TimeOut: integer;
  end;

  TDirType = (NoDir, Up, Down);
  TListFilesDir = (lfCurrent, lfUp, lfDown);
  TPositionMap = (pmMove, pmMoveZoom, pmNone);

  TRouteParm = (RoutePref, TransportMode);

  TFrmTripManager = class(TForm)
    HSplitterDevFiles_Info: TSplitter;
    ImageList: TImageList;
    HexPanel: TPanel;
    VSplitterTripInfo_HexOSM: TSplitter;
    PnlHexEditTrip: TPanel;
    PnlXTAndFileSys: TPanel;
    LstFiles: TListView;
    VSplitterDev_Files: TSplitter;
    PnlTripInfo: TPanel;
    VSplitterTree_Grid: TSplitter;
    TvTrip: TTreeView;
    VlTripInfo: TripManager_ValEdit.TValueListEditor;
    PctHexOsm: TPageControl;
    TsHex: TTabSheet;
    TsOSMMap: TTabSheet;
    AdvPanel_MapTop: TPanel;
    EditMapCoords: TEdit;
    AdvPanel_MapBottom: TPanel;
    EditMapBounds: TEdit;
    EdgeBrowser1: TEdgeBrowser;
    CmbDevices: TripManager_ComboBox.TComboBox;
    PnlXTLeft: TPanel;
    PnlFileSys: TPanel;
    ShellTreeView1: TripManager_ShellTree.TShellTreeView;
    VSplitterFile_Sys: TSplitter;
    ShellListView1: TripManager_ShellList.TShellListView;
    PnlXt2FileSys: TPanel;
    PnlFileSysFunc: TPanel;
    BtnAddToMap: TButton;
    BtnSaveTripGpiFile: TButton;
    PnlVlTripInfo: TPanel;
    PnlVlTripInfoTop: TPanel;
    BtnSaveTripValues: TButton;
    BtnApplyCoords: TButton;
    LblRoutePoint: TEdit;
    PnlCoordinates: TPanel;
    PnlRoutePoint: TPanel;
    SpeedBtn_MapClear: TSpeedButton;
    LblRoute: TEdit;
    EdDeviceFolder: TEdit;
    PnlDeviceTop: TPanel;
    BtnRefresh: TButton;
    EdFileSysFolder: TripManager_ComboBox.TComboBox;
    BgDevice: TButtonGroup;
    BtnSetDefault: TButton;
    DeviceMenu: TPopupMenu;
    FileFunctions1: TMenuItem;
    N1: TMenuItem;
    TripFunctions1: TMenuItem;
    BtnFunctions: TButton;
    N3: TMenuItem;
    Setselectedtripstosaved1: TMenuItem;
    Setselectedtripstoimported1: TMenuItem;
    DeleteFiles: TMenuItem;
    N2: TMenuItem;
    Rename1: TMenuItem;
    TripGpiFitExplTimer: TTimer;
    N4: TMenuItem;
    Setdeparturedatetimeofselected1: TMenuItem;
    N5: TMenuItem;
    Renameselectedtripfilestotripname1: TMenuItem;
    Groupselectedtrips1: TMenuItem;
    Ungroupselectedtrips1: TMenuItem;
    N6: TMenuItem;
    MnuSetTransportMode: TMenuItem;
    Automotive1: TMenuItem;
    MotorCycling1: TMenuItem;
    OffRoad1: TMenuItem;
    MnuSetRoutePref: TMenuItem;
    Fastertime1: TMenuItem;
    Shorterdistance1: TMenuItem;
    Directrouting1: TMenuItem;
    Curvyroads1: TMenuItem;
    BtnFromDev: TButton;
    BtnToDev: TButton;
    PnlTopFiller: TPanel;
    BtnRefreshFileSys: TButton;
    PnlBotFileSys: TPanel;
    BtnOpenTemp: TButton;
    MapTimer: TTimer;
    PnlTripGpiInfo: TPanel;
    CmbModel: TripManager_ComboBox.TComboBox;
    BtnPostProcess: TButton;
    ChkWatch: TCheckBox;
    OpenTrip: TOpenDialog;
    ActionMainMenuBar: TActionMainMenuBar;
    ActionManager: TActionManager;
    ActAbout: TAction;
    ActOnline: TAction;
    PopupTripInfo: TPopupMenu;
    ActSettings: TAction;
    SaveCSV1: TMenuItem;
    SaveTrip: TSaveDialog;
    SaveGPX1: TMenuItem;
    BtnGeoSearch: TSpeedButton;
    BtnTripEditor: TButton;
    SpltRoutePoint: TSplitter;
    PopupTripEdit: TPopupMenu;
    MnuTripNewMTP: TMenuItem;
    MnuTripEdit: TMenuItem;
    MnuTripNewWindows: TMenuItem;
    ChkZoomToPoint: TCheckBox;
    SbPostProcess: TStatusBar;
    LblBounds: TLabel;
    StatusTimer: TTimer;
    BtnSendTo: TButton;
    N8: TMenuItem;
    MnuCompareGpxRoute: TMenuItem;
    N9: TMenuItem;
    DeleteDirs: TMenuItem;
    NewDirectory: TMenuItem;
    MnuNextDiff: TMenuItem;
    MnuPrevDiff: TMenuItem;
    MnuCompareGpxTrack: TMenuItem;
    CompareTriptoGPX1: TMenuItem;
    N11: TMenuItem;
    N10: TMenuItem;
    CheckandFixcurrentgpx1: TMenuItem;
    TsSQlite: TTabSheet;
    PnlSQliteTop: TPanel;
    DbgDeviceDb: TripManager_DBGrid.TDBGrid;
    DsDeviceDb: TDataSource;
    CdsDeviceDb: TClientDataSet;
    DBMemo: TMemo;
    SpltGridBlob: TSplitter;
    SaveBlob: TSaveDialog;
    MemoSQL: TMemo;
    PnlQuickSql: TPanel;
    LblSqlResults: TLabel;
    PnlQuickSqlGo: TPanel;
    CmbSQliteTabs: TComboBox;
    BitBtnSQLGo: TBitBtn;
    ActInstalledDoc: TAction;
    N12: TMenuItem;
    MnuTripOverview: TMenuItem;
    N13: TMenuItem;
    Explore1: TMenuItem;
    MnuQueryDeviceDb: TMenuItem;
    N14: TMenuItem;
    PopupAddToMap: TPopupMenu;
    MnuAddtoMap: TMenuItem;
    MnuOpenInKurviger: TMenuItem;
    N15: TMenuItem;
    TsExplore: TTabSheet;
    CompareEploredbwithTrips1: TMenuItem;
    LvExplore: TListView;
    PnlExploreTop: TPanel;
    VirtualImageListExplore: TVirtualImageList;
    ImageCollectionExplore: TImageCollection;
    SpbRefreshExplore: TSpeedButton;
    SpbCorrectUuid: TSpeedButton;
    Exploredb1: TMenuItem;
    N16: TMenuItem;
    N17: TMenuItem;
    OpeninKurviger1: TMenuItem;
    Addtomap1: TMenuItem;
    PopupSetDeviceDefault: TPopupMenu;
    OverrideDeviceName: TMenuItem;
    Cleardevicename: TMenuItem;
    SpltMemoSql: TSplitter;
    SelectDeviceTimer: TTimer;
    ProcessTrackLogs1: TMenuItem;
    PopupPostProcess: TPopupMenu;
    MnuPostProcess: TMenuItem;
    MenuItem2: TMenuItem;
    MnuProcessTrackLogs: TMenuItem;
    PopupDropped: TPopupMenu;
    MnuPostprocessDropped: TMenuItem;
    MnuSendToDropped: TMenuItem;
    PopupDBMemo: TPopupMenu;
    DbMemoSavetoFile: TMenuItem;
    DBMemoFormatJSON: TMenuItem;
    PnlHideGrid: TPanel;
    ResetAvoidancesUpdProfile: TMenuItem;
    ExportExploredbtoGPX1: TMenuItem;
    PopupTripEditor: TPopupMenu;
    InsertRoutePoint: TMenuItem;
    MoveRoutePoint: TMenuItem;
    DeleteRoutePoint: TMenuItem;
    RoutePoint: TMenuItem;
    N18: TMenuItem;
    BgTripInfo: TButtonGroup;
    PnlTripInfoDetail: TPanel;
    CdsExploreDb: TClientDataSet;
    CdsCollectionTab: TClientDataSet;
    ChkCollections: TCheckBox;
    PopupTripAddToMap: TMenuItem;
    N19: TMenuItem;
    Routepreview1: TMenuItem;
    N7: TMenuItem;
    FindTurnArounds: TMenuItem;
    VirtualImageListExploreDB: TVirtualImageList;
    ImageCollectionExploreDB: TImageCollection;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnRefreshClick(Sender: TObject);
    procedure LstFilesDblClick(Sender: TObject);
    procedure LstFilesDeletion(Sender: TObject; Item: TListItem);
    procedure LstFilesColumnClick(Sender: TObject; Column: TListColumn);
    procedure LstFilesCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure LstFilesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure LstFilesItemChecked(Sender: TObject; Item: TListItem);
    procedure FormShow(Sender: TObject);
    procedure BtnSaveTripGpiFileClick(Sender: TObject);
    procedure ValueListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure TvTripChange(Sender: TObject; Node: TTreeNode);
    procedure EdgeBrowser1CreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure EdgeBrowser1NavigationStarting(Sender: TCustomEdgeBrowser; Args: TNavigationStartingEventArgs);
    procedure EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser; Args: TWebMessageReceivedEventArgs);
    procedure EdgeBrowser1ZoomFactorChanged(Sender: TCustomEdgeBrowser; AZoomFactor: Double);
    procedure EditMapCoordsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CmbDevicesChange(Sender: TObject);
    procedure ShellListView1AddFolder(Sender: TObject; AFolder: TShellFolder; var CanAdd: Boolean);
    procedure ShellTreeView1Change(Sender: TObject; Node: TTreeNode);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ShellListView1Click(Sender: TObject);
    procedure SpeedBtn_MapClearClick(Sender: TObject);
    procedure VlTripInfoStringsChange(Sender: TObject);
    procedure VlTripInfoEditButtonClick(Sender: TObject);
    procedure BtnSaveTripValuesClick(Sender: TObject);
    procedure BtnApplyCoordsClick(Sender: TObject);
    procedure TvTripCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure BtnFunctionsMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SetSelectedTrips(Sender: TObject);
    procedure BtnSetDefaultClick(Sender: TObject);
    procedure TripGpiFitExplTimerTimer(Sender: TObject);
    procedure DeleteFilesClick(Sender: TObject);
    procedure RenameFile(Sender: TObject);
    procedure Setdeparturedatetimeofselected1Click(Sender: TObject);
    procedure Renameselectedtripfilestotripname1Click(Sender: TObject);
    procedure Groupselectedtrips1Click(Sender: TObject);
    procedure Ungroupselectedtrips1Click(Sender: TObject);
    procedure TransportModeClick(Sender: TObject);
    procedure RoutePreferenceClick(Sender: TObject);
    procedure PostProcessClick(Sender: TObject);
    procedure BgDeviceClick(Sender: TObject);
    procedure BtnOpenTempClick(Sender: TObject);
    procedure DeviceMenuPopup(Sender: TObject);
    procedure BtnFromDevClick(Sender: TObject);
    procedure BtnToDevClick(Sender: TObject);
    procedure BtnRefreshFileSysClick(Sender: TObject);
    procedure AdvPanel_MapTopResize(Sender: TObject);
    procedure ShellTreeView1CustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
      var DefaultDraw: Boolean);
    procedure EdDeviceFolderKeyPress(Sender: TObject; var Key: Char);
    procedure EdFileSysFolderKeyPress(Sender: TObject; var Key: Char);
    procedure MapTimerTimer(Sender: TObject);
    procedure ShellListView1KeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ShellListView1ColumnClick(Sender: TObject; Column: TListColumn);
    procedure LstFilesKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ChkWatchClick(Sender: TObject);
    procedure ShellListView1DblClick(Sender: TObject);
    procedure ActAboutExecute(Sender: TObject);
    procedure ActOnlineExecute(Sender: TObject);
    procedure ActSettingsExecute(Sender: TObject);
    procedure SaveCSV1Click(Sender: TObject);
    procedure SaveGPX1Click(Sender: TObject);
    procedure BtnGeoSearchClick(Sender: TObject);
    procedure BtnTripEditorMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MnuTripEditClick(Sender: TObject);
    procedure MnuTripNewMTPClick(Sender: TObject);
    procedure MnuTripNewWindowsClick(Sender: TObject);
    procedure PopupTripEditPopup(Sender: TObject);
    procedure PnlTripInfoResize(Sender: TObject);
    procedure ShellListView1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure StatusTimerTimer(Sender: TObject);
    procedure CmbModelChange(Sender: TObject);
    procedure BtnSendToClick(Sender: TObject);
    procedure VlTripInfoBeforeDrawCell(Sender: TObject; ACol, ARow: LongInt; Rect: TRect; State: TGridDrawState);
    procedure CompareWithGpx(Sender: TObject);
    procedure PopupTripInfoPopup(Sender: TObject);
    procedure DeleteDirsClick(Sender: TObject);
    procedure NewDirectoryClick(Sender: TObject);
    procedure MnuNextDiffClick(Sender: TObject);
    procedure MnuPrevDiffClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CheckandFixcurrentgpx1Click(Sender: TObject);
    procedure BgDeviceItemsTripsClick(Sender: TObject);
    procedure CmbSQliteTabsChange(Sender: TObject);
    procedure CdsDeviceDbAfterScroll(DataSet: TDataSet);
    procedure DbgDeviceDbColEnter(Sender: TObject);
    procedure BitBtnSQLGoClick(Sender: TObject);
    procedure MemoSQLKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ActInstalledDocExecute(Sender: TObject);
    procedure ActInstalledDocUpdate(Sender: TObject);
    procedure BgDeviceItemsPoiClick(Sender: TObject);
    procedure MnuTripOverviewClick(Sender: TObject);
    procedure EdFileSysFolderCloseUp(Sender: TObject);
    procedure BgDeviceItemsGpxClick(Sender: TObject);
    procedure BtnAddToMapMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MnuAddtoMapClick(Sender: TObject);
    procedure MnuOpenInKurvigerClick(Sender: TObject);
    procedure CompareEploredbwithTrips1Click(Sender: TObject);
    procedure SpbRefreshExploreClick(Sender: TObject);
    procedure SpbCorrectUuidClick(Sender: TObject);
    procedure QueryDeviceClick(Sender: TObject);
    procedure ShowDeviceFilesOnMap(Sender: TObject);
    procedure CmbDevicesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure CmbDevicesDropDown(Sender: TObject);
    procedure SetOverrideDeviceNameClick(Sender: TObject);
    procedure CmbDevicesEnter(Sender: TObject);
    procedure PnlDeviceTopResize(Sender: TObject);
    procedure CmbModelDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure CmbModelDropDown(Sender: TObject);
    procedure SelectDeviceTimerTimer(Sender: TObject);
    procedure ProcessTrackLogs1Click(Sender: TObject);
    procedure MnuProcessTrackLogsClick(Sender: TObject);
    procedure BtnPostProcessMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PctHexOsmChange(Sender: TObject);
    procedure PnlTripGpiInfoDblClick(Sender: TObject);
    procedure MnuPostprocessDroppedClick(Sender: TObject);
    procedure MnuSendToDroppedClick(Sender: TObject);
    procedure DbMemoSavetoFileClick(Sender: TObject);
    procedure DBMemoFormatJSONClick(Sender: TObject);
    procedure PnlHideGridClick(Sender: TObject);
    procedure ResetAvoidancesUpdProfileClick(Sender: TObject);
    procedure ExportExploredbtoGPX1Click(Sender: TObject);
    procedure DbgDeviceDbKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure DBMemoKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure InsertRoutePointClick(Sender: TObject);
    procedure DeleteRoutePointClick(Sender: TObject);
    procedure MoveRoutePointClick(Sender: TObject);
    procedure PopupTripEditorPopup(Sender: TObject);
    procedure BgTripInfoClick(Sender: TObject);
    procedure ChkCollectionsClick(Sender: TObject);
    procedure PopupTripAddToMapClick(Sender: TObject);
    procedure Routepreview1Click(Sender: TObject);
    procedure FindTurnAroundsClick(Sender: TObject);
  private
    { Private declarations }
    FStyleServices: TCustomStyleServices;
    DeviceFile: Boolean;
    HexEditFile: string;
    SqlFile: string;
    ExploreList: TStringList;
    HasPortableDeviceApi: boolean;
    CurrentDevice: TBase_Device;
    FSavedParent: WideString;
    FSavedFolderId: WideString;

    FCurrentPath: WideString;
    InsertedDevices: TStringList;
    DeviceList: TList;
    FSortSpecification: TSortSpecification;
    HexEdit: TBCHexEditor;
    ATripList: TTripList;
    APOIGroupList: TPOIGroupList;
    AFitInfo: TStringList;
    DefaultItemHeight: integer;
    AnExploreList: TObjectlist<TExpl_Object>;

    WarnRecalc: integer;      // MrNone, MrYes, MrNo, mrIgnore
    WarnOverWrite: integer;   // MrNone, MrYes, MrNo, mrYesToAll, mrNoToAll
    ModifiedList: TStringList;
    DirectoryMonitor: TDirectoryMonitor;

    FMapReq: TMapReq;
    FEdgeZoom: double;
    FMapZoom: string;
    RoutePointTimeOut: string;
    GeoSearchTimeOut: string;
    USBEvent: TUSBEvent;

    TrackLogFiles: TGPXFiles;
    TrackLogDirectory: string;
    procedure ReAlignEdgeBrowser;
    procedure DirectoryEvent(Sender: TObject; Action: TDirectoryMonitorAction; const FileName: WideString);
    procedure ProcessInsertedDevices;
    procedure WaitForAllInsertedDevices(const TmpInserted: TStringList;
                                        const CurDevice: TBase_Device);
    procedure ConnectedDeviceChanged(const Device, Status: string);
    procedure FileSysDrop(var Msg: TWMDROPFILES); message WM_DROPFILES;
    function SelectedScPosn: TmScPosn;
    function SelectedLocation: TLocation;
    procedure EnableApplyCoords;
    procedure ClearSelHexEdit;
    procedure SyncHexEdit(Sender: TObject);
    procedure VlTripInfoSelectionMoved(Sender: TObject);
    procedure HexEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure HexEditKeyPress(Sender: TObject; var Key: Char);
    procedure LoadHex(const FileName: string);
    procedure LoadTripOnMap(CurrentTrip: TTripList; Id: string; Zoom: boolean = true);
    procedure LoadGpiOnMap(PoiGroupList: TPOIGroupList; Id: string);
    procedure LoadFitOnMap(FitAsGpxFile: string; Id: string);
    function HasExploreData(const ExploreType: integer = -1): boolean;
    procedure LoadExploreOnMap(AnExplore: TObject; Id: string);
    procedure AddToMap(const FileName: string;
                       const SkipTrkDialog: boolean = false);
    procedure DeviceFilesOnMap(Tag: integer);
    function ChooseTracksDirectory: boolean;
    procedure OpenInKurviger(const FileName: string);
    procedure MapRequest(const Coords, Desc, TimeOut: string;
                         const PositionMap: TPositionMap = pmMoveZoom);
    procedure SaveTripGpiFile;
    procedure SetupBgTripInfo(const Caption: string);
    procedure SetupPnlTripGpiInfo(const Caption: string = '');
    procedure LoadTripFile(const FileName: string; const FromDevice: boolean);
    procedure LoadGpiFile(const FileName: string; const FromDevice: boolean);
    procedure LoadFitFile(const FileName: string; const FromDevice: boolean);
    procedure LoadSqlFile(const FileName: string; const FromDevice: boolean);
    procedure UpdateChildNodesCount(const ANode: TTreeNode;
                                    const Cnt: integer);
    procedure LoadExploreDb(const SelectNode: string = '');
    procedure FreeDeviceData(const TmpDevice: TBase_Device);
    procedure FreeDevices;
    procedure ClearDeviceDbFiles;
    procedure RebuildTransportAndRoutePrefMenu;
    procedure RebuildDeviceDbMenu;
    procedure ModelChanged;
    procedure GuessModel(const DisplayedDevice: string);
    procedure SelectDevice(const Indx: integer);
    procedure SelectKnownDevice;
    procedure SelectDeviceById(const Device: string);
    function GetItemType(const AListview: TListView): TDirType;
    procedure CloseDevice;
    function CheckDevice(RaiseException: boolean = true): boolean;
    function HasTMTPDevice(const ADevice: TObject = nil): boolean;
    procedure SetDeviceColumnWidths;
    procedure GetDeviceList(KeepDevice: TBase_Device = nil);
    function GetDevicePath(const CompletePath: string): string;
    procedure SetDeviceDisplayPath;
    function GetSelectedFile: string;
    procedure SetSelectedFile(AFile: string);
    procedure SetCurrentPath(const APath: string);
    function CopyFileToTmp(const AListItem: TListItem): string;
    procedure CopyFileFromTmp(const LocalFile: string; const AListItem: TListItem);
    procedure ListFiles(const ListFilesDir: TListFilesDir = TListFilesDir.lfCurrent;
                        const SelectFile: string = '');
    procedure DeleteObjects(const AllowRecurse: boolean);
    procedure PostReloadFileList;
    procedure SetCheckMark(const AListItem: TListItem; const NewValue: boolean);
    procedure SetImported(const AListItem: TListItem; const NewValue: boolean);
    procedure GroupTrips(Group: Boolean);
    procedure SetRouteParm(ARouteParm: TRouteParm; Value: byte);
    procedure CheckExploreDb;
    function CheckTrip(const AListItem: TListItem; const ALocalFile: string = ''): boolean;
    procedure CheckTrips;
    procedure RecreateTrips;
    procedure ShowWarnRecalc;
    procedure ReadDefaultFolders;
    procedure SetDeviceListColumns;
    procedure ReadFormLayout;
    procedure WriteFormLayout;
    procedure ReadColumnSettings;
    procedure WriteColumnSettings;
    procedure OnSetPostProcessPrefs(Sender: TObject);
    procedure OnSetSendToPrefs(Sender: TObject);
    procedure ReadSettings;
    procedure ClearTvTrip;
    procedure ClearTripInfo;
    procedure InstallTripEdit;
    function EditTrip(NewFile: boolean): boolean;
    procedure SyncDiff(Sender: TObject);
  protected
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure WMDirChanged(var Msg: TMessage); message WM_DIRCHANGED;
    procedure WMAddrLookUp(var Msg: TMessage); message WM_ADDRLOOKUP;
    procedure WMListFiles(var Msg: TMessage); message WM_LISTFILES;
    procedure WMUSBConnectEvent(var Msg: TMessage); message WM_USBCONNECTEVENT;
    procedure ProcessTrackLogs(var Msg: TMessage); message WM_PROCESSTRACKS;
  public
    { Public declarations }
    DeviceFolder: array[0..2] of string;
    procedure ReloadTripOnMap(Sender: TObject);
    procedure RoutePointsShowing(Sender: TObject; Showing: boolean);
    procedure RoutePointUpdated(Sender: TObject);
    procedure TripFileUpdating(Sender: TObject);
    procedure TripFileCanceled(Sender: TObject);
    procedure TripFileUpdated(Sender: TObject);
    procedure TripFileCalculated(Sender: TObject; GPXFile: string; IncludeRoute, Add2Map: boolean);
    function GetMapCoords: string;
  end;

var
  FrmTripManager: TFrmTripManager;

implementation

uses
  System.StrUtils, System.UITypes, System.DateUtils, System.TypInfo, System.IOUtils, System.JSON,
  Winapi.ShellAPI, Winapi.CommCtrl,
  Vcl.Clipbrd,
  UnitGarminDevice, UnitProcessOptions, UnitRegistry, UnitRegistryKeys, UnitStringUtils, UnitSqlite, UnitOSMMap,
  UnitGeoCode, UnitVerySimpleXml, UnitRedirect, UnitGpxTripCompare, UnitModelConv, UnitVehProfile,
  MsgLoop, UDmRoutePoints, TripManager_GridSelItem,
  UFrmDateDialog, UFrmPostProcess, UFrmSendTo, UFrmAdvSettings, UFrmTripEditor, UFrmNewTrip,
  UFrmSelectGPX, UFrmShowLog, UFrmEditRoutePref;

const
  DupeCount = 10;

{$R *.dfm}

var
  FormatSettings: TFormatSettings;

function OffsetInRecord(const Base; const Field): IntPtr;
begin
  result := IntPtr(@Field) - IntPtr(@Base);
end;

procedure DeleteCompareFiles;
begin
  DeleteTempFiles(GetOSMTemp, Format('\%s_%s%s%s',
                                     [App_Prefix,
                                     CompareTrip,
                                     '*',
                                     GetTracksExt]));
end;

procedure DeleteTripTrackFiles;
begin
  DeleteTempFiles(GetOSMTemp, Format('\%s_%s_track%s', [App_Prefix, CurrentMapItem, GetTracksExt]));
end;

procedure DeleteExploreFiles;
begin
  DeleteTempFiles(GetOSMTemp, Format('\%s_%s*.*', [App_Prefix, ExploreTrip]));
end;

procedure TFrmTripManager.GuessModel(const DisplayedDevice: string);
var
  ModelIndex: integer;
  ModelDescription: string;
  TmpGarminDevice: TGarminDevice;
  CurrentMTPDevice: TGarminMTP_Device;
begin
  if (HasTMTPDevice) then
  begin
    // We have a TMTP device, read GarminDevice.XML
    CurrentMTPDevice := TGarminMTP_Device(CurrentDevice);
    CurrentMTPDevice.ReadGarminDevice(DisplayedDevice, DeviceList);
    ModelIndex := TModelConv.Garmin2Display(CurrentMTPDevice.GarminDevice.GarminModel);
    ModelDescription := CurrentMTPDevice.GarminDevice.ModelDescription;
    SetDeviceColumnWidths; // Column widths may have changed;
  end
  else
  begin
    // Guess, based on the device name
    TmpGarminDevice := TGarminDevice.Create;
    try
      TmpGarminDevice.Init(DisplayedDevice);
      ModelIndex := TModelConv.Garmin2Display(TmpGarminDevice.GarminModel);
      ModelDescription := TmpGarminDevice.ModelDescription;
    finally
      TmpGarminDevice.Free;
    end;
  end;

  // Change description for 'old' Garmin units and Edge
  if (TModelConv.DisplayableGarminModel(TGarminModel.GarminEdge)) then
    CmbModel.items[TModelConv.Garmin2Display(TGarminModel.GarminEdge)] := Edge_Name;
  if (TModelConv.DisplayableGarminModel(TGarminModel.GarminForeRunner)) then
    CmbModel.items[TModelConv.Garmin2Display(TGarminModel.GarminForeRunner)] := ForeRunner_Name;
  CmbModel.items[TModelConv.Garmin2Display(TGarminModel.GarminGeneric)] := Garmin_Name;

  if (ModelIndex = TModelConv.Garmin2Display(TGarminModel.GarminEdge)) or
     (ModelIndex = TModelConv.Garmin2Display(TGarminModel.GarminForeRunner)) or
     (ModelIndex = TModelConv.Garmin2Display(TGarminModel.GarminGeneric)) then
  begin
    if (DisplayedDevice <> CmbModel.Items[ModelIndex]) and
       (ModelDescription <> '') then
      CmbModel.Items[ModelIndex] := ModelDescription;
  end;
  CmbModel.AdjustWidth;

  CmbModel.ItemIndex := ModelIndex;
  ModelChanged;

  TModelConv.SetCurrentDevice(ModelIndex);
end;

// No need to close manually.
procedure TFrmTripManager.CloseDevice;
begin
  CurrentDevice := nil;
end;

procedure TFrmTripManager.CdsDeviceDbAfterScroll(DataSet: TDataSet);
var
  AField: TField;
  B: TBytes;
  Index: integer;
  TmpText: string;
begin
  DBMemo.PopupMenu := nil;
  if (Dataset.ControlsDisabled) then
    exit;

  AField := Dataset.FieldByName(DbgDeviceDb.Columns[DbgDeviceDb.Col -1].FieldName);
  if (AField.Tag = 1) then
  begin
    TmpText := Format('%sChars (Max. 1024):%s%s%s', [#10, #10, AField.DisplayText, #10]);

    B := AField.AsBytes;
    TmpText := Format('Blob size: %d (Right Click for more options)%sHex Dump:%s', [Length(B), TmpText, #10]);
    for Index := 0 to Length(B) -1 do
    begin
      TmpText := TmpText + IntToHex(B[Index], 2);
      if ((Index+1) mod 4 = 0) then
        TmpText := TmpText + ' ';
    end;
    DBMemo.Lines.Text := TmpText;
    DBMemo.PopupMenu := PopupDBMemo;
  end
  else
    DBMemo.Lines.Text := AField.DisplayText;
end;

procedure TFrmTripManager.CheckandFixcurrentgpx1Click(Sender: TObject);
var
  CurrentObjectId, FolderId: widestring;
  NFile: string;
  GpxFile: TGPXFile;
  FixMessages: TStringList;
  Rc: integer;
begin
  CheckDevice;
  ReadDefaultFolders;

  FolderId := CurrentDevice.PathId[DeviceFolder[1]];
  if (FolderId = '') then
    raise exception.Create(Format(MTP_ERR_Not_Found, [DeviceFolder[1]]));

  // Get Id of File
  NFile := 'Current.gpx';
  CurrentObjectId := CurrentDevice.FileId[FolderId, NFile];
  if (CurrentObjectId = '') then
    raise exception.Create(Format(MTP_ERR_Not_Found, [NFile]));

  if not CurrentDevice.GetFile(CurrentObjectId, CreatedTempPath, NFile) then
    raise Exception.Create(Format(MTP_ERR_Copy_Failed, [NFile, CurrentDevice.Device]));

  FixMessages := TStringList.Create;
  GpxFile := TGPXFile.Create(CreatedTempPath + NFile, '', nil, nil, FixMessages);
  try
    GpxFile.AnalyzeGpx;
    if (FixMessages.Text = '') then
    begin
      MessageDlg('No problems found', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
      exit;
    end;

    Rc := MessageDlg(FixMessages.Text + #10 + 'Continue with Fix?',
                     TMsgDlgType.mtWarning, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0);
    if (Rc = ID_YES) then
    begin
      GpxFile.FixCurrentGPX;
      if not CurrentDevice.DelFile(CurrentObjectId) then
        raise exception.Create(Format(MTP_ERR_Delete_Failed, [NFile]));
      if (CurrentDevice.TransferNewFile(CreatedTempPath + NFile, FolderId) = '') then
        raise exception.Create(Format(MTP_ERR_Write_Failed, [NFile]));

      MessageDlg('Fix complete. Restart BaseCamp!', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK], 0);
    end;
  finally
    GpxFile.Free;
    FixMessages.Free;
    DeleteFile(CreatedTempPath + NFile);
  end;

end;

function TFrmTripManager.CheckDevice(RaiseException: boolean = true): boolean;
begin
  result := Assigned(CurrentDevice) and
            CurrentDevice.CheckDevice;

  if (not result) and
     (RaiseException) then
    raise exception.Create(MTP_ERR_No_Dev_Open);
end;

function TFrmTripManager.HasTMTPDevice(const ADevice: TObject = nil): boolean;
begin
  if (ADevice = nil) then
    result := CheckDevice(false) and
              (CurrentDevice is TGarminMTP_Device)
  else
    result := (ADevice is TGarminMTP_Device);
end;

procedure TFrmTripManager.ActAboutExecute(Sender: TObject);
begin
  ShowMessage(VerInfo);
end;

procedure TFrmTripManager.ActOnlineExecute(Sender: TObject);
begin
  ShellExecute(0, 'Open', OnlineHelp, '','', SW_SHOWNORMAL);
end;

procedure TFrmTripManager.ActSettingsExecute(Sender: TObject);
begin
  ParseLatLon(EditMapCoords.Text, FrmAdvSettings.SampleLat, FrmAdvSettings.SampleLon);
  FrmAdvSettings.CurrentDevice := CurrentDevice;

  if (Sender is TMenuItem) then
    FrmAdvSettings.PctMain.ActivePage := FrmAdvSettings.TabDevice;

  if FrmAdvSettings.ShowModal = mrOk then
    ReadSettings;

  BgDeviceClick(BgDevice);
  CmbDevices.HideSelection;
end;

procedure TFrmTripManager.ActInstalledDocExecute(Sender: TObject);
begin
  ShellExecute(0, 'Open', PChar(IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + LocalHelp),
               '','', SW_SHOWNORMAL);
end;

procedure TFrmTripManager.ActInstalledDocUpdate(Sender: TObject);
begin
  TAction(Sender).Enabled := FileExists(IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + LocalHelp);
end;

procedure TFrmTripManager.AdvPanel_MapTopResize(Sender: TObject);
var
  SizeLeft: integer;
begin
  SizeLeft := AdvPanel_MapTop.Width - (PnlRoutePoint.Left + PnlRoutePoint.Width);
  LblRoute.Width := SizeLeft div 2;
end;

procedure TFrmTripManager.ReAlignEdgeBrowser;
begin
  if not HasPortableDeviceApi then
    EdgeBrowser1.AlignWithMargins := not EdgeBrowser1.AlignWithMargins;
end;

procedure TFrmTripManager.BgDeviceClick(Sender: TObject);
begin
  SetDeviceListColumns;

  if CheckDevice(false) then
  begin
    SetCurrentPath(DeviceFolder[BgDevice.ItemIndex]);
    PostReloadFileList;
  end;
end;

procedure TFrmTripManager.BgDeviceItemsTripsClick(Sender: TObject);
begin
  if (GetRegistry(Reg_EnableTripFuncs, false) = false) and
     (GetRegistry(Reg_EnableFitFuncs, false) = false)  then
    Abort;
end;

procedure TFrmTripManager.BgTripInfoClick(Sender: TObject);
begin
  TripGpiFitExplTimer.Enabled := false;
  TripGpiFitExplTimer.Enabled := true;
end;

procedure TFrmTripManager.BgDeviceItemsGpxClick(Sender: TObject);
begin
  if (GetRegistry(Reg_EnableGpxFuncs, false) = false) then
    Abort;
end;

procedure TFrmTripManager.BgDeviceItemsPoiClick(Sender: TObject);
begin
  if (GetRegistry(Reg_EnableGpiFuncs, false) = false) and
     (GetRegistry(Reg_EnableFitFuncs, false) = false) then
    Abort;
end;

procedure TFrmTripManager.BitBtnSQLGoClick(Sender: TObject);
var
  CrWait, CrNormal: HCURSOR;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);

  LblSqlResults.Caption := Format('Executing: %s', [MemoSQL.Lines.Text]);
  LblSqlResults.Update;
  try
    DBMemo.Lines.Clear;
    if not StartsText('select', MemoSQL.Lines.Text) then
      LblSqlResults.Caption := Format('Records affected: %d',
                                      [ExecUpdateSql(SqlFile, MemoSQL.Lines.Text)])
    else
      LblSqlResults.Caption := Format('Records selected: %d',
                                      [CDSFromQuery(SqlFile, MemoSQL.Lines.Text, CdsDeviceDb, true)]);
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.BtnApplyCoordsClick(Sender: TObject);
var
  ALocation: TLocation;
  AmScPosn: TmScPosn;
  LocationScPosn: TmScPosn;

  procedure LocationUpdated;
  begin
    ATripList.ForceRecalc;
    LoadTripOnMap(ATripList, CurrentMapItem, FMapZoom = '0');
    BtnSaveTripValues.Enabled := true;
  end;

begin
  // Updating location for Trip Editor
  if (FrmTripEditor.Showing) then
  begin
    DmRoutePoints.CoordinatesApplied(Self, EditMapCoords.Text);
    exit;
  end;

  // Updating location for Compare
  if (FrmShowLog.Showing) then
  begin
    FrmShowLog.CoordinatesApplied(Self, EditMapCoords.Text);
    exit;
  end;

  // Updating location for TvTrip
  ALocation := SelectedLocation;
  if (Assigned(ALocation)) then
  begin
    LocationScPosn := ALocation.LocationTmScPosn;
    if (LocationScPosn <> nil) then
    begin
      LocationScPosn.MapCoords := EditMapCoords.Text;
      LocationUpdated;

      // Will update the Grid and the Map
      if (Assigned(TvTrip.OnChange)) then
        TvTrip.OnChange(TvTrip, TvTrip.Selected);
    end;

    exit;
  end;

  // Updating location for vlTripInfo
  AmScPosn := SelectedScPosn;
  if (Assigned(AmScPosn)) then
  begin
    AmScPosn.MapCoords := EditMapCoords.Text;
    VlTripInfo.Cells[1, VlTripInfo.Row] := AmScPosn.AsString;
    BtnSaveTripValues.Enabled := true;;

    exit;
  end;
end;

procedure TFrmTripManager.BtnFromDevClick(Sender: TObject);
var
  AnItem: TListItem;
  ABase_Data: TBase_Data;
  CrWait, CrNormal: HCURSOR;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try

    CheckDevice;

    WarnOverWrite := mrNone;
    for AnItem in LstFiles.Items do
    begin
      if (AnItem.Selected = false) then
        continue;
      ABase_Data := TBase_Data(AnItem.Data);
      if (ABase_Data.IsFolder) then
        continue;

      if (FileExists(IncludeTrailingPathDelimiter(ShellTreeView1.Path) + AnItem.Caption)) then
      begin
        TBase_Device.ShowWarnOverWrite(AnItem.Caption, WarnOverWrite);
        if (WarnOverWrite in [mrNo, mrNoToAll]) then
          continue;
      end;

      EdDeviceFolder.Text := Format(MTP_INF_Transferring, [AnItem.Caption]);
      EdDeviceFolder.Update;
      CurrentDevice.GetFile(ABase_Data.ObjectId, ShellTreeView1.Path, AnItem.Caption);
    end;
    SetDeviceDisplayPath;
    ShellListView1.Refresh;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.BtnToDevClick(Sender: TObject);
var
  AnItem, CurrentItem: TlistItem;
  AFolder: TShellFolder;
  CurrentObjectId, NFile: string;
  Index: integer;
  CrWait, CrNormal: HCURSOR;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try

    CheckDevice;

    WarnOverWrite := mrNone;
    for AnItem in ShellListView1.Items do
    begin
      if (AnItem.Selected = false) then
        continue;
      AFolder := ShellListView1.Folders[AnItem.Index];
      if (AFolder.IsFolder) then
        continue;

      NFile := ExtractFileName(AFolder.PathName);
      CurrentObjectId := CurrentDevice.FileId[FSavedFolderId, NFile];
      if (CurrentObjectId = '') then
      begin
        EdFileSysFolder.Text := Format(MTP_INF_Transferring, [NFile]);
        EdFileSysFolder.Update;
        if (CurrentDevice.TransferNewFile(AFolder.PathName, FSavedFolderId) = '') then
          raise exception.Create(Format(MTP_ERR_Write_Failed, [NFile]));
      end
      else
      begin
        TBase_Device.ShowWarnOverWrite(NFile, WarnOverWrite);
        SetCursor(CrWait);

        if (WarnOverWrite in [mrNo, mrNoToAll]) then
          continue;

        CurrentItem := nil;
        for Index := 0 to LstFiles.Items.Count -1 do
        begin
          if (Assigned(LstFiles.Items[Index].Data)) and
             (TBase_Data(LstFiles.Items[Index].Data).ObjectId = CurrentObjectId) then
          begin
            CurrentItem := LstFiles.Items[Index];
            break;
          end;
        end;
        if (CurrentItem = nil) then
          raise exception.Create(Format(MTP_ERR_Overwrite_Failed, [NFile]));
        EdFileSysFolder.Text := Format(MTP_INF_Transferring, [CurrentItem.Caption]);
        EdFileSysFolder.Update;
        if not CurrentDevice.TransferExistingFile(AFolder.PathName, FSavedFolderId, CurrentItem) then
          raise exception.Create(Format(MTP_ERR_Overwrite_Failed, [CurrentItem.Caption]));
      end;
    end;

    PostReloadFileList;
  finally
    EdFileSysFolder.Text := ShellTreeView1.Path;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.BtnFunctionsMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Pt: TPoint;
begin
  CheckDevice;
  Pt.X := X;
  Pt.Y := Y;
  Pt := TButton(Sender).ClientToScreen(Pt);
  DeviceMenu.Popup(Pt.X, Pt.Y);
end;

procedure TFrmTripManager.BtnGeoSearchClick(Sender: TObject);
var
  Lat, Lon: string;
  Place: TPlace;
begin
  if (CreateOSMMapHtml) then
    EdgeBrowser1.Navigate(GetHtmlTmp);

  GetCoordsOfPlace('', Lat, Lon);
  if (Lat <> '') and
     (Lon <> '') then
  begin
    Place := GetPlaceOfCoords(Lat, Lon);
    Clipboard.AsText := Place.DisplayPlace;
    MapRequest(Format('%s, %s', [Lat, Lon]), TPlace.UnEscape(Place.HtmlPlace), GeoSearchTimeOut);
  end;
end;

procedure TFrmTripManager.BtnSendToClick(Sender: TObject);
var
  CrWait, CRNormal: HCURSOR;
  GPXFile, TempFile, TempExt, CurrentObjectId, SavedFolderId: string;
  AnItem: TListItem;
  Fs: TSearchRec;
  Rc: integer;
begin
  if (ShellListView1.SelectedFolder = nil) then
    exit;

  // Revert to default (startup) locations
  ReadDefaultFolders;
  FrmSendTo.CurrentDevice := nil;
  if CheckDevice(false) then
    FrmSendTo.CurrentDevice := CurrentDevice;

  if (FrmSendTo.ShowModal <> ID_OK) then
    exit;

  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  SavedFolderId := FSavedFolderId;
  WarnOverWrite := mrNone;
  BtnSendTo.Enabled := false;
  try
{$IFNDEF DEBUG_TRANSFER}
    // Also checks for connected MTP
    if (FrmSendTo.SendToDest = TSendToDest.stDevice) then
    begin
      CheckDevice;
      SetDeviceListColumns;
      SetCurrentPath(DeviceFolder[BgDevice.ItemIndex]);
    end;
{$ENDIF}

    for AnItem in ShellListView1.Items do
    begin
      if (AnItem.Selected = false) then
        continue;
      if (ShellListView1.Folders[AnItem.Index].IsFolder) then
        continue;
      GPXFile := ShellListView1.Folders[AnItem.Index].PathName;
      if not (ContainsText(ExtractFileExt(GPXFile), GpxExtension)) then
        continue;

      case FrmSendTo.SendToDest of
        TSendToDest.stDevice:
          begin
            // Clean up 'Routes' Temp directory.
            DeleteTempFiles(GetRoutesTmp, '*.*');
            TGPXFile.PerformFunctions(FrmSendTo.Funcs, GPXFile,
                                      OnSetSendToPrefs, SetProcessOptions.SavePrefs,
                                      GetRoutesTmp, nil, AnItem.Index);

            {$IFNDEF DEBUG_TRANSFER}
            // The Temp directory 'Routes' now has all the files to send.
            // Do the transfer, based on Extension.
            Rc := FindFirst(GetRoutesTmp + '\*.*', faAnyFile - faDirectory, Fs);
            while (Rc = 0) do
            begin
              // Save the File name and Extension. The rest of the loop must use these vars.
              TempFile := Fs.Name;
              TempExt := ExtractFileExt(TempFile);

              // Make sure we read the next, so we can use Continue in the loop
              Rc := FindNext(Fs);

              if (ContainsText(TempExt, TripExtension)) then
                SetCurrentPath(DeviceFolder[0])
              else if (ContainsText(TempExt, GpxExtension)) or
                      (ContainsText(TempExt, FitExtension)) then
                SetCurrentPath(DeviceFolder[1])
              else if (ContainsText(TempExt, GPIExtension)) then
                SetCurrentPath(DeviceFolder[2])
              else
                continue;

              // Overwrite?
              CurrentObjectid := CurrentDevice.FileId[FSavedFolderId, TempFile];
              if (CurrentObjectid <> '') then
              begin
                TBase_Device.ShowWarnOverWrite(TempFile, WarnOverWrite);
                if (WarnOverWrite in [mrNo, mrNoToAll]) then
                  continue;
                if not CurrentDevice.DelFile(CurrentObjectid) then
                  raise Exception.Create(Format(MTP_ERR_Could_Not_RMFile, [TempFile, CurrentDevice.DisplayedDevice]));
              end;

              // Transfer
              EdFileSysFolder.Text := Format(MTP_INF_Transferring, [TempFile]);
              EdFileSysFolder.Update;
              TempFile := IncludeTrailingPathDelimiter(GetRoutesTmp) + TempFile;

              // Did the transfer work?
              if (CurrentDevice.TransferNewFile(TempFile, FSavedFolderId) = '') then
                raise Exception.Create(Format(MTP_ERR_Overwrite_Dev_Failed,
                                              [ExtractFileName(TempFile), CurrentDevice.DisplayedDevice]));
            end;
            FindClose(Fs);
            {$ENDIF}
          end;
        TSendToDest.stWindows:
          begin
            TGPXFile.PerformFunctions(FrmSendTo.Funcs, GPXFile,
                                      OnSetSendToPrefs, SetProcessOptions.SavePrefs,
                                      '', nil, AnItem.Index);
          end;
      end;
    end;
  finally
    EdFileSysFolder.Text := ShellTreeView1.Path;
    FSavedFolderId := SavedFolderId;
    BtnSendTo.Enabled := true;
    SetCursor(CrNormal);
  end;

  case FrmSendTo.SendToDest of
    TSendToDest.stDevice:
      {$IFNDEF DEBUG_TRANSFER}PostReloadFileList{$ENDIF};
    TSendToDest.stWindows:
      BtnRefreshFileSysClick(Sender);
  end;

end;

procedure TFrmTripManager.BtnRefreshClick(Sender: TObject);
var
  CurDevice: TBase_Device;
begin
  CurDevice := TBase_Device.Clone(CurrentDevice); // Save currently selected device
  try
    GetDeviceList(CurDevice);
    try
      SelectDeviceById(CurDevice.Device);
      if CheckDevice(false) then
      begin
        if not (CurDevice.Device = '') and
           (HasTMTPDevice(CurrentDevice)) then  // No device was connected, now it is. Read settings.
          TGarminMTP_Device(CurrentDevice).ReadDeviceDB(ExploreList);

        RebuildDeviceDbMenu;
        PostReloadFileList;
      end;
    except
      CloseDevice;  // Prevent needless tries
    end;
  finally
    CurDevice.Free;
  end;
end;

function TFrmTripManager.GetSelectedFile: string;
begin
  result := '';
  if (ShellListView1.SelectedFolder <> nil) then
    result := ShellListView1.SelectedFolder.PathName;
end;

procedure TFrmTripManager.SetSelectedFile(AFile: string);
var
  Index: integer;
begin
  if (AFile = '') then
    exit;

 for Index := 0 to ShellListView1.Items.Count -1 do
  begin
    if (ShellListView1.Folders[Index].PathName = AFile) then
    begin
      ShellListView1.Items[Index].Selected := true;
      break;
    end;
  end;

  ShellListView1.SetFocus;
end;

procedure TFrmTripManager.BtnRefreshFileSysClick(Sender: TObject);
var
  SavedPath: string;
  SelName: string;
begin
  SavedPath := ShellTreeView1.Path;
  SelName := GetSelectedFile;

  try
    ShellTreeView1.ObjectTypes := ShellTreeView1.ObjectTypes;
  finally
    ShellTreeView1.Path := SavedPath;

    // Refresh ShellList retaining selection
    ShellListView1.Refresh;
    SetSelectedFile(SelName);
  end;
end;

procedure TFrmTripManager.RoutePointUpdated(Sender: TObject);
begin
  MapRequest(DmRoutePoints.CdsRoutePoints.FieldByName('Coords').AsString,
             DmRoutePoints.CdsRoutePoints.FieldByName('Name').AsString,
             RoutePointTimeOut);
end;

function TFrmTripManager.GetMapCoords: string;
begin
  result := EditMapCoords.Text;
end;

procedure TFrmTripManager.InsertRoutePointClick(Sender: TObject);
begin
  FrmTripEditor.TbInsertPointClick(nil);
end;

procedure TFrmTripManager.InstallTripEdit;
begin
// Set FrmTripEditor Events
  FrmTripEditor.OnTripFileCanceled := TripFileCanceled;
  FrmTripEditor.OnTripFileUpdating := TripFileUpdating;
  FrmTripEditor.OnTripFileUpdated := TripFileUpdated;
  FrmTripEditor.OnRoutePointsShowing := RoutePointsShowing;

// Set DmRoutePoints events and parms
  DmRoutePoints.OnGetMapCoords := GetMapCoords;
  DmRoutePoints.OnRouteUpdated := ReloadTripOnMap;
  DmRoutePoints.OnTripFileCalculated := TripFileCalculated;
  DmRoutePoints.UuidList := ExploreList;
end;

function TFrmTripManager.EditTrip(NewFile: boolean): boolean;
var
  ActGpxFile: string;
  AnItem: TBaseItem;
begin
  result := true;

  // Create triplist?
  if not Assigned(ATripList) then
    ATripList := TTripList.Create;

  // Set FrmTripEditor Params
  FrmTripEditor.CurTripList := ATripList;
  FrmTripEditor.CurPath := ShellTreeView1.Path;
  FrmTripEditor.CurrentDevice := CurrentDevice;
  FrmTripEditor.CurWarnRecalc := (NewFile = false);

  // Change Source if from Explore
  FrmTripEditor.CurIsExplore := HasExploreData(Expl_RteType);
  if (FrmTripEditor.CurIsExplore) then
  begin
    FrmTripEditor.CurWarnRecalc := false; // Dont want warning
    HexEditFile := ChangeFileExt(IncludeTrailingPathDelimiter(CreatedTempPath) + TExpl_Object(TvTrip.Selected.Data).Expl_Name, TripExtension);
    DeviceFile := true;
  end;
  FrmTripEditor.CurFile := HexEditFile;
  FrmTripEditor.CurIsDeviceFile := DeviceFile;

  if (NewFile) then
  begin
    // New triplist for selected model?
    ATripList.TripModel := TModelConv.Display2Trip(TModelConv.GetCurrentDevice);
    ATripList.CreateTemplate(FrmNewTrip.EdNewTrip.Text,
                             TTripFuncs.RoutePref2Desc(TRoutePreference.rmFasterTime, ATripList.TripModel),  // faster they all know.
                             TTripFuncs.DefaultTransportMode(ATripList.TripModel));
  end
  else
  begin
    // Load from Explore?
    if (FrmTripEditor.CurIsExplore) then
    begin
      ATripList.TripModel := TModelConv.Display2Trip(TModelConv.GetCurrentDevice);
      ATripList.CreateTemplate(TExpl_Object(TvTrip.Selected.Data).Expl_Name);

      // GPX should be in temp
      ActGpxFile := TExpl_Object(TvTrip.Selected.Data).TempFile(ExploreTrip);
      if (FileExists(ActGpxFile) = false) then
        exit(false);

      // Set UUID
      AnItem := ATripList.GetItem(TmExploreUuid.GetKey);
      if (AnItem <> nil)  then;
        TmExploreUuid(AnItem).AsString := TExpl_Object(TvTrip.Selected.Data).Expl_UUID;

      // Set TransportationMode from vehicleType
      AnItem := ATripList.GetItem(TmTransportationMode.GetKey);
      if (AnItem <> nil)  then
        TmTransportationMode(AnItem).AsByte := Expl_VehicleType(CdsExploreDb, TvTrip.Selected.Data);

      // Load route points from GPX
      if not DmRoutePoints.LoadExplore(ATripList, ActGpxFile) then
        exit;
    end;
  end;

  // Set FrmTripEditor Events
  InstallTripEdit;

  // Position left from the map.
  FrmTripEditor.Top := Top;
  FrmTripEditor.Left := Left;
end;

procedure TFrmTripManager.ReloadTripOnMap(Sender: TObject);
var
  ATripList: TTripList;
begin
  DmRoutePoints.SaveTrip;
  ATripList := TTripList(FrmTripEditor.CurTripList);
  ATripList.ForceRecalc;
  LoadTripOnMap(ATripList, CurrentMapItem);
end;

procedure TFrmTripManager.RoutePointsShowing(Sender: TObject; Showing: boolean);
begin
  if Showing then
    DmRoutePoints.OnRoutePointUpdated := RoutePointUpdated
  else
  begin
    DmRoutePoints.OnRoutePointUpdated := nil;

    if (DeviceFile) and
       (BgDevice.ItemIndex = 0) then
      PostReloadFileList;

    if (FrmTripEditor.CurIsExplore) then
    begin
      LstFiles.Selected := nil;
      LoadExploreDb(ChangeFileExt(ExtractFileName(FrmTripEditor.CurFile), ''));
    end;
  end;

  EnableApplyCoords;
end;

procedure TFrmTripManager.TripFileUpdating(Sender: TObject);
begin
  ClearTvTrip;
  ClearTripInfo;
end;

procedure TFrmTripManager.TripFileCanceled(Sender: TObject);
begin
  case BgTripInfo.ItemIndex of
  0:
    begin
       if (FileExists(FrmTripEditor.CurFile)) then
         LoadTripFile(FrmTripEditor.CurFile, FrmTripEditor.CurIsDeviceFile);
     end;
  end;
end;

procedure TFrmTripManager.TripFileUpdated(Sender: TObject);
begin
  if (FrmTripEditor.CurWarnRecalc) then
  begin
    ShowWarnRecalc;
    if (WarnRecalc = mrNo) then
      exit;
  end;

  ATripList.ForceRecalc;
  ATripList.SaveToFile(FrmTripEditor.CurFile);
  if (FrmTripEditor.CurIsDeviceFile) then
    FrmTripEditor.SendDeviceFile(0, FrmTripEditor.CurFile)
  else
    BtnRefreshFileSysClick(Sender);
end;

procedure TFrmTripManager.TripFileCalculated(Sender: TObject; GPXFile: string; IncludeRoute, Add2Map: boolean);
begin
  if (Add2map) then
    AddToMap(GPXFile,not IncludeRoute)
  else
    BtnRefreshFileSysClick(Sender);
end;

procedure TFrmTripManager.BtnTripEditorMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Pt: TPoint;
begin
  Pt.X := X;
  Pt.Y := Y;
  Pt := TButton(Sender).ClientToScreen(Pt);
  PopupTripEdit.Popup(Pt.X, Pt.Y);
end;

function TFrmTripManager.HasExploreData(const ExploreType: integer = -1): boolean;
begin
  result := (BgTripInfo.ItemIndex = 1) and
            (CdsExploreDb.State in [dsBrowse]) and
            (TvTrip.Selected <> nil) and
            (TvTrip.Selected.Data <> nil) and
            (TObject(TvTrip.Selected.Data) is TExpl_Object) and
            ((ExploreType = -1) or (TExpl_Object(TvTrip.Selected.Data).Expl_Type = ExploreType));
end;

procedure TFrmTripManager.SaveCSV1Click(Sender: TObject);
begin
  SaveTrip.Filter := '*.csv|*.csv';
  SaveTrip.InitialDir := ShellTreeView1.Path;
  if (HasExploreData) and
     (TExpl_Object(TvTrip.Selected.Data).Expl_RecNo > -1) then
  begin
    CdsExploreDb.RecNo := TExpl_Object(TvTrip.Selected.Data).Expl_RecNo;
    SaveTrip.FileName := ChangeFileExt(CdsExploreDb.FieldByName('name').AsString, '.csv')
  end
  else
    SaveTrip.FileName := ChangeFileExt(ExtractFileName(HexEditFile), '.csv');
  if not SaveTrip.Execute then
    exit;

  VlTripInfo.SaveAsCSV(SaveTrip.FileName);
end;

procedure TFrmTripManager.SaveGPX1Click(Sender: TObject);
var
  GPIRec: TGPI;
  OOutput, OError: string;
  Rc: DWORD;
begin
  SaveTrip.Filter := '*.gpx|*.gpx';
  SaveTrip.InitialDir := ShellTreeView1.Path;
  if (HasExploreData) and
     (TExpl_Object(TvTrip.Selected.Data).Expl_RecNo > -1) then
  begin
    CdsExploreDb.RecNo := TExpl_Object(TvTrip.Selected.Data).Expl_RecNo;
    SaveTrip.FileName := ChangeFileExt(CdsExploreDb.FieldByName('name').AsString, '.gpx')
  end
  else
    SaveTrip.FileName := ChangeFileExt(ExtractFileName(HexEditFile), '.gpx');
  if not SaveTrip.Execute then
    exit;

  if (AFitInfo <> nil) and
     (AFitInfo.Count > 0) then
  begin
    Sto_RedirectedExecute(Format('Fit2Gpx.exe "%s"', [HexEditFile]),
                          GetRoutesTmp, OOutput, OError, Rc);
    if (Rc <> 0) then
      raise Exception.Create(OOutput + #10 + OError);
    TFile.WriteAllText(SaveTrip.FileName, OOutput, TEncoding.UTF8);
  end
  else if (APOIGroupList <> nil) and
          (APOIGroupList.Count > 0) then
    GPIRec.SaveGpx(SaveTrip.FileName, APOIGroupList, TProcessOptions.GetCatSymbol)
  else if (Assigned(ATripList) and
          (ATripList.ItemList.Count > 0)) then
    ATripList.SaveAsGPX(SaveTrip.FileName)
  else if (HasExploreData) and (FileExists(HexEditFile)) then
    CopyFile(PWideChar(HexEditFile), PWideChar(SaveTrip.FileName), false)
  else
    exit;

  BtnRefreshFileSysClick(BtnRefreshFileSys);
end;

procedure TFrmTripManager.DbMemoSavetoFileClick(Sender: TObject);
var
  AField: TField;
begin
  AField := CdsDeviceDb.FieldByName(DbgDeviceDb.Columns[DbgDeviceDb.Col -1].FieldName);
  SaveBlob.InitialDir := ShellTreeView1.Path;
  SaveBlob.FileName := AField.FieldName;
  if (SaveBlob.Execute) then
    TFile.WriteAllBytes(SaveBlob.FileName, AField.AsBytes);
end;

procedure TFrmTripManager.DBMemoFormatJSONClick(Sender: TObject);
var
  AField: TField;
  JSONValue: TJSONValue;
begin
  AField := CdsDeviceDb.FieldByName(DbgDeviceDb.Columns[DbgDeviceDb.Col -1].FieldName);
  JSONValue := TJSONObject.ParseJSONValue(AField.AsString);
  try
    if (Assigned(JSONValue)) then
      DBMemo.Text := JSONValue.Format;
  finally
    JSONValue.Free;
  end;
end;

procedure TFrmTripManager.DBMemoKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (ssCtrl in Shift) and
     (Chr(Key) = 'A') then
    DBMemo.SelectAll;
end;

procedure TFrmTripManager.CompareEploredbwithTrips1Click(Sender: TObject);
begin
  CheckExploreDb;
  TsExplore.TabVisible := true;
  PctHexOsm.ActivePage := TsExplore;
  ReAlignEdgeBrowser;
end;

procedure TFrmTripManager.CheckExploreDb;
var
  AnITem, OrgItem, DupItem: TListItem;
  ExploreIndex, TripIndex, DupIndex: integer;
  TmpExploreList: TStringList;
  PerfectList: Tlist<TlistItem>;
  CrNormal, CrWait: HCURSOR;
  Base_Data: TBase_Data;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  LvExplore.Items.BeginUpdate;
  PerfectList := TList<TListItem>.Create;
  TmpExploreList := TStringList.Create;
  try
    SpbCorrectUuid.Enabled := false;
    LvExplore.Items.Clear;

    // GroupId
    // 0: In Explore, not in Trips
    // 1: In Trips, in Explore, but multiple trips with same trip name
    // 2: In Explore, in Trip, but Uuid is different
    // 3: In Trips, not in Explore
    // 4: In Explore, in Trip, Uuid is Equal

    for ExploreIndex := 0 to ExploreList.Count -1 do
    begin
      AnITem := LvExplore.Items.Add;
      AnITem.Caption := ExploreList.KeyNames[ExploreIndex];
      AnITem.SubItems.Add(ExploreList.ValueFromIndex[ExploreIndex]);

      AnITem.GroupID := 0;
      for TripIndex := 0 to LstFiles.Items.Count -1 do
      begin
        Base_Data := LstFiles.Items[TripIndex].Data;
        if (Base_Data = nil) then
          continue;
        if (Base_Data.IsFolder) then
          continue;
        if not (Base_Data is TMTP_Data) then
          continue;

        if (Sametext(LstFiles.Items[TripIndex].SubItems[TripNameCol -1], ExploreList.KeyNames[ExploreIndex])) then
        begin
          AnITem.SubItems.Add(LstFiles.Items[TripIndex].Caption);
          AnITem.SubItems.Add(TMTP_Data(Base_Data).ExploreUUID);
          if (TMTP_Data(Base_Data).ExploreUUID = ExploreList.ValueFromIndex[ExploreIndex]) then
          begin
            PerfectList.Add(AnITem);
            AnITem.GroupID := 4;
          end
          else
            AnITem.GroupID := 2;
          break;
        end;
      end;
      SpbCorrectUuid.Enabled := SpbCorrectUuid.Enabled or
                                (AnITem.GroupId = 2);
      AnITem.ImageIndex := AnITem.GroupId;
    end;

    // Use TmpExploreList to match tripname only once.
    // A matched trip is deleted from the list, to prevent that
    TmpExploreList.NameValueSeparator := #9;
    TmpExploreList.Sorted := true;
    TmpExploreList.Duplicates := TDuplicates.dupIgnore;
    TmpExploreList.Text := ExploreList.Text;

    for TripIndex := 0 to LstFiles.Items.Count -1 do
    begin
      Base_Data := LstFiles.Items[TripIndex].Data;
      if (Base_Data = nil) then
        continue;
      if (Base_Data.IsFolder) then
        continue;
      if not (Base_Data is TMTP_Data) then
        continue;

      ExploreIndex := TmpExploreList.IndexOfName(LstFiles.Items[TripIndex].SubItems[TripNameCol -1]);
      if (ExploreIndex < 0) then
      begin
        // Trip not in Explore
        AnITem := LvExplore.Items.Add;
        AnITem.Caption := LstFiles.Items[TripIndex].SubItems[TripNameCol -1];
        AnITem.SubItems.Add('');
        AnITem.SubItems.Add(LstFiles.Items[TripIndex].Caption);
        AnITem.SubItems.Add(TMTP_Data(Base_Data).ExploreUUID);

        // Check in complete Explore List.
        // If found, that means multiple trips with same trip name exist.
        DupIndex := ExploreList.IndexOfName(LstFiles.Items[TripIndex].SubItems[TripNameCol -1]);
        if (DupIndex > -1) then
        begin
          AnITem.SubItems[0] := ExploreList.ValueFromIndex[DupIndex];
          AnITem.GroupId := 1;
        end
        else
          AnITem.GroupId := 3;
        AnITem.ImageIndex := AnITem.GroupId;
      end
      else
        TmpExploreList.Delete(ExploreIndex);
    end;

    // Add the item from the correct(matching) to the duplicates group.
    for OrgItem in PerfectList do
    begin
      for AnITem in LvExplore.Items do
      begin
        if (AnITem.GroupID <> 1) or
           (AnITem.Caption <> OrgItem.Caption) then
          continue;
        DupItem := LvExplore.Items.Add;
        DupItem.Assign(AnITem);
        DupItem.SubItems[1] := OrgItem.SubItems[1];
        break;
      end;
    end;

    if (LvExplore.Items.Count > 0) then
      LvExplore.Items[0].Selected := true;

  finally
    TmpExploreList.Free;
    PerfectList.Free;
    LvExplore.Items.EndUpdate;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.CompareWithGpx(Sender: TObject);
var
  GPXFileObj: TGPXTripCompare;
  CrWait, CrNormal: HCURSOR;
  OsmTrack: TStringList;
  GpxSelected: boolean;
  TagsToShow: TTagsToShow;
  AnItem: TListItem;
  Index: integer;
begin
  if (ATripList = nil) or
    (ATripList.GetItem(TmAllRoutes.GetKey) = nil) then
    exit;

  // Handlers
  if not EditTrip(false) then
    exit;

  TagsToShow := TTagsToShow(TMenuItem(Sender).Tag);  //Rte = 20, Track = 30
  OpenTrip.DefaultExt := GpxExtension;
  OpenTrip.Filter := GpxMask + '|' + GpxMask;
  OpenTrip.InitialDir := ShellTreeView1.Path;

  // Select the fist GPX
  for AnItem in ShellListView1.Items do
  begin
    if EndsText(GpxExtension, ExtractFileExt(ShellListView1.Folders[AnItem.Index].PathName)) then
    begin
      OpenTrip.FileName := ExtractFileName(ShellListView1.Folders[AnItem.Index].PathName);
      break;
    end;
  end;

  if not OpenTrip.Execute then
    exit;

  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);

  OsmTrack := TStringList.Create;

  GPXFileObj := TGPXTripCompare.Create(OpenTrip.FileName, ATripList, FrmShowLog.GpxRptList);
  try
    GPXFileObj.AnalyzeGpx;
    GpxSelected := GPXFileObj.ShowSelectTracks(TagsToShow,
                                              'Compare with GPX: ' + ExtractFileName(OpenTrip.FileName),
                                              'Use the Checkboxes to select 1 Route or Track',
                                               ATripList.TripName, nil);
    if (GpXSelected) then
    begin
      SetCursor(CrWait);
      FrmShowLog.ClearLog;
      case (TagsToShow) of
        TTagsToShow.Rte:
          GPXFileObj.CompareGpxRoute(FrmShowLog.LbLog.Items, OsmTrack);
        TTagsToShow.RteTrk:
          GPXFileObj.CompareGpxTrack(FrmShowLog.LbLog.Items, OsmTrack);
      end;

      for Index := 0 to FrmShowLog.LbLog.Items.Count -1 do
        FrmShowLog.LbLog.Header[Index] := not (ContainsText(FrmShowLog.LbLog.Items[Index], TripFile)) and
                                          not (ContainsText(FrmShowLog.LbLog.Items[Index], GpxFile));

      DeleteCompareFiles;
      OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s%s',
                                              [App_Prefix,
                                              CompareTrip,
                                              ExtractFileName(OpenTrip.FileName),
                                              GetTracksExt]));
      Clipboard.AsText := FrmShowLog.LbLog.Items.Text;
      FrmShowLog.OnSyncTreeview := SyncDiff;
      FrmShowLog.OnTripFileUpdating := TripFileUpdating;
      FrmShowLog.CompareGpx := OpenTrip.FileName;
      FrmShowLog.Show;
    end;
  finally
    OsmTrack.Free;
    GPXFileObj.Free;

    TvTrip.Invalidate;
    VlTripInfo.Invalidate;

    SetCursor(CrNormal);
    if (CreateOSMMapHtml) then
      EdgeBrowser1.Navigate(GetHtmlTmp);
  end;
end;

procedure TFrmTripManager.SaveTripGpiFile;
begin
  // Only if loaded from device
  if (DeviceFile) then
    CopyFileFromTmp(HexEditFile, LstFiles.Selected);

  // Reload changes
  BgTripInfoClick(BgTripInfo);
end;

procedure TFrmTripManager.BtnSaveTripValuesClick(Sender: TObject);
begin
  ShowWarnRecalc;
  if (WarnRecalc = mrNo) then
    exit;

  ATripList.ForceRecalc;
  ATripList.SaveToFile(HexEditFile);
  SaveTripGpiFile;
end;

procedure TFrmTripManager.BtnSetDefaultClick(Sender: TObject);
var
  CurrentDevicePath: string;
  SubKey: string;
begin
  // Need a device
  if (not CheckDevice(false)) then
    exit;

  CurrentDevicePath := WildCardDrive(GetDevicePath(FCurrentPath));
  SubKey := TModelConv.GetDefaultDevice(CmbModel.ItemIndex);

  case (BgDevice.ItemIndex) of
    0: SetRegistry(Reg_PrefDevTripsFolder_Key, CurrentDevicePath, SubKey);
    1: SetRegistry(Reg_PrefDevGpxFolder_Key,   CurrentDevicePath, SubKey);
    2: SetRegistry(Reg_PrefDevPoiFolder_Key,   CurrentDevicePath, SubKey);
  end;
end;

procedure TFrmTripManager.BtnOpenTempClick(Sender: TObject);
begin
  ShellExecute(0, 'OPEN', PWideChar(CreatedTempPath), nil, nil, SW_SHOWNORMAL);
end;

procedure TFrmTripManager.BtnPostProcessMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ShellListView1.SelectedFolder = nil then
    exit;

  if (ssCtrl in Shift) then
    MnuProcessTrackLogsClick(MnuProcessTrackLogs)
  else
    PostProcessClick(BtnPostProcess);
end;

procedure TFrmTripManager.PnlHideGridClick(Sender: TObject);
begin
  if (PnlTripInfo.Width < TvTrip.Width + VSplitterTree_Grid.Width + VlTripInfo.Width) then
  begin
    PnlHideGrid.Caption := '<';
    PnlTripInfo.Width := TvTrip.Width + VSplitterTree_Grid.Width + VlTripInfo.Width;
  end
  else
  begin
    PnlHideGrid.Caption := '>';
    PnlTripInfo.Width := TvTrip.Width;
  end;
end;

procedure TFrmTripManager.PctHexOsmChange(Sender: TObject);
begin
  ReAlignEdgeBrowser;
end;

procedure TFrmTripManager.PnlTripInfoResize(Sender: TObject);
begin
  SbPostProcess.Panels[0].Width := PnlTripInfo.Width div 2;
  SbPostProcess.Panels[1].Width := PnlTripInfo.Width div 2;
end;

procedure TFrmTripManager.PnlDeviceTopResize(Sender: TObject);
begin
  CmbDevices.HideSelection;
end;

procedure TFrmTripManager.PnlTripGpiInfoDblClick(Sender: TObject);
begin
  PnlHideGridClick(Sender);
end;

procedure TFrmTripManager.PopupTripAddToMapClick(Sender: TObject);
begin
  AddToMap(HexEditFile);
end;

procedure TFrmTripManager.PopupTripEditorPopup(Sender: TObject);
begin
  if (DmRoutePoints.CdsRoutePoints.Active) and
     (DmRoutePoints.CdsRoutePoints.RecNo > 0) then
    RoutePoint.Caption := DmRoutePoints.CdsRoutePointsName.AsString
  else
    RoutePoint.Caption := NotApplicable;
  RoutePreview1.Visible := (GetRegistry(Reg_GeoApifyKey, '') <> '');
end;

procedure TFrmTripManager.PopupTripEditPopup(Sender: TObject);
var
  HasExploreRoutes: boolean;
begin
  HasExploreRoutes := HasExploreData(Expl_RteType); // Explore Routes
  MnuTripNewMTP.Enabled := CheckDevice(false) and
                           not HasExploreRoutes;
  MnuTripNewWindows.Enabled := not HasExploreRoutes;
  MnuTripEdit.Enabled := ((ATripList <> nil) and (ATripList.ItemList.Count > 0)) or
                          HasExploreRoutes;
end;

procedure TFrmTripManager.PopupTripInfoPopup(Sender: TObject);
var
  Ext: string;
begin
  MnuCompareGpxRoute.Enabled := (ATripList <> nil) and
                                (ATripList.ItemList.Count > 0) and
                                (TvTrip.Items.Count > 0);
  MnuCompareGpxTrack.Enabled := MnuCompareGpxRoute.Enabled;
  MnuTripOverview.Enabled := MnuCompareGpxRoute.Enabled;
  FindTurnArounds.Enabled := MnuCompareGpxRoute.Enabled;
  SaveGPX1.Enabled := ( MnuCompareGpxRoute.Enabled ) or
                      ( (APOIGroupList <> nil)  and (APOIGroupList.Count > 0)) or
                      ( (AFitInfo <> nil)  and (AFitInfo.Count > 0)) or
                      ( (BgTripInfo.ItemIndex = 1) and (CdsExploreDb.RecordCount > 0));

  MnuPrevDiff.ShortCut := TextToShortCut('Alt+Up'); // Tshortcut(32806);
  MnuNextDiff.ShortCut := TextToShortCut('Alt+Down'); //Tshortcut(32808);

  Ext := ExtractFileExt(HexEditFile);
  PopupTripAddToMap.Enabled := ContainsText(Ext, TripExtension) or
                               ContainsText(Ext, FitExtension) or
                               ContainsText(Ext, GPIExtension) or
                               ContainsText(Ext, GPXExtension);
end;

procedure TFrmTripManager.MnuPostprocessDroppedClick(Sender: TObject);
begin
  PostProcessClick(Self);
end;

procedure TFrmTripManager.PostProcessClick(Sender: TObject);
var
  AnItem: TListItem;
  Ext: string;
  CrNormal,CrWait: HCURSOR;
begin
  DirectoryMonitor.Active := false;
  BtnPostProcess.Enabled := false;
  try
    if (ShellListView1.SelectedFolder = nil) then
      exit;

    if FrmPostProcess.ShowModal <> ID_OK then
      exit;
    CrWait := LoadCursor(0,IDC_WAIT);
    CrNormal := SetCursor(CrWait);
    try
      for AnItem in ShellListView1.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        if (ShellListView1.Folders[AnItem.Index].IsFolder) then
          continue;
        Ext := ExtractFileExt(ShellListView1.Folders[AnItem.Index].PathName);
        if (ContainsText(Ext, GpxExtension)) then
        begin
          SbPostProcess.Panels[0].Text := ShellListView1.Folders[AnItem.Index].PathName;
          ProcessMessages;
          TGPXFile.PerformFunctions([PostProcess], ShellListView1.Folders[AnItem.Index].PathName,
                                    OnSetPostProcessPrefs, SetProcessOptions.SavePrefs);
        end;
      end;
    finally
      SbPostProcess.Panels[0].Text := '';
      SbPostProcess.Panels[1].Text := '';
      SetCursor(CrNormal);
    end;
  finally
    DirectoryMonitor.Active := ChkWatch.Checked;
    BtnPostProcess.Enabled := true;
  end;
end;

procedure TFrmTripManager.BtnSaveTripGpiFileClick(Sender: TObject);
begin
  HexEdit.SaveToFile(HexEditFile);
  SaveTripGpiFile;
end;

procedure TFrmTripManager.ClearTvTrip;
begin
  TvTrip.Items.Clear;
  TvTrip.StateImages := nil;
  TreeView_SetItemHeight(TvTrip.Handle, DefaultItemHeight);
  SetupPnlTripGpiInfo;
end;

procedure TFrmTripManager.ClearTripInfo;
var
  Index: integer;
begin
  VlTripInfo.Strings.BeginUpdate;
  try
    for Index := 0 to VlTripInfo.Strings.Count -1 do
      FreeAndNil(VlTripInfo.Strings.Objects[Index]);
    VlTripInfo.Strings.Clear;
    VlTripInfo.Row := 1;
  finally
    VlTripInfo.Strings.EndUpdate;
  end;
end;

procedure TFrmTripManager.ShowWarnRecalc;
begin
  case WarnRecalc of
    mrIgnore:
      exit;
  end;
  WarnRecalc := MessageDlg('Saving the trip will force recalculation. OK?',
                   TMsgDlgType.mtWarning,
                    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo, TMsgDlgBtn.mbIgnore], 0);
end;

procedure TFrmTripManager.EdDeviceFolderKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) then
  begin
    SetCurrentPath(GetDevicePath(EdDeviceFolder.Text));
    PostReloadFileList;
    Key := #0;
  end;
end;

procedure TFrmTripManager.EdFileSysFolderCloseUp(Sender: TObject);
begin
  if (EdFileSysFolder.ItemIndex > -1) then
  begin
    EdFileSysFolder.Text := EdFileSysFolder.Items[EdFileSysFolder.ItemIndex];
    ShellTreeView1.Path := TPath.GetFullPath(EdFileSysFolder.Text);
  end;
end;

procedure TFrmTripManager.EdFileSysFolderKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) then
  begin
    ShellTreeView1.Path := TPath.GetFullPath(EdFileSysFolder.Text);
    if not (EdFileSysFolder.DroppedDown) then
      Key := #0;
  end;
end;

procedure TFrmTripManager.EdgeBrowser1CreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
var
  Settings: ICoreWebView2Settings;
begin
  if (AResult <> S_OK) then
  begin
    ShowMessage(Format('Could not load OSM Map: %s', [IntToHex(AResult, 8)]));
    exit;
  end;

  if Succeeded(EdgeBrowser1.DefaultInterface.Get_Settings(Settings)) then
    ICoreWebView2Settings2(Settings).Set_UserAgent(PWideChar(UserAgent));
end;

procedure TFrmTripManager.EdgeBrowser1NavigationStarting(Sender: TCustomEdgeBrowser; Args: TNavigationStartingEventArgs);
begin
  Sender.ZoomFactor := FEdgeZoom;
end;

procedure TFrmTripManager.EdgeBrowser1WebMessageReceived(Sender: TCustomEdgeBrowser; Args: TWebMessageReceivedEventArgs);
var
  Message: PChar;
  Msg, Parm1, Parm2, Parm3, Parm4, Lat, Lon: string;
  Place: TPlace;
  Pt: TPoint;
begin
  Args.ArgsInterface.Get_webMessageAsJson(Message);
  ParseJsonMessage(Message, Msg, Parm1, Parm2, Parm3, Parm4);

  if (Msg = OSM_ContextMenu) then
  begin
    if (FrmTripEditor.Showing) then
    begin
      FMapZoom := Parm1;
      Lat := Parm2;
      Lon := Parm3;
      AdjustLatLon(Lat, Lon, OSM_Coord_Decimals);
      EditMapCoords.Text := Lat + ', ' + Lon;

      GetCursorPos(Pt);
      PopupTripEditor.Popup(Pt.X, Pt.Y);
    end;

    exit;
  end;

  if (Msg = OSM_GetBounds) then
  begin
    FMapZoom := Parm1;
    EditMapBounds.Text := Format('%s (Zoom level: %s)', [Parm2, Parm1]);
    Lat := Parm3;
    Lon := Parm4;
    AdjustLatLon(Lat, Lon, OSM_Coord_Decimals);
    EditMapCoords.Text := Lat + ', ' + Lon;

    exit;
  end;

  if (Msg = OSM_GetRoutePoint) then
  begin
    FMapZoom := Parm1;
    if (Parm2 <> '') then
      LblRoute.Text := Parm2;
    if (Parm3 <> '') then
    begin
      LblRoutePoint.Text := Parm3;
      if (FrmTripEditor.Showing) and
         (CtrlPressed) then
      begin
        if (DmRoutePoints.CdsRoutePoints.Locate('Name', LblRoutePoint.Text, [loCaseInsensitive])) then
        begin
          if (ChkZoomToPoint.Checked = false) then
            MapRequest(DmRoutePoints.CdsRoutePoints.FieldByName('Coords').AsString,
                       DmRoutePoints.CdsRoutePoints.FieldByName('Name').AsString,
                       RoutePointTimeOut);
        end;
      end;
    end;

    exit;
  end;

  if (Msg = OSM_Base_Layer_Changed) then
  begin
    if (Parm1 <> '') then
      SetRegistry(Reg_BaseLayer_Key, Parm1);

    exit;
  end;

  if (Msg = OSM_Key) then
  begin
    if (FrmTripEditor.Showing) then
    begin
      case StrToIntDef(Parm2, 0) of
        VK_INSERT:
          InsertRoutePointClick(InsertRoutePoint);
        Ord('M'):
           MoveRoutePointClick(MoveRoutePoint);
        Ord('R'):
          Routepreview1Click(Routepreview1);
        VK_DELETE:
           DeleteRoutePointClick(DeleteRoutePoint);
      end;
    end;

    exit;
  end;

  if (Msg = OSM_LeftClick) then
  begin
    Lat := Parm2;
    Lon := Parm3;
    AdjustLatLon(Lat, Lon, OSM_Coord_Decimals);
    EditMapCoords.Text := Lat + ', ' + Lon;

    if (SameText(Parm1, 'Ctrl')) then
    begin
      Place := GetPlaceOfCoords(Lat, Lon);
      if (Assigned(Place)) then
      begin
        Clipboard.AsText := Place.DisplayPlace;
        MapRequest(EditMapCoords.Text, Place.HtmlPlace, GeoSearchTimeOut);
      end
      else
        MapRequest(EditMapCoords.Text, Parm1 + ' ' + OSM_LeftClick, GeoSearchTimeOut);
    end;

    exit;
  end;

end;

procedure TFrmTripManager.EdgeBrowser1ZoomFactorChanged(Sender: TCustomEdgeBrowser; AZoomFactor: Double);
begin
  FEdgeZoom := AZoomFactor;
end;

procedure TFrmTripManager.MnuTripNewMTPClick(Sender: TObject);
begin
  ReadDefaultFolders;
  FrmNewTrip.DevicePath := DeviceFolder[0];

  FrmNewTrip.CurrentDevice := CurrentDevice;
  SetCurrentPath(DeviceFolder[0]);
  FrmNewTrip.SavedFolderId := FSavedFolderId;
  DeviceFile := true;

  if (FrmNewTrip.ShowModal = mrOk) then
  begin
    HexEditFile := ChangeFileExt(IncludeTrailingPathDelimiter(CreatedTempPath) + FrmNewTrip.EdNewTrip.Text, TripExtension);
    if EditTrip(true) then
      FrmTripEditor.Show;
  end;
end;

procedure TFrmTripManager.MnuTripNewWindowsClick(Sender: TObject);
begin
  FrmNewTrip.SavedFolderId := '';
  FrmNewTrip.CurrentDevice := nil;
  FrmNewTrip.CurPath := ShellTreeView1.Path;
  DeviceFile := false;

  if (FrmNewTrip.ShowModal = mrOk) then
  begin
    HexEditFile := ChangeFileExt(IncludeTrailingPathDelimiter(ShellTreeView1.Path) + FrmNewTrip.EdNewTrip.Text, TripExtension);
    if EditTrip(true) then
      FrmTripEditor.Show;
  end;
end;

procedure TFrmTripManager.MnuNextDiffClick(Sender: TObject);
var
  ANode: TTreeNode;
begin
  if (TvTrip.Items.Count = 0) then
    exit;
  if (TvTrip.Selected <> nil) then
    ANode := TvTrip.Selected.GetNext
  else
    ANode := TvTrip.Items[0].GetNext;
  while (ANode <> nil) do
  begin
    if (ANode.Data <> nil) and
       (TObject(ANode.Data) is TUdbDir) and
       not (TUdbDir(ANode.Data).Status in [TUdbDirStatus.udsUnchecked]) then
    begin
      TvTrip.Selected := ANode;
      break;
    end;
    ANode := ANode.GetNext;
  end;
end;

procedure TFrmTripManager.MnuPrevDiffClick(Sender: TObject);
var
  ANode: TTreeNode;
begin
  if (TvTrip.Items.Count = 0) then
    exit;
  if (TvTrip.Selected <> nil) then
    ANode := TvTrip.Selected.GetPrev
  else
    ANode := TvTrip.Items[TvTrip.Items.Count -1].GetPrev;
  while (ANode <> nil) do
  begin
    if (ANode.Data <> nil) and
       (TObject(ANode.Data) is TUdbDir) and
       not (TUdbDir(ANode.Data).Status in [TUdbDirStatus.udsUnchecked]) then
    begin
      TvTrip.Selected := ANode;
      break;
    end;
    ANode := ANode.GetPrev;
  end;
end;

procedure TFrmTripManager.SyncDiff(Sender: TObject);
var
  ANode: TTreeNode;
  CoordGpx: TCoords;
  BestLat, BestLon: string;
begin
  BtnApplyCoords.Enabled := false;
  if (Assigned(Sender)) and
     (Sender is TXmlVSNode) then
  begin
    BtnApplyCoords.Enabled := true;
    CoordGpx.FromAttributes(TXmlVSNode(Sender).AttributeList);
    CoordGpx.FormatLatLon(BestLat, BestLon);
    MapRequest(BestLat + ', ' + BestLon, TXmlVSNode(Sender).NodeValue, RoutePointTimeOut);
    exit;
  end;

  if (Assigned(Sender)) and
     (Sender is TUdbDir) then
  begin
    BtnApplyCoords.Enabled := true;
    TvTrip.Selected := TvTrip.Items[0];
    ANode := TvTrip.Items[0];
    while (ANode <> nil) do
    begin
      if (ANode.Data <> nil) and
         (TObject(ANode.Data) is TUdbDir) and
         (ANode.Data = Sender) then
      begin
        TvTrip.Selected := ANode;
        break;
      end;
      ANode := ANode.GetNext;
    end;
    exit;
  end;
end;

procedure TFrmTripManager.MnuTripEditClick(Sender: TObject);
begin
  if EditTrip(false) then
    FrmTripEditor.Show;
end;

procedure TFrmTripManager.EditMapCoordsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_Return) and
     (EditMapCoords.Text <> '') then
    MapRequest(EditMapCoords.Text, EditMapCoords.Text, RoutePointTimeOut);
end;

procedure TFrmTripManager.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  EdgeBrowser1.CloseBrowserProcess; // Close Edge. Else we can not remove the tempdir.
  SetRegistry(Reg_SavedMapPosition_Key, EditMapCoords.Text);

  if (DirectoryMonitor.Active) then
    DirectoryMonitor.Stop;

  CloseDevice;
  WriteColumnSettings;
  WriteFormLayout;
end;

procedure TFrmTripManager.FormCreate(Sender: TObject);
var
  AFilePath: string;
begin
  ReadFormLayout;

  FStyleServices := TStyleManager.ActiveStyle;

  DirectoryMonitor := TDirectoryMonitor.Create;
  DirectoryMonitor.Subdirectories := false;
  DirectoryMonitor.Actions := [awChangeCreation, awChangeLastWrite];
  DirectoryMonitor.OnChange := DirectoryEvent;
  ModifiedList := TStringList.Create;
  ModifiedList.Sorted := true;
  ModifiedList.Duplicates := TDuplicates.dupIgnore;

  InsertedDevices := TStringList.Create;
  USBEvent := TUSBEvent.Create;
  if not USBEvent.RegisterUSBHandler(GUID_DEVINTERFACE_WPD, Handle, WM_USBCONNECTEVENT) then
    ShowMessage('Failed to register WPD Events');

  TsSQlite.TabVisible := false;
  HexEdit := TBCHexEditor.Create(Self);
  HexEdit.Parent := HexPanel;
  HexEdit.Align := alClient;
  HexEdit.ShowPositionIfNotFocused := true;
  HexEdit.OnKeyPress := HexEditKeyPress;
  HexEdit.OnKeyDown := HexEditKeyDown;
  VlTripInfo.OnSelectionMoved := VlTripInfoSelectionMoved;
  VlTripInfo.OnBeforeDrawCell := VlTripInfoBeforeDrawCell;
  ShellTreeView1.OnCustomDrawItem := ShellTreeView1CustomDrawItem;
{$IFDEF VER350}
  ShellTreeView1.ToolTips := false;
{$ENDIF}
  ShellListView1.DragSource := true;
  ShellListView1.ColumnSorted := true;
  InitSortSpec(LstFiles.Columns[0], true, FSortSpecification);

  TModelConv.CmbModelDevices(CmbModel.Items);
  CmbModel.DropDownCount := CmbModel.Items.Count;
  CmbModel.AdjustWidth;
  if (GetRegistry(Reg_UnsafeModels, false)) then
  begin
    BtnSetDefault.DropDownMenu := PopupSetDeviceDefault;
    BtnSetDefault.Style := TCustomButton.TButtonStyle.bsSplitButton;
  end;
  ExploreList := TStringList.Create;
  ExploreList.NameValueSeparator := #9;
  ExploreList.Sorted := true;
  ExploreList.Duplicates := TDuplicates.dupIgnore;
  ExploreList.OwnsObjects := true;
  TsExplore.TabVisible := false;

  ReadSettings;
  ATripList := TTripList.Create;
  APOIGroupList := TPOIGroupList.Create;
  AFitInfo := TStringList.Create;
  AnExploreList := TObjectList<TExpl_Object>.Create(true);

  try
    AFilePath := GetRegistry(Reg_PrefFileSysFolder_Key);
    if (AFilePath <> '') and
       (System.SysUtils.DirectoryExists(AFilePath)) then
      ShellTreeView1.Path := AFilePath;
  except
    ShellTreeView1.Root := Reg_PrefFileSysFolder_Val;
  end;
  SetDeviceListColumns;
  GetDeviceList;
  SelectKnownDevice;

  // Get DB files from device
  ClearDeviceDbFiles;  // Should not be there.
  if (CheckDevice(false)) then
  begin
    if (HasTMTPDevice(CurrentDevice)) then
      TGarminMTP_Device(CurrentDevice).ReadDeviceDB(ExploreList);
  end;
  RebuildDeviceDbMenu;
  CdsDeviceDb.AfterOpen := FCDSEvents.AfterOpen;
  CdsExploreDb.AfterOpen := FCDSEvents.AfterOpen;
  CdsCollectionTab.AfterOpen := FCDSEvents.AfterOpen;
  DefaultItemHeight := TreeView_GetItemHeight(TvTrip.Handle);
end;

procedure TFrmTripManager.FormDestroy(Sender: TObject);
begin
  DirectoryMonitor.Free;
  ModifiedList.Free;
  ExploreList.Free;

  if not USBEvent.UnRegisterUSBHandler then
    ShowMessage('Failed to unregister USB Events');
  USBEvent.Free;
  InsertedDevices.Free;

  ClearTripInfo;
  ATripList.Free;
  APOIGroupList.Free;
  AFitInfo.Free;
  AnExploreList.Free;
  FreeDevices;
  DeviceList.Free;
end;

procedure TFrmTripManager.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (ssAlt in Shift) then
  begin
    case Key of
      VK_DOWN:
        begin
          Key := 0;
          MnuNextDiffClick(MnuNextDiff);
        end;
      VK_UP:
        begin
          Key := 0;
          MnuPrevDiffClick(MnuPrevDiff);
        end;
    end;
  end;

  if (ssCtrl in Shift) and
     (ssAlt in Shift) then
  begin
    case Chr(Key) of
      'C':
        begin
          Key := 0;
          CompareWithGpx(MnuCompareGpxTrack);
        end;
      'B':
        begin
          Key := 0;
          CompareWithGpx(MnuCompareGpxRoute);
        end;
    end;
  end;

end;

procedure TFrmTripManager.FormShow(Sender: TObject);
begin
  if (PnlTripInfo.Width = TvTrip.Width) then
    PnlHideGrid.Caption := '>'
  else
    PnlHideGrid.Caption := '<';
  SetupBgTripInfo(BgTripInfoCaption);
  PctHexOsm.ActivePageIndex := 1;
  ReAlignEdgeBrowser;
end;

procedure TFrmTripManager.FreeDeviceData(const TmpDevice: TBase_Device);
begin
  if not (Assigned(TmpDevice)) then
    exit;
  TmpDevice.PortableDev := nil;
  TmpDevice.Free;
end;

procedure TFrmTripManager.FreeDevices;
var
  Indx: integer;
begin
  if (Assigned(DeviceList)) then
  begin
    for Indx := 0 to DeviceList.Count - 1 do
      FreeDeviceData(DeviceList[Indx]);
    FreeAndNil(DeviceList);
  end;
  DeviceList := TList.Create;
  CmbDevices.Items.Clear;
end;

procedure TFrmTripManager.SetDeviceColumnWidths;
var
  Index: integer;
  CurrentMTPDevice: TGarminMTP_Device;
  GarminFmts: string;
begin
  // Setup Column widths
  CmbDevices.SetColCount(9);
  for Index := 0 to DeviceList.Count - 1 do
  begin
    if (HasTMTPDevice(DeviceList[Index])) then
      CurrentMTPDevice := TGarminMTP_Device(DeviceList[Index])
    else
      break;
    GarminFmts := TModelConv.GarminFmtsDesc(CurrentMTPDevice.GarminDevice.GarminModel);

    CmbDevices.SetColWidth(CurrentMTPDevice.FriendlyName,                  0);
    CmbDevices.SetColWidth(CurrentMTPDevice.Description,                   1);
    CmbDevices.SetColWidth(CurrentMTPDevice.Manufacturer,                  2);
    CmbDevices.SetColWidth(CurrentMTPDevice.GarminDevice.ModelDescription, 3);
    CmbDevices.SetColWidth(GarminFmts,                                     4);
    CmbDevices.SetColWidth(CurrentMTPDevice.GarminDevice.SoftwareVersion,  5);
    CmbDevices.SetColWidth(CurrentMTPDevice.GarminDevice.PartNumber,       6);
    CmbDevices.SetColWidth(CurrentMTPDevice.GarminDevice.SerialNumber,     7);
    CmbDevices.SetColWidth(CurrentMTPDevice.MediaType,                     8);
  end;

  CmbModel.SetColCount(2);
  for Index := 0 to CmbModel.Items.Count - 1 do
  begin
    CmbModel.SetColWidth(CmbModel.Items[Index],           0);
    GarminFmts := TModelConv.GarminFmtsDesc(TGarminModel(CmbModel.Items.Objects[Index]));
    CmbModel.SetColWidth(GarminFmts,                      1);
  end;
end;

procedure TFrmTripManager.GetDeviceList(KeepDevice: TBase_Device = nil);
var
  Index, DevIndex: integer;
begin
  CmbDevices.SetColCount(0);

  // Not really needed
  CloseDevice;

  // Get updated devicelist
  FreeDevices;

  HasPortableDeviceApi := TBase_Device.GetDeviceList(DeviceList, TMTP_Data, TGarminMTP_Device, TGarminDrv_Device);

  // Add to ComboBox
  for Index := 0 to DeviceList.Count - 1 do
    CmbDevices.Items.AddObject(TBase_Device(DeviceList[Index]).DisplayedDevice, TBase_Device(DeviceList[Index]));
  CmbDevices.DropDownCount := CmbDevices.Items.Count;

  SetDeviceColumnWidths;

  // Reopen Device, and reposition ComboBox to new position
  DevIndex := -1;
  if (Assigned(KeepDevice)) and
     (KeepDevice.Device <> '') then
    DevIndex := TBase_Device.DeviceIdInList(KeepDevice.Device, DeviceList);
  if (DevIndex < 0) then
  begin
    // Device not found
    CmbDevices.ItemIndex := -1;
    CmbDevices.Text := SelectMTPDevice;
    LstFiles.Clear;
  end
  else
  begin
    // Device is still there. Re-connect and set ComboBox
    CurrentDevice := DeviceList[DevIndex];
    if (CurrentDevice.Connect) then
      CmbDevices.ItemIndex := DevIndex;
  end;
  CmbDevices.HideSelection;
end;

procedure TFrmTripManager.SelectDevice(const Indx: integer);
begin
  CloseDevice;
  FSavedParent := '';
  FSavedFolderId := '';

  if (Indx < 0) or
     (Indx > DeviceList.Count - 1) then
    exit;

  CurrentDevice := DeviceList[Indx];

  if not CurrentDevice.Connect then
    raise exception.Create(Format(MTP_ERR_Could_Not_Open_Dev, [CurrentDevice.DisplayedDevice]));

  // Guess model from DisplayedDevice
  GuessModel(CurrentDevice.DisplayedDevice);

  // Refresh Trips folder? (Zumo 3x0)
  if (NeedRecreateTrips[TModelConv.Display2Trip(TModelConv.GetCurrentDevice)]) then
    RecreateTrips;

  // Need to set the folder?
  HexEditFile := '';
  if (DeviceFolder[BgDevice.ItemIndex] <> '') then
  begin
    SetCurrentPath(DeviceFolder[BgDevice.ItemIndex]);
    if (CheckDevice(false)) then
      PostReloadFileList;
  end;
end;

procedure TFrmTripManager.SelectKnownDevice;
begin
  CmbDevices.ItemIndex := -1;
  CmbDevices.Text := SelectMTPDevice;
  CmbDevices.ItemIndex := TModelConv.FirstKnownDeviceIndex(DeviceList);
  SelectDevice(CmbDevices.ItemIndex);
end;

procedure TFrmTripManager.MnuSendToDroppedClick(Sender: TObject);
begin
  BtnSendToClick(Self);
end;

procedure TFrmTripManager.SelectDeviceById(const Device: string);
var
  Index: integer;
begin
  if (Device = '') then
  begin
    SelectKnownDevice;
    exit;
  end;

  CmbDevices.ItemIndex := -1;
  CmbDevices.Text := SelectMTPDevice;

  for Index := 0 to DeviceList.Count - 1 do
  begin
    // Does this device match our registry setting? Select right away
    if (TBase_Device(DeviceList[Index]).Device = Device) then
    begin
      CmbDevices.ItemIndex := Index;
      SelectDevice(Index);
      break;
    end;
  end;
end;

procedure TFrmTripManager.CmbDevicesChange(Sender: TObject);
begin
  if (CmbDevices.ItemIndex > -1) and
     (CmbDevices.ItemIndex < CmbDevices.Items.Count) then
  begin
    SelectDevice(CmbDevices.ItemIndex);
    ClearDeviceDbFiles;
    if (HasTMTPDevice(CurrentDevice)) then
      TGarminMTP_Device(CurrentDevice).ReadDeviceDB(ExploreList);
    RebuildDeviceDbMenu;
  end;
  TComboBox(Sender).HideSelection;
end;

procedure TFrmTripManager.CmbDevicesDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
const
  Margin = 3;

var
  AMTP_Device: TGarminMTP_Device;
  AComboBox: TComboBox;
  GarminFmts: string;
begin
  AComboBox := TComboBox(Control);
  AComboBox.Canvas.FillRect(Rect);

  if not HasTMTPDevice(AComboBox.Items.Objects[Index]) then
    AComboBox.Canvas.TextOut(Rect.Left + 2, Rect.Top, AComboBox.Items[Index])
  else
  begin
    AMTP_Device := TGarminMTP_Device(AComboBox.Items.Objects[Index]);
    GarminFmts := TModelConv.GarminFmtsDesc(AMTP_Device.GarminDevice.GarminModel);

    AComboBox.DrawCol(0, AMTP_Device.FriendlyName, Rect);
    AComboBox.DrawLine(0, Rect);

    AComboBox.DrawCol(1, AMTP_Device.Description, Rect);
    AComboBox.DrawLine(1, Rect);

    AComboBox.DrawCol(2, AMTP_Device.Manufacturer, Rect);
    AComboBox.DrawLine(2, Rect);

    AComboBox.DrawCol(3, AMTP_Device.GarminDevice.ModelDescription, Rect);
    AComboBox.DrawLine(3, Rect);

    AComboBox.DrawCol(4, GarminFmts, Rect);
    AComboBox.DrawLine(4, Rect);

    AComboBox.DrawCol(5, AMTP_Device.GarminDevice.SoftwareVersion, Rect);
    AComboBox.DrawLine(5, Rect);

    AComboBox.DrawCol(6, AMTP_Device.GarminDevice.PartNumber, Rect);
    AComboBox.DrawLine(6, Rect);

    AComboBox.DrawCol(7, AMTP_Device.GarminDevice.SerialNumber, Rect);
    AComboBox.DrawLine(7, Rect);

    AComboBox.DrawCol(8, AMTP_Device.MediaType, Rect);
  end;
end;

procedure TFrmTripManager.CmbDevicesDropDown(Sender: TObject);
begin
  CmbDevices.AdjustDropDownWidth;
end;

procedure TFrmTripManager.CmbDevicesEnter(Sender: TObject);
begin
  TComboBox(Sender).HideSelection;
end;

procedure TFrmTripManager.ModelChanged;
var
  ModelIndex: integer;
  GarminModel: TGarminModel;
begin
  ModelIndex := CmbModel.ItemIndex;
  GarminModel := TModelConv.Display2Garmin(ModelIndex);
  BgDevice.ItemIndex := 0; // Default to trips/courses

  if (TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaFit)) then
  begin
    BgDevice.Items[0].Caption := DefCoursesPath;
    BgDevice.Items[1].Caption := DefNewFilesPath;
    BgDevice.Items[2].Caption := DefActivitiesPath;
  end
  else
  begin
    if (TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaTrips)) then
      BgDevice.Items[0].Caption := DefTripsDesc
    else
    begin
      BgDevice.Items[0].Caption := DefUnusedDesc;
      BgDevice.ItemIndex := 1  // Default to GPX, if not trips capable
    end;
    if (TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaGPX)) then
      BgDevice.Items[1].Caption := DefGPXPath
     else
      BgDevice.Items[1].Caption := DefUnusedDesc;
    if (TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaPOI)) then
      BgDevice.Items[2].Caption := DefPOIDesc
     else
      BgDevice.Items[2].Caption := DefUnusedDesc;
  end;
  TModelConv.SetCurrentDevice(ModelIndex);
  SetRegistry(Reg_EnableTripFuncs, TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaTrips));
  SetRegistry(Reg_EnableGpxFuncs,  TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaGPX));
  SetRegistry(Reg_EnableGpiFuncs,  TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaPOI) or
                                   TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaFit));
  SetRegistry(Reg_EnableFitFuncs,  TModelConv.SupportsGarminFormat(GarminModel, TGarminFmt.gaFit));

  ReadDefaultFolders;

  // Different models have different paths
  if CheckDevice(false) then
    SetCurrentPath(DeviceFolder[BgDevice.ItemIndex]);

  SetDeviceListColumns;

  // Not all models support all transportation and routing preferences
  // EG: Nuvi does not have Motorcycling, but has Economic
  RebuildTransportAndRoutePrefMenu;
end;

procedure TFrmTripManager.MoveRoutePointClick(Sender: TObject);
begin
  DmRoutePoints.CoordinatesApplied(Self, EditMapCoords.Text);
end;

procedure TFrmTripManager.CmbModelChange(Sender: TObject);
begin
  ModelChanged;
  if (HasTMTPDevice) then
    PostReloadFileList;
end;

procedure TFrmTripManager.CmbModelDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  GarminFmts: string;
  AComboBox: TComboBox;
begin
  AComboBox := TComboBox(Control);
  AComboBox.Canvas.FillRect(Rect);

  AComboBox.DrawCol(0, AComboBox.Items[Index], Rect);
  AComboBox.DrawLine(0, Rect);

  GarminFmts := TModelConv.GarminFmtsDesc(TGarminModel(AComboBox.Items.Objects[Index]));
  AComboBox.DrawCol(1, GarminFmts, Rect);
end;

procedure TFrmTripManager.CmbModelDropDown(Sender: TObject);
begin
  CmbModel.AdjustDropDownWidth;
end;

procedure TFrmTripManager.CmbSQliteTabsChange(Sender: TObject);
begin
  CdsDeviceDb.IndexFieldNames := '';
  MemoSQL.Lines.Text := Format('Select * from %s limit 1000;', [CmbSQliteTabs.Text]);
  BitBtnSQLGoClick(BitBtnSQLGo);
end;

function TFrmTripManager.GetDevicePath(const CompletePath: string): string;
var
  P: integer;
begin
  result := CompletePath;

  P := Pos('\', result);
  if (P > 1) and
     (Pos(':\', result) = 0) then
    result := Copy(result, P + 1, Length(result));
end;

procedure TFrmTripManager.SetDeviceDisplayPath;
var
  DevPath: string;
begin
  DevPath := DeviceFolder[BgDevice.ItemIndex];
  if (Pos(':', DevPath) <> 2) then
    DevPath := IncludeTrailingPathDelimiter(CurrentDevice.FriendlyName) + DevPath;
  EdDeviceFolder.Text := DevPath;
end;

procedure TFrmTripManager.SetCurrentPath(const APath: string);
begin
  CheckDevice;

  FSavedFolderId := CurrentDevice.PathId[APath];
end;

procedure TFrmTripManager.Setdeparturedatetimeofselected1Click(Sender: TObject);
var
  Arrival: TmArrival;
  ADateTime: TDateTime;
  IncrementDay: boolean;
  Rc: integer;
  AnItem: TListItem;
  ABase_Data: TBase_Data;
  TmpTripList: TTripList;
  LocalFile: string;
  CrNormal,CrWait: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;
  if (ATripList = nil) then
    exit;

  Arrival := ATripList.GetArrival;
  if (Arrival = nil) then
    exit;

  ADateTime := TUnixDateConv.CardinalAsDateTime(Arrival.AsUnixDateTime);
  with TFrmDateDialog.Create(nil) do
  begin
    DtPicker.DateTime := ADateTime;
    ChkIncrement.Visible := (LstFiles.SelCount > 1);
    Rc := ShowModal;
    ADateTime := DtPicker.DateTime;
    IncrementDay := ChkIncrement.Checked;
    Free;
  end;
  if Rc <> ID_OK then
    exit;

  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    TmpTripList := TTripList.Create;
    try
      for AnItem in LstFiles.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        ABase_Data := TBase_Data(AnItem.Data);
        if (ABase_Data.IsFolder) then
          continue;

        LocalFile := IncludeTrailingPathDelimiter(CreatedTempPath) + AnItem.Caption;
        TmpTripList.LoadFromFile(LocalFile);
        Arrival := TmpTripList.GetArrival;
        Arrival.AsUnixDateTime := TUnixDateConv.DateTimeAsCardinal(ADateTime);
        if (IncrementDay) then
          ADateTime := IncDay(ADateTime, 1);
        TmpTripList.SaveToFile(LocalFile);

        CopyFileFromTmp(LocalFile, AnItem);
      end;
    finally
      TmpTripList.Free;
    end;
    PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.SetSelectedTrips(Sender: TObject);
var AListItem: TListItem;
    CrNormal,CrWait: HCURSOR;
begin
  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    for AListItem in LstFiles.Items do
    begin
      if (AListItem.Selected) then
        SetImported(AListItem, Tbutton(Sender).Tag = 2);
    end;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.ShellListView1AddFolder(Sender: TObject; AFolder: TShellFolder; var CanAdd: Boolean);
var
  Ext: string;
begin
  Ext := ExtractFileExt(AFolder.PathName);
  CanAdd := (AFolder.IsFolder) or
            (ContainsText(Ext, GpxExtension)) or
            (ContainsText(Ext, TripExtension)) or
            (ContainsText(Ext, GPIExtension)) or
            (ContainsText(Ext, HtmlExtension)) or
            (ContainsText(Ext, KmlExtension)) or
            (ContainsText(Ext, FitExtension)) or
            (ContainsText(Ext, DBExtension));

end;

procedure TFrmTripManager.ShellListView1Click(Sender: TObject);
var
  Ext: string;
  AnItem: TlistItem;
  HasGpxSelected, HasTripSelected, HasFitSelected: boolean;
begin
  BtnAddToMap.Enabled :=  false;
  BtnSendTo.Enabled := false;
  BtnPostProcess.Enabled := false;

  if (ShellListView1.SelectedFolder = nil) then
    exit;

  HasGpxSelected := false;
  HasTripSelected := false;
  HasFitSelected := false;
  for AnItem in ShellListView1.Items do
  begin
    if (AnItem.Selected = false) or
       (ShellListView1.Folders[AnItem.Index].IsFolder) then
      continue;

    Ext := ExtractFileExt(ShellListView1.Folders[AnItem.Index].PathName);
    HasGpxSelected := HasGpxSelected or ContainsText(Ext, GpxExtension);
    HasTripSelected := HasTripSelected or ContainsText(Ext, TripExtension);
    HasFitSelected := HasFitSelected or ContainsText(Ext, FitExtension);
  end;

  BtnAddToMap.Enabled := (HasGpxSelected or HasTripSelected or HasFitSelected) and
                         (ShellListView1.SelCount = 1);
  BtnSendTo.Enabled := HasGpxSelected;
  BtnPostProcess.Enabled := HasGpxSelected;

  Ext := ExtractFileExt(ShellListView1.SelectedFolder.PathName);
  if (ContainsText(Ext, TripExtension)) then
    LoadTripFile(ShellListView1.SelectedFolder.PathName, false)
  else if (ContainsText(Ext, GPIExtension)) then
    LoadGPiFile(ShellListView1.SelectedFolder.PathName, false)
  else if (ContainsText(Ext, FitExtension)) then
    LoadFitFile(ShellListView1.SelectedFolder.PathName, false)
  else if (ContainsText(Ext, DBExtension)) then
    LoadSqlFile(ShellListView1.SelectedFolder.PathName, false);
end;

procedure TFrmTripManager.ShellListView1ColumnClick(Sender: TObject; Column: TListColumn);
begin
  ShellListView1.ColumnClick(Column);
  WriteColumnSettings;
end;

procedure TFrmTripManager.ShellListView1DblClick(Sender: TObject);
begin
  if (ShellListView1.SelectedFolder = nil) then
    exit;
  if (ShellListView1.SelectedFolder.IsFolder) then
    ShellTreeView1.Path := ShellListView1.PathForParsing(ShellListView1.SelectedFolder)
  else
    ShellExecute(0, 'OPEN', PWideChar(ShellListView1.SelectedFolder.PathName), '' ,'', SW_SHOWNORMAL);
end;

procedure TFrmTripManager.ShellListView1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_F2) and (ShellListView1.Selected <> nil) then
    ShellListView1.Selected.EditCaption;

  if (ssCtrl in Shift) then
  begin
    case Key of
      Ord('A'):
        begin
          ShellListView1.SelectAll;
          ShellListView1Click(Sender);
        end;
    end;
  end;
end;

procedure TFrmTripManager.ShellListView1KeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ShellListView1.IsEditing then
    exit;
  if (ssAlt in Shift) then
    exit;

  case Key of
    VK_HOME,
    VK_END,
    VK_UP,
    VK_DOWN,
    VK_LEFT,
    VK_RIGHT,
    VK_PRIOR,
    VK_NEXT:
      ShellListView1Click(Sender);
  end;
end;

procedure TFrmTripManager.ShellTreeView1Change(Sender: TObject; Node: TTreeNode);
begin
  if (Self.Showing) then
    SetRegistry(Reg_PrefFileSysFolder_Key, ShellTreeView1.Path);

  EdFileSysFolder.AddFullTextSearch(ShellTreeView1.Path);

  ShellListView1Click(ShellListView1);
  ChkWatch.Checked := false;
  if (DirectoryMonitor <> nil) then
    DirectoryMonitor.Directory := ShellTreeView1.Path;
end;

procedure TFrmTripManager.ShellTreeView1CustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
  var DefaultDraw: Boolean);
{$IFDEF VER350}
var
  r1, r2: Trect;
{$ENDIF}
begin
{$IFDEF VER350}
  Sender.Canvas.Brush.Color := clWhite;
{$ENDIF}
  if Node.Selected then
    Sender.Canvas.Font.Style := Sender.Canvas.Font.Style + [fsBold]
// Artifacts on the Treeview with Rad11. Clear the rectangle after the text.
{$IFDEF VER350}
  else
  begin
    r1 := Node.DisplayRect(false);
    r2 := Node.DisplayRect(true);
    r1.Left := r2.Left;
    Sender.Canvas.FillRect(r1);
  end;
{$ENDIF}
end;

procedure TFrmTripManager.SpbCorrectUuidClick(Sender: TObject);
var
  AnITem: TListItem;
  LocalFile: string;
  TmpTriplist: TTripList;
  mExploreUuid: TmExploreUuid;
  CrNormal, CrWait: HCURSOR;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  TmpTriplist := TTripList.Create;
  try
    for AnITem in LvExplore.Items do
    begin
      if (AnITem.GroupID <> 1) then
        continue;

      LocalFile := IncludeTrailingPathDelimiter(CreatedTempPath) + AnITem.SubItems[1];
      TmpTriplist.LoadFromFile(LocalFile);
      mExploreUuid := TmpTriplist.GetItem(TmExploreUuid.GetKey) as TmExploreUuid;
      if (mExploreUuid = nil) then
        continue;

      mExploreUuid.AsString := AnITem.SubItems[0];
      TmpTriplist.SaveToFile(LocalFile);

      CopyFileFromTmp(LocalFile, TListItem(AnITem.Data));
    end;
    CheckExploreDb;
  finally
    TmpTriplist.Free;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.SpbRefreshExploreClick(Sender: TObject);
begin
  CheckExploreDb;
end;

procedure TFrmTripManager.SpeedBtn_MapClearClick(Sender: TObject);
begin
  DeleteTempFiles(GetOSMTemp, GetTracksMask);
  if (CreateOSMMapHtml(GetRegistry(Reg_SavedMapPosition_Key, Reg_DefaultCoordinates))) then
    EdgeBrowser1.Navigate(GetHtmlTmp);
end;

procedure TFrmTripManager.AddToMap(const FileName: string;
                                   const SkipTrkDialog: boolean = false);
var
  MapTrip: TTripList;
  OsmTrack: TStringList;
  Ext, ActGpxFile, OOutput, OError: string;
  Rc: DWord;
begin
  Ext := ExtractFileExt(FileName);
  OsmTrack := TStringList.Create;
  try
    if (ContainsText(Ext, TripExtension)) then
    begin
      MapTrip := TTripList.Create;
      try
        if not MapTrip.LoadFromFile(FileName) then
          exit;
        LoadTripOnMap(MapTrip, Format('%s%s', [FileSysTrip, ExtractFileName(FileName)]));
      finally
        MapTrip.Free;
      end;
    end
    else
    begin
      ActGpxFile := FileName;
      if (ContainsText(Ext, FitExtension)) then
      begin
        DeleteTempFiles(GetRoutesTmp, '*.*');
        Sto_RedirectedExecute(Format('Fit2Gpx.exe "%s"', [ActGpxFile]),
                              GetRoutesTmp, OOutput, OError, Rc);
        if (Rc <> 0) then
          raise Exception.Create(OOutput + #10 + OError);
        ActGpxFile := GetRoutesTmp + ChangeFileExt(ExtractFilename(ActGpxFile), GpxExtension);
        TFile.WriteAllText(ActGpxFile, OOutput);
      end;
      if (SkipTrkDialog) then
        TGPXFile.PerformFunctions([CreateOSMPoints], ActGpxFile,
                                   SetProcessOptions.SetSkipTrackDlgPrefs, nil,
                                   '', OsmTrack)
      else
        TGPXFile.PerformFunctions([CreateOSMPoints], ActGpxFile,
                                   nil, SetProcessOptions.SavePrefs,
                                   '', OsmTrack);
      OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s%s',
                                              [App_Prefix,
                                              FileSysTrip,
                                              ExtractFileName(ActGpxFile),
                                              GetTracksExt]));
    end;

    if (CreateOSMMapHtml) then
      EdgeBrowser1.Navigate(GetHtmlTmp);

  finally
    OsmTrack.Free;
  end;
end;

procedure TFrmTripManager.MnuAddtoMapClick(Sender: TObject);
begin
  AddToMap(ShellListView1.SelectedFolder.PathName);
end;

procedure TFrmTripManager.OpenInKurviger(const FileName: string);
var
  OsmTrack: TStringList;
  TmpTripList: TTripList;
  Url, Ext: string;
begin
  Ext := ExtractFileExt(FileName);
  if (ContainsText(Ext, TripExtension)) then
  begin
    TmpTripList := TTripList.Create;
    try
      TmpTripList.LoadFromFile(FileName);
      ShellExecute(0, 'Open', PChar(TmpTripList.KurvigerUrl), '','', SW_SHOWNORMAL);
    finally
      TmpTripList.Free;
    end;
  end
  else if (ContainsText(Ext, GPXExtension)) then
  begin
    OsmTrack := TStringList.Create;
    try
      TGPXFile.PerformFunctions([CreateKurviger], FileName,
                                 nil, SetProcessOptions.SavePrefs,
                                 '', OsmTrack);
      for Url in OsmTrack do
        ShellExecute(0, 'OPEN', PWideChar(Url), '', '', SW_SHOWNORMAL);

    finally
      OsmTrack.Free;
    end;
  end;
end;

procedure TFrmTripManager.SetOverrideDeviceNameClick(Sender: TObject);
var
  SubKey: string;
begin
  // Need a device
  if (not CheckDevice(false)) then
    exit;

  SubKey := TModelConv.GetDefaultDevice(CmbModel.ItemIndex);
  if (TMenuItem(Sender).Tag = 0) then
    SetRegistry(Reg_PrefDev_Key, WildCardDrive(CmbDevices.Text), SubKey)
  else
  begin
    SetRegistry(Reg_PrefDev_Key,            '', SubKey);
    SetRegistry(Reg_PrefDevTripsFolder_Key, '', SubKey);
    SetRegistry(Reg_PrefDevGpxFolder_Key,   '', SubKey);
    SetRegistry(Reg_PrefDevPoiFolder_Key,   '', SubKey);
  end;
  ActSettingsExecute(Sender);
end;

procedure TFrmTripManager.DeviceFilesOnMap(Tag: integer);
var
  AnItem: TlistItem;
  TempFile: string;
begin
  for AnItem in LstFiles.Items do
  begin
    if (AnItem.Selected = false) then
      continue;
    if (TBase_Data(AnItem.Data).IsFolder) then
      continue;

    if (SameText(TripExtension, AnItem.SubItems[2])) or
       (SameText(FITExtension, AnItem.SubItems[2])) or
       (SameText(GPXExtension, AnItem.SubItems[2])) then
    begin
      TempFile := CopyFileToTmp(AnItem);
      if (TempFile = '') then
        continue;
      case (Tag) of
        1:
          AddToMap(TempFile);
        2:
          OpenInKurviger(TempFile);
      end;
    end;
  end;
end;

procedure TFrmTripManager.ShowDeviceFilesOnMap(Sender: TObject);
begin
  if (HasExploreData) then
    AddToMap(HexEditFile)
  else
    DeviceFilesOnMap(TMenuItem(Sender).Tag);
end;

procedure TFrmTripManager.MnuOpenInKurvigerClick(Sender: TObject);
begin
  OpenInKurviger(ShellListView1.SelectedFolder.PathName);
end;

procedure TFrmTripManager.BtnAddToMapMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ShellListView1.SelectedFolder = nil then
    exit;

  if (ssCtrl in Shift) then
    OpenInKurviger(ShellListView1.SelectedFolder.PathName)
  else
    AddToMap(ShellListView1.SelectedFolder.PathName);
end;

procedure TFrmTripManager.LoadTripOnMap(CurrentTrip: TTripList; Id: string; Zoom: boolean = true);
var
  OsmTrack: TStringList;
  TrackToRouteInfoMap: TmTrackToRouteInfoMap;
  ProcessOptions: TProcessOptions;
begin
  if not Assigned(CurrentTrip) then
    exit;

  ProcessOptions := TProcessOptions.Create;
  OsmTrack := TStringList.Create;

  try
    DeleteCompareFiles;
    DeleteTripTrackFiles;

    CurrentTrip.CreateOSMPoints(OsmTrack, OSMColor(GetRegistry(Reg_TripColor_Key, Reg_TripColor_Val)));
    OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s', [App_Prefix, Id, GetTracksExt]));
    TrackToRouteInfoMap := CurrentTrip.GetItem(TmTrackToRouteInfoMap.GetKey) as TmTrackToRouteInfoMap;
    if (Assigned(TrackToRouteInfoMap)) and
       (TrackToRouteInfoMap.TrackHeader.TrackPoints.TrkPntCnt > 0)  then
    begin
      OsmTrack.Text := TrackToRouteInfoMap.GetCoords(ProcessOptions.TripTrackColor);
      OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s_track%s', [App_Prefix, Id, GetTracksExt]));
    end;
    if (CreateOSMMapHtml(Zoom)) then
      EdgeBrowser1.Navigate(GetHtmlTmp);
  finally
    OsmTrack.Free;
    ProcessOptions.Free;
  end;
end;

procedure TFrmTripManager.LoadGpiOnMap(PoiGroupList: TPoiGroupList; Id: string);
var
  OsmTrack: TStringList;
  GroupData: TPOIGroupData;
  AGPXwayPoint: TGPXWayPoint;
  Category: string;
begin
  if not Assigned(PoiGroupList) then
    exit;
  OsmTrack := TStringList.Create;
  try
    for GroupData in PoiGroupList do
    begin
      for AGPXwayPoint in GroupData do
      begin
        if (AGPXwayPoint.Lat = '') or
           (AGPXwayPoint.Lon = '') then
          continue;
        Category := Format('Poi Symbol: %d ', [AGPXwayPoint.BitmapId]);
        if (AGPXwayPoint.Category <> '') then
          Category := Category + Format('Category: %s ', [AGPXwayPoint.Category]);
        if (AGPXwayPoint.Speed <> 0) then
          Category := Category + Format('Speed: %d ', [AGPXwayPoint.Speed]);
        Category := EscapeDQuote(Category);
        OsmTrack.Add(Format('  AddPOI("%s", %s, %s, "./%d_%d.png", "%s");',
                            [EscapeDQuote(string(AGPXwayPoint.Name)),
                             AGPXwayPoint.Lat, AGPXwayPoint.Lon,
                             GroupData.Id, AGPXwayPoint.BitmapId,
                             Category] ));
      end;
    end;
    DeleteCompareFiles;
    OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s', [App_Prefix, Id, GetTracksExt]));
    if (CreateOSMMapHtml) then
      EdgeBrowser1.Navigate(GetHtmlTmp);

  finally
    OsmTrack.Free;
  end;
end;

procedure TFrmTripManager.LoadFitOnMap(FitAsGpxFile: string; Id: string);
var
  OsmTrack: TStringList;
begin
  OsmTrack := TStringList.Create;
  try
    TGPXFile.PerformFunctions([CreateOSMPoints], FitAsGpxFile,
                              SetProcessOptions.SetSkipTrackDlgPrefs, SetProcessOptions.SavePrefs,
                              '', OsmTrack);
    OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s', [App_Prefix, Id, GetTracksExt]));

    if (CreateOSMMapHtml) then
      EdgeBrowser1.Navigate(GetHtmlTmp);

  finally
    OsmTrack.Free;
  end;
end;

procedure TFrmTripManager.LoadExploreOnMap(AnExplore: TObject; Id: string);
var
  OsmTrack: TStringList;
begin
  HexEditFile := TExpl_Object(AnExplore).TempFile(ExploreTrip);
  DeviceFile := true;
  Expl_ExportToGPX(CdsExploreDb, HexEditFile,
                   TExpl_Object(AnExplore).Expl_RecNo);
  OsmTrack := TStringList.Create;
  try
    TGPXFile.PerformFunctions([CreateOSMPoints], HexEditFile,
                               SetProcessOptions.SetSkipTrackDlgPrefs, SetProcessOptions.SavePrefs, '', OsmTrack);
    OsmTrack.SaveToFile(GetOSMTemp + Format('\%s_%s%s',
                                            [App_Prefix,
                                             Id,
                                             GetTracksExt]));
  finally
    OsmTrack.Free;
  end;
  if (CreateOSMMapHtml) then
    EdgeBrowser1.Navigate(GetHtmlTmp);
end;

function TFrmTripManager.CheckTrip(const AListItem: TListItem; const ALocalFile: string = ''): boolean;
var
  TmpTripList: TTripList;
  LocalFile: string;
  Imported: TmImported;
  AMTP_Data: TMTP_Data;
  ExploreIndex: integer;
begin
  result := false;

  if (ContainsText(AListItem.SubItems[2], TripExtension) = false) then
    exit;

  if (AListItem.Data <> nil) and
     (TObject(AListItem.Data) is TMTP_Data) then
    AMTP_Data := TMTP_Data(AListItem.Data)
  else
    exit;

  if (AMTP_Data.IsFolder) then
    exit;

  TmpTripList := TTripList.Create;
  try
    if (ALocalFile <> '') then
      // Local file already current
      LocalFile := ALocalFile
    else
      // Copy File to Local directory
      LocalFile := CopyFileToTmp(AListItem);

    if (LocalFile = '') then // Copy failed?
      exit;

    // Check mImported, Calculation and Explore UUID by loading tmp file
    TmpTripList.LoadFromFile(LocalFile);

    // Check Imported/Saved
    Imported := TmImported(TmpTripList.GetItem(TmImported.GetKey));
    AMTP_Data.IsNotSavedTrip := (Imported <> nil) and
                                Imported.AsBoolean;
    SetCheckMark(AListItem, not AMTP_Data.IsNotSavedTrip);

    // Check Calculated
    AMTP_Data.IsCalculated := TmpTripList.IsCalculated;
    if (AMTP_Data.IsCalculated = false) then
      AListItem.ImageIndex := 2
    else if (TmpTripList.FindTurnArounds > 0) then
      AListItem.ImageIndex := 3;

    // Save Explore UUID, TripName and FileName
    AMTP_Data.ExploreUUID := TmpTripList.ExploreUUID;
    ExploreIndex := ExploreList.IndexOfName(TmpTripList.TripName);
    if (ExploreIndex > -1) and
       (SameText(AMTP_Data.ExploreUUID, ExploreList.ValueFromIndex[ExploreIndex])) then  // Guid must also match
    begin
      // Save filename in Explorelist
      if (ExploreList.Objects[ExploreIndex] <> nil) and
         (ExploreList.Objects[ExploreIndex] is TStringObject) then
        TStringObject(ExploreList.Objects[ExploreIndex]).Value := AListItem.Caption
      else
        ExploreList.Objects[ExploreIndex] := TStringObject.Create(AListItem.Caption);
    end;

    // Show trip name
    AListItem.SubItems[TripNameCol -1] := TmpTripList.TripName;

    // File Checked
    result := true;
  finally
    TmpTripList.Free;
  end;
end;

procedure TFrmTripManager.CheckTrips;
var
  AListItem: TListItem;
  CrNormal,CrWait: HCURSOR;
  CanUseStatusBar, TripChecked: boolean;
begin
  if (GetRegistry(Reg_EnableTripFuncs, false) = false) then
    exit;
  if (GetRegistry(Reg_EnableFitFuncs, false) = true) then
    exit;

  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);

  CanUseStatusBar := (SbPostProcess.Panels[0].Text = '') and
                     (SbPostProcess.Panels[1].Text = '');
  if (CanUseStatusBar) then
    SbPostProcess.Panels[1].Text := 'Trip file checked';

  try
    for AListItem in LstFiles.Items do
    begin
      TripChecked := CheckTrip(AListItem);
      if (TripChecked) and
         (CanUseStatusBar) then
      begin
        SbPostProcess.Panels[0].Text := AListItem.Caption;
        SbPostProcess.Update;
      end;
    end;
  finally
    SetCursor(CrNormal);
    StatusTimer.Enabled := false;
    StatusTimer.Enabled := true;
  end;
end;

procedure TFrmTripManager.FindTurnAroundsClick(Sender: TObject);
var
  Rc: integer;
  Msg: string;
  MsgType: TMsgDlgType;
  MsgButtons: TMsgDlgButtons;
begin
  if (ATripList = nil) or
     (TvTrip.Items.Count = 0) then
    exit;

  Rc := ATripList.FindTurnArounds;
  Msg := 'Turnarounds found';
  MsgType := TMsgDlgType.mtInformation;
  MsgButtons := [TMsgDlgBtn.mbOK];
  case Rc of
    0: Msg := Format('%s %s', ['No', Msg]);
  else
    begin
      Msg := Format('%s: %d%s%s%s%s', [Msg, Rc,
                                       #10, 'Select the first?',
                                       #10#10, '(Alt+Down/Up finds a Next/Previous)']);
      MsgType := TMsgDlgType.mtWarning;
      MsgButtons := [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo];
    end;
  end;

  if (MessageDlg(Msg, MsgType, MsgButtons, 0) <> idYes) then
    exit;

  TvTrip.Repaint;
  TvTrip.Selected := TvTrip.Items[0];

  MnuNextDiffClick(Sender);
end;

procedure TFrmTripManager.RecreateTrips;
var
  CrNormal,CrWait: HCURSOR;
begin
  CrWait := LoadCursor(0,IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    ReadDefaultFolders; // Make sure we do this for the .System\Trips folder
    if (TGarminMTP_Device(CurrentDevice).RecreateTrips(DeviceFolder[0], LstFiles.Items)) then
    begin
      SbPostProcess.Panels[0].Text := 'Directory recreated succesfully';
      SbPostProcess.Panels[1].Text := SystemTripsPath;
    end;

  finally
    SetCursor(CrNormal);
    StatusTimer.Enabled := false;
    StatusTimer.Enabled := true;
  end;
end;

procedure TFrmTripManager.ChkCollectionsClick(Sender: TObject);
begin
  LoadExploreDb;
end;

procedure TFrmTripManager.ChkWatchClick(Sender: TObject);
begin
  if (DirectoryMonitor <> nil) then
  begin
    DirectoryMonitor.Active := ChkWatch.Checked;
    if (DirectoryMonitor.Active) then
      ShellListView1.ClearSelection;
  end;
end;

function TFrmTripManager.SelectedScPosn: TmScPosn;
var
  AGridSel: TGridSelItem;
begin
  result := nil;

  AGridSel := TGridSelItem.GridSelItem(VlTripInfo, VlTripInfo.Row -1);
  if (AGridSel <> nil) and
     (AGridSel.BaseItem <> nil) and
     (AGridSel.BaseItem is TmScPosn) then
    exit(TmScPosn(AGridSel.BaseItem));
end;

function TFrmTripManager.SelectedLocation: TLocation;
begin
  result := nil;

  if (TvTrip.Selected = nil) then
    exit;

  if (TvTrip.Selected.Data <> nil) and
     (TObject(TvTrip.Selected.Data) is TLocation) then
    exit(TLocation(TvTrip.Selected.Data));

  if (TvTrip.Selected.Parent <> nil) and
     (TvTrip.Selected.Parent.Data <> nil) and
     (TObject(TvTrip.Selected.Parent.Data) is TLocation) then
    exit(TLocation(TvTrip.Selected.Parent.Data));
end;

procedure TFrmTripManager.EnableApplyCoords;
begin
  BtnApplyCoords.Enabled := FrmTripEditor.Showing or
                            FrmShowLog.Showing or
                            (SelectedLocation <> nil) or
                            (SelectedScPosn <> nil);
end;

procedure TFrmTripManager.ExportExploredbtoGPX1Click(Sender: TObject);
var
  TmpExploreDb: TClientDataSet;
begin
  SaveTrip.Filter := '*.gpx|*.gpx';
  SaveTrip.InitialDir := ShellTreeView1.Path;
  SaveTrip.FileName := ChangeFileExt(ChangeFileExt(ExploreDb, '')  + '_' + FormatDateTime('yyyy-mm-dd', Now), '.gpx');
  if not SaveTrip.Execute then
    exit;
  TmpExploreDb := TClientDataSet.Create(nil);
  try
    TmpExploreDb.AfterOpen := FCDSEvents.AfterOpen;
    CDSFromQuery(GetDeviceTmp + ExploreDb, Format(Expl_Item_Query, ['true']), TmpExploreDb);
    Expl_ExportToGPX(TmpExploreDb, SaveTrip.FileName);
  finally
    TmpExploreDb.Free;
  end;
end;

procedure TFrmTripManager.QueryDeviceClick(Sender: TObject);
begin
  LoadSqlFile(GetDeviceTmp + StripHotkey(TMenuItem(Sender).Caption), false);
end;

procedure TFrmTripManager.ClearDeviceDbFiles;
begin
  ExploreList.Clear;
  CdsDeviceDb.Close;
  CdsExploreDb.Close;
  CdsCollectionTab.Close;
  TsSQlite.TabVisible := false;
  DeleteTempFiles(GetDeviceTmp, '*.db');
end;

procedure TFrmTripManager.RebuildTransportAndRoutePrefMenu;
var
  ATripModel: TTripModel;
  ASubMenuItem: TMenuItem;
  PickList: TStringList;
  ALine: string;
begin
  PickList := TStringList.Create;
  try
    ATripModel := TModelConv.Display2Trip(TModelConv.GetCurrentDevice);

    MnuSetTransportMode.Clear;
    PickList.Text := TTransportModeFuncs.ModelPickList(ATripModel);
    for ALine in PickList do
    begin
      ASubMenuItem := TMenuItem.Create(MnuSetTransportMode);
      ASubMenuItem.Caption  := ALine;
      ASubMenuItem.Tag      := Ord(TTransportModeFuncs.TransPortMethod(ALine));
      ASubMenuItem.OnClick  := TransportModeClick;
      MnuSetTransportMode.Add(ASubMenuItem);
    end;

    MnuSetRoutePref.Clear;
    PickList.Text := TRoutePrefFuncs.ModelPickList(ATripModel);
    for ALine in PickList do
    begin
      ASubMenuItem := TMenuItem.Create(MnuSetRoutePref);
      ASubMenuItem.Caption  := ALine;
      ASubMenuItem.Tag      := Ord(TRoutePrefFuncs.RoutePreference(ALine, ATripModel));
      ASubMenuItem.OnClick  := RoutePreferenceClick;
      MnuSetRoutePref.Add(ASubMenuItem);
    end;
  finally
    PickList.Free;
  end;
end;

procedure TFrmTripManager.RebuildDeviceDbMenu;
var
  Rc: integer;
  Fs: TSearchRec;
  ASubMenuItem: TMenuItem;
begin
  MnuQueryDeviceDb.Clear;

  Rc := FindFirst(IncludeTrailingPathDelimiter(GetDeviceTmp) + '*.db', faAnyFile - faDirectory, Fs);
  while (Rc = 0) do
  begin
    ASubMenuItem := TMenuItem.Create(MnuQueryDeviceDb);
    ASubMenuItem.Caption := Fs.Name;
    ASubMenuItem.OnClick := QueryDeviceClick;
    MnuQueryDeviceDb.Add(ASubMenuItem);

    Rc := FindNext(Fs);
  end;
  FindClose(Fs);
  SetupBgTripInfo(BgTripInfoCaption);
end;

procedure TFrmTripManager.ClearSelHexEdit;
begin
  // Default no selection
  if (HexEdit.DataSize > 0) then
  begin
    HexEdit.SelStart := 0;
    HexEdit.SelEnd := -1;
  end;

  EnableApplyCoords;

end;

procedure TFrmTripManager.SyncHexEdit(Sender: TObject);
var
  ANode: TBaseItem;
  HeaderOffset: integer;
  SelStart, SelEnd: integer;
begin

  ClearSelHexEdit;

  ANode := nil;
  SelStart := -1;
  SelEnd := -1;

  if (Sender is TGridSelItem) then
  begin
    ANode := TGridSelItem(Sender).BaseItem;
    SelStart := TGridSelItem(Sender).SelStart;
    SelEnd := SelStart + TGridSelItem(Sender).SelLength;
  end else if (Sender is TBaseItem) then
  begin
    ANode := TBaseItem(Sender);
    SelStart := ANode.SelStart;
    SelEnd := ANode.SelEnd;
  end else if (Sender is TPOIGroupData) then
  begin
    SelStart := TPOIGroupData(Sender).SelStart;
    SelEnd := SelStart + TPOIGroupData(Sender).SelLength;
  end else if (Sender is TGPXWayPoint) then
  begin
    SelStart := TGPXWayPoint(Sender).SelStart[0];
    SelEnd := SelStart + TGPXWayPoint(Sender).SelLength[0];
  end;

  if (ANode = nil) or
     (ANode is THeader) then
    HeaderOffset := 0
  else
    HeaderOffset := SizeOf(TGenericHeaderValue);

  SelStart := SelStart + HeaderOffset;
  if (SelStart < 0) then
    exit;
  if (SelStart >= HexEdit.DataSize) then
    SelStart := HexEdit.DataSize -1;

  SelEnd := SelEnd + HeaderOffset - SizeOf(biInitiator);
  if (SelEnd < SelStart) then
    SelEnd := SelStart;
  if (SelEnd >= HexEdit.DataSize) then
    SelEnd := HexEdit.DataSize -1;

  // Set new selection
  HexEdit.SelStart := SelStart;
  HexEdit.SelEnd := SelEnd;

  // Position selection on top
  if (HexEdit.BytesPerRow > 0) then
    HexEdit.TopRow := SelStart div HexEdit.BytesPerRow;
end;

// Defer loading trips. Speeds up selecting files
procedure TFrmTripManager.TripGpiFitExplTimerTimer(Sender: TObject);
begin
  TTimer(Sender).Enabled := false;

  case BgTripInfo.ItemIndex of
    0:
      begin
        if (LstFiles.Selected = nil) or
           (TBase_Data(LstFiles.Selected.Data).IsFolder) then
          exit;

        if (ContainsText(LstFiles.Selected.SubItems[2], TripExtension)) or
           (ContainsText(LstFiles.Selected.SubItems[2], GpiExtension)) or
           (ContainsText(LstFiles.Selected.SubItems[2], FitExtension)) then
        begin
          CopyFileToTmp(LstFiles.Selected);
          if (ContainsText(LstFiles.Selected.SubItems[2], GpiExtension)) then
            LoadGpiFile(IncludeTrailingPathDelimiter(CreatedTempPath) + LstFiles.Selected.Caption, true)
          else if (ContainsText(LstFiles.Selected.SubItems[2], FitExtension)) then
            LoadFitFile(IncludeTrailingPathDelimiter(CreatedTempPath) + LstFiles.Selected.Caption, true)
          else
            LoadTripFile(IncludeTrailingPathDelimiter(CreatedTempPath) + LstFiles.Selected.Caption, true);
        end;
      end;
    1:
      begin
        LoadExploreDb;
      end;
  end;
end;

procedure TFrmTripManager.TvTripChange(Sender: TObject; Node: TTreeNode);
var
  AnItem: TBaseItem;
  Index: integer;

  procedure AddBaseData(ABaseData: TBaseDataItem);
  begin
    VlTripInfo.Strings.AddObject(ABaseData.DisplayName + VlTripInfo.Strings.NameValueSeparator + ABaseData.AsString,
                                 TGridSelItem.Create(ABaseData));
  end;

  procedure AddScPosn(AScPosn: TmScPosn);
  begin
    VlTripInfo.Strings.AddPair(AScPosn.DisplayName, AScPosn.AsString,
                               TGridSelItem.Create(AScPosn));
    VlTripInfo.Strings.AddObject(AScPosn.DisplayName + '_LatLon' + VlTripInfo.Strings.NameValueSeparator + AScPosn.MapCoords,
                                 TGridSelItem.Create(AScPosn, AScPosn.LenValue, AScPosn.OffsetValue));
  end;

  procedure AddTrackToRouteInfoMap(ATrackToRouteInfoMap: TmTrackToRouteInfoMap);
  var
    Offset: integer;
    CoordsList: TStringList;
    ACoord: string;
  begin
    CoordsList := TStringList.Create;
    try
      VlTripInfo.Strings.AddPair('*** mTrackToRouteInfoMap', DupeString('-', DupeCount),
                                 TGridSelItem.Create(ATrackToRouteInfoMap));

      if (ATrackToRouteInfoMap.TrackHeader.TrackPoints.TrkPntCnt > 0) then
      begin
        Offset := ATrackToRouteInfoMap.OffsetValue + OffsetInRecord(ATrackToRouteInfoMap.TrackHeader,
                                                                    ATrackToRouteInfoMap.TrackHeader.TrackPoints.ValueLen);
        VlTripInfo.Strings.AddPair('Track size', Format('%d', [Swap32(ATrackToRouteInfoMap.TrackHeader.TrackPoints.ValueLen)]),
                                   TGridSelItem.Create(ATrackToRouteInfoMap,
                                                       SizeOf(ATrackToRouteInfoMap.TrackHeader.TrackPoints.ValueLen), Offset));

        Offset := ATrackToRouteInfoMap.OffsetValue + OffsetInRecord(ATrackToRouteInfoMap.TrackHeader,
                                                                    ATrackToRouteInfoMap.TrackHeader.TrackPoints.TrkPntCnt);
        VlTripInfo.Strings.AddPair('Track points', Format('%d', [Swap32(ATrackToRouteInfoMap.TrackHeader.TrackPoints.TrkPntCnt)]),
                                   TGridSelItem.Create(ATrackToRouteInfoMap,
                                                       SizeOf(ATrackToRouteInfoMap.TrackHeader.TrackPoints.TrkPntCnt), Offset));

        CoordsList.Text := ATrackToRouteInfoMap.GetCoords;
        Offset := SizeOf(ATrackToRouteInfoMap.TrackHeader);
        for ACoord in CoordsList do
        begin
          VlTripInfo.Strings.AddPair('trkpt', ACoord,
                                     TGridSelItem.Create(ATrackToRouteInfoMap,
                                                         SizeOf(TTrackPoint), ATrackToRouteInfoMap.OffsetValue + Offset));
          Inc(Offset, SizeOf(TTrackPoint));
        end;
      end;
      VlTripInfo.Strings.AddPair('*** End mTrackToRouteInfoMap', DupeString('-', DupeCount),
                                 TGridSelItem.Create(ATrackToRouteInfoMap, 1, ATrackToRouteInfoMap.SelEnd - ATrackToRouteInfoMap.SelStart -1 ));
    finally
      CoordsList.Free;
    end;
  end;

  procedure AddRoutePreferences(ARoutePreferences: TBaseRoutePreferences);
  var
    SegmentNr: integer;
    Segments: TStringList;
    Offset: Cardinal;
  begin
    Segments := TStringList.Create;
    try
      Offset := (ARoutePreferences.SelEnd - ARoutePreferences.SelStart - ARoutePreferences.LenValue) +
                SizeOf(biInitiator);
      if (ARoutePreferences is TmRoutePreferences) then
        Segments.Text := ARoutePreferences.GetRoutePrefs
      else // Need the base route prefs. Distinguish N/A and Not Selected
        Segments.Text := ARoutePreferences.GetRoutePrefs(ATripList.GetItem(TmRoutePreferences.GetKey));

      VlTripInfo.Strings.AddObject(Format('%s #Segments', [ARoutePreferences.Name]) +
                                     VlTripInfo.Strings.NameValueSeparator +
                                     Format('%d', [ARoutePreferences.Count]),
                                   TGridSelItem.Create(ARoutePreferences));
      Inc(Offset, SizeOf(Cardinal));
      for SegmentNr := 0 to Segments.Count -1 do
      begin
        VlTripInfo.Strings.AddObject(Format('Segment %d', [SegmentNr +1]) + VlTripInfo.Strings.NameValueSeparator + Segments[SegmentNr],
                                     TGridSelItem.Create(ARoutePreferences, SizeOf(Word), Offset));
        Inc(Offset, SizeOf(Word));
      end;
    finally
      Segments.Free;
    end;
  end;

  procedure AddLink(ALink: TLink);
  var
    ANitem: TBaseItem;
  begin
    VlTripInfo.Strings.AddPair('*** Link header', ALink.DisplayName,
                               TGridSelItem.Create(ALink,
                                                   SizeOf(ALink.Value) ));

    VlTripInfo.Strings.AddPair('ID', string(ALink.Value.Id),
                               TGridSelItem.Create(ALink,
                                                   SizeOf(ALink.Value.ID),
                                                   OffsetInRecord(ALink.Value, ALink.Value.ID) ));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [ALink.Value.Size]),
                               TGridSelItem.Create(ALink,
                                                   SizeOf(ALink.Value.Size),
                                                   OffsetInRecord(ALink.Value, ALink.Value.Size) ));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [ALink.Value.DataType]),
                               TGridSelItem.Create(ALink, SizeOf(ALink.Value.DataType), OffsetInRecord(ALink.Value, ALink.Value.DataType) ));

    VlTripInfo.Strings.AddPair('Count', Format('%d', [ALink.Value.Count]),
                               TGridSelItem.Create(ALink,
                                                   SizeOf(ALink.Value.Count),
                                                   OffsetInRecord(ALink.Value, ALink.Value.Count) ));

    VlTripInfo.Strings.AddPair('*** End link header', DupeString('-', DupeCount),
                               TGridSelItem.Create(ALink, 1,  SizeOf(ALink.Value) -1 ));

    for ANitem in ALink.Items do
    begin
      if (ANitem is TBaseDataItem) then
        AddBaseData(TBaseDataItem(ANitem));
    end;

    VlTripInfo.Strings.AddPair('*** End Link', DupeString('-', DupeCount),
                               TGridSelItem.Create(ALink, 1,
                                                   (ALink.SelEnd - ALink.SelStart) -1) );
  end;

  procedure AddAllLinks(AAllLinks: TmAllLinks);
  var
    ANitem: TBaseItem;
  begin

    VlTripInfo.Strings.AddPair('*** AllLinks', DupeString('-', DupeCount),
                               TGridSelItem.Create(AAllLinks));

    for ANitem in AAllLinks.Links do
    begin
      if (ANitem is TLink) then
        AddLink(TLink(ANitem));
    end;

    VlTripInfo.Strings.AddPair('*** End AllLinks', DupeString('-', DupeCount),
                               TGridSelItem.Create(AAllLinks, 1, AAllLinks.SelEnd - AAllLinks.SelStart -1));
  end;

  procedure AddLocation(ALocation: TLocation; ZoomToPoint: boolean);
  var
    ANitem: TBaseItem;
    LocationValue: TGenericHeaderValue;
    LocationName, GpsCoords, RoutePreference, AdventurousLevel: string;
  begin
    LocationValue := ALocation.LocationValue;
    LocationName := ALocation.LocationTmName.AsString;
    GpsCoords := ALocation.LocationTmScPosn.MapCoords;

    if (ZoomToPoint) then
      MapRequest(GpsCoords, LocationName, RoutePointTimeOut);

    VlTripInfo.Strings.AddPair('*** Location header', LocationName,
                               TGridSelItem.Create(ALocation));

    if (ALocation.RoutePref <> TRoutePreference.rmNA) then
    begin
      RoutePreference := TTripFuncs.RoutePref2Desc(ALocation.RoutePref, ATripList.TripModel, false);
      AdventurousLevel := '';
      if (ALocation.RoutePref = TRoutePreference.rmAdventurous) then
         IntToIdent(Ord(ALocation.AdvLevel), AdventurousLevel, AdvLevelMap);
      VlTripInfo.Strings.AddPair('Route preference', Format('%s %s', [RoutePreference, AdventurousLevel]),
                                 TGridSelItem.Create(ALocation));
    end;

    VlTripInfo.Strings.AddPair('ID', string(LocationValue.Id),
                               TGridSelItem.Create(ALocation,
                                                   SizeOf(LocationValue.ID),
                                                   OffsetInRecord(LocationValue, LocationValue.ID) ));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [LocationValue.Size]),
                               TGridSelItem.Create(ALocation,
                                                   SizeOf(LocationValue.Size),
                                                   OffsetInRecord(LocationValue, LocationValue.Size) ));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [LocationValue.DataType]),
                               TGridSelItem.Create(ALocation, SizeOf(LocationValue.DataType), OffsetInRecord(LocationValue, LocationValue.DataType) ));

    VlTripInfo.Strings.AddPair('Count', Format('%d', [LocationValue.Count]),
                               TGridSelItem.Create(ALocation,
                                                   SizeOf(LocationValue.Count),
                                                   OffsetInRecord(LocationValue, LocationValue.Count) ));

    VlTripInfo.Strings.AddPair('*** End location header', DupeString('-', DupeCount),
                               TGridSelItem.Create(ALocation, 1, ALocation.SelEnd - ALocation.SelStart -1 ));

    for ANitem in ALocation.LocationItems do
    begin
      if (AnItem is TmScPosn) then
        AddScPosn(TmScPosn(ANitem))
      else if (ANitem is TBaseDataItem) then
        AddBaseData(TBaseDataItem(ANitem));
    end;

    VlTripInfo.Strings.AddPair('*** End location', DupeString('-', DupeCount),
                               TGridSelItem.Create(ALocation, 1,
                                                   SizeOf(LocationValue.Id) + SizeOf(LocationValue.Size) + LocationValue.Size -1) );
  end;

  procedure AddLocations(AmLocations: TmLocations);
  var
    ANitem: TBaseItem;
  begin
    VlTripInfo.Strings.AddPair('*** mLocations', DupeString('-', DupeCount),
                               TGridSelItem.Create(AmLocations));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [AmLocations.LenValue]),
                               TGridSelItem.Create(AmLocations,
                                                   SizeOf(AmLocations.LenValue),
                                                   AmLocations.OffsetLenValue));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [AmLocations.DataType]),
                               TGridSelItem.Create(AmLocations,
                                                   SizeOf(AmLocations.DataType),
                                                   AmLocations.OffsetDataType));

    VlTripInfo.Strings.AddPair('Count',    Format('%d', [AmLocations.LocationCount]),
                               TGridSelItem.Create(AmLocations,
                                                   SizeOf(AmLocations.LocationCount),
                                                   AmLocations.OffsetValue));

    for ANitem in AmLocations.Locations do
    begin
      if (ANitem is TLocation) then
        AddLocation(TLocation(ANitem), false);
    end;

    VlTripInfo.Strings.AddPair('*** End locations', DupeString('-', DupeCount),
                               TGridSelItem.Create(AmLocations, 1, AmLocations.SelEnd - AmLocations.SelStart -1));
  end;

  procedure AddUdbDir(AnUdbDir: TUdbDir; ZoomToPoint: boolean);
  var
    MapInfo: string;
  begin
    VlTripInfo.Strings.AddPair('*** UdbDir', DupeString('-', DupeCount), TGridSelItem.Create(AnUdbDir));
    VlTripInfo.Strings.AddPair('MapSegment + RoadId', AnUdbDir.MapSegRoadDisplay,
                              TGridSelItem.Create(AnUdbDir,
                                                  SizeOf(AnUdbDir.SubClass.MapSegment) +
                                                    SizeOf(AnUdbDir.SubClass.RoadId),
                                                  OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.MapSegment)));

    VlTripInfo.Strings.AddPair('PointType', AnUdbDir.PointType,
                              TGridSelItem.Create(AnUdbDir,
                                                  SizeOf(AnUdbDir.SubClass.PointType),
                                                  OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.PointType)));

    if (AnUdbDir.UdbDirValue.SubClass.IsKnownComprLatLon) then
      VlTripInfo.Strings.AddPair('Compressed LatLon', AnUdbDir.ComprLatLon,
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.SubClass.ComprLatLon),
                                                    OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.ComprLatLon)))
    else
    begin
      VlTripInfo.Strings.AddPair('Direction', AnUdbDir.Direction,
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.SubClass.Direction),
                                                    OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.Direction)));

      VlTripInfo.Strings.AddPair('Subclass Unknown2', Format('%s %s %s',
                                                         [IntToHex(AnUdbDir.SubClass.Unknown2[0], 2),
                                                          IntToHex(AnUdbDir.SubClass.Unknown2[1], 2),
                                                          IntToHex(Swap(AnUdbDir.SubClass.Unknown3), 4)]
                                                        ),
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.SubClass.Unknown2) + SizeOf(AnUdbDir.SubClass.Unknown3),
                                                    OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.Unknown2)));

      VlTripInfo.Strings.AddPair(Format('Subclass Distance (* %1.3f Mtr)', [SubClassDistFact]), Format('%1f',
                                                         [AnUdbDir.SubClass.Distance * SubClassDistFact]
                                                        ),
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.SubClass.Distance),
                                                    OffsetInRecord(AnUdbDir.SubClass, AnUdbDir.SubClass.Distance)));
    end;
    if (AnUdbDir.Heading <> 0) then
      VlTripInfo.Strings.AddPair('Lat, Lon', Format('%s Heading %1.1f', [AnUdbDir.MapCoords, AnUdbDir.Heading]),
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.UdbDirValue.Lat) + SizeOf(AnUdbDir.UdbDirValue.Lon),
                                                    OffsetInRecord(AnUdbDir.UdbDirValue, AnUdbDir.UdbDirValue.Lat)))
    else
      VlTripInfo.Strings.AddPair('Lat, Lon', Format('%s', [AnUdbDir.MapCoords]),
                                TGridSelItem.Create(AnUdbDir,
                                                    SizeOf(AnUdbDir.UdbDirValue.Lat) + SizeOf(AnUdbDir.UdbDirValue.Lon),
                                                    OffsetInRecord(AnUdbDir.UdbDirValue, AnUdbDir.UdbDirValue.Lat)));

    VlTripInfo.Strings.AddPair('UdbDir Magic', Format('%s',
                                                         [IntToHex(Swap32(AnUdbDir.UdbDirValue.UdbDirMagic), 8)]
                                                        ),
                              TGridSelItem.Create(AnUdbDir,
                                                  SizeOf(AnUdbDir.UdbDirValue.UdbDirMagic),
                                                  OffsetInRecord(AnUdbDir.UdbDirValue, AnUdbDir.UdbDirValue.UdbDirMagic)));

    VlTripInfo.Strings.AddPair('Time', Format('%d sec.', [AnUdbDir.UdbDirValue.Time]),
                              TGridSelItem.Create(AnUdbDir,
                                                  SizeOf(AnUdbDir.UdbDirValue.Time),
                                                  OffsetInRecord(AnUdbDir.UdbDirValue, AnUdbDir.UdbDirValue.Time)));

    VlTripInfo.Strings.AddPair('UdbDir Unknown2', Format('%d bytes', [Length(AnUdbDir.Unknown2)]),
                              TGridSelItem.Create(AnUdbDir,
                                                  Length(AnUdbDir.Unknown2),
                                                  SizeOf(AnUdbDir.UdbDirValue)));

    VlTripInfo.Strings.AddPair('Address', AnUdbDir.DisplayName,
                              TGridSelItem.Create(AnUdbDir,
                                                  AnUdbDir.DisplayLength, SizeOf(AnUdbDir.UdbDirValue) + Length(AnUdbDir.Unknown2)));

    VlTripInfo.Strings.AddPair('*** End UdbDir', DupeString('-', DupeCount),
                              TGridSelItem.Create(AnUdbDir, 1, SizeOf(AnUdbDir.UdbDirValue) + Length(AnUdbDir.Unknown2) +
                                                               AnUdbDir.NameLength -1));
    if (ZoomToPoint) then
    begin
      if (AnUdbDir.UdbDirValue.SubClass.IsKnownComprLatLon) then
        MapInfo := AnUdbDir.PointType
      else
        MapInfo := AnUdbDir.Direction;
      MapRequest(AnUdbDir.MapCoords,
                 Format('%s<br>%s', [AnUdbDir.DisplayName, MapInfo]), RoutePointTimeOut);
    end;
  end;


  procedure AddUdbHandle(AnUdbhandle: TmUdbDataHndl; ShowBounds: boolean);
  var
    ANitem: TBaseItem;
    Unknown3Offset, OffSetPref, LUnknown2: integer;
    BoundsDesc, BoundsCall: string;
  begin
    OffSetPref := - SizeOf(AnUdbhandle.HeaderValue);
    VlTripInfo.Strings.AddPair('*** UdbHandle header', DupeString('-', DupeCount),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.HeaderValue),
                                                   OffSetPref));

    VlTripInfo.Strings.AddPair('ID', Format('0x%s', [IntToHex(integer(AnUdbhandle.HeaderValue.ID))]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.HeaderValue.ID),
                                                   OffSetPref));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [AnUdbhandle.HeaderValue.Size]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.HeaderValue.Size),
                                                   OffSetPref + OffsetInRecord(AnUdbhandle.HeaderValue, AnUdbhandle.HeaderValue.Size) ));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [AnUdbhandle.HeaderValue.DataType]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.HeaderValue.DataType),
                                                   OffSetPref + OffsetInRecord(AnUdbhandle.HeaderValue, AnUdbhandle.HeaderValue.DataType) ));

    VlTripInfo.Strings.AddPair('Count', Format('%d', [AnUdbhandle.HeaderValue.Count]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.HeaderValue.Count),
                                                   OffSetPref + OffsetInRecord(AnUdbhandle.HeaderValue, AnUdbhandle.HeaderValue.Count) ));

    VlTripInfo.Strings.AddPair('*** End UdbHandle header', DupeString('-', DupeCount),
                                 TGridSelItem.Create(AnUdbhandle, 1, -1));


    VlTripInfo.Strings.AddPair('*** UdbHandle', DupeString('-', DupeCount),
                               TGridSelItem.Create(AnUdbhandle));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [AnUdbhandle.LenValue]),
                               TGridSelItem.Create(AnUdbhandle,
                                                    SizeOf(AnUdbhandle.LenValue),
                                                    AnUdbhandle.OffsetLenValue));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [AnUdbhandle.DataType]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.DataType),
                                                   AnUdbhandle.OffsetDataType));

    VlTripInfo.Strings.AddPair('UdbHandleSize', Format('%d', [AnUdbhandle.UdbHandleValue.UdbHandleSize]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.UdbHandleValue.UdbHandleSize),
                                                   AnUdbhandle.OffsetValue));

    VlTripInfo.Strings.AddPair('Calculation status', Format('0x%s',
                                                       [IntToHex(AnUdbhandle.UdbHandleValue.CalcStatus, 8)]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.UdbHandleValue.CalcStatus),
                                                   AnUdbhandle.OffsetValue + OffsetInRecord(AnUdbhandle.UdbHandleValue, AnUdbhandle.UdbHandleValue.CalcStatus) ));

    LUnknown2 := Length(AnUdbhandle.UdbHandleValue.Unknown2);
    VlTripInfo.Strings.AddPair('Unknown2', Format('%d bytes', [LUnknown2]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   LUnknown2,
                                                   AnUdbhandle.OffsetValue + OffsetInRecord(AnUdbhandle.UdbHandleValue, AnUdbhandle.UdbHandleValue.Unknown2) ));

    LUnknown2 := LUnknown2 - SizeOf(AnUdbhandle.UdbHandleValue.Unknown2);
    VlTripInfo.Strings.AddPair('UdbDir count', Format('%d', [AnUdbhandle.UdbHandleValue.UDbDirCount]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.UdbHandleValue.UDbDirCount),
                                                   AnUdbhandle.OffsetValue + LUnknown2 + OffsetInRecord(AnUdbhandle.UdbHandleValue, AnUdbhandle.UdbHandleValue.UDbDirCount) ));

    VlTripInfo.Strings.AddPair('Shaping point count', Format('%d', [AnUdbhandle.UdbHandleValue.ShapingCount]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(AnUdbhandle.UdbHandleValue.ShapingCount),
                                                    AnUdbhandle.OffsetValue + LUnknown2 + OffsetInRecord(AnUdbhandle.UdbHandleValue, AnUdbhandle.UdbHandleValue.ShapingCount) ));

    Unknown3Offset := AnUdbhandle.OffsetValue + LUnknown2 + OffsetInRecord(AnUdbhandle.UdbHandleValue, AnUdbhandle.UdbHandleValue.Unknown3);
    VlTripInfo.Strings.AddPair('Unknown3', Format('%d bytes', [Length(AnUdbhandle.UdbHandleValue.Unknown3)]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   Length(AnUdbhandle.UdbHandleValue.Unknown3),
                                                   Unknown3Offset));

    VlTripInfo.Strings.AddPair('Unknown3 Bounds', Format('%s', [AnUdbhandle.GetBounds]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(Cardinal) * 4,
                                                   Unknown3Offset + AnUdbhandle.BoundsOffset[0]));

    VlTripInfo.Strings.AddPair('Unknown3 Distance', Format('%d (meters)', [AnUdbhandle.UdbHandleValue.GetUnknown3(AnUdbhandle.DistOffset)]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(Cardinal),
                                                   Unknown3Offset + AnUdbhandle.DistOffset));

    VlTripInfo.Strings.AddPair('Unknown3 Time', Format('%d (seconds)', [AnUdbhandle.UdbHandleValue.GetUnknown3(AnUdbhandle.TimeOffset)]),
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(Cardinal),
                                                   Unknown3Offset + AnUdbhandle.TimeOffset));

    VlTripInfo.Strings.AddPair('Unknown3 Route Preference', AnUdbhandle.RoutePref,
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(byte),
                                                   Unknown3Offset + AnUdbhandle.RoutePrefOffset));

    VlTripInfo.Strings.AddPair('Unknown3 9 Floats', AnUdbhandle.NineFloats,
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(Single) * 9,
                                                   Unknown3Offset + AnUdbhandle.FloatOffset));

    VlTripInfo.Strings.AddPair('Unknown3 TransportMode', AnUdbhandle.TransportMode,
                               TGridSelItem.Create(AnUdbhandle,
                                                   SizeOf(Byte),
                                                   Unknown3Offset + AnUdbhandle.TransportModeOffset));

    if (AnUdbhandle.MagicOffset <> 0) then
    begin
      VlTripInfo.Strings.AddPair('Unknown3 Magic', Format('0x%s', [IntToHex(Swap32(AnUdbhandle.UdbHandleValue.GetUnknown3(AnUdbhandle.MagicOffset)), 8)]),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     SizeOf(Cardinal),
                                                     Unknown3Offset + AnUdbhandle.MagicOffset));

      VlTripInfo.Strings.AddPair('Unknown3 Avoidances', Format('%s', [AnUdbhandle.UdbHandleValue.GetAvoidances(AnUdbhandle.AvoidancesOffset)]),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     SizeOf(Byte),
                                                     Unknown3Offset + AnUdbhandle.AvoidancesOffset));
    end;

    if (AnUdbhandle.AdvLevelV6Offset <> 0) then
      VlTripInfo.Strings.AddPair('Unknown3 Adventurous Levels',
                                 Format('Curves: %d, Hills: %d, Highways: %d',
                                        [AnUdbhandle.AdvLevelV6.Curves,
                                         AnUdbhandle.AdvLevelV6.Hills,
                                         AnUdbhandle.AdvLevelV6.Highways]),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     SizeOf(AnUdbhandle.AdvLevelV6),
                                                     Unknown3Offset + AnUdbhandle.AdvLevelV6Offset));
    if (AnUdbhandle.TimeStampOffset <> 0) then
      VlTripInfo.Strings.AddPair('Unknown3 TimeStamp',
                                 Format('%s', [TUnixDateConv.CardinalAsDateTimeString(
                                                 AnUdbhandle.UdbHandleValue.GetUnknown3(AnUdbhandle.TimeStampOffset))]
                                                                                     ),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     SizeOf(Cardinal),
                                                     Unknown3Offset + AnUdbhandle.TimeStampOffset));

    if (AnUdbhandle.AdvLevelV7Offset <> 0) then
      VlTripInfo.Strings.AddPair('Unknown3 Adventurous Level',
                                 Format('%d',
                                        [AnUdbhandle.AdvLevelV7]),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     SizeOf(AnUdbhandle.AdvLevelV7),
                                                     Unknown3Offset + AnUdbhandle.AdvLevelV7Offset));


    if (AnUdbhandle.ShapeOffset <> 0) then
      VlTripInfo.Strings.AddPair('Unknown3 Shape bitmap', AnUdbhandle.UdbHandleValue.GetShapeBitmap(AnUdbhandle.ShapeOffset),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     AnUdbhandle.UdbHandleValue.GetShapeBitmapLen(AnUdbhandle.ShapeOffset),
                                                     Unknown3Offset + AnUdbhandle.ShapeOffset));
    for ANitem in AnUdbhandle.Items do
    begin
      if (ANitem is TUdbDir) then
        AddUdbDir(TUdbDir(ANitem), false);
    end;

    if (Length(AnUdbhandle.Trailer) > 0) then
      VlTripInfo.Strings.AddPair('Trailer', Format('%d bytes', [Length(AnUdbhandle.Trailer)]),
                                 TGridSelItem.Create(AnUdbhandle,
                                                     Length(AnUdbhandle.Trailer),
                                                     AnUdbhandle.SelEnd - AnUdbhandle.SelStart - Cardinal(Length(AnUdbhandle.Trailer))));

    VlTripInfo.Strings.AddPair('*** End UdbHandle', DupeString('-', DupeCount),
                               TGridSelItem.Create(AnUdbhandle, 1, AnUdbhandle.SelEnd - AnUdbhandle.SelStart -1));
    if (ShowBounds) and
       (AnUdbhandle.HasBounds) then
    begin
      BoundsDesc := ATripList.TripName;
      BoundsCall := 'ShowBounds("Bounds';
      if (ChkZoomToPoint.Checked = false) then
        BoundsCall := Format('%s %s")', [BoundsCall, BoundsDesc])
      else
        BoundsCall := Format('%s %s", %s, %s)', [BoundsCall, BoundsDesc, AnUdbhandle.BoundsTL, AnUdbhandle.BoundsBR]);
      EdgeBrowser1.ExecuteScript(BoundsCall);
      if (AnUdbhandle.Items.Count > 0) then
        BoundsDesc := AnUdbhandle.Items[0].DisplayName;
      MapRequest(AnUdbhandle.BoundsTL, BoundsDesc, RoutePointTimeOut, TPositionMap.pmNone); // Dont move map
    end;
  end;

  procedure AddAllRoutes(AmAllRoutes: TmAllRoutes);
  var
    ANitem: TBaseItem;
  begin
    VlTripInfo.Strings.AddPair('*** AllRoutes', DupeString('-', DupeCount),
                               TGridSelItem.Create(AmAllRoutes));

    VlTripInfo.Strings.AddPair('Size', Format('%d', [AmAllRoutes.LenValue]),
                               TGridSelItem.Create(AmAllRoutes,
                                                   SizeOf(AmAllRoutes.LenValue),
                                                   AmAllRoutes.OffsetLenValue ));

    VlTripInfo.Strings.AddPair('DataType', Format('%d', [AmAllRoutes.DataType]),
                               TGridSelItem.Create(AmAllRoutes,
                                                   SizeOf(AmAllRoutes.DataType),
                                                   AmAllRoutes.OffsetDataType ));

    VlTripInfo.Strings.AddPair('UdbHandleCount', Format('%d', [AmAllRoutes.AllRoutesValue.UdbHandleCount]),
                               TGridSelItem.Create(AmAllRoutes,
                                                   SizeOf(AmAllRoutes.AllRoutesValue.UdbHandleCount),
                                                   AmAllRoutes.OffsetValue ));

    for ANitem in AmAllRoutes.Items do
    begin
      if (ANitem is TmUdbDataHndl) then
        AddUdbHandle(TmUdbDataHndl(ANitem), false);
    end;

    VlTripInfo.Strings.AddPair('*** End AllRoutes', DupeString('-', DupeCount),
                               TGridSelItem.Create(AmAllRoutes,
                                                   1,
                                                   AmAllRoutes.SelEnd - AmAllRoutes.SelStart -1));
  end;

  procedure AddHeader(AHeader: Theader);
  var
    HeaderValue: TGenericHeaderValue;
  begin
    HeaderValue := AHeader.HeaderValue;
    VlTripInfo.Strings.AddPair('*** Trip header', DupeString('-', DupeCount),
                               TGridSelItem.Create(AHeader, SizeOf(HeaderValue)));
    VlTripInfo.Strings.AddPair('ID', string(HeaderValue.ID),
                               TGridSelItem.Create(AHeader, SizeOf(HeaderValue.ID)));
    VlTripInfo.Strings.AddPair('Size',          Format('%d', [HeaderValue.Size]),
                               TGridSelItem.Create(AHeader,
                                                   SizeOf(HeaderValue.Size),
                                                   OffsetInRecord(HeaderValue, HeaderValue.Size) ));
    VlTripInfo.Strings.AddPair('Datatype',      Format('%d', [HeaderValue.DataType]),
                               TGridSelItem.Create(AHeader,
                                                   SizeOf(HeaderValue.DataType),
                                                   OffsetInRecord(HeaderValue, HeaderValue.DataType) ));
    VlTripInfo.Strings.AddPair('Count',         Format('%d', [HeaderValue.Count]),
                               TGridSelItem.Create(AHeader,
                                                   SizeOf(HeaderValue.Count),
                                                   OffsetInRecord(HeaderValue, HeaderValue.Count) ));
    VlTripInfo.Strings.AddPair('*** End Trip header', DupeString('-', DupeCount),
                               TGridSelItem.Create(AHeader,
                                                   1,
                                                   AHeader.SelStart + SizeOf(HeaderValue) -1 ));
  end;

  procedure AddTrip(ATrip: TTripList);
  var
    ANitem: TBaseItem;
  begin
    AddHeader(ATrip.Header);

    for ANitem in ATrip.ItemList do
    begin
      if (ANitem is TmAllLinks) then
      begin
        AddAllLinks(TmAllLinks(ANitem));
        continue;
      end;

      if (ANitem is TmAllRoutes) then
      begin
        AddAllRoutes(TmAllRoutes(ANitem));
        continue;
      end;

      if (ANitem is TmUdbDataHndl) then
      begin
        AddUdbHandle(TmUdbDataHndl(ANitem), false);
        continue;
      end;

      if (ANitem is TUdbDir) then
      begin
        AddUdbDir(TUdbDir(ANitem), false);
        continue;
      end;

      if (ANitem is TmLocations) then
      begin
        AddLocations(TmLocations(ANitem));
        continue;
      end;

      if (ANitem is TLocation) then
      begin
        AddLocation(TLocation(ANitem), false);
        continue;
      end;

      if (ANitem is TBaseRoutePreferences) then
      begin
        AddRoutePreferences(TBaseRoutePreferences(ANitem));
        continue;
      end;

      if (ANitem is TBaseDataItem) then
      begin
        AddBaseData(TBaseDataItem(ANitem));
        continue;
      end;

    end;
  end;

  procedure AddGPXWayPoint(AGPXWayPoint: TGPXWayPoint; ZoomRequest: boolean);

    procedure AddItem(ARecType: integer; AKey, AValue: string);
    begin
      if (AGPXWayPoint.SelLength[ARecType] <> 0) then
        VlTripInfo.Strings.AddPair(AKey, AValue,
          TGridSelItem.Create(AGPXWayPoint.SelLength[ARecType], AGPXWayPoint.SelStart[ARecType]));
    end;

  begin
    AddItem(2, 'Name', string(AGPXWayPoint.Name));
    AddItem(2, 'Lat, Lon', Format('%s, %s', [AGPXWayPoint.Lat, AGPXWayPoint.Lon]));
    AddItem(2, 'PoiGroup', string(AGPXWayPoint.PoiGroup));

    AddItem(6, 'Category', string(AGPXWayPoint.Category));

    AddItem(4, 'Symbol (Temp path)', string(Format('%d_%d.png', [AGPXWayPoint.PoiId, AGPXWayPoint.BitmapId])));

    if (AGPXWayPoint.Speed <> 0) then
      AddItem(3, 'Speed', Format('%d Km', [AGPXWayPoint.Speed]));
    if (AGPXWayPoint.Proximity <> 0) then
      AddItem(3, 'Proximity', Format('%d Mtr.', [AGPXWayPoint.Proximity]));
    AddItem(3, 'Alert type', Format('%d (0=360%s,1=Along road,2=Tour guide)', [AGPXWayPoint.AlertType, #$00b0]));
    case (AGPXWayPoint.AudioAlert) of
      $10: AddItem(3, 'Sound Nbr', Format('%d (0=Beep, 1=Tone,2=3x Beep,3=Silence,4=Plung,5=Double Plung)', [AGPXWayPoint.SoundNbr]));
      $20: AddItem(3, 'Custom Media', Format('%d', [AGPXWayPoint.SoundNbr]));
    end;
    AddItem(10, 'Comment', ReplaceAll(string(AGPXWayPoint.Comment), [#10, #13], ['_','']));

    if (AGPXWayPoint.Phone <> '') then
      AddItem(12, 'Phone', string(AGPXWayPoint.Phone));
    if (AGPXWayPoint.Email <> '') then
      AddItem(12, 'Email', string(AGPXWayPoint.Email));

    if (AGPXWayPoint.Country <> '') then
      AddItem(11, 'Country', string(AGPXWayPoint.Country));
    if (AGPXWayPoint.State <> '') then
      AddItem(11, 'State', string(AGPXWayPoint.State));
    if (AGPXWayPoint.PostalCode <> '') then
      AddItem(11, 'PostalCode', string(AGPXWayPoint.PostalCode));
    if (AGPXWayPoint.City <> '') then
      AddItem(11, 'City', string(AGPXWayPoint.City));
    if (AGPXWayPoint.Street <> '') or
       (AGPXWayPoint.HouseNbr <> '') then
      AddItem(11, 'Street', string(Format('%s %s', [AGPXWayPoint.Street, AGPXWayPoint.HouseNbr])));

    AddItem(13, 'Image', Format('Count: %d', [AGPXWayPoint.ImageCnt]));

    AddItem(14, 'Description', string(AGPXWayPoint.Description));

    AddItem(5, 'Bitmap', string(AGPXWayPoint.Name));

    AddItem(7, 'Category', string(AGPXWayPoint.Name));

    AddItem(18, 'Media', string(AGPXWayPoint.Name));

    if (ZoomRequest) then
      MapRequest(Format('%s, %s',[AGPXWayPoint.Lat, AGPXWayPoint.Lon]),
                 Format('%s', [AGPXWayPoint.Name]), RoutePointTimeOut);

  end;

  procedure AddPOIList(APOIList: TPOIList);
  var
    AGPXWayPoint: TGPXWayPoint;
  begin
    for AGPXWayPoint in APOIList do
    begin
      VlTripInfo.Strings.AddPair(Format('*** POI %s', [AGPXWayPoint.Name]), DupeString('-', DupeCount),
        TGridSelItem.Create(AGPXWayPoint.SelLength[0], AGPXWayPoint.SelStart[0]));
      AddGPXWayPoint(AGPXWayPoint, false);
    end;
  end;

  procedure AddPOIGroupData(APOIGroupData: TPOIGroupData);
  begin
    VlTripInfo.Strings.AddPair(Format('*** POI Group %s', [APOIGroupData.Name]), DupeString('-', DupeCount),
      TGridSelItem.Create(APOIGroupData.SelLength, APOIGroupData.SelStart));
    VlTripInfo.Strings.AddPair('*** Area''s', DupeString('-', DupeCount),
      TGridSelItem.Create(APOIGroupData.SelLengthArea, APOIGroupData.SelStartArea));
    AddPOIList(APOIGroupData);
  end;

  procedure AddPOIGroupList(APOIGroupList: TPOIGroupList);
  var
    APOIGroupData: TPOIGroupData;
  begin
    VlTripInfo.Strings.AddPair('*** Begin POI File', DupeString('-', DupeCount),
      TGridSelItem.Create);

    for APOIGroupData in APOIGroupList do
      AddPOIGroupData(APOIGroupData);
  end;

  procedure AddStringList(AStringList: TStringList);
  var
    ALine: string;
  begin
    VlTripInfo.Strings.AddPair('*** Begin FIT', DupeString('-', DupeCount));
    for ALine in AStringList do
    begin
      VlTripInfo.Strings.Add(ALine)
    end;
  end;

  procedure AddExplore(AnExplore: TExpl_Object);
  var
    AField: TField;
    AStringList: TStringList;
    CollectionKey: string;
  begin
    AStringList := TStringList.Create;
    try
      if (AnExplore.Expl_RecNo < 0) then
        exit;
      CdsExploreDb.RecNo := AnExplore.Expl_RecNo;
      CdsCollectionTab.Filter := Format('item_id = ''%s''', [CdsExploreDb.FieldByName('id').AsString]);
      CdsCollectionTab.Filtered := true;
      CollectionKey := 'COLLECTION(S)';
      if (CdsCollectionTab.Bof) and
         (CdsCollectionTab.Eof) then
        VlTripInfo.Strings.AddPair(CollectionKey, Expl_Unorganised)
      else
      begin
        while not CdsCollectionTab.Eof do
        begin
          VlTripInfo.Strings.AddPair(CollectionKey, CdsCollectionTab.FieldByName('collection').AsString);
          CollectionKey := '';
          CdsCollectionTab.Next;
        end;
      end;
      VlTripInfo.Strings.Add('-');
      for AField in CdsExploreDb.Fields do
      begin
        if (AField.FieldNo in Expl_Hide_Item_Fields) then
          continue;

        if (SameText(AField.FieldName, 'TRACK_POINTS')) then
          VlTripInfo.Strings.AddPair(AField.FieldName, 'Binary')
        else if (SameText(AField.FieldName, 'METADATA')) or
                (SameText(AField.FieldName, 'ROUTE_POINTS')) then
        begin
          VlTripInfo.Strings.AddPair(AField.FieldName, 'JSON');
          Expl_ParseJson(AField.AsString, AStringList);
          VlTripInfo.Strings.AddStrings(AStringList);
        end
        else
          VlTripInfo.Strings.AddPair(AField.FieldName, AField.DisplayText);
      end;
    finally
      AStringList.Free;
    end;

    LoadExploreOnMap(AnExplore, CurrentMapItem);

    if (TsSQlite.TabVisible) and
       (CmbSQliteTabs.Text = 'items') and
       (CdsDeviceDb.FindField('id') <> nil) then
      CdsDeviceDb.Locate('id', AnExplore.Expl_Item_Id, []);
  end;

begin
  VlTripInfo.Strings.BeginUpdate;
  ClearTripInfo;
  VlTripInfo.Tag := 1;
  try
// Trip Data
    if (TObject(Node.Data) is TTripList) then
      AddTrip(TTripList(Node.Data))

    else if (TObject(Node.Data) is TmAllRoutes) then
      AddAllRoutes(TmAllRoutes(Node.Data))

    else if (TObject(Node.Data) is TmUdbDataHndl) then
      AddUdbHandle(TmUdbDataHndl(Node.Data), true)

    else if (TObject(Node.Data) is TUdbDir) then
      AddUdbDir(TUdbDir(Node.Data), true)

    else if (TObject(Node.Data) is TmAllLinks) then
      AddAllLinks(TmAllLinks(Node.Data))

    else if (TObject(Node.Data) is TLink) then
      AddLink(TLink(Node.Data))

    else if (TObject(Node.Data) is TmLocations) then
      AddLocations(TmLocations(Node.Data))

    else if (TObject(Node.Data) is TLocation) then
      AddLocation(TLocation(Node.Data), true)

    else if (TObject(Node.Data) is TBaseRoutePreferences) then
      AddRoutePreferences(TBaseRoutePreferences(Node.Data))

    else if (TObject(Node.Data) is TmTrackToRouteInfoMap) then
      AddTrackToRouteInfoMap(TmTrackToRouteInfoMap(Node.Data))

    else if (TObject(Node.Data) is TBaseDataItem) then
      AddBaseData(TBaseDataItem(Node.Data))

    else if (TObject(Node.Data) is THeader) then
      AddHeader(THeader(Node.Data))
// GPI data
    else if (TObject(Node.Data) is TPOIGroupList) then
      AddPOIGroupList(TPOIGroupList(Node.Data))
    else if (TObject(Node.Data) is TPOIGroupData) then
      AddPOIGroupData(TPOIGroupData(Node.Data))
    else if (TObject(Node.Data) is TPOIList) then
      AddPOIList(TPOIList(Node.Data))
    else if (TObject(Node.Data) is TGPXWayPoint) then
      AddGPXWayPoint(TGPXWayPoint(Node.Data), true)
// Fit Info. Only shown as raw data
    else if (TObject(Node.Data) is TStringList) then
      AddStringList(TStringList(Node.Data))
// Explore info.
    else if (TObject(Node.Data) is TExpl_Object) then
      AddExplore(TExpl_Object(Node.Data));

// Set Editmode of VlTripInfo
    for Index := 0 to VlTripInfo.Strings.Count -1 do
    begin

      AnItem := TGridSelItem.BaseDataItem(VlTripInfo, Index);
      if (AnItem = nil) then
      begin
        if (VlTripInfo.Cells[0, Index +1] = 'METADATA') or
           (VlTripInfo.Cells[0, Index +1] = 'ROUTE_POINTS') then
        begin
          VlTripInfo.ItemProps[Index].EditStyle := esEllipsis;
          continue;
        end;
        VlTripInfo.ItemProps[Index].ReadOnly := true;
        continue;
      end;

      case AnItem.ItemEditMode of
        TItemEditMode.emNone:
          VlTripInfo.ItemProps[Index].ReadOnly := true;
        TItemEditMode.emEdit: // Default
          VlTripInfo.ItemProps[Index].EditStyle := TEditStyle.esSimple;
        TItemEditMode.emButton:
          VlTripInfo.ItemProps[Index].EditStyle := TEditStyle.esEllipsis;
        TItemEditMode.emPickList:
          begin
            VlTripInfo.ItemProps[Index].ReadOnly := true;
            VlTripInfo.ItemProps[Index].EditStyle := TEditStyle.esPickList;
            VlTripInfo.ItemProps[Index].PickList.Text := AnItem.PickList;
          end;
      end;
    end;

  finally
    VlTripInfo.Strings.EndUpdate;
    VlTripInfo.Tag := 0;
  end;
  if (TObject(Node.Data) is TBaseItem) then
    SyncHexEdit(TBaseItem(Node.Data))
  else if (TObject(Node.Data) is TPOIGroupData) then
    SyncHexEdit(TPOIGroupData(Node.Data))
  else if (TObject(Node.Data) is TGPXWayPoint) then
    SyncHexEdit(TGPXWayPoint(Node.Data))
  else
    ClearSelHexEdit;
end;

procedure TFrmTripManager.TvTripCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState;
  var DefaultDraw: Boolean);
begin
  if (Node.Data <> nil) and
     (TObject(Node.Data) is TUdbDir) then
  begin
    if (TUdbDir(Node.Data).IsTurn) then
      Sender.Canvas.Font.Style := Sender.Canvas.Font.Style + [fsBold];
    case TUdbDir(Node.Data).Status of
      TUdbDirStatus.udsRoutePointNOK:
        Sender.Canvas.Brush.Color := clWebAqua;
      TUdbDirStatus.udsRoadNOK,
      TUdbDirStatus.udsUTurn:
        Sender.Canvas.Brush.Color := clWebRed;
      TUdbDirStatus.UdsRoadOKCoordsNOK,
      TUdbDirStatus.udsSharpTurn:
        Sender.Canvas.Brush.Color := clWebOrange;
      TUdbDirStatus.udsCoordsNOK:
        Sender.Canvas.Brush.Color := clWebYellow;
    end;
  end;
  if (Node.Data <> nil) and
     (TObject(Node.Data) is TExpl_Object) and
     (TExpl_Object(Node.Data).Expl_Item_Id < 0) then
    Sender.Canvas.Font.Style := Sender.Canvas.Font.Style + [fsBold];
end;

procedure TFrmTripManager.ValueListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = Ord('C')) and
     (ssCtrl in Shift) then
    with TValueListEditor(Sender) do
      Clipboard.AsText := Cells[Col, Row];
end;

procedure TFrmTripManager.VlTripInfoBeforeDrawCell(Sender: TObject; ACol, ARow: LongInt; Rect: TRect; State: TGridDrawState);
var
  AGridSelItem: TGridSelItem;
begin
  AGridSelItem := TGridSelItem.GridSelItem(VlTripInfo, ARow -1);
  if (AGridSelItem = nil) or
     not (AGridSelItem.BaseItem is TUdbDir) then
    exit;
  if (ACol = 0) then
  begin
    case TUdbDir(AGridSelItem.BaseItem).Status of
      TUdbDirStatus.udsRoutePointNOK:
        VlTripInfo.Canvas.Brush.Color := clWebAqua;
      TUdbDirStatus.udsRoadNOK:
        VlTripInfo.Canvas.Brush.Color := clWebRed;
      TUdbDirStatus.UdsRoadOKCoordsNOK:
        VlTripInfo.Canvas.Brush.Color := clWebOrange;
      TUdbDirStatus.udsCoordsNOK:
        VlTripInfo.Canvas.Brush.Color := clWebYellow;
    end;
  end;
end;

procedure TFrmTripManager.VlTripInfoEditButtonClick(Sender: TObject);
var
  ABaseDataItem: TBaseDataItem;
  ADateTime: TDateTime;
  Rc: integer;
begin
  ABaseDataItem := TGridSelItem.BaseDataItem(VlTripInfo, VlTripInfo.Row -1);
  if not Assigned(ABaseDataItem) then
    exit;

  if (ABaseDataItem is TmRoutePreferences) or
     (ABaseDataItem is TBaseAdvRoutePreferences) or
     (ABaseDataItem is TmRoutePreferencesAdventurousMode) then
  begin
    FrmEditRoutePref.CurTripList := ATripList;
    if (FrmEditRoutePref.ShowModal = IDOK) and
       (FrmEditRoutePref.PrefsModified) then
    begin
      BtnSaveTripValues.Enabled := true;
      TvTripChange(TvTrip, TvTrip.Selected);
    end;
  end
  else if (ABaseDataItem is TmScPosn) then
    ShowMessage('Position Map and click on ''Apply Coordinates''.' + #10 +
                'Tip: Use Ctrl + Click on Map to get precise coordinates')
  else if (ABaseDataItem is TUnixDate) then
  begin
    ADateTime := TUnixDateConv.CardinalAsDateTime(TUnixDate(ABaseDataItem).AsUnixDateTime);
    with TFrmDateDialog.Create(nil) do
    begin
      DtPicker.DateTime := ADateTime;
      Rc := ShowModal;
      ADateTime := DtPicker.DateTime;
      Free;
    end;
    if Rc = ID_OK then
    begin
      TUnixDate(ABaseDataItem).AsUnixDateTime := TUnixDateConv.DateTimeAsCardinal(ADateTime);
      BtnSaveTripValues.Enabled := true;
      TvTripChange(TvTrip, TvTrip.Selected);
    end;
  end;
end;

procedure TFrmTripManager.HexEditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (ssCtrl in Shift) then
  begin
    case Chr(Key) of
      'C': begin
             if (ssShift in Shift) then
               Clipboard.AsText := String(HexEdit.SelectionAsText)
             else
               Clipboard.AsText := String(HexEdit.SelectionAsHex);
           end;
      'Z': HexEdit.Undo;
      'Y': HexEdit.Redo;
    end;
  end;
end;

procedure TFrmTripManager.HexEditKeyPress(Sender: TObject; var Key: Char);
begin
  BtnSaveTripGpiFile.Enabled := true;
end;

procedure TFrmTripManager.VlTripInfoSelectionMoved(Sender: TObject);
var
  AGridSel: TGridSelItem;
  AVle: TValueListEditor;
begin
  AVle := TValueListEditor(Sender);
  AGridSel := TGridSelItem.GridSelItem(AVle, AVle.Row -1);
  if not Assigned(AGridSel) then
    exit;

  SyncHexEdit(AGridSel);

  if (AGridSel.BaseItem is TmTrackToRouteInfoMap) and
     (Sametext(AVle.Cells[0, AVle.Row], 'trkpt')) then
    MapRequest(AVle.Cells[1, AVle.Row], Format('%s %s', [AVle.Cells[0, AVle.Row], AVle.Cells[1, AVle.Row]]),
               RoutePointTimeOut);
end;

procedure TFrmTripManager.VlTripInfoStringsChange(Sender: TObject);
var
  ANItem: TBaseDataItem;
  StringRow: integer;
begin
  if VlTripInfo.Tag <> 0 then
    exit;

  StringRow := VlTripInfo.Row -1;
  ANItem := TGridSelItem.BaseDataItem(VlTripInfo, StringRow);
  if (Assigned(ANItem)) and
     (ANItem.AsString <> VlTripInfo.Strings.ValueFromIndex[StringRow]) then
  begin
    ANItem.AsString := VlTripInfo.Strings.ValueFromIndex[StringRow];
    BtnSaveTripValues.Enabled := true;
  end;
end;

function TFrmTripManager.CopyFileToTmp(const AListItem: TListItem): string;
begin
  result := '';
  CheckDevice;
  result := TGarminMTP_Device(CurrentDevice).CopyFileToTmp(AListItem);
end;

procedure TFrmTripManager.DeviceMenuPopup(Sender: TObject);
var
  AMenuItem: TMenuItem;
  ExploreEnabled: boolean;
begin
  ExploreEnabled := GetRegistry(Reg_EnableExploreFuncs, true);
  for AMenuItem in TPopupMenu(Sender).Items do
  begin
    AMenuItem.Enabled := ((AMenuItem.GroupIndex = 1) and (AMenuItem.Enabled)) or
                         ((AMenuItem.GroupIndex = 2) and DeviceFile and (BgDevice.ItemIndex = 0)) or
                         ((AMenuItem.GroupIndex = 3) and
                          (ExploreEnabled) and
                          (BgDevice.ItemIndex = 0) and
                          (FileExists(GetDeviceTmp + ExploreDb)));
  end;
end;

procedure TFrmTripManager.DeleteObjects(const AllowRecurse: boolean);
const
  ObjectName: array[boolean] of string = ('Files', 'Folders + Sub folders');
var
  ANitem: TlistItem;
  ABase_Data: TBase_Data;
  SelCount: integer;
  UnSafeExt: boolean;
  UnlockFiles: boolean;
  CrWait, CrNormal: HCURSOR;
begin
  UnSafeExt := false;
  UnlockFiles := false;

  // Count Selected Files, or Directories
  SelCount := 0;
  for ANitem in LstFiles.Items do
  begin
    if not (ANitem.Selected) then
      continue;
    // Check file, or dir
    ABase_Data := TBase_Data(ANitem.Data);
    if (ABase_Data.IsFolder <> AllowRecurse) then
      continue;

    // Extension check only for file
    if (AllowRecurse = false) then
    begin
      UnSafeExt := not ( (ContainsText(ANitem.SubItems[2], GpxExtension)) or
                         (ContainsText(ANitem.SubItems[2], TripExtension)) or
                         (ContainsText(ANitem.SubItems[2], GPIExtension)) or
                         (ContainsText(ANitem.SubItems[2], FITExtension))
                       );
      UnlockFiles := UnlockFiles or
                     (CurrentDevice.FileId[FSavedFolderId, ChangeFileExt(ANitem.Caption, UnlExtension)] <> '');
    end;
    Inc(SelCount);
  end;

  if (SelCount = 0) then
  begin
    MessageDlg(Format('No %s are selected to delete from %s.', [ObjectName[AllowRecurse],
                                                                CurrentDevice.DisplayedDevice]),
                 TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK], 0);
    exit;
  end;

  // Extension check only for file
  if (AllowRecurse = false) then
  begin
    if UnlockFiles and (MessageDlg('Selected files have unlock files and are unsafe to delete. Continue?',
                   TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbCancel], 0) <> ID_OK) then
      exit;

    if UnSafeExt and (MessageDlg('Selected files have extensions that are unsafe to delete. Continue?',
                   TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbCancel], 0) <> ID_OK) then
      exit;
  end;

  // Prompt for verification
  if (MessageDlg(Format('%d %s will be deleted from %s.', [SelCount,
                                                           ObjectName[AllowRecurse],
                                                           CurrentDevice.DisplayedDevice]),
                 TMsgDlgType.mtConfirmation, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbCancel], 0) <> ID_OK) then
    exit;

  if (AllowRecurse) then
  begin
    if (MessageDlg('This will allow you to delete files that have unsafe extensions to delete. Continue?',
                   TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbCancel], 0) <> ID_OK) then
      exit;
  end;

  // Do the work
  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    for ANitem in LstFiles.Items do
    begin
      if not (ANitem.Selected) then
        continue;
      ABase_Data := TBase_Data(ANitem.Data);
      if (ABase_Data.IsFolder <> AllowRecurse) then
        continue;
      if not CurrentDevice.DelFile(ABase_Data.ObjectId, AllowRecurse) then
        raise Exception.Create(Format(MTP_ERR_Could_Not_RMObject, [ObjectName[AllowRecurse],
                                                                   ANitem.Caption,
                                                                   CurrentDevice.DisplayedDevice]));
    end;
     PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.DeleteRoutePointClick(Sender: TObject);
begin
  FrmTripEditor.TbDeletePointClick(nil);
end;

procedure TFrmTripManager.DeleteFilesClick(Sender: TObject);
begin
  DeleteObjects(false);
end;

procedure TFrmTripManager.DbgDeviceDbColEnter(Sender: TObject);
begin
  CdsDeviceDbAfterScroll(CdsDeviceDb);
end;

procedure TFrmTripManager.DbgDeviceDbKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  I, J: integer;
  S: string;
  ADs: TDataSet;
begin
  if (ssCtrl in Shift) and
     (Chr(Key) = 'A') then
  begin
    ADs := DbgDeviceDb.DataSource.DataSet;
    ADs.disablecontrols;
    try
      ADs.first;
      while not ADs.eof do
      begin
        DbgDeviceDb.SelectedRows.CurrentRowSelected:=true;
        ADs.next;
      end;
    finally
      ADs.EnableControls;
    end;
  end;

  if (ssCtrl in Shift) and
     (Chr(Key) = 'C') and
     (DbgDeviceDb.SelectedRows.Count > 0) then
  begin
    Clipboard.Clear;
    ADs := DbgDeviceDb.DataSource.DataSet;
    S := '';
    for I := 0 to ADs.FieldCount -1 do
       S  :=S + ADs.Fields[I].FieldName + chr(9);
    S := S + Chr(10);
    for I := 0 to DbgDeviceDb.SelectedRows.Count-1 do
    begin
      ADs.GotoBookmark(DbgDeviceDb.SelectedRows.Items[I]);
      for J := 0 to DbgDeviceDb.Columns.Count -1 do
      begin
        S := S + ADs.Fields[J].DisplayText + Chr(9);
      end;
      S := S + Chr(10);
    end;
    Clipboard.AsText := S;
    DbgDeviceDb.SelectedRows.Clear;
  end;
end;

procedure TFrmTripManager.DeleteDirsClick(Sender: TObject);
begin
  DeleteObjects(true);
end;

procedure TFrmTripManager.NewDirectoryClick(Sender: TObject);
var
  NewName: string;
begin
  CheckDevice;
  if not (InputQuery('Create folder', 'Type a name', NewName)) then
    exit;

  if not CurrentDevice.CreatePath(FSavedFolderId, NewName) then
    raise Exception.Create(MTP_ERR_Could_Not_CREDir);

  PostReloadFileList;
end;

procedure TFrmTripManager.RenameFile(Sender: TObject);
var
  OldName, NewName: string;
  CrWait, CrNormal: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;

  OldName := LstFiles.Selected.Caption;
  NewName := OldName;
  if (ContainsText(LstFiles.Selected.SubItems[2], TripExtension)) and
     (Assigned(ATripList)) then
    NewName := ATripList.TripName + TripExtension;

  if not (InputQuery('Rename file.', Format('Type a new name for %s', [OldName]), NewName)) then
    exit;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    if (CurrentDevice.FileId[FSavedFolderId, NewName] <> '') then
      raise exception.Create(Format(MTP_ERR_File_Exists, [NewName]));

    if not CurrentDevice.RenameFile(TBase_Data(LstFiles.Selected.Data).ObjectId, NewName) then
      raise exception.Create(MTP_ERR_Rename_Failed);

    PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.Renameselectedtripfilestotripname1Click(Sender: TObject);
var
  TripName: string;
  TripFileName: string;
  AnItem: TListItem;
  ABase_Data: TBase_Data;
  TmpTripList: TTripList;
  CrWait, CrNormal: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    TmpTripList := TTripList.Create;
    try
      for AnItem in LstFiles.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        ABase_Data := TBase_Data(AnItem.Data);
        if (ABase_Data.IsFolder) then
          continue;

        // Get current trip name
        TripFileName := IncludeTrailingPathDelimiter(CreatedTempPath) + AnItem.Caption;
        TmpTripList.LoadFromFile(TripFileName);
        TripName := TmpTripList.TripName;
        TripFilename := TripName + TripExtension;

        // Check already exists
        if (CurrentDevice.FileId[FSavedFolderId, TripFilename] <> '') then
          raise exception.Create(Format(MTP_ERR_File_Exists, [TripFilename]));

        // Rename
        if not CurrentDevice.RenameFile(ABase_Data.ObjectId, TripFilename) then
          raise exception.Create(MTP_ERR_Rename_Failed);

        AnItem.Caption := TripFilename; // Change caption
        CurrentDevice.GetListInfo(FSavedFolderId, TripFilename, AnItem); // Get modified data

        // reload trip, and change mFilename
        TripFilename := CopyFileToTmp(AnItem);  // First copy to tmp
        TmpTripList.LoadFromFile(TripFilename);
        TmFileName(TmpTripList.GetItem(TmFileName.GetKey)).AsString := Format(Trip_TripFileName, [TripName]);
        TmpTripList.SaveToFile(TripFilename);

        // Write back to dev
        CopyFileFromTmp(TripFilename, AnItem);
      end;
    finally
      TmpTripList.Free;
    end;
    PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.ResetAvoidancesUpdProfileClick(Sender: TObject);
var
  TripFileName: string;
  AnItem: TListItem;
  ABase_Data: TBase_Data;
  TmpTripList: TTripList;
  ProcessOptions: TProcessOptions;
  mAvoidancesChanged: TmAvoidancesChanged;
  mAvoidancesChangedTimeAtSave: TmAvoidancesChangedTimeAtSave;
  mVehicleProfileTruckType: TmVehicleProfileTruckType;
  mVehicleProfileName: TmVehicleProfileName;
  mVehicleProfileHash: TmVehicleProfileHash;
  mVehicleId: TmVehicleId;
  mVehicleProfileGuid: TmVehicleProfileGuid;
  CrWait, CrNormal: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  ProcessOptions := TProcessOptions.Create;
  try
    TmpTripList := TTripList.Create;
    try
      for AnItem in LstFiles.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        ABase_Data := TBase_Data(AnItem.Data);
        if (ABase_Data.IsFolder) then
          continue;

        // Get current trip name
        TripFileName := IncludeTrailingPathDelimiter(CreatedTempPath) + AnItem.Caption;

        // reload trip, and reset AvoidancesChanged
        TmpTripList.LoadFromFile(TripFilename);

        // Reset avoidances
        mAvoidancesChanged := TmpTripList.GetItem(TmAvoidancesChanged.GetKey) as TmAvoidancesChanged;
        if (mAvoidancesChanged <> nil) then
          mAvoidancesChanged.AsBoolean := false;

        mAvoidancesChangedTimeAtSave := TmpTripList.GetItem(TmAvoidancesChangedTimeAtSave.GetKey) as TmAvoidancesChangedTimeAtSave;
        if (mAvoidancesChangedTimeAtSave <> nil) then
          mAvoidancesChangedTimeAtSave.AsCardinal := ProcessOptions.AvoidancesChangedTimeAtSave;

        // Reset Vehicle Prrofile
        mVehicleProfileTruckType := TmpTripList.GetItem(TmVehicleProfileTruckType.GetKey) as TmVehicleProfileTruckType;
        if (mVehicleProfileTruckType <> nil) then
          mVehicleProfileTruckType.AsByte := ProcessOptions.VehicleProfileTruckType;

        mVehicleProfileName := TmpTripList.GetItem(TmVehicleProfileName.GetKey) as TmVehicleProfileName;
        if (mVehicleProfileName <> nil) then
          mVehicleProfileName.AsString := ProcessOptions.VehicleProfileName;

        mVehicleProfileHash := TmpTripList.GetItem(TmVehicleProfileHash.GetKey) as TmVehicleProfileHash;
        if (mVehicleProfileHash <> nil) then
          mVehicleProfileHash.AsCardinal := ProcessOptions.VehicleProfileHash;

        mVehicleId := TmpTripList.GetItem(TmVehicleId.GetKey) as TmVehicleId;
        if (mVehicleId <> nil) then
          mVehicleId.AsCardinal := ProcessOptions.VehicleId;

        mVehicleProfileGuid := TmpTripList.GetItem(TmVehicleProfileGuid.GetKey) as TmVehicleProfileGuid;
        if (mVehicleProfileGuid <> nil) then
          mVehicleProfileGuid.AsString := ProcessOptions.VehicleProfileGuid;

        // Save to tmp
        TmpTripList.SaveToFile(TripFilename);

        // Write to dev
        CopyFileFromTmp(TripFilename, AnItem);
      end;
    finally
      TmpTripList.Free;
    end;
    PostReloadFileList;
  finally
    ProcessOptions.Free;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.MnuTripOverviewClick(Sender: TObject);
begin
  SaveTrip.Filter := '*.csv|*.csv';
  SaveTrip.InitialDir := ShellTreeView1.Path;
  SaveTrip.FileName := ChangeFileExt(ExtractFileName(HexEditFile), '.csv');
  if not SaveTrip.Execute then
    exit;

  ATripList.ExportTripInfo(SaveTrip.FileName);
end;

procedure TFrmTripManager.GroupTrips(Group: Boolean);
var
  ParentName: string;
  ParentId: Cardinal;
  mParentTripName: TmParentTripName;
  mParentTripId: TmParentTripId;
  TripFileName: string;
  AnItem: TListItem;
  ABase_Data: TBase_Data;
  TmpTripList: TTripList;
  CrWait, CrNormal: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;

  ParentId := 0;
  ParentName := '';
  if (Group) then
  begin
    ParentName := 'Group1';
    if not InputQuery('Group selected trips', 'Group name', ParentName) then
      exit;
    ParentId := TUnixDateConv.DateTimeAsCardinal(Now);
  end;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    TmpTripList := TTripList.Create;
    try
      for AnItem in LstFiles.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        ABase_Data := TBase_Data(AnItem.Data);
        if (ABase_Data.IsFolder) then
          continue;

        // Get current trip name
        TripFileName := IncludeTrailingPathDelimiter(CreatedTempPath) + AnItem.Caption;

        // reload trip, and change mParentTripName
        TmpTripList.LoadFromFile(TripFilename);

        // Set mParentTripName
        mParentTripName := TmpTripList.GetItem(TmParentTripName.GetKey) as TmParentTripName;
        if not Assigned(mParentTripName) then
          continue;
        if (Group) then
          mParentTripName.AsString := ParentName
        else
          mParentTripName.AsString := TmpTripList.TripName;

        // Set mParentTripId
        mParentTripId := TmpTripList.GetItem(TmParentTripId.GetKey) as TmParentTripId;
        if not Assigned(mParentTripId) then
          continue;
        mParentTripId.AsCardinal := ParentId;

        // Save to tmp
        TmpTripList.SaveToFile(TripFilename);

        // Write to dev
        CopyFileFromTmp(TripFilename, AnItem);
      end;
    finally
      TmpTripList.Free;
    end;
    PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.Groupselectedtrips1Click(Sender: TObject);
begin
  GroupTrips(true);
end;

procedure TFrmTripManager.Ungroupselectedtrips1Click(Sender: TObject);
begin
  GroupTrips(false);
end;

procedure TFrmTripManager.SetRouteParm(ARouteParm: TRouteParm; Value: byte);
var
  TripFileName: string;
  AnItem: TListItem;
  ARouteParmItem: TByteItem;
  AllLinks: TmAllLinks;
  ABase_Data: TBase_Data;
  TmpTripList: TTripList;
  CrWait, CrNormal: HCURSOR;
begin
  if (LstFiles.Selected = nil) then
    exit;

  ShowWarnRecalc;
  if (WarnRecalc = mrNo) then
    exit;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    TmpTripList := TTripList.Create;
    try
      for AnItem in LstFiles.Items do
      begin
        if (AnItem.Selected = false) then
          continue;
        ABase_Data := TBase_Data(AnItem.Data);
        if (ABase_Data.IsFolder) then
          continue;

        // Get current trip name
        TripFileName := IncludeTrailingPathDelimiter(CreatedTempPath) + AnItem.Caption;

        // reload trip, and change RouteParm
        TmpTripList.LoadFromFile(TripFilename);

        // AllLinks (nuvi2595)
        AllLinks := TmAllLinks(TmpTripList.GetItem(TmAllLinks.GetKey));
        if (Assigned(AllLinks)) then
        begin
          case ARouteParm of
            TRouteParm.TransportMode:
              AllLinks.DefTransportMode := TTransportMode(Value);
            TRouteParm.RoutePref:
              AllLinks.DefRoutePref := TRoutePreference(Value);
          end;
        end
        else
        begin
          // Others
          ARouteParmItem := nil;
          case ARouteParm of
            TRouteParm.TransportMode:
              ARouteParmItem := TByteItem(TmpTripList.GetItem(TmTransportationMode.GetKey));
            TRouteParm.RoutePref:
              ARouteParmItem := TByteItem(TmpTripList.GetItem(TmRoutePreference.GetKey));
          end;
          if (Assigned(ARouteParmItem)) then
            ARouteParmItem.AsByte := Value;
        end;

        // Set to recalc and save
        TmpTripList.ForceRecalc;
        TmpTripList.SaveToFile(TripFilename);

        // Write to device
        CopyFileFromTmp(TripFilename, AnItem);
      end;
    finally
      TmpTripList.Free;
    end;
    PostReloadFileList;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.TransportModeClick(Sender: TObject);
begin
  SetRouteParm(TRouteParm.TransportMode, TMenuItem(Sender).Tag);
end;

procedure TFrmTripManager.RoutePreferenceClick(Sender: TObject);
begin
  SetRouteParm(TRouteParm.RoutePref, TMenuItem(Sender).Tag);
end;

procedure TFrmTripManager.Routepreview1Click(Sender: TObject);
begin
  DmRoutePoints.RoutePreview(FrmTripEditor.DBGRoutePoints, '', false, true);
end;

procedure TFrmTripManager.CopyFileFromTmp(const LocalFile: string; const AListItem: TListItem);
begin
  CheckDevice;
  CurrentDevice.TransferExistingFile(LocalFile, FSavedFolderId, AListItem);
  CheckTrip(AListItem, LocalFile);
end;

procedure TFrmTripManager.ListFiles(const ListFilesDir: TListFilesDir = TListFilesDir.lfCurrent;
                                    const SelectFile: string = '');
var
  ABASE_Data: TBase_Data;
  SParent: Widestring;
  CrWait, CrNormal: HCURSOR;
  Index: integer;
begin
  if (LstFiles.Tag > 0) then
    exit;
  LstFiles.Tag := 1;

  CrWait := LoadCursor(0, IDC_WAIT);
  CrNormal := SetCursor(CrWait);
  try
    case (ListFilesDir) of
      TListFilesDir.lfUp:
        SParent := FSavedParent;
      TListFilesDir.lfDown:
        begin
          if (LstFiles.ItemIndex >= 0) then
          begin
            ABASE_Data := TBase_Data(LstFiles.Items.Item[LstFiles.ItemIndex].Data);
            SParent := ABASE_Data.ObjectId;
          end;
        end;
      else
        SParent := FSavedFolderId;
    end;
    FSavedFolderId := SParent;

    VlTripInfo.Strings.BeginUpdate;
    try
      ClearTripInfo;
    finally
      VlTripInfo.Strings.EndUpdate;
    end;
    case BgDevice.ItemIndex of
      0: DeleteTempFiles(CreatedTempPath, TripMask);
      1: DeleteTempFiles(CreatedTempPath, GpxMask);
      2: DeleteTempFiles(CreatedTempPath, GPIMask);
    end;

    if (CurrentDevice <> nil) then
    begin
      // LstFile.Items should contain at least a Caption (Filename) and 4 subitems Date, Time, Ext and Size.
      // ReadFilesFromDevice will populate the data.
      // It returns the Parent ObjectId, we save it to be able to navigate to the parent directory.
      // Defined in the Listview on the form.

      FSavedParent := CurrentDevice.ReadFiles(LstFiles.Items, SParent, FCurrentPath);

      // Save Device and folder info
      DeviceFolder[BgDevice.ItemIndex] := GetDevicePath(FCurrentPath);
      SetDeviceDisplayPath;

      // Trips need to be checked, and tripname filled
      case BgDevice.ItemIndex of
        0: CheckTrips;
      // Future use
      end;

      // Now sort
      DoListViewSort(LstFiles, FSortSpecification.Column, FSortSpecification.Ascending, FSortSpecification);

      // Select a file?
      if (SelectFile <> '') then
      begin
        for Index := 0 to LstFiles.Items.Count -1 do
        begin
          if (SameText(LstFiles.Items[Index].Caption, SelectFile)) then
          begin
            LstFiles.Items[Index].Selected := true;
            LstFiles.Items[Index].Focused := true;
            LstFiles.Items[Index].MakeVisible(false);
            break;
          end;
        end;
      end;

    end;
  finally
    LstFiles.Tag := 0;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.WMListFiles(var Msg: TMessage);
var
  SelectedFile: string;
begin
  SelectedFile := '';
  if (LstFiles.Selected <> nil) then
    SelectedFile := LstFiles.Selected.Caption;
  ListFiles(lfCurrent, SelectedFile);
  Msg.Result := 0;
end;

procedure TFrmTripManager.PostReloadFileList;
begin
  PostMessage(Self.Handle, WM_LISTFILES, 0 ,0);
end;

function TFrmTripManager.GetItemType(const AListview: TListView): TDirType;
begin
  result := TDirType.NoDir;   // No directory

  // maybe file is double clicked
  if (AListview.ItemIndex >= 0) and
    (TBase_Data(AListview.Items.Item[AListview.ItemIndex].Data).IsFolder = false) then
    exit;

  if ((AListview.ItemIndex > -1) and
      (AListview.Items.Item[AListview.ItemIndex].Caption = UpDirString)) then
    result := TDirType.Up     // Need to go up, '..' was chosen
  else
    result := TDirType.Down;  // Need to go down, a directory was chosen.
end;

procedure TFrmTripManager.LstFilesColumnClick(Sender: TObject; Column: TListColumn);
begin
  ListViewColumnClick(LstFiles, Column, FSortSpecification);
end;

procedure TFrmTripManager.LstFilesCompare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
begin
  ListViewCompare(Item1, Item2, FSortSpecification, Data, Compare);
end;

procedure TFrmTripManager.LstFilesDblClick(Sender: TObject);
begin
  case GetItemType(LstFiles) of
    TDirType.Up:
      ListFiles(TListFilesDir.lfUp);
    TDirType.Down:
      ListFiles(TListFilesDir.lfDown);
    TDirType.NoDir:;  // no action
  end;
end;

procedure TFrmTripManager.LstFilesDeletion(Sender: TObject; Item: TListItem);
var
  ABase_Data: TBase_Data;
begin
  if Assigned(Item.Data) then
  begin
    ABase_Data := Item.Data;
    FreeAndNil(ABase_Data);
  end;
end;

procedure TFrmTripManager.LstFilesItemChecked(Sender: TObject; Item: TListItem);
begin
  if (TListView(Sender).Tag <> 0) then // Only want to set the Checkmark, Dont execute
    exit;
  if (Item.Data = nil) then
    exit;
  if TBase_Data(Item.Data).IsFolder then
    exit;

  SetImported(Item, not Item.Checked);

  LoadTripFile(IncludeTrailingPathDelimiter(CreatedTempPath) + Item.Caption, true);
end;

procedure TFrmTripManager.LstFilesKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (ssCtrl in Shift) and
     (Key = Ord('A')) then
    LstFiles.SelectAll;
end;

procedure TFrmTripManager.LstFilesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  if (Selected = false) then
    exit;

  if (ContainsText(Item.SubItems[2], TripExtension)) or
     (ContainsText(Item.SubItems[2], GpiExtension)) or
     (ContainsText(Item.SubItems[2], FitExtension)) then
  begin
    BgTripInfo.ItemIndex := 0;
    TripGpiFitExplTimer.Enabled := false;
    TripGpiFitExplTimer.Enabled := true;
  end;
end;

procedure TFrmTripManager.MapRequest(const Coords, Desc, TimeOut: string;
                                     const PositionMap: TPositionMap = pmMoveZoom);

begin
  ParseLatLon(Coords, FMapReq.Lat, FMapReq.Lon);
  AdjustLatLon(FMapReq.Lat, FMapReq.Lon, OSM_Coord_Decimals);
  FMapReq.Desc := Desc;

  FMapReq.PositionMap := '';
  FMapReq.ZoomLevel := 0;
  case (PositionMap) of
    pmMoveZoom:
      begin
        FMapReq.PositionMap := 'MoveZoom';
        if (ChkZoomToPoint.Checked = false) then
          FMapReq.ZoomLevel := StrToIntDef(FMapZoom, 0);
      end;
    pmMove:
        FMapReq.PositionMap := 'Move';
  end;
  FMapReq.TimeOut := StrToIntDef(TimeOut, 0);
  MapTimer.Enabled := false;
  MapTimer.Enabled := true;
end;

procedure TFrmTripManager.MapTimerTimer(Sender: TObject);
begin
  TTimer(Sender).Enabled := false;
  EdgeBrowser1.ExecuteScript(Format('PopupAtPoint("%s", %s, %s, "%s", %d, %d);',
                                    [FMapReq.Desc,
                                     FMapReq.Lat,
                                     FMapReq.Lon,
                                     FMapReq.PositionMap,
                                     FMapReq.ZoomLevel, // 0 = % of numzoomlevels
                                     FMapReq.TimeOut]));
end;

procedure TFrmTripManager.MemoSQLKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_F5) then
    BitBtnSQLGoClick(BitBtnSQLGo);
end;

procedure TFrmTripManager.MnuProcessTrackLogsClick(Sender: TObject);
var
  AnItem: TlistItem;
  TempFile: string;
begin
  if not ChooseTracksDirectory then
    exit;

  SetLength(TrackLogFiles, 0);
  for AnItem in ShellListView1.Items do
  begin
    if (AnItem.Selected = false) then
      continue;
    if (ShellListView1.Folders[AnItem.Index].IsFolder) then
      continue;
    TempFile := ShellListView1.Folders[AnItem.Index].PathName;
    if not (ContainsText(ExtractFileExt(TempFile), GpxExtension)) then
      continue;
    TrackLogFiles := TrackLogFiles + [TempFile];
  end;

  PostMessage(Handle, WM_PROCESSTRACKS, 0 ,0);
end;

procedure TFrmTripManager.LoadHex(const FileName: string);
begin
  HexEdit.LoadFromFile(FileName);
  BtnSaveTripGpiFile.Enabled := true;
end;

procedure TFrmTripManager.SetupBgTripInfo(const Caption: string);
var
  BtnCount: integer;
begin
  BtnCount := 1;
  if (FileExists(GetDeviceTmp + ExploreDb)) then
    Inc(BtnCount);
  if (BgTripInfo.Items.Count <> BtnCount) then
  begin
    BgTripInfo.Items.Clear;
    while (BgTripInfo.Items.Count < BtnCount) do
      BgTripInfo.Items.Add;
  end;
  BgTripInfo.Items[0].Caption := Caption;
  BgTripInfo.ItemIndex := 0;
  if (BtnCount > 1) then
    BgTripInfo.Items[1].Caption := BgExploreCaption;
end;

procedure TFrmTripManager.SetupPnlTripGpiInfo(const Caption: string = '');
begin
  if (DeviceFile) then
    PnlTripGpiInfo.Color := clLime
  else
    PnlTripGpiInfo.Color := clAqua;
  PnlTripGpiInfo.Caption := Caption;
  ChkCollections.Visible := (BgTripInfo.ItemIndex = 1);
end;

procedure TFrmTripManager.LoadTripFile(const FileName: string; const FromDevice: boolean);
var
  CrWait, CrNormal: HCURSOR;
  ANItem: TBaseItem;
  CurrentNode: TTreeNode;
  RootNode: TTreeNode;
  TripFileName: string;
  TripName: string;
  ParentTripName: string;

  procedure AddLinks(AParentNode: TTreeNode; ALinkList: TmAllLinks);
  var
    ANItem: TBaseItem;
    LinkCnt: integer;
    RoutePoints: TList<TLocation>;
    mLocations: TmLocations;
  begin
    RoutePoints := Tlist<TLocation>.Create;
    mLocations := TmLocations(ALinkList.TripList.GetItem(TmLocations.GetKey));
    if (Assigned(mLocations)) then
      mLocations.GetRoutePoints(RoutePoints);
    try
      LinkCnt := 0;
      for ANItem in ALinkList.Links do
      begin
        if ANItem is Tlink then
        begin
          Tlink(ANItem).DisplayName := Format('Link: %d', [LinkCnt]);
          if (LinkCnt < RoutePoints.Count) then
            Tlink(ANItem).DisplayName := RoutePoints[LinkCnt].LocationTmName.AsString;
          TvTrip.Items.AddChildObject(AParentNode, Tlink(ANItem).DisplayName, ANItem);
          AParentNode.Expand(false);
        end;
        Inc(LinkCnt);
      end;
    finally
      RoutePoints.Free;
    end;
  end;

  procedure AddLocations(AParentNode: TTreeNode; ALocationList: TmLocations);
  var
    ANItem: TBaseItem;
    CurrentLocation: TTreeNode;
    FirstLocation: boolean;
  begin
    CurrentLocation := nil;
    FirstLocation := true;
    for ANItem in ALocationList.Locations do
    begin
      if ANItem is TLocation then
      begin
        CurrentLocation := TvTrip.Items.AddChildObject(AParentNode, string(TLocation(ANItem).LocationValue.id), ANItem);
        AParentNode.Expand(false);
        continue;
      end;
      if (ANItem is TBaseDataItem) and
         (Assigned(CurrentLocation))then
      begin
        if (FirstLocation) and
           (ANItem is TmArrival) then
        begin
          FirstLocation := false;
          if (TmArrival(ANItem).AsUnixDateTime <> 0) then
            PnlTripGpiInfo.Caption := PnlTripGpiInfo.Caption + ', Departure: ' + TmArrival(ANItem).AsString;
        end;
        TvTrip.Items.AddChildObject(CurrentLocation, TBaseDataItem(ANItem).DisplayName, ANItem);
        if (ANItem is TmName) then
          CurrentLocation.Text := CurrentLocation.Text + ' (' + TmName(ANItem).AsString + ')';
      end;
    end;
  end;

  procedure AddRoutes(AParentNode: TTreeNode; ARouteList: TmAllRoutes);
  var
    AnUdbHandle: TmUdbDataHndl;
    AnUdbDir: TUdbDir;
    CurrentUdbNode, CurrentRTPNode: TTreeNode;
  begin
    for AnUdbHandle in ARouteList.Items do
    begin
      CurrentUdbNode := TvTrip.Items.AddChildObject(AParentNode, AnUdbHandle.DisplayName, AnUdbHandle);
      AParentNode.Expand(false);
      CurrentRTPNode := nil;
      for AnUdbDir in AnUdbHandle.Items do
      begin
        if (CurrentRTPNode = nil) or
           (AnUdbDir.SubClass.IsKnownRoutePoint) then
          CurrentRTPNode := TvTrip.Items.AddChildObject(CurrentUdbNode, AnUdbDir.DisplayName, AnUdbDir)
        else
          TvTrip.Items.AddChildObject(CurrentRTPNode, AnUdbDir.DisplayName, AnUdbDir);
      end;
    end;
  end;

begin
  // Prevent AV's in Compare when a new trip file is loaded.
  if (FrmShowLog.Showing) then
  begin
    if (MessageDlg('Loading a new trip file will close the Compare. Continue?',
                   TMsgDlgType.mtWarning, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbCancel], 0) = mrCancel) then
      exit;
    FrmShowLog.Close;
  end;

  CrWait := LoadCursor(0, IDC_WAIT);
  CRNormal := SetCursor(CrWait);

  TsSQlite.TabVisible := false;
  SetupBgTripInfo(BgTripInfoCaption);
  ATripList.Clear;
  if (Assigned(APOIGroupList)) then
    APOIGroupList.Clear;
  if (Assigned(AnExploreList)) then
    AnExploreList.Clear;
  if (Assigned(AFitInfo)) then
    AFitInfo.Clear;

  TvTrip.Items.BeginUpdate;
  ClearTvTrip;

  VlTripInfo.Strings.BeginUpdate;
  ClearTripInfo;

  try
    if not ATripList.LoadFromFile(FileName) then
      raise Exception.Create(TRP_ERR_No_Valid_Trip);

    DeviceFile := FromDevice;
    HexEditFile := FileName;

    if (DeviceFile) then
    begin
      if (ATripList.IsCalculated = false) then
      begin
        SbPostProcess.Panels[0].Text := 'Not a calculated trip. Marked with !';
        SbPostProcess.Panels[1].Text := 'BaseCamp may have problems reading current.gpx';
        StatusTimer.Enabled := false;
        StatusTimer.Enabled := true;
      end
      else if (ATripList.FindTurnArounds > 0) then
      begin
        SbPostProcess.Panels[0].Text := 'Turnarounds found !';
        SbPostProcess.Panels[1].Text := 'Closest Entry Point may have problems';
        StatusTimer.Enabled := false;
        StatusTimer.Enabled := true;
      end;
    end;

    LoadHex(FileName);
    LoadTripOnMap(ATripList, CurrentMapItem);

    TripName := ATripList.TripName;
    ParentTripName := ATripList.GetValue(TmParentTripName.GetKey);

    TripFileName := ExtractFileName(FileName);
    if SameText(ChangeFileExt(TripFileName, ''), TripName) then
      TripFileName := ''
    else
      TripFileName := Format('%s, ', [TripFileName]);
    if (ParentTripName = TripName) then
      ParentTripName := ''
    else
      ParentTripName := Format(', (%s)', [ParentTripName]);
    SetupPnlTripGpiInfo(Format('%sTrip: %s%s', [TripFileName, TripName, ParentTripName]));

    RootNode := TvTrip.Items.AddObject(nil, ExtractFileName(FileName), ATripList);
    TvTrip.Items.AddChildObject(RootNode,
                                Format('%s (%s)', [ATripList.Header.ClassName, ATripList.ModelDescription]),
                                ATripList.Header);
    RootNode.Expand(false);

    for ANItem in ATripList.ItemList do
    begin
      if (ANItem is TBaseDataItem) then
      begin
        with TBaseDataItem(ANItem) do
        begin
          CurrentNode := TvTrip.Items.AddChildObject(RootNode, DisplayName + '=' + AsString, ANItem);
          RootNode.Expand(false);

          if (ANItem is TmAllLinks) then
            AddLinks(CurrentNode, TmAllLinks(AnItem));
          if (ANItem is TmLocations) then
            AddLocations(CurrentNode, TmLocations(AnItem));
          if (ANItem is TmAllRoutes) then
            AddRoutes(CurrentNode, TmAllRoutes(AnItem));
        end;
      end;
    end;

    RootNode.Selected := true;
  finally
    VlTripInfo.Strings.EndUpdate;
    TvTrip.Items.EndUpdate;
    BtnSaveTripValues.Enabled := false;
    BtnSaveTripGpiFile.Enabled := false;
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.LoadGpiFile(const FileName: string; const FromDevice: boolean);
var
  CrWait, CrNormal: HCURSOR;
  AStream: TBufferedFileStream;
  AGPXWayPoint: TGPXWayPoint;
  APoiGroupData: TPOIGroupData;
  RootNode, PoiGroupNode: TTreeNode;
  GPIRec: TGPI;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CRNormal := SetCursor(CrWait);
  try
    TsSQlite.TabVisible := false;
    if (Assigned(ATripList)) then
      ATripList.Clear;
    if (Assigned(AnExploreList)) then
      AnExploreList.Clear;
    if (Assigned(AFitInfo)) then
      AFitInfo.Clear;
    SetupBgTripInfo(BgPoiInfoCaption);
    AStream := TBufferedFileStream.Create(FileName, fmOpenRead);

    TvTrip.LockDrawing;
    TvTrip.items.BeginUpdate;
    ClearTvTrip;
    VlTripInfo.Strings.BeginUpdate;
    ClearTripInfo;
    DeviceFile := FromDevice;
    HexEditFile := FileName;
    try
      DeleteTempFiles(GetOSMTemp, '*.png');
      GPIRec.Read(AStream, APOIGroupList, GetOSMTemp);

      RootNode := TvTrip.Items.AddObject(nil, ExtractFileName(FileName), APOIGroupList);
      TvTrip.ShowRoot := true;

      SetupPnlTripGpiInfo(RootNode.Text);
      for APoiGroupData in APOIGroupList do
      begin
        PoiGroupNode := TvTrip.Items.AddChildObject(RootNode, string(APoiGroupData.Name), APoiGroupData);
        RootNode.Expand(false);
        for AGPXWayPoint in APoiGroupData do
        begin
          TvTrip.Items.AddChildObject(PoiGroupNode, string(AGPXWayPoint.Name), AGPXWayPoint);
          PoiGroupNode.Expand(false);
        end;
      end;
    finally
      TvTrip.Items.EndUpdate;
      TvTrip.UnlockDrawing;
      VlTripInfo.Strings.EndUpdate;
      AStream.Free;
    end;
    LoadHex(FileName);
    LoadGpiOnMap(APOIGroupList, CurrentMapItem);
    RootNode.Selected := true;
    BtnSaveTripValues.Enabled := false;
    BtnSaveTripGpiFile.Enabled := false;
  finally
    SetCursor(CrNormal);
  end;
end;

procedure TFrmTripManager.LoadFitFile(const FileName: string; const FromDevice: boolean);
var
  RootNode: TTreeNode;
  ActGpxFile: string;
  FitInfo, FormattedGpx, OError: string;
  Rc: DWORD;
begin
  TsSQlite.TabVisible := false;
  if (Assigned(ATripList)) then
    ATripList.Clear;
  if (Assigned(APOIGroupList)) then
    APOIGroupList.Clear;
  if (Assigned(AnExploreList)) then
    AnExploreList.Clear;

  SetupBgTripInfo(BgFitInfoCaption);
  TvTrip.LockDrawing;
  TvTrip.items.BeginUpdate;
  ClearTvTrip;
  VlTripInfo.Strings.BeginUpdate;
  ClearTripInfo;
  DeviceFile := FromDevice;
  HexEditFile := FileName;
  try
    Sto_RedirectedExecute(Format('FitInfo.exe "%s"', [FileName]),
                          GetRoutesTmp, FitInfo, OError, Rc);
    if (Rc <> 0) then
      raise Exception.Create(FitInfo + #10 + OError);
    AFitInfo.Text := FitInfo;

    ActGpxFile := GetRoutesTmp + ChangeFileExt(ExtractFilename(FileName), GpxExtension);
    DeleteTempFiles(GetRoutesTmp, '*.*');
    Sto_RedirectedExecute(Format('Fit2Gpx.exe "%s"', [FileName]),
                          GetRoutesTmp, FormattedGpx, OError, Rc);
    if (Rc <> 0) then
      raise Exception.Create(FormattedGpx + #10 + OError);
    TFile.WriteAllText(ActGpxFile, FormattedGpx);

    RootNode := TvTrip.Items.AddObject(nil, ExtractFileName(FileName), AFitInfo);
    SetupPnlTripGpiInfo(RootNode.Text);
    TvTrip.ShowRoot := true;

    RootNode.Expand(false);
  finally
    TvTrip.Items.EndUpdate;
    TvTrip.UnlockDrawing;
    VlTripInfo.Strings.EndUpdate;
  end;
  LoadHex(FileName);
  LoadFitOnMap(ActGpxFile, CurrentMapItem);
  RootNode.Selected := true;
  BtnSaveTripValues.Enabled := false;
  BtnSaveTripGpiFile.Enabled := false;
end;

procedure TFrmTripManager.LoadSqlFile(const FileName: string; const FromDevice: boolean);
begin
  SqlFile := FileName;
  GetTables(SqlFile, CmbSQliteTabs.Items);
  CmbSQliteTabs.ItemIndex := Min(0, CmbSQliteTabs.Items.Count -1);
  CmbSQliteTabsChange(CmbSQliteTabs);
  TsSQlite.TabVisible := true;
  PctHexOsm.ActivePage := TsSQlite;
  ReAlignEdgeBrowser;
end;

procedure TFrmTripManager.UpdateChildNodesCount(const ANode: TTreeNode;
                                                const Cnt: integer);
begin
  if Assigned(ANode) then
    ANode.Text := Format('%s (%d)', [ANode.Text, Cnt]);
end;

procedure TFrmTripManager.LoadExploreDb(const SelectNode: string = '');
var
  CurCol: string;
  CurType, RootCnt, ColCnt, ColTypeCnt: integer;
  RootNode, CollectionNode, ExplGroupNode, Node2Select, ItemNode: TTreeNode;
  AExpl_Object: TExpl_Object;
  CrWait, CrNormal: HCURSOR;
begin
  CrWait := LoadCursor(0, IDC_WAIT);
  CRNormal := SetCursor(CrWait);
  try
    if (Assigned(ATripList)) then
      ATripList.Clear;
    if (Assigned(AFitInfo)) then
      AFitInfo.Clear;

    TvTrip.Items.BeginUpdate;
    TvTrip.LockDrawing;
    VlTripInfo.Strings.BeginUpdate;
    try
      ClearTvTrip;
      TvTrip.StateImages := VirtualImageListExploreDB;
      TreeView_SetItemHeight(TvTrip.Handle, VirtualImageListExploreDB.Height);
      ClearTripInfo;
      AnExploreList.Clear;
      DeleteExploreFiles;

      AExpl_Object := TExpl_Object.Create;
      AnExploreList.Add(AExpl_Object);
      RootNode := TvTrip.Items.AddObject(nil, 'Explore.db', AExpl_Object);
      RootNode.StateIndex := 1;
      SetupPnlTripGpiInfo(RootNode.Text);
      Node2Select := RootNode;
      CurCol := '';
      CurType := -1;
      RootCnt := 0;
      ColCnt := 0;
      ColTypeCnt := 0;
      ExplGroupNode := nil;
      CollectionNode := nil;
      CDSFromQuery(GetDeviceTmp + ExploreDb, Expl_Collection_Query, CdsCollectionTab);
      CDSFromQuery(GetDeviceTmp + ExploreDb,
                   ReplaceAll(Expl_Item_Query,
                              ['%s'],
                              [BoolToStr(ChkCollections.Checked = false, true)]),
                   CdsExploreDb);
      CdsExploreDb.First;
      while not CdsExploreDb.Eof do
      begin
        if (CdsExploreDb.FieldByName('collection_name').AsString <> CurCol) then
        begin
          UpdateChildNodesCount(CollectionNode, ColCnt);
          UpdateChildNodesCount(ExplGroupNode, ColTypeCnt);
          AExpl_Object := TExpl_Object.Create;
          AnExploreList.Add(AExpl_Object);
          CurCol := CdsExploreDb.FieldByName('collection_name').AsString;
          CurType := -1;
          ColCnt := 0;
          ColTypeCnt := 0;

          if (ChkCollections.Checked) then
          begin
            CollectionNode := TvTrip.Items.AddChildObject(RootNode, CurCol, AExpl_Object);
            CollectionNode.StateIndex := CdsExploreDb.FieldByName('show_on_map').AsInteger + 2;
          end
          else
            CollectionNode := RootNode;

          ExplGroupNode := nil;
          RootNode.Expand(false);
        end;
        if (CdsExploreDb.FieldByName('type').AsInteger <> CurType) then
        begin
          UpdateChildNodesCount(ExplGroupNode, ColTypeCnt);
          AExpl_Object := TExpl_Object.Create;
          AnExploreList.Add(AExpl_Object);
          CurType := CdsExploreDb.FieldByName('type').AsInteger;
          ColTypeCnt := 0;
          case (CurType) of
            Expl_WptType:
              begin
                ExplGroupNode := TvTrip.Items.AddChildObject(CollectionNode, 'Waypoints', AExpl_Object);
                ExplGroupNode.StateIndex := 4;
              end;
            Expl_TrkType:
              begin
                ExplGroupNode := TvTrip.Items.AddChildObject(CollectionNode, 'Tracks', AExpl_Object);
                ExplGroupNode.StateIndex := 5;
              end;
            Expl_RteType:
              begin
                ExplGroupNode := TvTrip.Items.AddChildObject(CollectionNode, 'Routes', AExpl_Object);
                ExplGroupNode.StateIndex := 6;
              end
          else
            ExplGroupNode := nil;
          end;
          CollectionNode.Expand(false);
        end;
        if (ExplGroupNode <> nil) then
        begin
          Inc(RootCnt);
          Inc(ColCnt);
          Inc(ColTypeCnt);
          AExpl_Object := TExpl_Object.Create(CdsExploreDb);
          AnExploreList.Add(AExpl_Object);
          ItemNode := TvTrip.Items.AddChildObject(ExplGroupNode, CdsExploreDb.FieldByName('name').AsString, AExpl_Object);
          if (SameText(CdsExploreDb.FieldByName('name').AsString, SelectNode)) then
            Node2Select := ItemNode;
          ExplGroupNode.Expand(false);
        end;
        CdsExploreDb.Next;
      end;
      UpdateChildNodesCount(CollectionNode, ColCnt);
      UpdateChildNodesCount(ExplGroupNode, ColTypeCnt);
      if (ChkCollections.Checked) then
        UpdateChildNodesCount(RootNode, RootCnt);
    finally
      TvTrip.Items.EndUpdate;
      TvTrip.UnlockDrawing;
      VlTripInfo.Strings.EndUpdate;
    end;
    Node2Select.Selected := true;
  finally
    SetCursor(CrNormal);
    BtnSaveTripValues.Enabled := false;
    BtnSaveTripGpiFile.Enabled := false;
  end;
end;

procedure TFrmTripManager.SetCheckMark(const AListItem: TListItem; const NewValue: boolean);
begin
  // Set Check marks
  LstFiles.Tag := LstFiles.Tag + 1; // Prevent an action to be executed
  try
    AListItem.Checked := NewValue;
  finally
    LstFiles.Tag := LstFiles.Tag - 1;
  end;
end;

procedure TFrmTripManager.SetImported(const AListItem: TListItem; const NewValue: boolean);
var
  TmpTripList: TTripList;
  LocalFile: string;
  NewCheck: boolean;
  Imported: TmImported;
begin
  NewCheck := NewValue;
  TmpTripList := TTripList.Create;
  try
    // Copy File to Local directory
    LocalFile := CopyFileToTmp(AListItem);
    if (LocalFile = '') then
      exit;

    // Check mImported by loading tmp file
    TmpTripList.LoadFromFile(LocalFile);
    Imported := TmImported(TmpTripList.GetItem(TmImported.GetKey));
    if (Imported <> nil) then
      Imported.AsBoolean := NewValue;
    TmpTripList.SaveToFile(LocalFile);

    CopyFileFromTmp(LocalFile, AListItem);
    NewCheck := not NewCheck;
  finally
    TmpTripList.Free;
    SetCheckMark(AListItem, NewCheck);
  end;
end;

procedure TFrmTripManager.ReadDefaultFolders;
var
  ModelIndex: integer;
  SubKey: string;
begin
  ModelIndex := TModelConv.GetCurrentDevice;
  SubKey := TModelConv.GetDefaultDevice(ModelIndex);
  DeviceFolder[0] := TModelConv.GetKnownGarminPath(CurrentDevice,
                                                   Reg_PrefDevTripsFolder_Key,
                                                   ModelIndex,
                                                   0);
  DeviceFolder[1] := TModelConv.GetKnownGarminPath(CurrentDevice,
                                                   Reg_PrefDevGpxFolder_Key,
                                                   ModelIndex,
                                                   1);
  DeviceFolder[2] := TModelConv.GetKnownGarminPath(CurrentDevice,
                                                   Reg_PrefDevPoiFolder_Key,
                                                   ModelIndex,
                                                   2);
end;

procedure TFrmTripManager.SetDeviceListColumns;
var
  ShowTrips: boolean;
begin
  LstFiles.Tag := 1;
  try
    ShowTrips := (BgDevice.ItemIndex = 0) and
                 (GetRegistry(Reg_EnableFitFuncs, false) = false);  // Not for fit files.

    LstFiles.Checkboxes := ShowTrips;

    if (ShowTrips) then
      LstFiles.Columns[TripNameCol].Width := TripNameColWidth
    else
    begin
      LstFiles.Columns[TripNameCol].Width := 0;
      LvExplore.Items.Clear;
      TsExplore.TabVisible := false;
    end;

  finally
    LstFiles.Tag := 0;
  end;
end;

procedure TFrmTripManager.ReadColumnSettings;
var
  ColWidths: string;
  AColWidth, Index: integer;
begin
  ColWidths := GetRegistry(Reg_WidthColumns_Key, Reg_WidthColumns_Val);
  Index := 0;
  while (ColWidths <> '') and
        (Index < ShellListView1.Columns.Count) do
  begin
    AColWidth := StrToIntDef(NextField(ColWidths, ','), 50);
    ShellListView1.Columns[Index].Width := AColWidth;
    Inc(Index);
  end;

  ShellListView1.SortColumn := GetRegistry(Reg_SortColumn_Key, 0);
  if (GetRegistry(Reg_SortAscending_Key, True)) then
    ShellListView1.SortState := THeaderSortState.hssAscending
  else
    ShellListView1.SortState := THeaderSortState.hssDescending;
end;

procedure TFrmTripManager.WriteColumnSettings;
var
  ColWidths: string;
  Index: integer;
begin
  SetRegistry(Reg_SortColumn_Key, ShellListView1.SortColumn);
  SetRegistry(Reg_SortAscending_Key, (ShellListView1.SortState = hssAscending));
  ColWidths := '';
  for Index := 0 to ShellListView1.Columns.Count -1 do
  begin
    if (ColWidths <> '') then
      ColWidths := ColWidths + ',';
    ColWidths := ColWidths + IntToStr(ShellListView1.Columns[Index].Width);
  end;
  SetRegistry(Reg_WidthColumns_Key, ColWidths);
end;

procedure TFrmTripManager.WriteFormLayout;
begin
  SaveControlPosition(Reg_SavedLayout, Self);
  SaveControlSize(Reg_SavedLayout, Self);
  SaveControlSize(Reg_SavedLayout, TvTrip);
  SaveControlSize(Reg_SavedLayout, PnlXTLeft);
  SaveControlSize(Reg_SavedLayout, PnlTripInfo);
  SaveControlSize(Reg_SavedLayout, PnlXTAndFileSys);
end;

procedure TFrmTripManager.OnSetPostProcessPrefs(Sender: TObject);
begin
  SetProcessOptions.SetPostProcessPrefs(Sender);

  with Sender as TProcessOptions do
  begin
    // Lookup Messages
    LookUpWindow := FrmTripManager.Handle;
    LookUpMessage := UFrmTripManager.WM_ADDRLOOKUP;
  end;
end;

procedure TFrmTripManager.OnSetSendToPrefs(Sender: TObject);
begin
  SetProcessOptions.SetSendToPrefs(Sender);

  with Sender as TProcessOptions do
  begin
    ExploreUUIDList := ExploreList;
  end;
end;

procedure TFrmTripManager.ReadFormLayout;
begin
  Self.Position := poScreenCenter;

  if (GetRegistry(Reg_Maximized_Key, False)) then
    WindowState := TWindowState.wsMaximized
  else
    WindowState := TWindowState.wsNormal;

  if (GetRegistry(Reg_RememberLayout, false) = true) then
  begin
    Self.Position := poDesigned;
    ReadControlPosition(Reg_SavedLayout, Self);
    ReadControlSize(Reg_SavedLayout, Self);
    ReadControlSize(Reg_SavedLayout, TvTrip);
    ReadControlSize(Reg_SavedLayout, PnlXTLeft);
    ReadControlSize(Reg_SavedLayout, PnlTripInfo);
    ReadControlSize(Reg_SavedLayout, PnlXTAndFileSys);
  end;
end;

procedure TFrmTripManager.ReadSettings;
var
  ModelIndex: integer;
  SubKey: string;
begin
  TModelConv.SetupKnownDevices;
  ModelIndex := TModelConv.GetCurrentDevice;
  SubKey := TModelConv.GetDefaultDevice(ModelIndex);

  TSetProcessOptions.CheckSymbolsDir(Reg_GPISymbolSize, SubKey);

  if (Assigned(CurrentDevice)) then
    GuessModel(CurrentDevice.DisplayedDevice)
  else
    GuessModel(GetRegistry(Reg_PrefDev_Key, TModelConv.GetKnownDevice(ModelIndex), TModelConv.GetDefaultDevice(ModelIndex)));

  WarnRecalc := mrNone;
  RoutePointTimeOut := GetRegistry(Reg_RoutePointTimeOut_Key, Reg_RoutePointTimeOut_Val);
  GeoSearchTimeOut := GetRegistry(Reg_GeoSearchTimeOut_Key, Reg_GeoSearchTimeOut_Val);
  ReadGeoCodeSettings;
  BtnGeoSearch.Enabled := (GeoSettings.GeoCodeApiKey <> '');
  DeleteDirs.Enabled := GetRegistry(Reg_EnableDirFuncs, false);
  NewDirectory.Enabled := GetRegistry(Reg_EnableDirFuncs, false);

  ReadColumnSettings;

  EdgeBrowser1.UserDataFolder := CreatedTempPath;
  if not Assigned(ATripList) then
  begin
    DeleteTempFiles(GetOSMTemp, GetTracksMask);
    if (CreateOSMMapHtml(GetRegistry(Reg_SavedMapPosition_Key, Reg_DefaultCoordinates))) then
      EdgeBrowser1.Navigate(GetHtmlTmp);
  end;
end;

// Drag and Drop methods
procedure TFrmTripManager.CreateWnd;
begin
  inherited;
  DragAcceptFiles(Handle, True);
{$IFDEF HOOK_MOUSE}
  EnableMouseHook;
{$ENDIF}
end;

procedure TFrmTripManager.DestroyWnd;
begin
  DragAcceptFiles(Handle, False);
  inherited;
end;

procedure TFrmTripManager.FileSysDrop(var Msg: TWMDROPFILES);
var
  NumFiles, FileNum: integer;
  FName: string;
  FNames: TStringList;
  Index: integer;
  HasGpx: boolean;
  PopupMenu: boolean;
  Pt: TPoint;
begin
  HasGpx := false;
  FNames := TStringList.Create;
  try
    NumFiles := DragQueryFile(Msg.Drop, UINT(-1), nil, 0);
    for FileNum := 0 to NumFiles -1 do
    begin
      // Get Filename
      SetLength(FName, DragQueryFile(Msg.Drop, FileNum, nil, 0));
      DragQueryFile(Msg.Drop, FileNum, PChar(FName), Length(FName) +1);

      // Dropped a directory? Just set the path
      if (System.SysUtils.DirectoryExists(FName)) then
      begin
        ShellTreeView1.Path := FName;
        HasGpx := false;
        break;
      end;

      // First file sets path
      if (FileNum = 0) then
        ShellTreeView1.Path := ExtractFileDir(FName)
      else if (ShellTreeView1.Path <> ExtractFileDir(FName)) then // all files should be in same dir!
        break;
      // Add to selection
      FNames.Add(FName);
      HasGpx := HasGpx or
        ContainsText(ExtractFileExt(FName), GpxExtension);
    end;

    ShellListView1.ClearSelection;
    for Index := 0 to ShellListView1.Items.Count -1 do
      ShellListView1.Items[Index].Selected := (FNames.IndexOf(ShellListView1.Folders[Index].PathName) > -1);

    Application.BringToFront;

  finally
    FNames.Free;
    DragFinish(Msg.Drop);
  end;

  if (HasGpx) then
  begin
    PopupMenu := MouseButtonHook.Right_Button or // GetAsyncKeyState does not work for DropFiles. Need MouseHook
                 ((GetAsyncKeyState(VK_CONTROL) and $8000) <> 0);
    Pt := Mouse.CursorPos;
    if PopupMenu then
      PopupDropped.Popup(Pt.X, Pt.Y)
    else
    begin
      Pt := LstFiles.ScreenToClient(Pt);
      if PtInRect(LstFiles.ClientRect, Pt) then
        BtnSendToClick(Self)
      else
        PostProcessClick(Self);
    end;
  end;
end;

procedure TFrmTripManager.WMDirChanged(var Msg: TMessage);
var
  AGpx: string;
begin
  Msg.Result := 0;

  // Show Dialog
  if (FrmPostProcess.Showing) then
    exit;

  // Bring to front by switching FormStyle
  Self.FormStyle := fsStayOnTop;
  Self.FormStyle := fsNormal;

  // PostProcess
  if FrmPostProcess.ShowModal <> ID_OK then
    exit;

  // Stop directory monitor.
  // If not we will get an event when postprocessing.
  System.TMonitor.Enter(ModifiedList);
  DirectoryMonitor.Active := false;
  BtnPostProcess.Enabled := false;
  try
    while (ModifiedList.Count > 0) do
    begin
      AGpx := ModifiedList[0];
      ModifiedList.Delete(0);
      SbPostProcess.Panels[0].Text := AGpx;
      ProcessMessages;
      TGPXFile.PerformFunctions([PostProcess], AGpx,
                                OnSetPostProcessPrefs, SetProcessOptions.SavePrefs);
    end;
  finally
    DirectoryMonitor.Active := ChkWatch.Checked;
    System.TMonitor.Exit(ModifiedList);
    SbPostProcess.Panels[0].Text  := '';
    SbPostProcess.Panels[1].Text  := '';
    BtnPostProcess.Enabled := true;
  end;
end;

procedure TFrmTripManager.WMAddrLookUp(var Msg: TMessage);
begin
  SbPostProcess.Panels[1].Text  := TPlace(Msg.LParam).FormattedAddress;
  ProcessMessages;
  Msg.Result := 0;
end;

procedure TFrmTripManager.DirectoryEvent(Sender: TObject; Action: TDirectoryMonitorAction; const FileName: WideString);
var
  Ext: string;

  procedure SelectModifiedFiles;
  var
    Index: integer;
  begin
    for Index := 0 to ShellListView1.Items.Count -1 do
    begin
      if (ShellListView1.Folders[Index].IsFolder) then
        continue;
      ShellListView1.Items[Index].Selected := ModifiedList.IndexOf(ShellListView1.Folders[Index].PathName) > -1;
    end;
  end;

begin
  // Only want GPX files
  Ext := ExtractFileExt(Filename);
  if not (ContainsText(Ext, GpxExtension)) then
    exit;

  // ModifiedList has duplicates set to dupIgnore to skip multiple events for same file
  System.TMonitor.Enter(ModifiedList);
  try
    ModifiedList.Add(IncludeTrailingPathDelimiter(DirectoryMonitor.Directory) + FileName);
  finally
    System.TMonitor.Exit(ModifiedList);
  end;

  // Is this a new file? Refresh
  if (ShellListView1.FindCaption(0, Filename, true, true, false) = nil) then
    ShellListView1.Refresh;

  // Select the files in the ShellListView
  SelectModifiedFiles;

  PostMessage(Self.Handle, WM_DIRCHANGED, 0, 0);
end;

procedure TFrmTripManager.ProcessTrackLogs(var Msg: TMessage);
var
  GPXFile: TGPXFile;
  CRWait, CRNormal: HCURSOR;
  ProcessMsg: string;
begin
  CRWait := LoadCursor(0, IDC_WAIT);
  CRNormal := SetCursor(CRWait);
  try
    GpxFile := TGPXFile.Create(TrackLogFiles[0], TrackLogDirectory, nil, nil);
    try
      ProcessMsg := GPXFile.ProcessTrackLogs(TrackLogFiles, TrackLogDirectory, SbPostProcess);
      if (ProcessMsg <> '') then
        ShowMessage(ProcessMsg);
    finally
      GpxFile.Free;
    end;

    BtnRefreshFileSysClick(BtnRefreshFileSys);
  finally
    StatusTimer.Enabled := false;
    StatusTimer.Enabled := true;
    SetCursor(CRNormal);
  end;
end;

function TFrmTripManager.ChooseTracksDirectory: boolean;
begin
  TrackLogDirectory := ShellTreeView1.Path;
  result := SelectDirectory('Select directory for processed track logs', TrackLogDirectory);
end;

procedure TFrmTripManager.ProcessTrackLogs1Click(Sender: TObject);
var
  AnItem: TlistItem;
  TempFile: string;
  CRWait, CRNormal: HCURSOR;
begin
  CheckDevice;

  ChooseTracksDirectory;

  CRWait := LoadCursor(0, IDC_WAIT);
  CRNormal := SetCursor(CRWait);
  try
    SetLength(TrackLogFiles, 0);
    DeleteTempFiles(CreatedTempPath, '*.gpx');

    SbPostProcess.Panels[0].Text := 'Copying to Tmp';
    for AnItem in LstFiles.Items do
    begin
      if (AnItem.Selected = false) then
        continue;
      if (TBase_Data(AnItem.Data).IsFolder) then
        continue;

      if (SameText(GPXExtension, AnItem.SubItems[2])) then
      begin
        SbPostProcess.Panels[1].Text := AnItem.Caption;
        SbPostProcess.Update;

        TempFile := CopyFileToTmp(AnItem);
        if (TempFile = '') then
          continue;
        TrackLogFiles := TrackLogFiles + [TempFile];
      end;
    end;

    PostMessage(Handle, WM_PROCESSTRACKS, 0, 0);
  finally
    SetCursor(CRNormal);
  end;
end;

procedure TFrmTripManager.WaitForAllInsertedDevices(const TmpInserted: TStringList;
                                                    const CurDevice: TBase_Device);
const
  MaxTries = 5;
var
  Retries: integer;
  AllDevicesReady: boolean;
  InsertedDevice: string;
begin
  Retries := MaxTries;
  AllDevicesReady := false;
  while (Retries > 0) and
        not AllDevicesReady do
  begin
    Dec(Retries);
    AllDevicesReady := true;
    GetDeviceList(CurDevice);

    for InsertedDevice in TmpInserted do
    begin
      if (TBase_Device.DeviceIdInList(InsertedDevice, DeviceList) = -1) then
      begin
        AllDevicesReady := false;
        Sleep(250);
        break;
      end;
    end;
  end;
end;

procedure TFrmTripManager.ProcessInsertedDevices;
var
  CurDevice, SelDevice: TBase_Device;
begin
  // Save currently selected device
  CurDevice := TBase_Device.Clone(CurrentDevice);
  try
    // Edge in VirtualBox
    WaitForAllInsertedDevices(InsertedDevices, CurDevice);

    SelDevice := TModelConv.GetPreferredDevice(InsertedDevices, DeviceList);
    InsertedDevices.Clear;

     if (SelDevice = nil) then
      exit;

    if (CurDevice.Device = '') or
       ((CurDevice.Serial = SelDevice.Serial) and (SelDevice.PartitionPrio > CurDevice.PartitionPrio)) then
    begin
      ConnectedDeviceChanged(SelDevice.DisplayedDevice, 'Connected');
      CmbDevices.ItemIndex := SelDevice.ID;
      CmbDevicesChange(CmbDevices);
    end;
  finally
    CurDevice.Free;
  end;
end;

procedure TFrmTripManager.SelectDeviceTimerTimer(Sender: TObject);
begin
  SelectDeviceTimer.Enabled := false;
  ProcessInsertedDevices;
end;

procedure TFrmTripManager.ConnectedDeviceChanged(const Device, Status: string);
begin
  SbPostProcess.Panels[0].Text := Device;
  SbPostProcess.Panels[1].Text := Status;
  SbPostProcess.Update;

  ClearTvTrip;
  ClearTripInfo;
  ClearDeviceDbFiles;
  RebuildDeviceDbMenu;
  TsExplore.TabVisible := false;

  StatusTimer.Enabled := false;
  StatusTimer.Enabled := true;
end;

procedure TFrmTripManager.WMUSBConnectEvent(var Msg: TMessage);
var
  ANUSBDevice: TUSBDevice;
  CurDevice: TBase_Device;
begin
  Msg.Result := 0;
  ANUSBDevice := TUSBDevice(Msg.LParam);
  try
    case Msg.WParam of
      DBT_DEVICEREMOVECOMPLETE:
        begin
          // Save currently selected device info.
          CurDevice := TBase_Device.Clone(CurrentDevice);
          try
            // Update the list of devices, keeping Current Device if possible
            GetDeviceList(CurDevice);
            if (CurDevice.Device <> '') then
            begin
              if (TBase_Device.DeviceIdInList(CurDevice.Device, DeviceList) < 0) then
                ConnectedDeviceChanged(CurDevice.DisplayedDevice, 'Disconnected');
            end;
          finally
            CurDevice.Free;
          end;
        end;
        DBT_DEVICEARRIVAL:
          begin
            InsertedDevices.Add(ANUSBDevice.Devicename);

            // Mass Storage Mode can have multiple devices. Wait until all are available.
            // E.G. Zumo 590
            if (TBase_Device.GetMediaType(ANUSBDevice.DeviceName) = TMediaType.mtMTP) then
              ProcessInsertedDevices
            else
            begin
              SelectDeviceTimer.Enabled := false;
              SelectDeviceTimer.Enabled := true;
            end
          end;
    end;
  finally
    ANUSBDevice.Free;
  end;
end;

procedure TFrmTripManager.StatusTimerTimer(Sender: TObject);
begin
  TTimer(Sender).Enabled := false;
  SbPostProcess.Panels[0].Text := '';
  SbPostProcess.Panels[1].Text := '';
end;

initialization
  FormatSettings.ThousandSeparator := ',';
  FormatSettings.DecimalSeparator := '.';

end.
