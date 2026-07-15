unit CrmRotaPaylasU;

{ Rota paylasim: Google Maps, ICS takvim. }

interface

uses
  SysUtils, Classes, System.NetEncoding;

type
  TRotaPaylasDurak = record
    Sira: Integer;
    Unvan: string;
    GpsEnlem: Double;
    GpsBoylam: Double;
    BasZaman: TDateTime;
    BitZaman: TDateTime;
  end;

function CrmGoogleMapsRotaUrl(const ABasLa, ABasLn, ABitLa, ABitLn: Double;
  const ADuraklar: TArray<TRotaPaylasDurak>): string;

function CrmRotaIcsIcerik(const ARotaAd, AOzet: string;
  const ADuraklar: TArray<TRotaPaylasDurak>): string;

implementation

uses
  System.DateUtils;

function KoordGecerli(ALa, ALn: Double): Boolean;
begin
  Result := (Abs(ALa) > 1E-9) or (Abs(ALn) > 1E-9);
end;

function KoordGoogleStr(ALa, ALn: Double): string;
var
  FS: TFormatSettings;
begin
  FS := TFormatSettings.Invariant;
  Result := FormatFloat('0.######', ALa, FS) + ',' + FormatFloat('0.######', ALn, FS);
end;

function CrmGoogleMapsRotaUrl(const ABasLa, ABasLn, ABitLa, ABitLn: Double;
  const ADuraklar: TArray<TRotaPaylasDurak>): string;
var
  I: Integer;
  Origin, Dest, Wp, Part: string;
  Wps: TStringList;
begin
  Result := '';
  if not KoordGecerli(ABasLa, ABasLn) then
    Exit;
  Origin := KoordGoogleStr(ABasLa, ABasLn);
  if KoordGecerli(ABitLa, ABitLn) then
    Dest := KoordGoogleStr(ABitLa, ABitLn)
  else
    Dest := Origin;
  Wps := TStringList.Create;
  try
    for I := 0 to High(ADuraklar) do
      if KoordGecerli(ADuraklar[I].GpsEnlem, ADuraklar[I].GpsBoylam) then
      begin
        Part := KoordGoogleStr(ADuraklar[I].GpsEnlem, ADuraklar[I].GpsBoylam);
        if (Dest <> Part) and (Origin <> Part) then
          Wps.Add(Part);
      end;
    Wp := '';
    if Wps.Count > 0 then
    begin
      Wp := Wps[0];
      for I := 1 to Wps.Count - 1 do
        Wp := Wp + '|' + Wps[I];
      Wp := TNetEncoding.URL.Encode(Wp);
    end;
    Result := 'https://www.google.com/maps/dir/?api=1&travelmode=driving&origin=' +
      TNetEncoding.URL.Encode(Origin) + '&destination=' + TNetEncoding.URL.Encode(Dest);
    if Wp <> '' then
      Result := Result + '&waypoints=' + Wp;
  finally
    Wps.Free;
  end;
end;

function IcsEscape(const S: string): string;
begin
  Result := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, ';', '\;', [rfReplaceAll]);
  Result := StringReplace(Result, ',', '\,', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, '\n', [rfReplaceAll]);
end;

function IcsUtc(const ADt: TDateTime): string;
var
  U: TDateTime;
begin
  U := TTimeZone.Local.ToUniversalTime(ADt);
  Result := FormatDateTime('yyyymmdd"T"hhnnss"Z"', U);
end;

function CrmRotaIcsIcerik(const ARotaAd, AOzet: string;
  const ADuraklar: TArray<TRotaPaylasDurak>): string;
var
  I: Integer;
  Sl: TStringList;
  Bas, Bit: TDateTime;
  Baslik: string;
begin
  Sl := TStringList.Create;
  try
    Sl.Add('BEGIN:VCALENDAR');
    Sl.Add('VERSION:2.0');
    Sl.Add('PRODID:-//Yucel CRM//Rota//TR');
    Sl.Add('CALSCALE:GREGORIAN');
    Sl.Add('METHOD:PUBLISH');
    for I := 0 to High(ADuraklar) do
    begin
      if YearOf(ADuraklar[I].BasZaman) < 2000 then
        Continue;
      Bas := ADuraklar[I].BasZaman;
      if YearOf(ADuraklar[I].BitZaman) >= 2000 then
        Bit := ADuraklar[I].BitZaman
      else
        Bit := IncMinute(Bas, 30);
      Baslik := Format('%d: %s', [ADuraklar[I].Sira, ADuraklar[I].Unvan]);
      Sl.Add('BEGIN:VEVENT');
      Sl.Add('UID:crm-rota-' + IntToStr(ADuraklar[I].Sira) + '-' +
        FormatDateTime('yyyymmddhhnnss', Bas) + '@yucel.local');
      Sl.Add('DTSTAMP:' + IcsUtc(Now));
      Sl.Add('DTSTART:' + IcsUtc(Bas));
      Sl.Add('DTEND:' + IcsUtc(Bit));
      Sl.Add('SUMMARY:' + IcsEscape(Baslik));
      if Trim(ARotaAd) <> '' then
        Sl.Add('CATEGORIES:' + IcsEscape(ARotaAd));
      if Trim(AOzet) <> '' then
        Sl.Add('DESCRIPTION:' + IcsEscape(AOzet));
      Sl.Add('END:VEVENT');
    end;
    Sl.Add('END:VCALENDAR');
    Result := Sl.Text;
  finally
    Sl.Free;
  end;
end;

end.
