unit CrmIptalCascadeU;

{ Teklif / siparis iptalinde bagli CRM aktivite ve gorevleri IPTAL + neden + log. }

interface

uses
  SysUtils, StrUtils, DBAccess, Uni, CrmAktiviteLogU;

procedure CrmAktiviteIptalById(AQ: TUniQuery; AAktiviteId: Int64; const ANeden: string;
  AKullaniciId: Integer; AGorevModu: Boolean);

procedure CrmTeklifBagliKayitlariIptal(AQ: TUniQuery; ATeklifId: Int64; const ANeden: string;
  AKullaniciId: Integer);

procedure CrmFisNoBagliKayitlariIptal(AQ: TUniQuery; const AFisNo: string; const ANeden: string;
  AKullaniciId: Integer; ASiparisMi: Boolean);

implementation

uses
  CrmRotaGorevU;

procedure CrmAktiviteIptalById(AQ: TUniQuery; AAktiviteId: Int64; const ANeden: string;
  AKullaniciId: Integer; AGorevModu: Boolean);
var
  IptalDid: Int64;
  EskiDur: string;
  GorevMod: Boolean;
  Gid: Int64;
  NedenKirp: string;
begin
  if (AQ = nil) or (AAktiviteId <= 0) then
    Exit;
  NedenKirp := CrmMetinKirp(ANeden, 500);

  AQ.Close;
  AQ.SQL.Text :=
    'SELECT DURUM, TIP FROM dbo.CRM_AKTIVITE WHERE AKTIVITE_ID = :A';
  AQ.ParamByName('A').AsLargeInt := AAktiviteId;
  AQ.Open;
  if AQ.IsEmpty then
  begin
    AQ.Close;
    Exit;
  end;
  if SameText(AQ.FieldByName('DURUM').AsString, 'IPTAL') or
     SameText(AQ.FieldByName('DURUM').AsString, 'TAMAMLANDI') then
  begin
    AQ.Close;
    Exit;
  end;
  GorevMod := AGorevModu or SameText(AQ.FieldByName('TIP').AsString, 'TASK');
  EskiDur := AQ.FieldByName('DURUM').AsString;
  AQ.Close;

  IptalDid := CrmAktiviteDurumIdByKod(AQ.Connection, 'IPTAL');
  AQ.Close;
  if IptalDid > 0 then
    AQ.SQL.Text :=
      'UPDATE dbo.CRM_AKTIVITE SET DURUM = ''IPTAL'', AKTIVITE_DURUM_ID = :DID, ' +
      'IPTAL_NEDEN = :NEDEN, GUNCELLEME_UTC = SYSUTCDATETIME() WHERE AKTIVITE_ID = :A'
  else
    AQ.SQL.Text :=
      'UPDATE dbo.CRM_AKTIVITE SET DURUM = ''IPTAL'', IPTAL_NEDEN = :NEDEN, ' +
      'GUNCELLEME_UTC = SYSUTCDATETIME() WHERE AKTIVITE_ID = :A';
  AQ.ParamByName('A').AsLargeInt := AAktiviteId;
  AQ.ParamByName('NEDEN').AsString := NedenKirp;
  if IptalDid > 0 then
    AQ.ParamByName('DID').AsLargeInt := IptalDid;
  AQ.Execute;

  if GorevMod then
  begin
    Gid := 0;
    AQ.Close;
    AQ.SQL.Text := 'SELECT GOREV_ID FROM dbo.CRM_GOREV WHERE AKTIVITE_ID = :A';
    AQ.ParamByName('A').AsLargeInt := AAktiviteId;
    AQ.Open;
    if not AQ.IsEmpty then
      Gid := AQ.Fields[0].AsLargeInt;
    AQ.Close;
    if Gid > 0 then
    begin
      AQ.SQL.Text :=
        'UPDATE dbo.CRM_GOREV SET TAMAMLANDI = 0, TAMAMLANMA_UTC = NULL WHERE GOREV_ID = :G';
      AQ.ParamByName('G').AsLargeInt := Gid;
      AQ.Execute;
    end;
  end;

  CrmLogAlanDegisti(AQ, AAktiviteId, IfThen(GorevMod, 'GOREV', 'AKTIVITE'), 'IPTAL_CASCADE',
    'DURUM', EskiDur, 'IPTAL', AKullaniciId);
  if NedenKirp <> '' then
    CrmLogEkle(AQ, AAktiviteId, IfThen(GorevMod, 'GOREV', 'AKTIVITE'), 'IPTAL_NEDEN',
      'IPTAL_NEDEN', '', NedenKirp, NedenKirp, AKullaniciId);
end;

procedure CrmTeklifBagliKayitlariIptal(AQ: TUniQuery; ATeklifId: Int64; const ANeden: string;
  AKullaniciId: Integer);
var
  Aid: Int64;
  GorevMod: Boolean;
begin
  if (AQ = nil) or (ATeklifId <= 0) then
    Exit;
  AQ.Close;
  AQ.SQL.Text :=
    'SELECT AKTIVITE_ID, TIP FROM dbo.CRM_AKTIVITE WHERE TEKLIF_ID = :T ' +
    'AND DURUM NOT IN (''TAMAMLANDI'', ''IPTAL'')';
  AQ.ParamByName('T').AsLargeInt := ATeklifId;
  AQ.Open;
  while not AQ.Eof do
  begin
    Aid := AQ.FieldByName('AKTIVITE_ID').AsLargeInt;
    GorevMod := SameText(AQ.FieldByName('TIP').AsString, 'TASK');
    AQ.Next;
    CrmAktiviteIptalById(AQ, Aid, ANeden, AKullaniciId, GorevMod);
  end;
  AQ.Close;
end;

procedure CrmFisNoBagliKayitlariIptal(AQ: TUniQuery; const AFisNo: string; const ANeden: string;
  AKullaniciId: Integer; ASiparisMi: Boolean);
var
  Aid: Int64;
  GorevMod: Boolean;
  Fis: string;
begin
  if (AQ = nil) or (Trim(AFisNo) = '') then
    Exit;
  Fis := Trim(AFisNo);
  AQ.Close;
  if ASiparisMi then
    AQ.SQL.Text :=
      'SELECT AKTIVITE_ID, TIP FROM dbo.CRM_AKTIVITE WHERE SIPARIS_NO = :F ' +
      'AND DURUM NOT IN (''TAMAMLANDI'', ''IPTAL'')'
  else
    AQ.SQL.Text :=
      'SELECT AKTIVITE_ID, TIP FROM dbo.CRM_AKTIVITE WHERE TEKLIF_FISNO = :F ' +
      'AND DURUM NOT IN (''TAMAMLANDI'', ''IPTAL'')';
  AQ.ParamByName('F').AsString := Fis;
  AQ.Open;
  while not AQ.Eof do
  begin
    Aid := AQ.FieldByName('AKTIVITE_ID').AsLargeInt;
    GorevMod := SameText(AQ.FieldByName('TIP').AsString, 'TASK');
    AQ.Next;
    CrmAktiviteIptalById(AQ, Aid, ANeden, AKullaniciId, GorevMod);
  end;
  AQ.Close;
end;

end.
