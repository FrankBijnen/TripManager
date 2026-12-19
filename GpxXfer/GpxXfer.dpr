program GpxXfer;

{$R 'OpenLayers2.res' '..\CommonUnits\osm\Resources\OpenLayers2.rc'}
{$R 'TripManager_JS.res' '..\CommonUnits\osm\Resources\TripManager_JS.rc'}

uses
  System.StartUpCopy,
  FMX.Forms,
  GpxXferMain in 'GpxXferMain.pas' {TabbedForm},
  UnitAndMtp in 'UnitAndMtp.pas',
  UnitGpxXferUtils in 'UnitGpxXferUtils.pas',
  UnitLogCat in 'UnitLogCat.pas',
  UnitTripDefs in '..\CommonUnits\UnitTripDefs.pas',
  UnitStringUtils in '..\CommonUnits\UnitStringUtils.pas',
  UnitTripObjects in '..\CommonUnits\UnitTripObjects.pas',
  Xml.VerySimple in '..\CommonUnits\VerySimpleXml\Xml.VerySimple.pas',
  UnitVerySimpleXml in '..\CommonUnits\VerySimpleXml\UnitVerySimpleXml.pas',
  UnitGpxDefs in '..\CommonUnits\UnitGpxDefs.pas',
  UnitGpxObjects in '..\CommonUnits\UnitGpxObjects.pas',
  UnitProcessOptions in '..\CommonUnits\UnitProcessOptions.pas',
  UnitTripOverview in '..\CommonUnits\UnitTripOverview.pas',
  UnitAndGarmin in 'UnitAndGarmin.pas',
  UnitVehProfile in '..\CommonUnits\UnitVehProfile.pas',
  UnitOSMMap in '..\CommonUnits\osm\UnitOSMMap.pas',
  UnitBmp in '..\CommonUnits\UnitBmp.pas',
  UnitGpi in '..\CommonUnits\UnitGpi.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TTabbedForm, TabbedForm);
  Application.Run;
end.
