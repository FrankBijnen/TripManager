
unit Androidapi.JNI.Mtp;

interface

uses
  Androidapi.JNIBridge,
  Androidapi.JNI.App,
  Androidapi.JNI.Java.Security,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Os;

type
// ===== Forward declarations =====

  JUsbAccessory = interface;//android.hardware.usb.UsbAccessory
  JUsbConfiguration = interface;//android.hardware.usb.UsbConfiguration
  JUsbDevice = interface;//android.hardware.usb.UsbDevice
  JUsbDeviceConnection = interface;//android.hardware.usb.UsbDeviceConnection
  JUsbEndpoint = interface;//android.hardware.usb.UsbEndpoint
  JUsbInterface = interface;//android.hardware.usb.UsbInterface
  JUsbManager = interface;//android.hardware.usb.UsbManager
  JUsbRequest = interface;//android.hardware.usb.UsbRequest
  JULocale = interface;//android.icu.util.ULocale
  JULocale_AvailableType = interface;//android.icu.util.ULocale$AvailableType
  JULocale_Category = interface;//android.icu.util.ULocale$Category
  JMtpConstants = interface;//android.mtp.MtpConstants
  JMtpDevice = interface;//android.mtp.MtpDevice
  JMtpDeviceInfo = interface;//android.mtp.MtpDeviceInfo
  JMtpEvent = interface;//android.mtp.MtpEvent
  JMtpObjectInfo = interface;//android.mtp.MtpObjectInfo
  JMtpObjectInfo_Builder = interface;//android.mtp.MtpObjectInfo$Builder
  JMtpStorageInfo = interface;//android.mtp.MtpStorageInfo
  JUserPrincipal = interface;//java.nio.file.attribute.UserPrincipal
  JGroupPrincipal = interface;//java.nio.file.attribute.GroupPrincipal

// ===== Interface declarations =====

  JUsbAccessoryClass = interface(JObjectClass)
    ['{1D9B9887-3355-48AD-9E48-30EA6B124537}']
    {class} function _GetCREATOR: JParcelable_Creator; cdecl;
    {class} property CREATOR: JParcelable_Creator read _GetCREATOR;
  end;

  [JavaSignature('android/hardware/usb/UsbAccessory')]
  JUsbAccessory = interface(JObject)
    ['{083B13FB-2A1A-4659-BECD-9C245475B724}']
    function describeContents: Integer; cdecl;
    function equals(obj: JObject): Boolean; cdecl;
    function getDescription: JString; cdecl;
    function getManufacturer: JString; cdecl;
    function getModel: JString; cdecl;
    function getSerial: JString; cdecl;
    function getUri: JString; cdecl;
    function getVersion: JString; cdecl;
    function hashCode: Integer; cdecl;
    function toString: JString; cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJUsbAccessory = class(TJavaGenericImport<JUsbAccessoryClass, JUsbAccessory>) end;

  JUsbConfigurationClass = interface(JObjectClass)
    ['{98469519-6EAB-4A27-9B06-2C4A07DC51C8}']
    {class} function _GetCREATOR: JParcelable_Creator; cdecl;
    {class} property CREATOR: JParcelable_Creator read _GetCREATOR;
  end;

  [JavaSignature('android/hardware/usb/UsbConfiguration')]
  JUsbConfiguration = interface(JObject)
    ['{3CAF57A3-D977-4A31-BD15-1CFDE08316F5}']
    function describeContents: Integer; cdecl;
    function getId: Integer; cdecl;
    function getInterface(index: Integer): JUsbInterface; cdecl;
    function getInterfaceCount: Integer; cdecl;
    function getMaxPower: Integer; cdecl;
    function getName: JString; cdecl;
    function isRemoteWakeup: Boolean; cdecl;
    function isSelfPowered: Boolean; cdecl;
    function toString: JString; cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJUsbConfiguration = class(TJavaGenericImport<JUsbConfigurationClass, JUsbConfiguration>) end;

  JUsbDeviceClass = interface(JObjectClass)
    ['{23359F82-699F-48E1-B1DD-43DD18455D2D}']
    {class} function _GetCREATOR: JParcelable_Creator; cdecl;
    {class} function getDeviceId(name: JString): Integer; cdecl; overload;
    {class} function getDeviceName(id: Integer): JString; cdecl; overload;
    {class} property CREATOR: JParcelable_Creator read _GetCREATOR;
  end;

  [JavaSignature('android/hardware/usb/UsbDevice')]
  JUsbDevice = interface(JObject)
    ['{EAD5113C-AC54-4131-BED2-46F449FFD4B7}']
    function describeContents: Integer; cdecl;
    function equals(o: JObject): Boolean; cdecl;
    function getConfiguration(index: Integer): JUsbConfiguration; cdecl;
    function getConfigurationCount: Integer; cdecl;
    function getDeviceClass: Integer; cdecl;
    function getDeviceId: Integer; cdecl; overload;
    function getDeviceName: JString; cdecl; overload;
    function getDeviceProtocol: Integer; cdecl;
    function getDeviceSubclass: Integer; cdecl;
    function getInterface(index: Integer): JUsbInterface; cdecl;
    function getInterfaceCount: Integer; cdecl;
    function getManufacturerName: JString; cdecl;
    function getProductId: Integer; cdecl;
    function getProductName: JString; cdecl;
    function getSerialNumber: JString; cdecl;
    function getVendorId: Integer; cdecl;
    function getVersion: JString; cdecl;
    function hashCode: Integer; cdecl;
    function toString: JString; cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJUsbDevice = class(TJavaGenericImport<JUsbDeviceClass, JUsbDevice>) end;

  JUsbDeviceConnectionClass = interface(JObjectClass)
    ['{83888555-657F-42A1-9BC1-8B23E2F69899}']
  end;

  [JavaSignature('android/hardware/usb/UsbDeviceConnection')]
  JUsbDeviceConnection = interface(JObject)
    ['{6CC94621-8592-4C7F-B28A-2E644692B85A}']
    function bulkTransfer(endpoint: JUsbEndpoint; buffer: TJavaArray<Byte>; length: Integer; timeout: Integer): Integer; cdecl; overload;
    function bulkTransfer(endpoint: JUsbEndpoint; buffer: TJavaArray<Byte>; offset: Integer; length: Integer; timeout: Integer): Integer; cdecl; overload;
    function claimInterface(intf: JUsbInterface; force: Boolean): Boolean; cdecl;
    procedure close; cdecl;
    function controlTransfer(requestType: Integer; request: Integer; value: Integer; index: Integer; buffer: TJavaArray<Byte>; length: Integer; timeout: Integer): Integer; cdecl; overload;
    function controlTransfer(requestType: Integer; request: Integer; value: Integer; index: Integer; buffer: TJavaArray<Byte>; offset: Integer; length: Integer; timeout: Integer): Integer; cdecl; overload;
    function getFileDescriptor: Integer; cdecl;
    function getRawDescriptors: TJavaArray<Byte>; cdecl;
    function getSerial: JString; cdecl;
    function releaseInterface(intf: JUsbInterface): Boolean; cdecl;
    function requestWait: JUsbRequest; cdecl; overload;
    function requestWait(timeout: Int64): JUsbRequest; cdecl; overload;
    function setConfiguration(configuration: JUsbConfiguration): Boolean; cdecl;
    function setInterface(intf: JUsbInterface): Boolean; cdecl;
  end;
  TJUsbDeviceConnection = class(TJavaGenericImport<JUsbDeviceConnectionClass, JUsbDeviceConnection>) end;

  JUsbEndpointClass = interface(JObjectClass)
    ['{53DC559E-4126-4589-9CDF-681B6A461496}']
    {class} function _GetCREATOR: JParcelable_Creator; cdecl;
    {class} property CREATOR: JParcelable_Creator read _GetCREATOR;
  end;

  [JavaSignature('android/hardware/usb/UsbEndpoint')]
  JUsbEndpoint = interface(JObject)
    ['{A9A1F612-B537-4C37-8523-1B7AEADB1D43}']
    function describeContents: Integer; cdecl;
    function getAddress: Integer; cdecl;
    function getAttributes: Integer; cdecl;
    function getDirection: Integer; cdecl;
    function getEndpointNumber: Integer; cdecl;
    function getInterval: Integer; cdecl;
    function getMaxPacketSize: Integer; cdecl;
    function getType: Integer; cdecl;
    function toString: JString; cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJUsbEndpoint = class(TJavaGenericImport<JUsbEndpointClass, JUsbEndpoint>) end;

  JUsbInterfaceClass = interface(JObjectClass)
    ['{59313EE2-7603-4BBC-ACBC-4BC863D31B6C}']
    {class} function _GetCREATOR: JParcelable_Creator; cdecl;
    {class} property CREATOR: JParcelable_Creator read _GetCREATOR;
  end;

  [JavaSignature('android/hardware/usb/UsbInterface')]
  JUsbInterface = interface(JObject)
    ['{026556E6-07DF-422D-AF28-BC06795B91E7}']
    function describeContents: Integer; cdecl;
    function getAlternateSetting: Integer; cdecl;
    function getEndpoint(index: Integer): JUsbEndpoint; cdecl;
    function getEndpointCount: Integer; cdecl;
    function getId: Integer; cdecl;
    function getInterfaceClass: Integer; cdecl;
    function getInterfaceProtocol: Integer; cdecl;
    function getInterfaceSubclass: Integer; cdecl;
    function getName: JString; cdecl;
    function toString: JString; cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJUsbInterface = class(TJavaGenericImport<JUsbInterfaceClass, JUsbInterface>) end;

  JUsbManagerClass = interface(JObjectClass)
    ['{1048A6E9-E1B5-4DA5-A168-ED91E8DE5284}']
    {class} function _GetACTION_USB_ACCESSORY_ATTACHED: JString; cdecl;
    {class} function _GetACTION_USB_ACCESSORY_DETACHED: JString; cdecl;
    {class} function _GetACTION_USB_DEVICE_ATTACHED: JString; cdecl;
    {class} function _GetACTION_USB_DEVICE_DETACHED: JString; cdecl;
    {class} function _GetEXTRA_ACCESSORY: JString; cdecl;
    {class} function _GetEXTRA_DEVICE: JString; cdecl;
    {class} function _GetEXTRA_PERMISSION_GRANTED: JString; cdecl;
    {class} property ACTION_USB_ACCESSORY_ATTACHED: JString read _GetACTION_USB_ACCESSORY_ATTACHED;
    {class} property ACTION_USB_ACCESSORY_DETACHED: JString read _GetACTION_USB_ACCESSORY_DETACHED;
    {class} property ACTION_USB_DEVICE_ATTACHED: JString read _GetACTION_USB_DEVICE_ATTACHED;
    {class} property ACTION_USB_DEVICE_DETACHED: JString read _GetACTION_USB_DEVICE_DETACHED;
    {class} property EXTRA_ACCESSORY: JString read _GetEXTRA_ACCESSORY;
    {class} property EXTRA_DEVICE: JString read _GetEXTRA_DEVICE;
    {class} property EXTRA_PERMISSION_GRANTED: JString read _GetEXTRA_PERMISSION_GRANTED;
  end;

  [JavaSignature('android/hardware/usb/UsbManager')]
  JUsbManager = interface(JObject)
    ['{6F603A25-E816-4012-9B23-054B428A4A75}']
    function getAccessoryList: TJavaObjectArray<JUsbAccessory>; cdecl;
    function getDeviceList: JHashMap; cdecl;
    function hasPermission(accessory: JUsbAccessory): Boolean; cdecl; overload;
    function hasPermission(device: JUsbDevice): Boolean; cdecl; overload;
    function openAccessory(accessory: JUsbAccessory): JParcelFileDescriptor; cdecl;
    function openAccessoryInputStream(accessory: JUsbAccessory): JInputStream; cdecl;
    function openAccessoryOutputStream(accessory: JUsbAccessory): JOutputStream; cdecl;
    function openDevice(device: JUsbDevice): JUsbDeviceConnection; cdecl;
    procedure requestPermission(accessory: JUsbAccessory; pi: JPendingIntent); cdecl; overload;
    procedure requestPermission(device: JUsbDevice; pi: JPendingIntent); cdecl; overload;
  end;
  TJUsbManager = class(TJavaGenericImport<JUsbManagerClass, JUsbManager>) end;

  JUsbRequestClass = interface(JObjectClass)
    ['{8A8E6489-7B33-4CCC-B25E-2847FD29DA80}']
    {class} function init: JUsbRequest; cdecl;
  end;

  [JavaSignature('android/hardware/usb/UsbRequest')]
  JUsbRequest = interface(JObject)
    ['{C192EBAE-64F9-46FD-9E81-CB44E9D42FB1}']
    function cancel: Boolean; cdecl;
    procedure close; cdecl;
    function getClientData: JObject; cdecl;
    function getEndpoint: JUsbEndpoint; cdecl;
    function initialize(connection: JUsbDeviceConnection; endpoint: JUsbEndpoint): Boolean; cdecl;
    function queue(buffer: JByteBuffer): Boolean; cdecl; overload;
    function queue(buffer: JByteBuffer; length: Integer): Boolean; cdecl; overload;//Deprecated
    procedure setClientData(data: JObject); cdecl;
  end;
  TJUsbRequest = class(TJavaGenericImport<JUsbRequestClass, JUsbRequest>) end;

  JULocaleClass = interface(JObjectClass)
    ['{F1371E5B-1B55-4D2A-B747-0FCB0F988365}']
    {class} function _GetCANADA: JULocale; cdecl;
    {class} function _GetCANADA_FRENCH: JULocale; cdecl;
    {class} function _GetCHINA: JULocale; cdecl;
    {class} function _GetCHINESE: JULocale; cdecl;
    {class} function _GetENGLISH: JULocale; cdecl;
    {class} function _GetFRANCE: JULocale; cdecl;
    {class} function _GetFRENCH: JULocale; cdecl;
    {class} function _GetGERMAN: JULocale; cdecl;
    {class} function _GetGERMANY: JULocale; cdecl;
    {class} function _GetITALIAN: JULocale; cdecl;
    {class} function _GetITALY: JULocale; cdecl;
    {class} function _GetJAPAN: JULocale; cdecl;
    {class} function _GetJAPANESE: JULocale; cdecl;
    {class} function _GetKOREA: JULocale; cdecl;
    {class} function _GetKOREAN: JULocale; cdecl;
    {class} function _GetPRC: JULocale; cdecl;
    {class} function _GetPRIVATE_USE_EXTENSION: Char; cdecl;
    {class} function _GetROOT: JULocale; cdecl;
    {class} function _GetSIMPLIFIED_CHINESE: JULocale; cdecl;
    {class} function _GetTAIWAN: JULocale; cdecl;
    {class} function _GetTRADITIONAL_CHINESE: JULocale; cdecl;
    {class} function _GetUK: JULocale; cdecl;
    {class} function _GetUNICODE_LOCALE_EXTENSION: Char; cdecl;
    {class} function _GetUS: JULocale; cdecl;
    {class} function init(localeID: JString): JULocale; cdecl; overload;
    {class} function init(a: JString; b: JString): JULocale; cdecl; overload;
    {class} function init(a: JString; b: JString; c: JString): JULocale; cdecl; overload;
    {class} function acceptLanguage(acceptLanguageList: TJavaObjectArray<JULocale>; availableLocales: TJavaObjectArray<JULocale>; fallback: TJavaArray<Boolean>): JULocale; cdecl; overload;
    {class} function acceptLanguage(acceptLanguageList: TJavaObjectArray<JULocale>; fallback: TJavaArray<Boolean>): JULocale; cdecl; overload;
    {class} function acceptLanguage(acceptLanguageList: JString; availableLocales: TJavaObjectArray<JULocale>; fallback: TJavaArray<Boolean>): JULocale; cdecl; overload;
    {class} function acceptLanguage(acceptLanguageList: JString; fallback: TJavaArray<Boolean>): JULocale; cdecl; overload;
    {class} function addLikelySubtags(loc: JULocale): JULocale; cdecl;
    {class} function canonicalize(localeID: JString): JString; cdecl;
    {class} function createCanonical(locale: JULocale): JULocale; cdecl; overload;
    {class} function createCanonical(nonCanonicalID: JString): JULocale; cdecl; overload;
    {class} function forLanguageTag(languageTag: JString): JULocale; cdecl;
    {class} function forLocale(loc: JLocale): JULocale; cdecl;
    {class} function getAvailableLocales: TJavaObjectArray<JULocale>; cdecl;
    {class} function getAvailableLocalesByType(type_: JULocale_AvailableType): JCollection; cdecl;
    {class} function getBaseName(localeID: JString): JString; cdecl; overload;
    {class} function getCountry(localeID: JString): JString; cdecl; overload;
    {class} function getDefault: JULocale; cdecl; overload;
    {class} function getDefault(category: JULocale_Category): JULocale; cdecl; overload;
    {class} function getDisplayCountry(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayCountry(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayKeyword(keyword: JString): JString; cdecl; overload;
    {class} function getDisplayKeyword(keyword: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayKeyword(keyword: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayKeywordValue(localeID: JString; keyword: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayKeywordValue(localeID: JString; keyword: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayLanguage(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayLanguage(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayLanguageWithDialect(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayLanguageWithDialect(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayName(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayName(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayNameWithDialect(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayNameWithDialect(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayScript(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayScript(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getDisplayVariant(localeID: JString; displayLocale: JULocale): JString; cdecl; overload;
    {class} function getDisplayVariant(localeID: JString; displayLocaleID: JString): JString; cdecl; overload;
    {class} function getFallback(localeID: JString): JString; cdecl; overload;
    {class} function getISO3Country(localeID: JString): JString; cdecl; overload;
    {class} function getISO3Language(localeID: JString): JString; cdecl; overload;
    {class} function getISOCountries: TJavaObjectArray<JString>; cdecl;
    {class} function getISOLanguages: TJavaObjectArray<JString>; cdecl;
    {class} function getKeywordValue(localeID: JString; keywordName: JString): JString; cdecl; overload;
    {class} function getKeywords(localeID: JString): JIterator; cdecl; overload;
    {class} function getLanguage(localeID: JString): JString; cdecl; overload;
    {class} function getName(localeID: JString): JString; cdecl; overload;
    {class} function getScript(localeID: JString): JString; cdecl; overload;
    {class} function getVariant(localeID: JString): JString; cdecl; overload;
    {class} function minimizeSubtags(loc: JULocale): JULocale; cdecl;
    {class} function setKeywordValue(localeID: JString; keyword: JString; value: JString): JString; cdecl; overload;
    {class} function toLegacyKey(keyword: JString): JString; cdecl;
    {class} function toLegacyType(keyword: JString; value: JString): JString; cdecl;
    {class} function toUnicodeLocaleKey(keyword: JString): JString; cdecl;
    {class} function toUnicodeLocaleType(keyword: JString; value: JString): JString; cdecl;
    {class} property CANADA: JULocale read _GetCANADA;
    {class} property CANADA_FRENCH: JULocale read _GetCANADA_FRENCH;
    {class} property CHINA: JULocale read _GetCHINA;
    {class} property CHINESE: JULocale read _GetCHINESE;
    {class} property ENGLISH: JULocale read _GetENGLISH;
    {class} property FRANCE: JULocale read _GetFRANCE;
    {class} property FRENCH: JULocale read _GetFRENCH;
    {class} property GERMAN: JULocale read _GetGERMAN;
    {class} property GERMANY: JULocale read _GetGERMANY;
    {class} property ITALIAN: JULocale read _GetITALIAN;
    {class} property ITALY: JULocale read _GetITALY;
    {class} property JAPAN: JULocale read _GetJAPAN;
    {class} property JAPANESE: JULocale read _GetJAPANESE;
    {class} property KOREA: JULocale read _GetKOREA;
    {class} property KOREAN: JULocale read _GetKOREAN;
    {class} property PRC: JULocale read _GetPRC;
    {class} property PRIVATE_USE_EXTENSION: Char read _GetPRIVATE_USE_EXTENSION;
    {class} property ROOT: JULocale read _GetROOT;
    {class} property SIMPLIFIED_CHINESE: JULocale read _GetSIMPLIFIED_CHINESE;
    {class} property TAIWAN: JULocale read _GetTAIWAN;
    {class} property TRADITIONAL_CHINESE: JULocale read _GetTRADITIONAL_CHINESE;
    {class} property UK: JULocale read _GetUK;
    {class} property UNICODE_LOCALE_EXTENSION: Char read _GetUNICODE_LOCALE_EXTENSION;
    {class} property US: JULocale read _GetUS;
  end;

  [JavaSignature('android/icu/util/ULocale')]
  JULocale = interface(JObject)
    ['{2D2A3A39-79FB-4393-A3C4-06738C0DB270}']
    function clone: JObject; cdecl;
    function compareTo(other: JULocale): Integer; cdecl;
    function equals(obj: JObject): Boolean; cdecl;
    function getBaseName: JString; cdecl; overload;
    function getCharacterOrientation: JString; cdecl;
    function getCountry: JString; cdecl; overload;
    function getDisplayCountry: JString; cdecl; overload;
    function getDisplayCountry(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayKeywordValue(keyword: JString): JString; cdecl; overload;
    function getDisplayKeywordValue(keyword: JString; displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayLanguage: JString; cdecl; overload;
    function getDisplayLanguage(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayLanguageWithDialect: JString; cdecl; overload;
    function getDisplayLanguageWithDialect(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayName: JString; cdecl; overload;
    function getDisplayName(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayNameWithDialect: JString; cdecl; overload;
    function getDisplayNameWithDialect(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayScript: JString; cdecl; overload;
    function getDisplayScript(displayLocale: JULocale): JString; cdecl; overload;
    function getDisplayVariant: JString; cdecl; overload;
    function getDisplayVariant(displayLocale: JULocale): JString; cdecl; overload;
    function getExtension(key: Char): JString; cdecl;
    function getExtensionKeys: JSet; cdecl;
    function getFallback: JULocale; cdecl; overload;
    function getISO3Country: JString; cdecl; overload;
    function getISO3Language: JString; cdecl; overload;
    function getKeywordValue(keywordName: JString): JString; cdecl; overload;
    function getKeywords: JIterator; cdecl; overload;
    function getLanguage: JString; cdecl; overload;
    function getLineOrientation: JString; cdecl;
    function getName: JString; cdecl; overload;
    function getScript: JString; cdecl; overload;
    function getUnicodeLocaleAttributes: JSet; cdecl;
    function getUnicodeLocaleKeys: JSet; cdecl;
    function getUnicodeLocaleType(key: JString): JString; cdecl;
    function getVariant: JString; cdecl; overload;
    function hashCode: Integer; cdecl;
    function isRightToLeft: Boolean; cdecl;
    function setKeywordValue(keyword: JString; value: JString): JULocale; cdecl; overload;
    function toLanguageTag: JString; cdecl;
    function toLocale: JLocale; cdecl;
    function toString: JString; cdecl;
  end;
  TJULocale = class(TJavaGenericImport<JULocaleClass, JULocale>) end;

  JULocale_AvailableTypeClass = interface(JEnumClass)
    ['{E0DA8714-EF50-4E2A-9B18-466AA5A44A38}']
    {class} function _GetDEFAULT: JULocale_AvailableType; cdecl;
    {class} function _GetONLY_LEGACY_ALIASES: JULocale_AvailableType; cdecl;
    {class} function _GetWITH_LEGACY_ALIASES: JULocale_AvailableType; cdecl;
    {class} function valueOf(name: JString): JULocale_AvailableType; cdecl;
    {class} function values: TJavaObjectArray<JULocale_AvailableType>; cdecl;
    {class} property DEFAULT: JULocale_AvailableType read _GetDEFAULT;
    {class} property ONLY_LEGACY_ALIASES: JULocale_AvailableType read _GetONLY_LEGACY_ALIASES;
    {class} property WITH_LEGACY_ALIASES: JULocale_AvailableType read _GetWITH_LEGACY_ALIASES;
  end;

  [JavaSignature('android/icu/util/ULocale$AvailableType')]
  JULocale_AvailableType = interface(JEnum)
    ['{D4A72408-BDF1-4B18-8B73-02818F42B883}']
  end;
  TJULocale_AvailableType = class(TJavaGenericImport<JULocale_AvailableTypeClass, JULocale_AvailableType>) end;

  JULocale_CategoryClass = interface(JEnumClass)
    ['{2A1B1561-F979-4CC0-B181-70EAF90E0C42}']
    {class} function _GetDISPLAY: JULocale_Category; cdecl;
    {class} function _GetFORMAT: JULocale_Category; cdecl;
    {class} function valueOf(name: JString): JULocale_Category; cdecl;
    {class} function values: TJavaObjectArray<JULocale_Category>; cdecl;
    {class} property DISPLAY: JULocale_Category read _GetDISPLAY;
    {class} property FORMAT: JULocale_Category read _GetFORMAT;
  end;

  [JavaSignature('android/icu/util/ULocale$Category')]
  JULocale_Category = interface(JEnum)
    ['{DF754990-B298-414D-A2B8-31A80E41E5D1}']
  end;
  TJULocale_Category = class(TJavaGenericImport<JULocale_CategoryClass, JULocale_Category>) end;

  JMtpConstantsClass = interface(JObjectClass)
    ['{EC5BA041-619C-4A93-80A2-C82337DDC7B9}']
    {class} function _GetASSOCIATION_TYPE_GENERIC_FOLDER: Integer; cdecl;
    {class} function _GetFORMAT_3GP_CONTAINER: Integer; cdecl;
    {class} function _GetFORMAT_AAC: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_AUDIO_ALBUM: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_AUDIO_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_AV_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_DOCUMENT: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_IMAGE_ALBUM: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_MEDIACAST: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_MULTIMEDIA_ALBUM: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_VIDEO_ALBUM: Integer; cdecl;
    {class} function _GetFORMAT_ABSTRACT_VIDEO_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_AIFF: Integer; cdecl;
    {class} function _GetFORMAT_ASF: Integer; cdecl;
    {class} function _GetFORMAT_ASSOCIATION: Integer; cdecl;
    {class} function _GetFORMAT_ASX_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_AUDIBLE: Integer; cdecl;
    {class} function _GetFORMAT_AVI: Integer; cdecl;
    {class} function _GetFORMAT_BMP: Integer; cdecl;
    {class} function _GetFORMAT_DEFINED: Integer; cdecl;
    {class} function _GetFORMAT_DNG: Integer; cdecl;
    {class} function _GetFORMAT_DPOF: Integer; cdecl;
    {class} function _GetFORMAT_EXECUTABLE: Integer; cdecl;
    {class} function _GetFORMAT_EXIF_JPEG: Integer; cdecl;
    {class} function _GetFORMAT_FLAC: Integer; cdecl;
    {class} function _GetFORMAT_GIF: Integer; cdecl;
    {class} function _GetFORMAT_HTML: Integer; cdecl;
    {class} function _GetFORMAT_JFIF: Integer; cdecl;
    {class} function _GetFORMAT_JP2: Integer; cdecl;
    {class} function _GetFORMAT_JPX: Integer; cdecl;
    {class} function _GetFORMAT_M3U_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_MP2: Integer; cdecl;
    {class} function _GetFORMAT_MP3: Integer; cdecl;
    {class} function _GetFORMAT_MP4_CONTAINER: Integer; cdecl;
    {class} function _GetFORMAT_MPEG: Integer; cdecl;
    {class} function _GetFORMAT_MPL_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_MS_EXCEL_SPREADSHEET: Integer; cdecl;
    {class} function _GetFORMAT_MS_POWERPOINT_PRESENTATION: Integer; cdecl;
    {class} function _GetFORMAT_MS_WORD_DOCUMENT: Integer; cdecl;
    {class} function _GetFORMAT_OGG: Integer; cdecl;
    {class} function _GetFORMAT_PICT: Integer; cdecl;
    {class} function _GetFORMAT_PLS_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_PNG: Integer; cdecl;
    {class} function _GetFORMAT_SCRIPT: Integer; cdecl;
    {class} function _GetFORMAT_TEXT: Integer; cdecl;
    {class} function _GetFORMAT_TIFF: Integer; cdecl;
    {class} function _GetFORMAT_TIFF_EP: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED_AUDIO: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED_COLLECTION: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED_DOCUMENT: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED_FIRMWARE: Integer; cdecl;
    {class} function _GetFORMAT_UNDEFINED_VIDEO: Integer; cdecl;
    {class} function _GetFORMAT_WAV: Integer; cdecl;
    {class} function _GetFORMAT_WINDOWS_IMAGE_FORMAT: Integer; cdecl;
    {class} function _GetFORMAT_WMA: Integer; cdecl;
    {class} function _GetFORMAT_WMV: Integer; cdecl;
    {class} function _GetFORMAT_WPL_PLAYLIST: Integer; cdecl;
    {class} function _GetFORMAT_XML_DOCUMENT: Integer; cdecl;
    {class} function _GetOPERATION_CLOSE_SESSION: Integer; cdecl;
    {class} function _GetOPERATION_COPY_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_DELETE_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_FORMAT_STORE: Integer; cdecl;
    {class} function _GetOPERATION_GET_DEVICE_INFO: Integer; cdecl;
    {class} function _GetOPERATION_GET_DEVICE_PROP_DESC: Integer; cdecl;
    {class} function _GetOPERATION_GET_DEVICE_PROP_VALUE: Integer; cdecl;
    {class} function _GetOPERATION_GET_NUM_OBJECTS: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_HANDLES: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_INFO: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_PROPS_SUPPORTED: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_PROP_DESC: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_PROP_VALUE: Integer; cdecl;
    {class} function _GetOPERATION_GET_OBJECT_REFERENCES: Integer; cdecl;
    {class} function _GetOPERATION_GET_PARTIAL_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_GET_PARTIAL_OBJECT_64: Integer; cdecl;
    {class} function _GetOPERATION_GET_STORAGE_INFO: Integer; cdecl;
    {class} function _GetOPERATION_GET_STORAGE_I_DS: Integer; cdecl;
    {class} function _GetOPERATION_GET_THUMB: Integer; cdecl;
    {class} function _GetOPERATION_INITIATE_CAPTURE: Integer; cdecl;
    {class} function _GetOPERATION_INITIATE_OPEN_CAPTURE: Integer; cdecl;
    {class} function _GetOPERATION_MOVE_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_OPEN_SESSION: Integer; cdecl;
    {class} function _GetOPERATION_POWER_DOWN: Integer; cdecl;
    {class} function _GetOPERATION_RESET_DEVICE: Integer; cdecl;
    {class} function _GetOPERATION_RESET_DEVICE_PROP_VALUE: Integer; cdecl;
    {class} function _GetOPERATION_SELF_TEST: Integer; cdecl;
    {class} function _GetOPERATION_SEND_OBJECT: Integer; cdecl;
    {class} function _GetOPERATION_SEND_OBJECT_INFO: Integer; cdecl;
    {class} function _GetOPERATION_SET_DEVICE_PROP_VALUE: Integer; cdecl;
    {class} function _GetOPERATION_SET_OBJECT_PROP_VALUE: Integer; cdecl;
    {class} function _GetOPERATION_SET_OBJECT_PROTECTION: Integer; cdecl;
    {class} function _GetOPERATION_SET_OBJECT_REFERENCES: Integer; cdecl;
    {class} function _GetOPERATION_SKIP: Integer; cdecl;
    {class} function _GetOPERATION_TERMINATE_OPEN_CAPTURE: Integer; cdecl;
    {class} function _GetPROTECTION_STATUS_NONE: Integer; cdecl;
    {class} function _GetPROTECTION_STATUS_NON_TRANSFERABLE_DATA: Integer; cdecl;
    {class} function _GetPROTECTION_STATUS_READ_ONLY: Integer; cdecl;
    {class} function _GetPROTECTION_STATUS_READ_ONLY_DATA: Integer; cdecl;
    {class} function init: JMtpConstants; cdecl;
    {class} function isAbstractObject(format: Integer): Boolean; cdecl;
    {class} property ASSOCIATION_TYPE_GENERIC_FOLDER: Integer read _GetASSOCIATION_TYPE_GENERIC_FOLDER;
    {class} property FORMAT_3GP_CONTAINER: Integer read _GetFORMAT_3GP_CONTAINER;
    {class} property FORMAT_AAC: Integer read _GetFORMAT_AAC;
    {class} property FORMAT_ABSTRACT_AUDIO_ALBUM: Integer read _GetFORMAT_ABSTRACT_AUDIO_ALBUM;
    {class} property FORMAT_ABSTRACT_AUDIO_PLAYLIST: Integer read _GetFORMAT_ABSTRACT_AUDIO_PLAYLIST;
    {class} property FORMAT_ABSTRACT_AV_PLAYLIST: Integer read _GetFORMAT_ABSTRACT_AV_PLAYLIST;
    {class} property FORMAT_ABSTRACT_DOCUMENT: Integer read _GetFORMAT_ABSTRACT_DOCUMENT;
    {class} property FORMAT_ABSTRACT_IMAGE_ALBUM: Integer read _GetFORMAT_ABSTRACT_IMAGE_ALBUM;
    {class} property FORMAT_ABSTRACT_MEDIACAST: Integer read _GetFORMAT_ABSTRACT_MEDIACAST;
    {class} property FORMAT_ABSTRACT_MULTIMEDIA_ALBUM: Integer read _GetFORMAT_ABSTRACT_MULTIMEDIA_ALBUM;
    {class} property FORMAT_ABSTRACT_VIDEO_ALBUM: Integer read _GetFORMAT_ABSTRACT_VIDEO_ALBUM;
    {class} property FORMAT_ABSTRACT_VIDEO_PLAYLIST: Integer read _GetFORMAT_ABSTRACT_VIDEO_PLAYLIST;
    {class} property FORMAT_AIFF: Integer read _GetFORMAT_AIFF;
    {class} property FORMAT_ASF: Integer read _GetFORMAT_ASF;
    {class} property FORMAT_ASSOCIATION: Integer read _GetFORMAT_ASSOCIATION;
    {class} property FORMAT_ASX_PLAYLIST: Integer read _GetFORMAT_ASX_PLAYLIST;
    {class} property FORMAT_AUDIBLE: Integer read _GetFORMAT_AUDIBLE;
    {class} property FORMAT_AVI: Integer read _GetFORMAT_AVI;
    {class} property FORMAT_BMP: Integer read _GetFORMAT_BMP;
    {class} property FORMAT_DEFINED: Integer read _GetFORMAT_DEFINED;
    {class} property FORMAT_DNG: Integer read _GetFORMAT_DNG;
    {class} property FORMAT_DPOF: Integer read _GetFORMAT_DPOF;
    {class} property FORMAT_EXECUTABLE: Integer read _GetFORMAT_EXECUTABLE;
    {class} property FORMAT_EXIF_JPEG: Integer read _GetFORMAT_EXIF_JPEG;
    {class} property FORMAT_FLAC: Integer read _GetFORMAT_FLAC;
    {class} property FORMAT_GIF: Integer read _GetFORMAT_GIF;
    {class} property FORMAT_HTML: Integer read _GetFORMAT_HTML;
    {class} property FORMAT_JFIF: Integer read _GetFORMAT_JFIF;
    {class} property FORMAT_JP2: Integer read _GetFORMAT_JP2;
    {class} property FORMAT_JPX: Integer read _GetFORMAT_JPX;
    {class} property FORMAT_M3U_PLAYLIST: Integer read _GetFORMAT_M3U_PLAYLIST;
    {class} property FORMAT_MP2: Integer read _GetFORMAT_MP2;
    {class} property FORMAT_MP3: Integer read _GetFORMAT_MP3;
    {class} property FORMAT_MP4_CONTAINER: Integer read _GetFORMAT_MP4_CONTAINER;
    {class} property FORMAT_MPEG: Integer read _GetFORMAT_MPEG;
    {class} property FORMAT_MPL_PLAYLIST: Integer read _GetFORMAT_MPL_PLAYLIST;
    {class} property FORMAT_MS_EXCEL_SPREADSHEET: Integer read _GetFORMAT_MS_EXCEL_SPREADSHEET;
    {class} property FORMAT_MS_POWERPOINT_PRESENTATION: Integer read _GetFORMAT_MS_POWERPOINT_PRESENTATION;
    {class} property FORMAT_MS_WORD_DOCUMENT: Integer read _GetFORMAT_MS_WORD_DOCUMENT;
    {class} property FORMAT_OGG: Integer read _GetFORMAT_OGG;
    {class} property FORMAT_PICT: Integer read _GetFORMAT_PICT;
    {class} property FORMAT_PLS_PLAYLIST: Integer read _GetFORMAT_PLS_PLAYLIST;
    {class} property FORMAT_PNG: Integer read _GetFORMAT_PNG;
    {class} property FORMAT_SCRIPT: Integer read _GetFORMAT_SCRIPT;
    {class} property FORMAT_TEXT: Integer read _GetFORMAT_TEXT;
    {class} property FORMAT_TIFF: Integer read _GetFORMAT_TIFF;
    {class} property FORMAT_TIFF_EP: Integer read _GetFORMAT_TIFF_EP;
    {class} property FORMAT_UNDEFINED: Integer read _GetFORMAT_UNDEFINED;
    {class} property FORMAT_UNDEFINED_AUDIO: Integer read _GetFORMAT_UNDEFINED_AUDIO;
    {class} property FORMAT_UNDEFINED_COLLECTION: Integer read _GetFORMAT_UNDEFINED_COLLECTION;
    {class} property FORMAT_UNDEFINED_DOCUMENT: Integer read _GetFORMAT_UNDEFINED_DOCUMENT;
    {class} property FORMAT_UNDEFINED_FIRMWARE: Integer read _GetFORMAT_UNDEFINED_FIRMWARE;
    {class} property FORMAT_UNDEFINED_VIDEO: Integer read _GetFORMAT_UNDEFINED_VIDEO;
    {class} property FORMAT_WAV: Integer read _GetFORMAT_WAV;
    {class} property FORMAT_WINDOWS_IMAGE_FORMAT: Integer read _GetFORMAT_WINDOWS_IMAGE_FORMAT;
    {class} property FORMAT_WMA: Integer read _GetFORMAT_WMA;
    {class} property FORMAT_WMV: Integer read _GetFORMAT_WMV;
    {class} property FORMAT_WPL_PLAYLIST: Integer read _GetFORMAT_WPL_PLAYLIST;
    {class} property FORMAT_XML_DOCUMENT: Integer read _GetFORMAT_XML_DOCUMENT;
    {class} property OPERATION_CLOSE_SESSION: Integer read _GetOPERATION_CLOSE_SESSION;
    {class} property OPERATION_COPY_OBJECT: Integer read _GetOPERATION_COPY_OBJECT;
    {class} property OPERATION_DELETE_OBJECT: Integer read _GetOPERATION_DELETE_OBJECT;
    {class} property OPERATION_FORMAT_STORE: Integer read _GetOPERATION_FORMAT_STORE;
    {class} property OPERATION_GET_DEVICE_INFO: Integer read _GetOPERATION_GET_DEVICE_INFO;
    {class} property OPERATION_GET_DEVICE_PROP_DESC: Integer read _GetOPERATION_GET_DEVICE_PROP_DESC;
    {class} property OPERATION_GET_DEVICE_PROP_VALUE: Integer read _GetOPERATION_GET_DEVICE_PROP_VALUE;
    {class} property OPERATION_GET_NUM_OBJECTS: Integer read _GetOPERATION_GET_NUM_OBJECTS;
    {class} property OPERATION_GET_OBJECT: Integer read _GetOPERATION_GET_OBJECT;
    {class} property OPERATION_GET_OBJECT_HANDLES: Integer read _GetOPERATION_GET_OBJECT_HANDLES;
    {class} property OPERATION_GET_OBJECT_INFO: Integer read _GetOPERATION_GET_OBJECT_INFO;
    {class} property OPERATION_GET_OBJECT_PROPS_SUPPORTED: Integer read _GetOPERATION_GET_OBJECT_PROPS_SUPPORTED;
    {class} property OPERATION_GET_OBJECT_PROP_DESC: Integer read _GetOPERATION_GET_OBJECT_PROP_DESC;
    {class} property OPERATION_GET_OBJECT_PROP_VALUE: Integer read _GetOPERATION_GET_OBJECT_PROP_VALUE;
    {class} property OPERATION_GET_OBJECT_REFERENCES: Integer read _GetOPERATION_GET_OBJECT_REFERENCES;
    {class} property OPERATION_GET_PARTIAL_OBJECT: Integer read _GetOPERATION_GET_PARTIAL_OBJECT;
    {class} property OPERATION_GET_PARTIAL_OBJECT_64: Integer read _GetOPERATION_GET_PARTIAL_OBJECT_64;
    {class} property OPERATION_GET_STORAGE_INFO: Integer read _GetOPERATION_GET_STORAGE_INFO;
    {class} property OPERATION_GET_STORAGE_I_DS: Integer read _GetOPERATION_GET_STORAGE_I_DS;
    {class} property OPERATION_GET_THUMB: Integer read _GetOPERATION_GET_THUMB;
    {class} property OPERATION_INITIATE_CAPTURE: Integer read _GetOPERATION_INITIATE_CAPTURE;
    {class} property OPERATION_INITIATE_OPEN_CAPTURE: Integer read _GetOPERATION_INITIATE_OPEN_CAPTURE;
    {class} property OPERATION_MOVE_OBJECT: Integer read _GetOPERATION_MOVE_OBJECT;
    {class} property OPERATION_OPEN_SESSION: Integer read _GetOPERATION_OPEN_SESSION;
    {class} property OPERATION_POWER_DOWN: Integer read _GetOPERATION_POWER_DOWN;
    {class} property OPERATION_RESET_DEVICE: Integer read _GetOPERATION_RESET_DEVICE;
    {class} property OPERATION_RESET_DEVICE_PROP_VALUE: Integer read _GetOPERATION_RESET_DEVICE_PROP_VALUE;
    {class} property OPERATION_SELF_TEST: Integer read _GetOPERATION_SELF_TEST;
    {class} property OPERATION_SEND_OBJECT: Integer read _GetOPERATION_SEND_OBJECT;
    {class} property OPERATION_SEND_OBJECT_INFO: Integer read _GetOPERATION_SEND_OBJECT_INFO;
    {class} property OPERATION_SET_DEVICE_PROP_VALUE: Integer read _GetOPERATION_SET_DEVICE_PROP_VALUE;
    {class} property OPERATION_SET_OBJECT_PROP_VALUE: Integer read _GetOPERATION_SET_OBJECT_PROP_VALUE;
    {class} property OPERATION_SET_OBJECT_PROTECTION: Integer read _GetOPERATION_SET_OBJECT_PROTECTION;
    {class} property OPERATION_SET_OBJECT_REFERENCES: Integer read _GetOPERATION_SET_OBJECT_REFERENCES;
    {class} property OPERATION_SKIP: Integer read _GetOPERATION_SKIP;
    {class} property OPERATION_TERMINATE_OPEN_CAPTURE: Integer read _GetOPERATION_TERMINATE_OPEN_CAPTURE;
    {class} property PROTECTION_STATUS_NONE: Integer read _GetPROTECTION_STATUS_NONE;
    {class} property PROTECTION_STATUS_NON_TRANSFERABLE_DATA: Integer read _GetPROTECTION_STATUS_NON_TRANSFERABLE_DATA;
    {class} property PROTECTION_STATUS_READ_ONLY: Integer read _GetPROTECTION_STATUS_READ_ONLY;
    {class} property PROTECTION_STATUS_READ_ONLY_DATA: Integer read _GetPROTECTION_STATUS_READ_ONLY_DATA;
  end;

  [JavaSignature('android/mtp/MtpConstants')]
  JMtpConstants = interface(JObject)
    ['{35317213-A18E-475C-B477-8C4841718F0D}']
  end;
  TJMtpConstants = class(TJavaGenericImport<JMtpConstantsClass, JMtpConstants>) end;

  JMtpDeviceClass = interface(JObjectClass)
    ['{F7C5A2C4-6432-4758-83D0-87C1399DDA7C}']
    {class} function init(device: JUsbDevice): JMtpDevice; cdecl;
  end;

  [JavaSignature('android/mtp/MtpDevice')]
  JMtpDevice = interface(JObject)
    ['{A39C1528-C301-405A-8122-22D8BCAA16F9}']
    procedure close; cdecl;
    function deleteObject(objectHandle: Integer): Boolean; cdecl;
    function getDeviceId: Integer; cdecl;
    function getDeviceInfo: JMtpDeviceInfo; cdecl;
    function getDeviceName: JString; cdecl;
    function getObject(objectHandle: Integer; objectSize: Integer): TJavaArray<Byte>; cdecl;
    function getObjectHandles(storageId: Integer; format: Integer; objectHandle: Integer): TJavaArray<Integer>; cdecl;
    function getObjectInfo(objectHandle: Integer): JMtpObjectInfo; cdecl;
    function getParent(objectHandle: Integer): Int64; cdecl;
    function getPartialObject(objectHandle: Integer; offset: Int64; size: Int64; buffer: TJavaArray<Byte>): Int64; cdecl;
    function getPartialObject64(objectHandle: Integer; offset: Int64; size: Int64; buffer: TJavaArray<Byte>): Int64; cdecl;
    function getStorageId(objectHandle: Integer): Int64; cdecl;
    function getStorageIds: TJavaArray<Integer>; cdecl;
    function getStorageInfo(storageId: Integer): JMtpStorageInfo; cdecl;
    function getThumbnail(objectHandle: Integer): TJavaArray<Byte>; cdecl;
    function importFile(objectHandle: Integer; descriptor: JParcelFileDescriptor): Boolean; cdecl; overload;
    function importFile(objectHandle: Integer; destPath: JString): Boolean; cdecl; overload;
    function open(connection: JUsbDeviceConnection): Boolean; cdecl;
    function readEvent(signal: JCancellationSignal): JMtpEvent; cdecl;
    function sendObject(objectHandle: Integer; size: Int64; descriptor: JParcelFileDescriptor): Boolean; cdecl;
    function sendObjectInfo(info: JMtpObjectInfo): JMtpObjectInfo; cdecl;
    function toString: JString; cdecl;
  end;
  TJMtpDevice = class(TJavaGenericImport<JMtpDeviceClass, JMtpDevice>) end;

  JMtpDeviceInfoClass = interface(JObjectClass)
    ['{365B5F68-C2B0-4BE1-B93E-2DABFAD4CA40}']
  end;

  [JavaSignature('android/mtp/MtpDeviceInfo')]
  JMtpDeviceInfo = interface(JObject)
    ['{9D7F7F2A-3B4A-4E32-8D0D-32A90D897F94}']
    function getEventsSupported: TJavaArray<Integer>; cdecl;
    function getManufacturer: JString; cdecl;
    function getModel: JString; cdecl;
    function getOperationsSupported: TJavaArray<Integer>; cdecl;
    function getSerialNumber: JString; cdecl;
    function getVersion: JString; cdecl;
    function isEventSupported(code: Integer): Boolean; cdecl;
    function isOperationSupported(code: Integer): Boolean; cdecl;
  end;
  TJMtpDeviceInfo = class(TJavaGenericImport<JMtpDeviceInfoClass, JMtpDeviceInfo>) end;

  JMtpEventClass = interface(JObjectClass)
    ['{CF4954F3-4AA4-46E3-BF9E-2A074BCE6AE4}']
    {class} function _GetEVENT_CANCEL_TRANSACTION: Integer; cdecl;
    {class} function _GetEVENT_CAPTURE_COMPLETE: Integer; cdecl;
    {class} function _GetEVENT_DEVICE_INFO_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_DEVICE_PROP_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_DEVICE_RESET: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_ADDED: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_INFO_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_PROP_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_PROP_DESC_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_REFERENCES_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_OBJECT_REMOVED: Integer; cdecl;
    {class} function _GetEVENT_REQUEST_OBJECT_TRANSFER: Integer; cdecl;
    {class} function _GetEVENT_STORAGE_INFO_CHANGED: Integer; cdecl;
    {class} function _GetEVENT_STORE_ADDED: Integer; cdecl;
    {class} function _GetEVENT_STORE_FULL: Integer; cdecl;
    {class} function _GetEVENT_STORE_REMOVED: Integer; cdecl;
    {class} function _GetEVENT_UNDEFINED: Integer; cdecl;
    {class} function _GetEVENT_UNREPORTED_STATUS: Integer; cdecl;
    {class} property EVENT_CANCEL_TRANSACTION: Integer read _GetEVENT_CANCEL_TRANSACTION;
    {class} property EVENT_CAPTURE_COMPLETE: Integer read _GetEVENT_CAPTURE_COMPLETE;
    {class} property EVENT_DEVICE_INFO_CHANGED: Integer read _GetEVENT_DEVICE_INFO_CHANGED;
    {class} property EVENT_DEVICE_PROP_CHANGED: Integer read _GetEVENT_DEVICE_PROP_CHANGED;
    {class} property EVENT_DEVICE_RESET: Integer read _GetEVENT_DEVICE_RESET;
    {class} property EVENT_OBJECT_ADDED: Integer read _GetEVENT_OBJECT_ADDED;
    {class} property EVENT_OBJECT_INFO_CHANGED: Integer read _GetEVENT_OBJECT_INFO_CHANGED;
    {class} property EVENT_OBJECT_PROP_CHANGED: Integer read _GetEVENT_OBJECT_PROP_CHANGED;
    {class} property EVENT_OBJECT_PROP_DESC_CHANGED: Integer read _GetEVENT_OBJECT_PROP_DESC_CHANGED;
    {class} property EVENT_OBJECT_REFERENCES_CHANGED: Integer read _GetEVENT_OBJECT_REFERENCES_CHANGED;
    {class} property EVENT_OBJECT_REMOVED: Integer read _GetEVENT_OBJECT_REMOVED;
    {class} property EVENT_REQUEST_OBJECT_TRANSFER: Integer read _GetEVENT_REQUEST_OBJECT_TRANSFER;
    {class} property EVENT_STORAGE_INFO_CHANGED: Integer read _GetEVENT_STORAGE_INFO_CHANGED;
    {class} property EVENT_STORE_ADDED: Integer read _GetEVENT_STORE_ADDED;
    {class} property EVENT_STORE_FULL: Integer read _GetEVENT_STORE_FULL;
    {class} property EVENT_STORE_REMOVED: Integer read _GetEVENT_STORE_REMOVED;
    {class} property EVENT_UNDEFINED: Integer read _GetEVENT_UNDEFINED;
    {class} property EVENT_UNREPORTED_STATUS: Integer read _GetEVENT_UNREPORTED_STATUS;
  end;

  [JavaSignature('android/mtp/MtpEvent')]
  JMtpEvent = interface(JObject)
    ['{EBEC21BF-B831-426C-8287-A032F165E8B0}']
    function getDevicePropCode: Integer; cdecl;
    function getEventCode: Integer; cdecl;
    function getObjectFormatCode: Integer; cdecl;
    function getObjectHandle: Integer; cdecl;
    function getObjectPropCode: Integer; cdecl;
    function getParameter1: Integer; cdecl;
    function getParameter2: Integer; cdecl;
    function getParameter3: Integer; cdecl;
    function getStorageId: Integer; cdecl;
    function getTransactionId: Integer; cdecl;
  end;
  TJMtpEvent = class(TJavaGenericImport<JMtpEventClass, JMtpEvent>) end;

  JMtpObjectInfoClass = interface(JObjectClass)
    ['{10D28D8B-4B8E-49D8-A996-38FAC6C68BAF}']
  end;

  [JavaSignature('android/mtp/MtpObjectInfo')]
  JMtpObjectInfo = interface(JObject)
    ['{9E324AB2-F52B-4B2E-8A8C-DA20363BCDFA}']
    function getAssociationDesc: Integer; cdecl;
    function getAssociationType: Integer; cdecl;
    function getCompressedSize: Integer; cdecl;
    function getCompressedSizeLong: Int64; cdecl;
    function getDateCreated: Int64; cdecl;
    function getDateModified: Int64; cdecl;
    function getFormat: Integer; cdecl;
    function getImagePixDepth: Integer; cdecl;
    function getImagePixDepthLong: Int64; cdecl;
    function getImagePixHeight: Integer; cdecl;
    function getImagePixHeightLong: Int64; cdecl;
    function getImagePixWidth: Integer; cdecl;
    function getImagePixWidthLong: Int64; cdecl;
    function getKeywords: JString; cdecl;
    function getName: JString; cdecl;
    function getObjectHandle: Integer; cdecl;
    function getParent: Integer; cdecl;
    function getProtectionStatus: Integer; cdecl;
    function getSequenceNumber: Integer; cdecl;
    function getSequenceNumberLong: Int64; cdecl;
    function getStorageId: Integer; cdecl;
    function getThumbCompressedSize: Integer; cdecl;
    function getThumbCompressedSizeLong: Int64; cdecl;
    function getThumbFormat: Integer; cdecl;
    function getThumbPixHeight: Integer; cdecl;
    function getThumbPixHeightLong: Int64; cdecl;
    function getThumbPixWidth: Integer; cdecl;
    function getThumbPixWidthLong: Int64; cdecl;
  end;
  TJMtpObjectInfo = class(TJavaGenericImport<JMtpObjectInfoClass, JMtpObjectInfo>) end;

  JMtpObjectInfo_BuilderClass = interface(JObjectClass)
    ['{998EB325-70E5-4D31-9419-A0949B5BEBC2}']
    {class} function init: JMtpObjectInfo_Builder; cdecl; overload;
    {class} function init(objectInfo: JMtpObjectInfo): JMtpObjectInfo_Builder; cdecl; overload;
  end;

  [JavaSignature('android/mtp/MtpObjectInfo$Builder')]
  JMtpObjectInfo_Builder = interface(JObject)
    ['{C5554601-2F6A-4173-AF9F-3C969423DC24}']
    function build: JMtpObjectInfo; cdecl;
    function setAssociationDesc(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setAssociationType(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setCompressedSize(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setDateCreated(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setDateModified(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setFormat(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setImagePixDepth(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setImagePixHeight(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setImagePixWidth(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setKeywords(value: JString): JMtpObjectInfo_Builder; cdecl;
    function setName(value: JString): JMtpObjectInfo_Builder; cdecl;
    function setObjectHandle(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setParent(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setProtectionStatus(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setSequenceNumber(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setStorageId(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setThumbCompressedSize(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setThumbFormat(value: Integer): JMtpObjectInfo_Builder; cdecl;
    function setThumbPixHeight(value: Int64): JMtpObjectInfo_Builder; cdecl;
    function setThumbPixWidth(value: Int64): JMtpObjectInfo_Builder; cdecl;
  end;
  TJMtpObjectInfo_Builder = class(TJavaGenericImport<JMtpObjectInfo_BuilderClass, JMtpObjectInfo_Builder>) end;

  JMtpStorageInfoClass = interface(JObjectClass)
    ['{6CFFC922-0DDA-44A9-B60C-C5BF49AE8F22}']
  end;

  [JavaSignature('android/mtp/MtpStorageInfo')]
  JMtpStorageInfo = interface(JObject)
    ['{F6A0007F-B205-4A53-B852-16461D3F8A31}']
    function getDescription: JString; cdecl;
    function getFreeSpace: Int64; cdecl;
    function getMaxCapacity: Int64; cdecl;
    function getStorageId: Integer; cdecl;
    function getVolumeIdentifier: JString; cdecl;
  end;
  TJMtpStorageInfo = class(TJavaGenericImport<JMtpStorageInfoClass, JMtpStorageInfo>) end;

  JUserPrincipalClass = interface(JPrincipalClass)
    ['{3A4E30AC-C080-4CEF-B16D-3BE169A79AFB}']
  end;

  [JavaSignature('java/nio/file/attribute/UserPrincipal')]
  JUserPrincipal = interface(JPrincipal)
    ['{368C434A-5D06-4C69-ACE9-FB952E4E8342}']
  end;
  TJUserPrincipal = class(TJavaGenericImport<JUserPrincipalClass, JUserPrincipal>) end;

  JGroupPrincipalClass = interface(JUserPrincipalClass)
    ['{AC00DB7A-54C1-48FE-97E9-FE412B618429}']
  end;

  [JavaSignature('java/nio/file/attribute/GroupPrincipal')]
  JGroupPrincipal = interface(JUserPrincipal)
    ['{5C76B8C3-59FE-425B-BF46-EF14A838DE08}']
  end;
  TJGroupPrincipal = class(TJavaGenericImport<JGroupPrincipalClass, JGroupPrincipal>) end;

implementation

procedure RegisterTypes;
begin
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbAccessory', TypeInfo(Androidapi.JNI.Mtp.JUsbAccessory));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbConfiguration', TypeInfo(Androidapi.JNI.Mtp.JUsbConfiguration));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbDevice', TypeInfo(Androidapi.JNI.Mtp.JUsbDevice));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbDeviceConnection', TypeInfo(Androidapi.JNI.Mtp.JUsbDeviceConnection));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbEndpoint', TypeInfo(Androidapi.JNI.Mtp.JUsbEndpoint));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbInterface', TypeInfo(Androidapi.JNI.Mtp.JUsbInterface));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbManager', TypeInfo(Androidapi.JNI.Mtp.JUsbManager));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUsbRequest', TypeInfo(Androidapi.JNI.Mtp.JUsbRequest));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JULocale', TypeInfo(Androidapi.JNI.Mtp.JULocale));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JULocale_AvailableType', TypeInfo(Androidapi.JNI.Mtp.JULocale_AvailableType));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JULocale_Category', TypeInfo(Androidapi.JNI.Mtp.JULocale_Category));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpConstants', TypeInfo(Androidapi.JNI.Mtp.JMtpConstants));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpDevice', TypeInfo(Androidapi.JNI.Mtp.JMtpDevice));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpDeviceInfo', TypeInfo(Androidapi.JNI.Mtp.JMtpDeviceInfo));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpEvent', TypeInfo(Androidapi.JNI.Mtp.JMtpEvent));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpObjectInfo', TypeInfo(Androidapi.JNI.Mtp.JMtpObjectInfo));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpObjectInfo_Builder', TypeInfo(Androidapi.JNI.Mtp.JMtpObjectInfo_Builder));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JMtpStorageInfo', TypeInfo(Androidapi.JNI.Mtp.JMtpStorageInfo));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JUserPrincipal', TypeInfo(Androidapi.JNI.Mtp.JUserPrincipal));
  TRegTypes.RegisterType('Androidapi.JNI.Mtp.JGroupPrincipal', TypeInfo(Androidapi.JNI.Mtp.JGroupPrincipal));
end;

initialization
  RegisterTypes;
end.