unit CrmIptalLogU;

{ Teklif / siparis / aktivite / gorev iptalleri icin ortak CRM_IPTAL_LOG kaydi. }

interface

uses
  SysUtils, DBAccess, Uni, CrmAktiviteLogU;

procedure CrmIptalLogEkle(AQ: TUniQuery; const AKaynakTur: string; AKaynakId: Int64;
  const AKaynakRef, ANeden: string; AKullaniciId: Integer);

implementation

function IptalLogTabloVar(AQ: TUniQuery): Boolean;
begin
  Result := False;
  if (AQ = nil) or (AQ.Connection = nil) then
    Exit;
  AQ.Close;
  AQ.SQL.Text :=
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_IPTAL_LOG'',''U'') IS NULL THEN 0 ELSE 1 END';
  AQ.Open;
  if not AQ.IsEmpty then
    Result := AQ.Fields[0].AsInteger > 0;
  AQ.Close;
end;

procedure CrmIptalLogEkle(AQ: TUniQuery; const AKaynakTur: string; AKaynakId: Int64;
  const AKaynakRef, ANeden: string; AKullaniciId: Integer);
var
  NedenKirp, TurKirp, RefKirp: string;
begin
  if AQ = nil then
    Exit;
  NedenKirp := CrmMetinKirp(ANeden, 500);
  if NedenKirp = '' then
    Exit;
  TurKirp := UpperCase(Trim(AKaynakTur));
  if TurKirp = '' then
    Exit;
  if not IptalLogTabloVar(AQ) then
    Exit;
  RefKirp := CrmMetinKirp(AKaynakRef, 50);
  AQ.Close;
  AQ.SQL.Text :=
    'INSERT INTO dbo.CRM_IPTAL_LOG (KAYNAK_TUR, KAYNAK_ID, KAYNAK_REF, IPTAL_NEDEN, KULLANICI_ID) ' +
    'VALUES (:TUR, :KID, :KREF, :NEDEN, :KUL)';
  AQ.ParamByName('TUR').AsString := TurKirp;
  if AKaynakId > 0 then
    AQ.ParamByName('KID').AsLargeInt := AKaynakId
  else
    AQ.ParamByName('KID').Clear;
  if RefKirp <> '' then
    AQ.ParamByName('KREF').AsString := RefKirp
  else
    AQ.ParamByName('KREF').Clear;
  AQ.ParamByName('NEDEN').AsString := NedenKirp;
  if AKullaniciId > 0 then
    AQ.ParamByName('KUL').AsInteger := AKullaniciId
  else
    AQ.ParamByName('KUL').Clear;
  AQ.Execute;
end;

end.
