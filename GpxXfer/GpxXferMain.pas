unit GpxXferMain;
{$DEFINE TIMED_DEV_SCAN}

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.TabControl, FMX.Platform,
  FMX.StdCtrls, FMX.Gestures, FMX.Controls.Presentation, System.Rtti, FMX.Grid.Style, FMX.Grid, FMX.ScrollBox, FMX.MultiView,
  UnitAndMtp, UnitAndGarmin, FMX.Memo.Types, FMX.Memo, System.Math.Vectors, FMX.Controls3D, FMX.Layers3D, System.ImageList, FMX.ImgList, FMX.Objects;

type
  TTabbedForm = class(TForm)
    HeaderToolBar: TToolBar;
    ToolBarLabel: TLabel;
    TabMain: TTabControl;
    TabDevice: TTabItem;
    TabDownloads: TTabItem;
    TabGpx: TTabItem;
    TabTrips: TTabItem;
    GridDevice: TGrid;
    GridDeviceInfo: TGrid;
    DevManufacturer: TColumn;
    SpbRefresh: TSpeedButton;
    DevModel: TColumn;
    MultiConfig: TMultiView;
    MultiViewHamburger: TMultiView;
    GridSettings: TGrid;
    SettingKey: TStringColumn;
    StyleBook1: TStyleBook;
    GridTrips: TGrid;
    TripName: TStringColumn;
    TripDateTime: TDateTimeColumn;
    GridGpx: TGrid;
    GpxName: TStringColumn;
    GpxDateTime: TDateTimeColumn;
    GridDownloads: TGrid;
    DownName: TColumn;
    DownDateTime: TDateTimeColumn;
    PnlDownload: TPanel;
    SpbSendGpx: TSpeedButton;
    PnlGpx: TPanel;
    SpbDelGpx: TSpeedButton;
    PnlTrips: TPanel;
    SpbDelTrip: TSpeedButton;
    SpbSendTrip: TSpeedButton;
    TripFix: TCheckColumn;
    SpbFixTrip: TSpeedButton;
    PnlDeviceInfo: TPanel;
    LblDeviceInfo: TLabel;
    TextLayer3D1: TTextLayer3D;
    DevInfoItem: TStringColumn;
    DevInfoValue: TStringColumn;
    SettingCheck: TCheckColumn;
    PnlConfig: TPanel;
    LblConfig: TLabel;
    ScanTimer: TTimer;
    SettingValue: TPopupColumn;
    BtnHamburger: TButton;
    BtnConfig: TSpeedButton;
    BtnOpen: TSpeedButton;
    BtnSendGpx: TSpeedButton;
    BtnSendTrip: TSpeedButton;
    SpbOpenTrip: TSpeedButton;
    SpbOpenGpx: TSpeedButton;
    SpbOpenDown: TSpeedButton;
    MultiViewHtml: TMultiView;
    GridHtml: TGrid;
    PnlHtmlTop: TToolBar;
    SpbHtmlDone: TSpeedButton;
    HtmlFile: TStringColumn;
    SpbShowOrShareHtml: TSpeedButton;
    TabsImageList: TImageList;
    BtnDeleteGpx: TSpeedButton;
    BtnDeleteTrip: TSpeedButton;
    BtnFixTrip: TSpeedButton;
    Line1: TLine;
    Line2: TLine;
    Line3: TLine;
    Line4: TLine;
    SpbDeleteDownGpx: TSpeedButton;
    BtnDeleteGpxDown: TSpeedButton;
    SpbTrackLogGpx: TSpeedButton;
    BtnTrackLogGpx: TSpeedButton;
    BtnPopupDownDelete: TButton;
    BtnPopupDownSendGpx: TButton;
    BtnPopupDownSendTrip: TButton;
    BtnPopupDownOpen: TButton;
    DownAction: TStringColumn;
    PopupDown: TPopup;
    PnlPopupDown: TPanel;
    PopupGpx: TPopup;
    PnlPopupGpx: TPanel;
    BtnPopupGpxDelete: TButton;
    BtnPopupGpxTracklog: TButton;
    BtnPopupGpxOpen: TButton;
    ActionGpx: TStringColumn;
    ActionTrip: TStringColumn;
    PopupTrips: TPopup;
    PnlPopupTrips: TPanel;
    BtnPopupTripsDelete: TButton;
    BtnPopupTripsFix: TButton;
    BtnPopupTripsOpen: TButton;
    procedure FormCreate(Sender: TObject);
    procedure GridDeviceGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure GridDeviceSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridSettingsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure FormDestroy(Sender: TObject);
    procedure SpbRefreshClick(Sender: TObject);
    procedure GridTripsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure GridGpxGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure GridDownloadsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure SendGpxClick(Sender: TObject);
    procedure SpbDelGpxClick(Sender: TObject);
    procedure TabMainChange(Sender: TObject);
    procedure SpbDelTripClick(Sender: TObject);
    procedure SendTripClick(Sender: TObject);
    procedure SpbFixTripClick(Sender: TObject);
    procedure GridResized(Sender: TObject);
    procedure GridDeviceInfoGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure GpxHeaderClick(Column: TColumn);
    procedure GridTripsHeaderClick(Column: TColumn);
    procedure GridDownloadsHeaderClick(Column: TColumn);
    procedure GridSettingsSetValue(Sender: TObject; const ACol, ARow: Integer; const Value: TValue);
    procedure FormShow(Sender: TObject);
    procedure ScanTimerTimer(Sender: TObject);
    procedure GridSettingsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
    procedure TabMainChanging(Sender: TObject; var AAllowChange: Boolean);
    procedure BtnOpenClick(Sender: TObject);
    procedure MultiViewHamburgerStartShowing(Sender: TObject);
    procedure SpbOpenTripClick(Sender: TObject);
    procedure SpbOpenGpxClick(Sender: TObject);
    procedure SpbOpenDownClick(Sender: TObject);
    procedure SpbHtmlDoneClick(Sender: TObject);
    procedure GridHtmlGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
    procedure SpbShowOrShareHtmlClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure SpbDeleteDownGpxClick(Sender: TObject);
    procedure SpbTrackLogGpxClick(Sender: TObject);
    procedure GridDownloadsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridDownloadsCellDblClick(const Column: TColumn; const Row: Integer);
    procedure GridGpxSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridGpxCellDblClick(const Column: TColumn; const Row: Integer);
    procedure GridTripsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridTripsCellDblClick(const Column: TColumn; const Row: Integer);
    procedure GridHtmlCellDblClick(const Column: TColumn; const Row: Integer);
  private
    { Private declarations }
    TempPath: string;
    TempTripsPath: string;
    TempRoutesPath: string;
    TempHtmlPath: string;
    TempDevicePath: string;
    FmtpDevice: TMtpDevice;
    FTripsList: TFileList;
    FSqlList: TFileList;
    FGpxList: TFileList;
    FHtmlList: TFileList;
    FDownloadList: TFileList;
    FGarminList: TFileList;
    DeviceInfoList: TStringList;
    FGarminDevice: TGarminDevice;
    IgnoreExplore: boolean;
    procedure SetMultiViewHtmlDimensions;
    procedure OpenHtmlDir(Share: boolean = false);
    procedure SetupTemp;
    procedure GetDevices(AGrid: TGrid);
    procedure StartScanDevices;
    procedure ScanDevices;
    procedure CheckTrip(ATrip: TFileInfo);
    procedure SendGpx(Sender: TObject; GpxFileInfo: TFileInfo);
    procedure SendTrip(Sender: TObject; GpxFileInfo: TFileInfo);
    procedure DoRefresh;
    procedure DeviceOpened(Sender: TObject);
    procedure DeviceNotOpened(Sender: TObject);
    procedure DeviceClosed(Sender: TObject);
    procedure DeviceChanged(Sender: TObject);
    procedure GetDownloads(AGrid: TGrid; Mask: string = '*.gpx');
    procedure GetGpxList(AGrid: TGrid);
    procedure GetTripsList(AGrid: TGrid);
    procedure HtmlFromDownloads(Sender: TObject);
    procedure HtmlFromGPX(Sender: TObject);
    procedure HtmlFromTrip(Sender: TObject);
    procedure GpxFromTrackLog(Sender: TObject);
    function HandleAppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
  public
    { Public declarations }
  end;

var
  TabbedForm: TTabbedForm;

const
  DevScanInterval = 250;  // ms to wait
  //Subdirs in Tmp
  TmpTrips        = 'Trips';
  TmpRoutes       = 'Routes';
  TmpHtml         = 'Html';
  TmpDevice       = 'Device';
  StrWorking      = 'Working...';
  StrOpening      = 'Opening %s';

implementation

uses
  System.Generics.Defaults,
  System.Math,
  System.Masks,
  System.IOUtils,
  System.Threading,
  Androidapi.JNI.Os,
  Posix.Unistd,
  FMX.DialogService,
  UnitStringUtils,
  UnitGpxXferUtils,
  UnitGpxDefs,
  UnitGpxObjects,
  UnitTripDefs,
  UnitTripObjects,
  UnitProcessOptions,
  UnitLogCat;

{$R *.fmx}

procedure TTabbedForm.SetupTemp;
begin
  TempPath := TPath.GetTempPath;
  CreateEmptyDirectory(TempPath);

  TempTripsPath := TPath.Combine([TempPath, TmpTrips], false);
  CreateEmptyDirectory(TempTripsPath);

  TempRoutesPath :=  TPath.Combine([TempPath, TmpRoutes], false);
  CreateEmptyDirectory(TempRoutesPath);

  TempHtmlPath :=  TPath.Combine([TPath.GetHomePath, TmpHtml], false);
  CreateEmptyDirectory(TempHtmlPath);

  TempDevicePath := TPath.Combine([TempPath, TmpDevice], false);
  CreateEmptyDirectory(TempDevicePath);
end;

procedure TTabbedForm.FormCreate(Sender: TObject);
var
  AppEventSvc: IFMXApplicationEventService;
begin
  ToolBarLabel.Text := Application.Title;
  TabMain.TabIndex := 0;
  MultiConfig.Mode := TMultiViewMode.Drawer;
  MultiConfig.MasterButton := BtnConfig;
  MultiViewHamburger.Mode := TMultiViewMode.Drawer;
  MultiViewHamburger.MasterButton := BtnHamburger;
  MultiViewHtml.Mode := TMultiViewMode.Drawer;

  FmtpDevice := TMtpDevice.Create;
  FmtpDevice.OnDevOpened := DeviceOpened;
  FmtpDevice.OnDevNotOpened := DeviceNotOpened;
  FmtpDevice.OnDevClosed := DeviceClosed;
  FmtpDevice.OnDevChanged := DeviceChanged;
  DeviceInfoList := TStringList.Create;
  GridDevice.RowCount := 0;
  GridDeviceInfo.RowCount := 0;

  FGpxList := TFileList.Create(true);
  GridGpx.RowCount := 0;
  FHtmlList := TFileList.Create(true);
  GridHtml.RowCount := 0;
  FTripsList := TFileList.Create(true);
  GridTrips.RowCount := 0;
  FGarminList := TFileList.Create(true);
  FSqlList := TFileList.Create(true);
  FDownloadList := TFileList.Create(true);
  FGarminDevice := TGarminDevice.Create;
  SetProcessOptions := TSetProcessOptions.Create(FGarminDevice);
  SetupTemp;
  GridSettings.RowCount := SetProcessOptions.SettingsList.Count;

  IgnoreExplore := false;

  if TPlatformServices.Current.SupportsPlatformService(IFMXApplicationEventService, IInterface(AppEventSvc)) then
    AppEventSvc.SetApplicationEventHandler(HandleAppEvent);
end;

procedure TTabbedForm.FormDestroy(Sender: TObject);
begin
  FTripsList.Free;
  FGpxList.Free;
  FHtmlList.Free;
  FGarminList.Free;
  FSqlList.Free;
  FDownloadList.Free;
  FmtpDevice.Free;
  FGarminDevice.Free;
  SetProcessOptions.Free;
  DeviceInfoList.Free;
end;

procedure TTabbedForm.FormResize(Sender: TObject);
begin
  SetMultiViewHtmlDimensions;
end;

procedure TTabbedForm.FormShow(Sender: TObject);
begin
  LogDebug('Main', 'FormShow');
end;

procedure TTabbedForm.GridDeviceInfoGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
var
  DevItem: string;
  DevValue: string;
begin
  DevValue := '';
  if (ARow < DeviceInfoList.Count) then
    DevValue := DeviceInfoList[ARow];
  DevItem := NextField(DevValue, #9);

  case ACol of
    0: Value := DevItem;
    1: Value := DevValue;
  end;
end;

procedure TTabbedForm.GridDeviceGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
begin
  if (Fmtpdevice.CurDevice = nil) then
    exit;
  case ACol of
    0: Value := Fmtpdevice.CurDevice.Manufacturer;
    1: Value := Fmtpdevice.CurDevice.ProductName;
  end;
end;

procedure TTabbedForm.GridDeviceSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
begin
  FmtpDevice.DevIndex := ARow;
end;

procedure TTabbedForm.GridDownloadsCellDblClick(const Column: TColumn; const Row: Integer);
begin
  PopupDown.IsOpen := true;
end;

procedure TTabbedForm.GridDownloadsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
begin
  if Assigned(FDownloadList) and
     (ARow < FDownloadList.Count) then
  begin
    case ACol of
      0: Value := FDownloadList[ARow].Name;
      1:
        begin
          if SetProcessOptions.SettingEnabled(PrefCreateDate) then
            Value := FDownloadList[ARow].Created
          else
            Value := FDownloadList[ARow].Modified;
        end;
      2: Value := '...';
    end;
  end;
end;

procedure TTabbedForm.GridDownloadsHeaderClick(Column: TColumn);
begin
  FmtpDevice.SortColumn := Column.Index;
  DoRefresh;
end;

procedure TTabbedForm.GridDownloadsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if (ACol = TGrid(Sender).ColumnCount -1) then
    PopupDown.IsOpen := true;
end;

procedure TTabbedForm.GridGpxCellDblClick(const Column: TColumn; const Row: Integer);
begin
  PopupGpx.IsOpen := true;
end;

procedure TTabbedForm.GridGpxGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
begin
  if Assigned(FGpxList) and
     (ARow < FGpxList.Count) then
  begin
    case ACol of
      0: Value := FGpxList[ARow].Name;
      1:
        begin
          if SetProcessOptions.SettingEnabled(PrefCreateDate) then
            Value := FGpxList[ARow].Created
          else
            Value := FGpxList[ARow].Modified;
        end;
      2: Value := '...';
    end;
  end;
end;

procedure TTabbedForm.GridGpxSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if (ACol = TGrid(Sender).ColumnCount -1) then
    PopupGpx.IsOpen := true;
end;

procedure TTabbedForm.GridHtmlCellDblClick(const Column: TColumn; const Row: Integer);
begin
  SpbShowOrShareHtmlClick(SpbShowOrShareHtml);
end;

procedure TTabbedForm.GridHtmlGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
begin
  if Assigned(FHtmlList) and
     (ARow < FHtmlList.Count) then
  begin
    case ACol of
      0: Value := FHtmlList[ARow].TripName;
    end;
  end;
end;

procedure TTabbedForm.GpxHeaderClick(Column: TColumn);
begin
  FmtpDevice.SortColumn := Column.Index;
  DoRefresh;
end;

procedure TTabbedForm.GridSettingsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
var
  IsCheck: boolean;
begin
  if Assigned(SetProcessOptions.SettingsList) and
     (ARow < SetProcessOptions.SettingsList.Count) then
  begin
    IsCheck :=
      SameText(SetProcessOptions.SettingsList.ValueFromIndex[ARow], 'true') or
      SameText(SetProcessOptions.SettingsList.ValueFromIndex[ARow], 'false');
    GridSettings.Columns[2].ReadOnly := IsCheck;
    GridSettings.Columns[1].ReadOnly := not IsCheck;

    case ACol of
      0: Value := SetProcessOptions.SettingsList.KeyNames[ARow];
      1: if IsCheck then
           Value := SameText(SetProcessOptions.SettingsList.ValueFromIndex[ARow], 'true');
      2: if (not IsCheck) then
           Value := SetProcessOptions.SettingsList.ValueFromIndex[ARow];
    end;
  end;
end;

procedure TTabbedForm.GridSettingsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
begin
  SettingValue.Items.Clear;
  // XT1, XT2 and XT3 share the same settings
  if (Sametext(SetProcessOptions.SettingsList.KeyNames[ARow], PrefTrackColor)) then
  begin
     SettingValue.Items.Text :=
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
  end
  else if (Sametext(SetProcessOptions.SettingsList.KeyNames[ARow], PrefTransportMode)) then
  begin
    SettingValue.Items.Text :=
      UnitAndGarmin.NoChange + #10 +
      TTransportModeFuncs.ModelPickList(TTripModel.XT);
  end
  else if (Sametext(SetProcessOptions.SettingsList.KeyNames[ARow], PrefCalculationMode)) then
  begin
    SettingValue.Items.Text :=
      UnitAndGarmin.NoChange + #10 +
      TRoutePrefFuncs.ModelPickList(TTripModel.XT);
  end
  else if (Sametext(SetProcessOptions.SettingsList.KeyNames[ARow], PrefAdventurousLevel)) then
  begin
    SettingValue.Items.Text :=
      UnitAndGarmin.NoChange + #10 +
      TRoutePrefFuncs.ModelPickListAdvLevel(TTripModel.XT);
  end;
end;

procedure TTabbedForm.GridSettingsSetValue(Sender: TObject; const ACol, ARow: Integer; const Value: TValue);
begin
  case ACol of
    1: begin
         if (Value.AsBoolean) then
           SetProcessOptions.SettingsList.ValueFromIndex[ARow] := 'True'
         else
           SetProcessOptions.SettingsList.ValueFromIndex[ARow] := 'False';
         GridSettings.Model.DataChanged(2, ACol);
       end;
    2: SetProcessOptions.SettingsList.ValueFromIndex[ARow] := Value.AsString;
  end;
  SetProcessOptions.SaveSettings;
end;

procedure TTabbedForm.CheckTrip(ATrip: TFileInfo);
var
  TmpTripList: TTripList;
  mImported: TmImported;
  mTripName: TmTripName;
begin
  TmpTripList := TTripList.Create;
  try
    ATrip.TripChecked := true;
    FmtpDevice.ImportFile(ATrip, TempTripsPath);
    if TmpTripList.LoadFromFile(TPath.Combine([TempTripsPath, ATrip.Name], false)) then
    begin
      mImported := TmImported(TmpTripList.GetItem(TmImported.GetKey));
      ATrip.IsNotSavedTrip := (mImported <> nil) and
                               mImported.AsBoolean;
      mTripName := TmTripName(TmpTripList.GetItem(TmTripName.GetKey));
      if (mTripName <> nil) then
        ATrip.TripName := mTripName.AsString;
      LogDebug('CheckTrip', ATrip.Name);
    end;
  finally
    TmpTripList.Free;
  end;
end;

procedure TTabbedForm.GridTripsCellDblClick(const Column: TColumn; const Row: Integer);
begin
  PopupTrips.IsOpen := true;
end;

procedure TTabbedForm.GridTripsGetValue(Sender: TObject; const ACol, ARow: Integer; var Value: TValue);
begin
  if Assigned(FTripsList) and
     (ARow < FTripsList.Count) then
  begin
    if (FTripsList[ARow].TripChecked = false) then
      CheckTrip(FTripsList[ARow]);

    case ACol of
      0: Value := (FTripsList[ARow].IsNotSavedTrip = false);
      1:
        begin
          if SetProcessOptions.SettingEnabled(PrefTripName) then
            Value := FTripsList[ARow].TripName
          else
            Value := FTripsList[ARow].Name;
        end;
      2:
        begin
          if SetProcessOptions.SettingEnabled(PrefCreateDate) then
            Value := FTripsList[ARow].Created
          else
            Value := FTripsList[ARow].Modified;
        end;
      3: Value := '...'
    end;
  end;
end;

procedure TTabbedForm.GridTripsHeaderClick(Column: TColumn);
begin
  FmtpDevice.SortColumn := Column.Index -1;
  DoRefresh;
end;

procedure TTabbedForm.GridTripsSelectCell(Sender: TObject; const ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if (ACol = TGrid(Sender).ColumnCount -1) then
    PopupTrips.IsOpen := true;
end;

procedure TTabbedForm.GetDevices(AGrid: TGrid);
begin
  TTask.Run(
    procedure
    var
      DevCount: integer;
    begin
      System.TMonitor.Enter(FmtpDevice);
      try
        TThread.Queue(nil,
          procedure
          begin
            ToolBarLabel.Text := StrWorking;
          end);

        DevCount := FMtpDevice.GetDevices;
      finally
        System.TMonitor.Exit(FmtpDevice);
      end;

      TThread.Queue(nil,
        procedure
        begin
          AGrid.RowCount := DevCount;
          if (DevCount = 0) then
            ToolBarLabel.Text := Application.Title
          else
            ToolBarLabel.Text := Format(StrOpening, [FmtpDevice.CurDevice.ProductName]);
        end);

      if (DevCount > 0) then
        FMtpDevice.DevIndex := 0;
    end);
end;

procedure TTabbedForm.DoRefresh;
begin
  case TabMain.TabIndex of
    0:  begin
          if (Assigned(FmtpDevice)) then
          begin
            FMtpDevice.DevIndex := -1; // Close Device
            GridDevice.RowCount := 0;
            GetDevices(GridDevice);
          end;
        end;
    1:  begin
          GridDownloads.RowCount := 0;
          GetDownloads(GridDownloads);
        end;
    2:  begin
          GridGpx.RowCount := 0;
          GetGpxList(GridGpx);
        end;
    3:  begin
          GridTrips.RowCount := 0;
          GetTripsList(GridTrips);
        end;
  end;
end;

procedure TTabbedForm.SpbRefreshClick(Sender: TObject);
begin
  TSpeedButton(Sender).Enabled := false;
  try
    if (TabMain.TabIndex = 0) then
      FmtpDevice.ResetPermissionDenied;
    DoRefresh;
  finally
    TSpeedButton(Sender).Enabled := true;
  end;
end;

procedure TTabbedForm.SendGpx(Sender: TObject; GpxFileInfo: TFileInfo);
begin
  TCustomButton(Sender).Enabled := false;

  TTask.Run(
    procedure
    var
      SplitFuncs: array of TGPXFunc;
      AFileInfo: TFileInfo;
      AGpx: string;
      SendGpxMsg: string;
    begin
      SendGpxMsg := '';
      try
        System.TMonitor.Enter(FmtpDevice);
        try
          TThread.Queue(nil,
            procedure
            begin
              ToolBarLabel.Text := StrWorking;
            end);

          SplitFuncs := [];
          if SetProcessOptions.SettingEnabled(FuncFilterStripRoutes) then
            SplitFuncs := SplitFuncs + [CreateRoutes];
          if SetProcessOptions.SettingEnabled(FuncFilterTracks) then
            SplitFuncs := SplitFuncs + [CreateTracks];
          if SetProcessOptions.SettingEnabled(FuncFilterWpts) then
            SplitFuncs := SplitFuncs + [CreateWayPoints];
          if (Length(SplitFuncs) = 0) then
            FmtpDevice.SendFile(GpxFileInfo,
                                TPath.GetSharedDownloadsPath, SetProcessOptions.GpxPath)
          else
          begin
            CreateEmptyDirectory(TempRoutesPath);

            AGpx := TPath.Combine(TPath.GetSharedDownloadsPath, GpxFileInfo.Name, false);
            logDebug('SendGpx', AGpx);
            TGPXFile.PerformFunctions(SplitFuncs, AGpx, nil, nil, IncludeTrailingPathDelimiter(TempRoutesPath));
            logDebug('SendGpx', 'SplitFuncs Done');
            AFileInfo := TFileInfo.Create;
            try
              for AGpx in TDirectory.GetFiles(TempRoutesPath) do
              begin
                AFileInfo.Name := ExtractFileName(AGpx);
                AFileInfo.Created := TFile.GetCreationTime(AGpx);
                AFileInfo.Modified := TFile.GetLastWriteTime(AGpx);
                AFileInfo.Size := TFile.GetSize(AGpx);
                try
                  if (FmtpDevice.SendFile(AFileInfo, TempRoutesPath, SetProcessOptions.GpxPath) = false) then
                  begin
                    SendGpxMsg := Format('Error sending %s', [AFileInfo.Name]);
                    break;
                  end;
                except
                  on E:Exception do
                  begin
                    LogDebug('SendGpx', E.Message);
                    SendGpxMsg := E.Message;
                    break;
                  end;
                end;
              end;
            finally
              AFileInfo.Free;
            end;
          end;
        finally
          System.TMonitor.Exit(FmtpDevice);
        end;
      finally
        TThread.Queue(nil,
          procedure
          begin
            TCustomButton(Sender).Enabled := true;
            ToolBarLabel.Text := Application.Title;
            if (SendGpxMsg <> '') then
              ShowMessage(SendGpxMsg);
          end);
      end;
    end);
end;

procedure TTabbedForm.SendGpxClick(Sender: TObject);
begin
  MultiViewHamburger.HideMaster;
  if (GridDownloads.Selected > -1) and
     (GridDownloads.Selected < FDownloadList.Count) then
    SendGpx(Sender, FDownloadList[GridDownloads.Selected]);
end;

procedure TTabbedForm.SendTrip(Sender: TObject; GpxFileInfo: TFileInfo);
begin
  TCustomButton(Sender).Enabled := false;

  TTask.Run(
    procedure
    var
      AFileInfo: TFileInfo;
      AGpx, ATrip: string;
      SendMsgTrip: string;
    begin
      try
        SendMsgTrip := '';
        System.TMonitor.Enter(FmtpDevice);
        try
          TThread.Queue(nil,
            procedure
            begin
              ToolBarLabel.Text := StrWorking;
            end);

          CreateEmptyDirectory(TempRoutesPath);

          AGpx := TPath.Combine(TPath.GetSharedDownloadsPath, FDownloadList[GridDownloads.Selected].Name, false);
          try
            TGPXFile.PerformFunctions([CreateTrips], AGpx, nil, nil, IncludeTrailingPathDelimiter(TempRoutesPath));
            AFileInfo := TFileInfo.Create;
            try
              for ATrip in TDirectory.GetFiles(TempRoutesPath) do
              begin
                AFileInfo.Name := ExtractFileName(ATrip);
                AFileInfo.Created := TFile.GetCreationTime(ATrip);
                AFileInfo.Modified := TFile.GetLastWriteTime(ATrip);
                AFileInfo.Size := TFile.GetSize(ATrip);
                LogDebug('SendTrip', AFileInfo.Name);
                if (FmtpDevice.SendFile(AFileInfo, TempRoutesPath, SetProcessOptions.TripsPath) = false) then
                begin
                  SendMsgTrip := Format('Error sending %s', [AFileInfo.Name]);
                  break;
                end;
              end;
            finally
              AFileInfo.Free;
            end;
          except
            on E:Exception do
              SendMsgTrip := E.Message;
          end;
        finally
          System.TMonitor.Exit(FmtpDevice);
        end;
      finally
        TThread.Queue(nil,
          procedure
          begin
            TCustomButton(Sender).Enabled := true;
            ToolBarLabel.Text := Application.Title;
            if (SendMsgTrip <> '') then
              ShowMessage(SendMsgTrip);
          end);
      end;
    end);
end;

procedure TTabbedForm.SendTripClick(Sender: TObject);
begin
  MultiViewHamburger.HideMaster;
  if (GridDownloads.Selected > -1) and
     (GridDownloads.Selected < FDownloadList.Count) then
    SendTrip(Sender, FDownloadList[GridDownloads.Selected]);
end;

procedure TTabbedForm.GridResized(Sender: TObject);
var
  ACol, ColCount, StringColCount: integer;
  SpaceLeft: single;
  RowHeight: single;
begin
  if (TGrid(Sender).ColumnCount < 2) then
    exit;
  ColCount := TGrid(Sender).ColumnCount;
  StringColCount := ColCount;
  SpaceLeft := TGrid(Sender).ViewportSize.Width;
  RowHeight := TGrid(Sender).Canvas.TextHeight('Q') * 2;

  for ACol := 0 to ColCount -1 do
  begin
    if (TGrid(Sender).Columns[ACol] is TCheckColumn) or
       (TGrid(Sender).Columns[ACol].Tag <> 0) then
    begin
      TGrid(Sender).Columns[ACol].Width := RowHeight;
      SpaceLeft := SpaceLeft - RowHeight;
      Dec(StringColCount);
    end;
  end;

  SpaceLeft := SpaceLeft * 0.95;
  for ACol := 0 to ColCount -1 do
  begin
    if not ((TGrid(Sender).Columns[ACol] is TCheckColumn) or
           (TGrid(Sender).Columns[ACol].Tag <> 0)) then
      TGrid(Sender).Columns[ACol].Width := SpaceLeft / StringColCount;
  end;
end;

procedure TTabbedForm.TabMainChange(Sender: TObject);
begin
  DoRefresh;
end;

procedure TTabbedForm.TabMainChanging(Sender: TObject; var AAllowChange: Boolean);
begin
  AAllowChange := not (ScanTimer.Enabled and (TTabControl(Sender).TabIndex = 0));
  if (AAllowChange = false) then
    LogDebug('TabMainChanging not allowed', 'Still scanning devices');
end;

procedure TTabbedForm.SpbDelGpxClick(Sender: TObject);
begin
  if (GridGpx.Selected > -1) and
     (GridGpx.Selected < FGpxList.Count) then
    FmtpDevice.DeleteFile(FGpxList[GridGpx.Selected], SetProcessOptions.GpxPath);
  PopupGpx.IsOpen := false;
  DoRefresh;
end;

procedure TTabbedForm.SpbDelTripClick(Sender: TObject);
var
  ATrip: TFileInfo;
begin
  if (GridTrips.Selected > -1) and
     (GridTrips.Selected < FTripsList.Count) then
  begin
    ATrip := FTripsList[GridTrips.Selected];
    if (FGarminDevice.ExploreList.ContainsName(ATrip.TripName)) then
    begin
      ShowMessage(Format('Trip "%s" exists in Explore.db!%sDelete this trip on the Device.', [ATrip.TripName, #10]));
      exit;
    end;
    FmtpDevice.DeleteFile(ATrip, SetProcessOptions.TripsPath);
  end;
  DoRefresh;
end;

procedure TTabbedForm.SpbFixTripClick(Sender: TObject);
var
  TmpTripList: TTripList;
  Imported: TmImported;
  AFileInfo: TFileInfo;
begin
  if (GridTrips.Selected > -1) and
     (GridTrips.Selected < FTripsList.Count) then
  begin
    AFileInfo := FTripsList[GridTrips.Selected];
    if (FmtpDevice.ImportFile(AFileInfo, TempTripsPath)) then
    begin
      TmpTripList := TTripList.Create;
      try
        TmpTripList.LoadFromFile(TPath.Combine([TempTripsPath, AFileInfo.Name], false));
        Imported := TmImported(TmpTripList.GetItem(TmImported.GetKey));
        if (Imported <> nil) then
        begin
          Imported.AsBoolean := not Imported.AsBoolean;
          TmpTripList.SaveToFile(TPath.Combine([TempTripsPath, AFileInfo.Name], false));
          FmtpDevice.SendFile(AFileInfo, TempTripsPath, SetProcessOptions.TripsPath);
        end;
      finally
        TmpTripList.Free;
      end;
    end;
  end;
  DoRefresh;
end;

procedure TTabbedForm.SpbOpenDownClick(Sender: TObject);
begin
  HtmlFromDownloads(Sender);
  PopupDown.IsOpen := false;
end;

procedure TTabbedForm.SpbOpenGpxClick(Sender: TObject);
begin
  HtmlFromGPX(Sender);
  PopupGpx.IsOpen := false;
end;

procedure TTabbedForm.SpbOpenTripClick(Sender: TObject);
begin
  HtmlFromTrip(Sender);
end;

procedure TTabbedForm.SpbTrackLogGpxClick(Sender: TObject);
begin
  GpxFromTrackLog(Sender);
end;

procedure TTabbedForm.SpbDeleteDownGpxClick(Sender: TObject);
var
  AGpx: string;
begin
  if (GridDownloads.Selected > -1) and
     (GridDownloads.Selected < FDownloadList.Count) then
  begin
    AGpx := TPath.Combine([TPath.GetSharedDownloadsPath, FDownloadList[GridDownloads.Selected].Name], false);
    if not DeleteFile(AGpx) then
      LogDebug('SpbDeleteDownGpxClick failed', AGpx);
  end;
  PopupDown.IsOpen := false;
  DoRefresh;
end;

procedure TTabbedForm.DeviceOpened(Sender: TObject);
var
  HasPermission: boolean;
begin
  ToolBarLabel.Text := 'Opening device';
  FGarminDevice.Init;
  IgnoreExplore := false;

  // Defaults for XT(2)(3)
  SetProcessOptions.SetDefaultPaths;
  HasPermission := FmtpDevice.CheckPermission(FmtpDevice.DevIndex);
  if (HasPermission) then
  begin
    // Debug Samsung
    if (FmtpDevice.LookupStorageId(SetProcessOptions.StorageId) < 0) then
      SetProcessOptions.StorageId := '*';

    if (FmtpDevice.LookupPath(SetProcessOptions.SystemPath) = false) then
      SetProcessOptions.SystemId := '*System';
  end;

  // GPX OK?
  FGarminDevice.GpxPathEnabled := HasPermission and
                                  FmtpDevice.LookupPath(SetProcessOptions.GpxPath);

  // .System OK?
  FGarminDevice.TripsPathEnabled := HasPermission and
                                    FmtpDevice.LookupPath(SetProcessOptions.TripsPath);

  TabTrips.Enabled := FGarminDevice.TripsPathEnabled;
  SpbSendTrip.Enabled := TabTrips.Enabled;
  BtnSendTrip.Enabled := TabTrips.Enabled;
  BtnPopupDownSendTrip.Enabled := TabTrips.Enabled;
  TabGpx.Enabled := FGarminDevice.GpxPathEnabled;
  SpbSendGpx.Enabled := TabGpx.Enabled;
  BtnSendGpx.Enabled := TabGpx.Enabled;
  BtnPopupDownSendGpx.Enabled := TabGpx.Enabled;

  try
    // Read GarminDevice.Xml in /Garmin
    if (FmtpDevice.LookupPath(SetProcessOptions.GarminPath)) then
    begin
      if (FmtpDevice.GetFileList(FGarminList, GarminDeviceXML) > 0) then
      begin
        FmtpDevice.ImportFile(FGarminList[0], TempDevicePath);
        FGarminDevice.ReadGarminDevice(FmtpDevice.CurDevice.ProductName,
                                       TPath.Combine([TempDevicePath, GarminDeviceXML], false));
      end;
    end;

    // Read DB files in /.System/SqLite
    if (FmtpDevice.LookupPath(SetProcessOptions.SqlLitePath)) then
    begin
      if (FmtpDevice.GetFileList(FSqlList, SettingsDb) > 0) then
      begin
        FmtpDevice.ImportFile(FSqlList[0], TempDevicePath);
        FGarminDevice.ReadAvoidancesChanged(TPath.Combine([TempDevicePath, SettingsDb], false));
      end;

      if (FmtpDevice.GetFileList(FSqlList, ProfileDb) > 0) then
      begin
        FmtpDevice.ImportFile(FSqlList[0], TempDevicePath);
        FGarminDevice.ReadVehicleProfile(TPath.Combine([TempDevicePath, ProfileDb], false));
      end;

      if (FmtpDevice.GetFileList(FSqlList, ExploreDb) > 0) then
      begin
        FmtpDevice.ImportFile(FSqlList[0], TempDevicePath);
        FGarminDevice.ReadExplore(TPath.Combine([TempDevicePath, ExploreDb], false));
      end;
    end;

  finally
    GridDeviceInfo.RowCount := 0;
    if (FmtpDevice.Opened) then
    begin
      DeviceInfoList.Text := FGarminDevice.Details;
      GridDeviceInfo.RowCount := DeviceInfoList.Count;
    end;
    ToolBarLabel.Text := Application.Title;
  end;
end;

procedure TTabbedForm.DeviceNotOpened(Sender: TObject);
const
  CouldNotOpen = 'Could not open';
begin
  if FmtpDevice.HasStorageIds = false then
    DeviceInfoList.Text := CouldNotOpen + #9 + 'No file systems available'
  else
    DeviceInfoList.Text := CouldNotOpen + #9 + 'Uknown cause';
  GridDeviceInfo.RowCount := 0;
  GridDeviceInfo.RowCount := DeviceInfoList.Count;
end;

procedure TTabbedForm.StartScanDevices;
begin
{$IFDEF TIMED_DEV_SCAN}
  ToolBarLabel.Text := 'Scanning device';
  ScanTimer.Enabled := true;
{$ELSE}
  ScanDevices;
{$ENDIF}
end;

procedure TTabbedForm.ScanDevices;
begin
  if (TabMain.TabIndex = 0) then
    DoRefresh
  else
    TabMain.TabIndex := 0;
end;

procedure TTabbedForm.ScanTimerTimer(Sender: TObject);
begin
  TTimer(Sender).Enabled := false;
  ScanDevices;
end;

procedure TTabbedForm.DeviceClosed(Sender: TObject);
begin
  TabTrips.Enabled := false;
  TabGpx.Enabled := false;
  FGpxList.Clear;
  GridGpx.RowCount := FGpxList.Count;
  FHtmlList.Clear;
  GridHtml.RowCount := FHtmlList.Count;
  FTripsList.Clear;
  GridTrips.RowCount := FTripsList.Count;
  FGarminDevice.Init;
  DeviceInfoList.Text := '';
  GridDeviceInfo.RowCount := 0;
  SpbSendGpx.Enabled := false;
  BtnSendGpx.Enabled := false;
  BtnPopupDownSendGpx.Enabled := false;
  SpbSendTrip.Enabled := false;
  BtnSendTrip.Enabled := false;
  BtnPopupDownSendTrip.Enabled := false;
end;

procedure TTabbedForm.SpbShowOrShareHtmlClick(Sender: TObject);
begin
  if (GridHtml.Selected > -1) and
     (GridHtml.Selected < FHtmlList.Count) then
  begin
    if (FHtmlList[GridHtml.Selected].ShareFile) then
      ShareFile(FHtmlList[GridHtml.Selected].Name)
    else
      OpenFileWithDefaultApp(FHtmlList[GridHtml.Selected].Name);
  end;
end;

procedure TTabbedForm.SetMultiViewHtmlDimensions;
begin
  SpbShowOrShareHtml.Text := 'Open';
  if (FHtmlList <> nil) and
     (FHtmlList.Count > 0) and
     (FHtmlList[0].ShareFile) then
    SpbShowOrShareHtml.Text := 'Share';

  MultiViewHtml.Width := TabbedForm.ClientWidth * 0.8;
  MultiViewHtml.Height := TabbedForm.ClientHeight * 0.6;
end;

procedure TTabbedForm.OpenHtmlDir(Share: boolean = false);
var
  AHtml: string;
  AFileInfo: TFileInfo;
begin
  FHtmlList.Clear;
  GridHtml.RowCount := FHtmlList.Count;
  for AHtml in TDirectory.GetFiles(TempHtmlPath) do
  begin
    LogDebug('OpenHtmlDir', AHtml);
    AFileInfo := TFileInfo.Create;
    AFileInfo.Name := AHtml;
    AFileInfo.TripName := ExtractFileName(AHtml);
    AFileInfo.ShareFile := Share;
    FHtmlList.Add(AFileInfo);
  end;
  GridHtml.RowCount := FHtmlList.Count;

  if (FHtmlList.Count = 1) then
  begin
    if (FHtmlList[0].ShareFile) then
      ShareFile(FHtmlList[0].Name)
    else
      OpenFileWithDefaultApp(FHtmlList[0].Name);
  end
  else
  begin
    MultiViewHtml.ShowMaster;
    SetMultiViewHtmlDimensions;
  end;
end;

procedure TTabbedForm.HtmlFromDownloads(Sender: TObject);
begin
  if (GridDownloads.Selected > -1) and
     (GridDownloads.Selected < FDownloadList.Count) then
  begin
    TCustomButton(Sender).Enabled := false;

    TTask.Run(
      procedure
      var
        AGpx: string;
      begin
        try
          System.TMonitor.Enter(FmtpDevice);
          try
            TThread.Queue(nil,
              procedure
              begin
                ToolBarLabel.Text := StrWorking;
              end);

            CreateEmptyDirectory(TempHtmlPath);

            AGpx := TPath.Combine(TPath.GetSharedDownloadsPath, FDownloadList[GridDownloads.Selected].Name, false);
            TGPXFile.PerformFunctions([CreateHTML], AGpx, nil, nil, IncludeTrailingPathDelimiter(TempHtmlPath));
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
        finally
          TThread.Queue(nil,
            procedure
            begin
              TCustomButton(Sender).Enabled := true;
              ToolBarLabel.Text := Application.Title;
              OpenHtmlDir;
            end);
        end;
      end);
  end;
end;

procedure TTabbedForm.HtmlFromGpx(Sender: TObject);
begin
  if (GridGpx.Selected > -1) and
     (GridGpx.Selected < FGpxList.Count) then
  begin
    TCustomButton(Sender).Enabled := false;

    TTask.Run(
      procedure
      var
        AGpx: string;
      begin
        try
          System.TMonitor.Enter(FmtpDevice);
          try
            TThread.Queue(nil,
              procedure
              begin
                ToolBarLabel.Text := StrWorking;
              end);

            CreateEmptyDirectory(TempHtmlPath);

            FmtpDevice.ImportFile(FGpxList[GridGpx.Selected], TempHtmlPath);
            AGpx := TPath.Combine(TempHtmlPath, FGpxList[GridGpx.Selected].Name, false);
            TGPXFile.PerformFunctions([CreateHTML], AGpx, nil, nil, IncludeTrailingPathDelimiter(TempHtmlPath));
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
        finally
          TThread.Queue(nil,
            procedure
            begin
              TCustomButton(Sender).Enabled := true;
              ToolBarLabel.Text := Application.Title;
              OpenHtmlDir;
            end);
        end;
      end);
  end;
end;

procedure TTabbedForm.HtmlFromTrip(Sender: TObject);
begin
  if (GridTrips.Selected > -1) and
     (GridTrips.Selected < FTripsList.Count) then
  begin
    TCustomButton(Sender).Enabled := false;

    TTask.Run(
      procedure
      var
        TmpTripList: TTripList;
        ATrip: TFileInfo;
        AGpx: string;
      begin
        try
          TThread.Queue(nil,
            procedure
            begin
              ToolBarLabel.Text := StrWorking;
            end);

          System.TMonitor.Enter(FmtpDevice);
          try
            CreateEmptyDirectory(TempHtmlPath);

            ATrip := FTripsList[GridTrips.Selected];
            if (FmtpDevice.ImportFile(ATrip, TempTripsPath) = false) then
              exit;
            TmpTripList := TTripList.Create;
            try
              if (TmpTripList.LoadFromFile(TPath.Combine([TempTripsPath, ATrip.Name], false))) then
              begin
                AGpx := TPath.Combine(TempHtmlPath, ChangeFileExt(ATrip.Name, '.Gpx'), false);
                TmpTripList.SaveAsGPX(AGpx);
                TGPXFile.PerformFunctions([CreateHTML], AGpx, nil, nil, IncludeTrailingPathDelimiter(TempHtmlPath));
              end;
            finally
              TmpTripList.Free;
            end;
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
       finally
          TThread.Queue(nil,
            procedure
            begin
              TCustomButton(Sender).Enabled := true;
              ToolBarLabel.Text := Application.Title;
              OpenHtmlDir;
            end);
        end;
      end);
  end;
end;

procedure TTabbedForm.GpxFromTrackLog(Sender: TObject);
begin
  if (GridGpx.Selected > -1) and
     (GridGpx.Selected < FGpxList.Count) then
  begin
    TCustomButton(Sender).Enabled := false;

    TTask.Run(
      procedure
      var
        AGpx: TGPXFiles;
        GpxFile: TGPXFile;
        ProcessMsg: string;
      begin
        try
          TThread.Queue(nil,
            procedure
            begin
              ToolBarLabel.Text := StrWorking;
            end);

          System.TMonitor.Enter(FmtpDevice);
          try
            CreateEmptyDirectory(TempHtmlPath);
            FmtpDevice.ImportFile(FGpxList[GridGpx.Selected], TempRoutesPath);

            SetLength(AGpx, 1);
            AGpx[0] := TPath.Combine(TempRoutesPath, FGpxList[GridGpx.Selected].Name, false);
            GpxFile := TGPXFile.Create(AGpx[0], IncludeTrailingPathDelimiter(TempHtmlPath), nil, nil);
            try
              ProcessMsg := GPXFile.ProcessTrackLogs(AGpx, IncludeTrailingPathDelimiter(TempHtmlPath), nil);
            finally
              GpxFile.Free;
            end;
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
        finally
          TThread.Queue(nil,
            procedure
            begin
              TCustomButton(Sender).Enabled := true;
              ToolBarLabel.Text := Application.Title;
              if (ProcessMsg <> '') then
                ShowMessage(ProcessMsg)
              else
                OpenHtmlDir(true);
            end);
        end;
      end);
  end;
end;

procedure TTabbedForm.SpbHtmlDoneClick(Sender: TObject);
begin
  MultiViewHtml.HideMaster;
end;

procedure TTabbedForm.BtnOpenClick(Sender: TObject);
begin
  try
    case TabMain.TabIndex of
      1: HtmlFromDownloads(Sender);
      2: HtmlFromGPX(Sender);
      3: HtmlFromTrip(Sender);
    end;
  finally
    MultiViewHamburger.HideMaster;
  end;
end;

// An USB device is Attached or Detached
procedure TTabbedForm.DeviceChanged(Sender: TObject);
begin
  ScanTimer.Interval := DevScanInterval;
  FmtpDevice.ResetPermissionDenied;
  StartScanDevices;
end;

procedure TTabbedForm.GetDownloads(AGrid: TGrid; Mask: string = '*.gpx');
begin
  CheckPermissions;
  FDownloadList.Clear;

  TTask.Run(
    procedure
    var
      DownPath: string;
      AFile: string;
      AFileInfo: TFileInfo;
    begin
      try
        System.TMonitor.Enter(FmtpDevice);
        try
          TThread.Queue(nil,
            procedure
            begin
              ToolBarLabel.Text := StrWorking;
            end);

          DownPath := TPath.GetSharedDownloadsPath;
          for Afile in TDirectory.GetFiles(DownPath) do
          begin
            if (MatchesMask(AFile, Mask) = false) then
              continue;
            AFileInfo := TFileInfo.Create;
            AFileInfo.Name := ExtractFileName(AFile);
            AFileInfo.Created := TFile.GetCreationTime(Afile);
            AFileInfo.Modified := TFile.GetLastWriteTime(Afile);
            AFileInfo.Size := TFile.GetSize(Afile);
            FDownloadList.Add(AFileInfo);
          end;
          FDownloadList.Sort(TComparer<TFileInfo>.Construct(FmtpDevice.FileComparison));
        finally
          System.TMonitor.Exit(FmtpDevice);
        end;

      finally
        TThread.Queue(nil,
          procedure
          begin
            AGrid.RowCount := FDownloadList.Count;
            ToolBarLabel.Text := Application.Title;
          end);
       end;
    end);
end;

procedure TTabbedForm.GetGpxList(AGrid: TGrid);
begin
  FGpxList.Clear;

  if (Assigned(FmtpDevice)) and
     (FmtpDevice.LookupPath(SetProcessOptions.GpxPath)) then
  begin
    TTask.Run(
      procedure
      begin
        try
          System.TMonitor.Enter(FmtpDevice);
          try
            TThread.Queue(nil,
              procedure
              begin
                ToolBarLabel.Text := StrWorking;
              end);

            FmtpDevice.GetFileList(FGpxList, '*.gpx');
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
        finally
          TThread.Queue(nil,
            procedure
            begin
              AGrid.RowCount := FGpxList.Count;
              ToolBarLabel.Text := Application.Title;
            end);
        end;
      end);
  end;
end;

procedure TTabbedForm.GetTripsList(AGrid: TGrid);
begin
  FTripsList.Clear;

  if (Assigned(FmtpDevice)) and
     (FmtpDevice.LookupPath(SetProcessOptions.TripsPath)) then
  begin
    TTask.Run(
      procedure
      begin
        try
          System.TMonitor.Enter(FmtpDevice);
          try
            TThread.Queue(nil,
              procedure
              begin
                ToolBarLabel.Text := StrWorking;
              end);

            FmtpDevice.GetFileList(FTripsList, '*.trip');
          finally
            System.TMonitor.Exit(FmtpDevice);
          end;
        finally
          TThread.Queue(nil,
            procedure
            begin
              AGrid.RowCount := FTripsList.Count;
              ToolBarLabel.Text := Application.Title;
            end);
        end;
      end);
  end;
end;

function TTabbedForm.HandleAppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
begin
  case AAppEvent of
    TApplicationEvent.BecameActive:
    begin
      if (TabMain.TabIndex = 0) then
      begin
        ScanTimer.Interval := DevScanInterval * 10;
        LogDebug('Main', Format('BecameActive. Setting timer for %d ms', [ScanTimer.Interval]));
        StartScanDevices;
      end;
    end;
    TApplicationEvent.WillTerminate:
      FmtpDevice.Free;
  end;
  Result := True;
end;

procedure TTabbedForm.MultiViewHamburgerStartShowing(Sender: TObject);
begin
  BtnDeleteGpxDown.Enabled := (TabMain.TabIndex = 1);
  BtnSendGpx.Enabled := (TabMain.TabIndex = 1) and
                        TabGpx.Enabled;
  BtnSendTrip.Enabled := (TabMain.TabIndex = 1) and
                         TabTrips.Enabled;;

  BtnDeleteGpx.Enabled := (TabMain.TabIndex = 2);
  BtnDeleteTrip.Enabled := (TabMain.TabIndex = 3);
  BtnFixTrip.Enabled := (TabMain.TabIndex = 3);

  BtnOpen.Enabled := (TabMain.TabIndex > 0);
end;

end.
