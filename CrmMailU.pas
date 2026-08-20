unit CrmMailU;

{ CRM gorev atama bildirimleri - sirket SMTP uzerinden (alici: kullanici EPOSTA) }

interface

uses
  DBAccess, Uni;

type
  TCrmMailConfig = record
    Aktif: Boolean;
    SmtpHost: string;
    SmtpPort: Integer;
    Kullanici: string;
    Sifre: string;
    GonderenAd: string;
    UseTls: Boolean;
  end;

function CrmMailConfigOku(AConn: TUniConnection; ASubeKodu: Integer): TCrmMailConfig;
procedure CrmGorevAtamaMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  AGorevId, AAktiviteId: Int64; AYeniAtananKullaniciId, AAtayanKullaniciId: Integer);

procedure CrmRotaOnayMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  ARotaId: Int64; AOlusturanKullaniciId: Integer);

{ Toplu gorev uretimi (rota / is plani) sonrasi atanan kullanici basina TEK ozet mail.
  AKaynakTip: 'ROTA' veya 'ISPLAN'. Ayni gun ayni kaynak+alici tekrari atlanir. }
procedure CrmTopluGorevAtamaOzetMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  const AKaynakTip: string; AKaynakId: Int64; AAtayanKullaniciId: Integer);

function CrmMailTestGonder(AConn: TUniConnection; ASubeKodu: Integer;
  const AAliciEposta: string; out AHata: string): Boolean;

{ AForce=True: test / manuel; idempotent kilidi atlar.
  Donus: basarili gonderilen alici sayisi. }
function CrmGunlukOzetMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  AForce: Boolean; out AHata: string): Integer;

function CrmMailLogMetin(AConn: TUniConnection; AMaxKayit: Integer = 40): string;

implementation

uses
  SysUtils, Classes, StrUtils, System.DateUtils, OverbyteIcsSmtpProt, OverbyteIcsTypes,
  OverbyteIcsSslBase, CrmGunlukIstatistikU;

var
  CrmIcsSslPathAyarlandi: Boolean = False;

procedure CrmIcsSslDllYoluAyarla;
begin
  if CrmIcsSslPathAyarlandi then
    Exit;
  GSSL_DLL_DIR := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  CrmIcsSslPathAyarlandi := True;
end;

procedure CrmSmtpOrtakAyar(const Cfg: TCrmMailConfig; Smtp: TSyncSmtpCli;
  const AAlici, AKonu: string; ABody: TStrings; AIsHtml: Boolean = False);
var
  GonderenAd: string;
begin
  Smtp.MultiThreaded := True;
  Smtp.SocketFamily := sfIPv4;
  Smtp.Host := Trim(Cfg.SmtpHost);
  Smtp.Port := IntToStr(Cfg.SmtpPort);
  Smtp.Timeout := 120;
  GonderenAd := Trim(Cfg.GonderenAd);
  if GonderenAd = '' then
    GonderenAd := 'Y'#252'cel CRM';
  Smtp.FromName := Trim(Cfg.Kullanici);
  Smtp.HdrFrom := GonderenAd + ' <' + Trim(Cfg.Kullanici) + '>';
  Smtp.RcptName.Clear;
  Smtp.RcptName.Add(Trim(AAlici));
  Smtp.HdrTo := Trim(AAlici);
  Smtp.HdrSubject := AKonu;
  Smtp.MailMessage := ABody;
  Smtp.OnGetData := nil;
  Smtp.CharSet := 'UTF-8';
  Smtp.ConvertToCharset := True;
  if AIsHtml then
    Smtp.ContentType := smtpHtml
  else
    Smtp.ContentType := smtpPlainText;
  if (Trim(Cfg.Kullanici) <> '') and (Cfg.Sifre <> '') then
  begin
    Smtp.Username := Trim(Cfg.Kullanici);
    Smtp.Password := Cfg.Sifre;
  end
  else
    Smtp.AuthType := smtpAuthNone;
end;

function CrmSmtpOpenDene(Smtp: TSyncSmtpCli; out AHata: string): Boolean;
const
  AUTH_SIRA: array[0..2] of TSmtpAuthType = (smtpAuthPlain, smtpAuthNtlm, smtpAuthLogin);
var
  I: Integer;
  SonHata: string;
begin
  Result := False;
  AHata := '';
  if Smtp.AuthType = smtpAuthNone then
    Exit(Smtp.OpenSync);
  for I := Low(AUTH_SIRA) to High(AUTH_SIRA) do
  begin
    Smtp.AuthType := AUTH_SIRA[I];
    if Smtp.OpenSync then
      Exit(True);
    SonHata := Trim(Smtp.ErrorMessage);
    Smtp.AbortSync;
    if SonHata <> '' then
      AHata := SonHata;
    if (SonHata <> '') and (Pos('504', SonHata) = 0) and (Pos('5.7.4', SonHata) = 0) and
      (Pos('Unrecognized authentication', SonHata) = 0) then
      Exit;
  end;
  if AHata = '' then
    AHata := 'SMTP kimlik dogrulama basarisiz.';
end;

function CrmSmtpGonderSync(Smtp: TSyncSmtpCli; out AHata: string): Boolean;
begin
  Result := False;
  AHata := '';
  if not CrmSmtpOpenDene(Smtp, AHata) then
  begin
    if AHata = '' then
      AHata := Trim(Smtp.ErrorMessage);
    if AHata = '' then
      AHata := 'SMTP baglantisi kurulamadi.';
    Exit;
  end;
  if Trim(Smtp.HdrFrom) <> '' then
    Smtp.FromName := Smtp.HdrFrom;
  Smtp.OwnHeaders := False;
  try
    if not Smtp.MailSync then
    begin
      AHata := Trim(Smtp.ErrorMessage);
      if AHata = '' then
        AHata := 'Mail gonderilemedi.';
      Exit;
    end;
    Result := True;
  finally
    Smtp.QuitSync;
  end;
end;

function CrmScalarStr(AConn: TUniConnection; const ASQL: string): string;
var
  Q: TUniQuery;
begin
  Result := '';
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text := ASQL;
    Q.Open;
    if not Q.Fields[0].IsNull then
      Result := Trim(Q.Fields[0].AsString);
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmKullaniciEposta(AConn: TUniConnection; AKullaniciId: Integer): string;
begin
  if AKullaniciId <= 0 then
    Exit('');
  Result := CrmScalarStr(AConn,
    'SELECT ISNULL(EPOSTA,'''') FROM dbo.Kullanici WITH(NOLOCK) WHERE KullaniciID = ' + IntToStr(AKullaniciId));
end;

function CrmKullaniciAd(AConn: TUniConnection; AKullaniciId: Integer): string;
begin
  if AKullaniciId <= 0 then
    Exit('');
  Result := CrmScalarStr(AConn,
    'SELECT ISNULL(KullaniciAd,'''') FROM dbo.Kullanici WITH(NOLOCK) WHERE KullaniciID = ' + IntToStr(AKullaniciId));
end;

procedure CrmMailLogYaz(AConn: TUniConnection; AGorevId, AAktiviteId: Int64;
  const AAlici, AKonu, ADurum, AHata: string);
var
  Q: TUniQuery;
begin
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_MAIL_LOG'',''U'') IS NULL THEN ''0'' ELSE ''1'' END') <> '1' then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'INSERT INTO dbo.CRM_MAIL_LOG (GOREV_ID, AKTIVITE_ID, ALICI_EPOSTA, KONU, DURUM, HATA_MESAJI) ' +
      'VALUES (:GID, :AID, :ALICI, :KONU, :DURUM, :HATA)';
    if AGorevId > 0 then
      Q.ParamByName('GID').AsLargeInt := AGorevId
    else
      Q.ParamByName('GID').Clear;
    if AAktiviteId > 0 then
      Q.ParamByName('AID').AsLargeInt := AAktiviteId
    else
      Q.ParamByName('AID').Clear;
    Q.ParamByName('ALICI').AsString := Copy(AAlici, 1, 255);
    Q.ParamByName('KONU').AsString := Copy(AKonu, 1, 500);
    Q.ParamByName('DURUM').AsString := Copy(ADurum, 1, 20);
    if Trim(AHata) = '' then
      Q.ParamByName('HATA').Clear
    else
      Q.ParamByName('HATA').AsString := Copy(AHata, 1, 1000);
    Q.Execute;
  finally
    Q.Free;
  end;
end;

function CrmMailConfigOku(AConn: TUniConnection; ASubeKodu: Integer): TCrmMailConfig;
var
  Q: TUniQuery;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.SmtpPort := 587;
  Result.GonderenAd := 'Y'#252'cel CRM';
  Result.UseTls := True;
  if (AConn = nil) or not AConn.Connected then
    Exit;
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_AKTIF'') IS NULL THEN ''0'' ELSE ''1'' END') <> '1' then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT CRM_MAIL_AKTIF, CRM_MAIL_SMTP_HOST, CRM_MAIL_SMTP_PORT, CRM_MAIL_KULLANICI, ' +
      'CRM_MAIL_SIFRE, CRM_MAIL_GONDEREN_AD, CRM_MAIL_USE_TLS FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = :SUBE';
    Q.ParamByName('SUBE').AsInteger := ASubeKodu;
    Q.Open;
    if Q.IsEmpty then
    begin
      Q.Close;
      Exit;
    end;
    Result.Aktif := Q.FieldByName('CRM_MAIL_AKTIF').AsInteger = 1;
    if not Q.FieldByName('CRM_MAIL_SMTP_HOST').IsNull then
      Result.SmtpHost := Trim(Q.FieldByName('CRM_MAIL_SMTP_HOST').AsString);
    if not Q.FieldByName('CRM_MAIL_SMTP_PORT').IsNull then
      Result.SmtpPort := Q.FieldByName('CRM_MAIL_SMTP_PORT').AsInteger;
    if Result.SmtpPort <= 0 then
      Result.SmtpPort := 587;
    if not Q.FieldByName('CRM_MAIL_KULLANICI').IsNull then
      Result.Kullanici := Trim(Q.FieldByName('CRM_MAIL_KULLANICI').AsString);
    if not Q.FieldByName('CRM_MAIL_SIFRE').IsNull then
      Result.Sifre := Q.FieldByName('CRM_MAIL_SIFRE').AsString;
    if not Q.FieldByName('CRM_MAIL_GONDEREN_AD').IsNull then
      Result.GonderenAd := Trim(Q.FieldByName('CRM_MAIL_GONDEREN_AD').AsString);
    if Result.GonderenAd = '' then
      Result.GonderenAd := 'Y'#252'cel CRM';
    if Q.FindField('CRM_MAIL_USE_TLS') <> nil then
      Result.UseTls := Q.FieldByName('CRM_MAIL_USE_TLS').AsInteger <> 0
    else
      Result.UseTls := True;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmGorevKonuOku(AConn: TUniConnection; AGorevId, AAktiviteId: Int64): string;
begin
  Result := '';
  if AGorevId > 0 then
    Result := CrmScalarStr(AConn,
      'SELECT A.KONU FROM dbo.CRM_GOREV G INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'WHERE G.GOREV_ID = ' + IntToStr(AGorevId));
  if (Result = '') and (AAktiviteId > 0) then
    Result := CrmScalarStr(AConn,
      'SELECT KONU FROM dbo.CRM_AKTIVITE WHERE AKTIVITE_ID = ' + IntToStr(AAktiviteId));
end;

function CrmMailGonderWorker(const Cfg: TCrmMailConfig; const AAlici, AKonu, AGovde: string;
  AIsHtml: Boolean; out AHata: string): Boolean;
var
  Body: TStringList;
  Sync: TSyncSmtpCli;
  SslSmtp: TSslSmtpCli;
  SslCtx: TSslContext;
  HataDetay: string;
begin
  Result := False;
  AHata := '';
  Body := TStringList.Create;
  try
    Body.Text := AGovde;
    if Cfg.UseTls then
    begin
      CrmIcsSslDllYoluAyarla;
      SslCtx := TSslContext.Create(nil);
      SslSmtp := TSslSmtpCli.Create(nil);
      try
        SslCtx.SslVerifyPeer := False;
        SslSmtp.SslContext := SslCtx;
        SslSmtp.SslType := smtpTlsExplicit;
        CrmSmtpOrtakAyar(Cfg, SslSmtp, AAlici, AKonu, Body, AIsHtml);
        Result := CrmSmtpGonderSync(SslSmtp, HataDetay);
      finally
        SslSmtp.Free;
        SslCtx.Free;
      end;
    end
    else
    begin
      Sync := TSyncSmtpCli.Create(nil);
      try
        CrmSmtpOrtakAyar(Cfg, Sync, AAlici, AKonu, Body, AIsHtml);
        Result := CrmSmtpGonderSync(Sync, HataDetay);
      finally
        Sync.Free;
      end;
    end;
    if not Result then
      AHata := HataDetay + Format(' [%s:%d%s]', [Cfg.SmtpHost, Cfg.SmtpPort,
        IfThen(Cfg.UseTls, ', TLS', ', TLS kapali')]);
  finally
    Body.Free;
  end;
end;

function CrmMailGonder(const Cfg: TCrmMailConfig; const AAlici, AKonu, AGovde: string;
  out AHata: string; AIsHtml: Boolean = False): Boolean;
begin
  Result := False;
  AHata := '';
  if Trim(AAlici) = '' then
  begin
    AHata := 'Alici e-posta bos.';
    Exit;
  end;
  if Trim(Cfg.SmtpHost) = '' then
  begin
    AHata := 'SMTP sunucu tanimli degil.';
    Exit;
  end;
  if Trim(Cfg.Kullanici) = '' then
  begin
    AHata := 'Gonderen mail adresi (kullanici) tanimli degil.';
    Exit;
  end;

  Result := CrmMailGonderWorker(Cfg, AAlici, AKonu, AGovde, AIsHtml, AHata);
end;

function CrmGorevDetayMetni(AConn: TUniConnection; AGorevId, AAktiviteId: Int64): string;
var
  Q: TUniQuery;
  Konu, CariKod, CariIsim, PotUnvan, Durum, Oncelik, BitisStr, KapAcik: string;
  PotId: Int64;
begin
  Result := '';
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT A.KONU, A.CARI_KOD, C.CARI_ISIM, A.POTANSIYEL_ID, P.FIRMA_UNVAN AS POT_UNVAN, ' +
      'A.DURUM, A.KAPANIS_ACIKLAMA, G.ONCELIK, G.BITIS_TARIHI, G.GOREV_ID, A.AKTIVITE_ID ' +
      'FROM dbo.CRM_GOREV G ' +
      'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
      'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
      'WHERE G.GOREV_ID = :GID';
    Q.ParamByName('GID').AsLargeInt := AGorevId;
    Q.Open;
    if Q.IsEmpty then
    begin
      Q.Close;
      if AAktiviteId > 0 then
      begin
        Q.SQL.Text :=
          'SELECT A.KONU, A.CARI_KOD, C.CARI_ISIM, A.POTANSIYEL_ID, P.FIRMA_UNVAN AS POT_UNVAN, ' +
          'A.DURUM, A.KAPANIS_ACIKLAMA, G.ONCELIK, G.BITIS_TARIHI, G.GOREV_ID, A.AKTIVITE_ID ' +
          'FROM dbo.CRM_AKTIVITE A ' +
          'LEFT JOIN dbo.CRM_GOREV G ON G.AKTIVITE_ID = A.AKTIVITE_ID ' +
          'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
          'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
          'WHERE A.AKTIVITE_ID = :AID';
        Q.ParamByName('AID').AsLargeInt := AAktiviteId;
        Q.Open;
      end;
    end;
    if Q.IsEmpty then
    begin
      Q.Close;
      Exit;
    end;
    Konu := Q.FieldByName('KONU').AsString;
    CariKod := Q.FieldByName('CARI_KOD').AsString;
    CariIsim := Q.FieldByName('CARI_ISIM').AsString;
    PotId := 0;
    if not Q.FieldByName('POTANSIYEL_ID').IsNull then
      PotId := Q.FieldByName('POTANSIYEL_ID').AsLargeInt;
    PotUnvan := Q.FieldByName('POT_UNVAN').AsString;
    Durum := Q.FieldByName('DURUM').AsString;
    KapAcik := '';
    if (Q.FindField('KAPANIS_ACIKLAMA') <> nil) and not Q.FieldByName('KAPANIS_ACIKLAMA').IsNull then
      KapAcik := Trim(Q.FieldByName('KAPANIS_ACIKLAMA').AsString);
    Oncelik := Q.FieldByName('ONCELIK').AsString;
    if Q.FieldByName('BITIS_TARIHI').IsNull then
      BitisStr := '-'
    else
      BitisStr := FormatDateTime('dd.mm.yyyy hh:nn', Q.FieldByName('BITIS_TARIHI').AsDateTime);
    if not Q.FieldByName('GOREV_ID').IsNull then
      AGorevId := Q.FieldByName('GOREV_ID').AsLargeInt;
    if not Q.FieldByName('AKTIVITE_ID').IsNull then
      AAktiviteId := Q.FieldByName('AKTIVITE_ID').AsLargeInt;
    Q.Close;

    Result := 'Gorev ID: ' + IntToStr(AGorevId) + sLineBreak +
      'Aktivite ID: ' + IntToStr(AAktiviteId) + sLineBreak +
      'Konu: ' + Konu + sLineBreak;
    if Trim(CariKod) <> '' then
      Result := Result + 'Cari: ' + Trim(CariKod) + ' - ' + Trim(CariIsim) + sLineBreak
    else if PotId > 0 then
      Result := Result + 'Potansiyel: ' + IntToStr(PotId) + ' - ' + Trim(PotUnvan) + sLineBreak;
    Result := Result +
      'Durum: ' + Durum + sLineBreak +
      'Oncelik: ' + Oncelik + sLineBreak +
      'Termin: ' + BitisStr + sLineBreak;
    if KapAcik <> '' then
      Result := Result + 'Kapanis aciklamasi: ' + KapAcik + sLineBreak;
  finally
    Q.Free;
  end;
end;

procedure CrmRotaOnayAlicilariDoldur(AConn: TUniConnection; ASubeKodu: Integer;
  AList: TStrings);
var
  Q: TUniQuery;
  ParamEposta, Part: string;
  I: Integer;
begin
  if AList = nil then
    Exit;
  AList.Clear;
  ParamEposta := '';
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_ONAY_EPOSTA'') IS NULL THEN ''0'' ELSE ''1'' END') = '1' then
    ParamEposta := CrmScalarStr(AConn,
      'SELECT ISNULL(ROTA_ONAY_EPOSTA,'''') FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = ' + IntToStr(ASubeKodu));
  Part := StringReplace(ParamEposta, ';', ',', [rfReplaceAll]);
  for I := 1 to Length(Part) do
    if Part[I] = #9 then
      Part[I] := ',';
  for Part in Part.Split([',']) do
    if (Trim(Part) <> '') and (Pos('@', Part) > 0) and (AList.IndexOf(Trim(Part)) < 0) then
      AList.Add(Trim(Part));
  if AList.Count > 0 then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT DISTINCT LTRIM(RTRIM(K.EPOSTA)) AS EPOSTA FROM dbo.Kullanici K WITH(NOLOCK) ' +
      'INNER JOIN dbo.KullaniciGrup KG WITH(NOLOCK) ON KG.KullaniciGrupID = K.KullaniciGrupID ' +
      'WHERE KG.Admin = 1 AND K.EPOSTA IS NOT NULL AND LTRIM(RTRIM(K.EPOSTA)) <> '''' ' +
      'ORDER BY EPOSTA';
    Q.Open;
    while not Q.Eof do
    begin
      Part := Trim(Q.FieldByName('EPOSTA').AsString);
      if (Part <> '') and (AList.IndexOf(Part) < 0) then
        AList.Add(Part);
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmRotaOnayOzetMetni(AConn: TUniConnection; ARotaId: Int64): string;
var
  Q: TUniQuery;
  Baslik, Detay, Durum, Olusturan, Personel, DurakOzet: string;
  PlanTar: TDateTime;
  DurakSay, UyariSay: Integer;
  ToplamKm: Double;

  function ScalarInt(const ASQL: string): Integer;
  begin
    Result := 0;
    Q.Close;
    Q.SQL.Text := ASQL;
    Q.Open;
    if not Q.Fields[0].IsNull then
      Result := Q.Fields[0].AsInteger;
    Q.Close;
  end;

begin
  Result := '';
  if (AConn = nil) or not AConn.Connected or (ARotaId <= 0) then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT R.BASLIK, R.DETAY, R.DURUM, R.PLANLAMA_TARIHI, ISNULL(R.TOPLAM_YOL_KM, 0) AS TOPLAM_KM, ' +
      'ISNULL(KO.KullaniciAd, '''') AS OLUSTURAN FROM dbo.CRM_ROTA_PLAN R ' +
      'LEFT JOIN dbo.Kullanici KO ON KO.KullaniciID = R.OLUSTURAN_KULLANICI_ID WHERE R.ROTA_ID = :ID';
    Q.ParamByName('ID').AsLargeInt := ARotaId;
    Q.Open;
    if Q.IsEmpty then
      Exit;
    Baslik := Trim(Q.FieldByName('BASLIK').AsString);
    Durum := Trim(Q.FieldByName('DURUM').AsString);
    Olusturan := Trim(Q.FieldByName('OLUSTURAN').AsString);
    if Q.FieldByName('PLANLAMA_TARIHI').IsNull then
      PlanTar := 0
    else
      PlanTar := Q.FieldByName('PLANLAMA_TARIHI').AsDateTime;
    ToplamKm := Q.FieldByName('TOPLAM_KM').AsFloat;
    if Q.FieldByName('DETAY').IsNull then
      Detay := ''
    else
      Detay := Trim(Q.FieldByName('DETAY').AsString);
    Q.Close;

    Q.SQL.Text :=
      'SELECT ISNULL(STUFF((SELECT '', '' + RTRIM(K.KullaniciAd) FROM dbo.CRM_ROTA_PLAN_PERSONEL RP ' +
      'INNER JOIN dbo.Kullanici K ON K.KullaniciID = RP.KULLANICI_ID WHERE RP.ROTA_ID = :ID ' +
      'ORDER BY K.KullaniciAd FOR XML PATH('''')), 1, 2, ''''), '''') AS PERS';
    Q.ParamByName('ID').AsLargeInt := ARotaId;
    Q.Open;
    Personel := Trim(Q.Fields[0].AsString);
    Q.Close;

    DurakSay := ScalarInt('SELECT COUNT(*) FROM dbo.CRM_ROTA_PLAN_DURAK WHERE ROTA_ID = ' + IntToStr(ARotaId));
    UyariSay := ScalarInt(
      'SELECT COUNT(*) FROM dbo.CRM_ROTA_PLAN_DURAK WHERE ROTA_ID = ' + IntToStr(ARotaId) +
      ' AND UYARI_METNI IS NOT NULL AND LTRIM(RTRIM(UYARI_METNI)) <> ''''');

    Q.SQL.Text :=
      'SELECT TOP 10 SIRA, ISNULL(UNVAN_SNAPSHOT, '''') AS UNVAN, ISNULL(ILCE_SNAPSHOT, '''') AS ILCE, ' +
      'CAST(ISNULL(BACAK_KM, 0) AS DECIMAL(10,1)) AS BK ' +
      'FROM dbo.CRM_ROTA_PLAN_DURAK WHERE ROTA_ID = :ID ORDER BY SIRA';
    Q.ParamByName('ID').AsLargeInt := ARotaId;
    Q.Open;
    DurakOzet := '';
    while not Q.Eof do
    begin
      if DurakOzet <> '' then
        DurakOzet := DurakOzet + sLineBreak;
      DurakOzet := DurakOzet + Format('%d) %s (%s) - %.1f km',
        [Q.FieldByName('SIRA').AsInteger,
         Trim(Q.FieldByName('UNVAN').AsString),
         Trim(Q.FieldByName('ILCE').AsString),
         Q.FieldByName('BK').AsFloat]);
      Q.Next;
    end;
    Q.Close;

    Result := 'Rota onay talebi' + sLineBreak + sLineBreak +
      'Baslik: ' + Baslik + sLineBreak +
      'Rota no: ' + IntToStr(ARotaId) + sLineBreak +
      'Durum: ' + Durum + sLineBreak;
    if YearOf(PlanTar) >= 2000 then
      Result := Result + 'Plan tarihi: ' + FormatDateTime('dd.mm.yyyy', PlanTar) + sLineBreak;
    if Olusturan <> '' then
      Result := Result + 'Hazirlayan: ' + Olusturan + sLineBreak;
    if Personel <> '' then
      Result := Result + 'Atanan personel: ' + Personel + sLineBreak;
    Result := Result + Format('Durak sayisi: %d', [DurakSay]) + sLineBreak +
      Format('Toplam yol: %.1f km', [ToplamKm]) + sLineBreak;
    if UyariSay > 0 then
      Result := Result + Format('Uyari olan durak: %d', [UyariSay]) + sLineBreak;
    if Detay <> '' then
      Result := Result + sLineBreak + 'Ozet / not:' + sLineBreak + Detay + sLineBreak;
    if DurakOzet <> '' then
      Result := Result + sLineBreak + 'Duraklar (ilk 10):' + sLineBreak + DurakOzet + sLineBreak;
    Result := Result + sLineBreak +
      'Onay icin: CRM > Rota planlama listesi > Durum: ONAY_BEKLIYOR filtresi ile acin.' + sLineBreak +
      '---' + sLineBreak + 'Yucel CRM';
  finally
    Q.Free;
  end;
end;

procedure CrmRotaOnayMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  ARotaId: Int64; AOlusturanKullaniciId: Integer);
var
  Cfg: TCrmMailConfig;
  Alicilar: TStringList;
  I: Integer;
  Alici, Konu, Govde, Hata, Baslik: string;
begin
  if ARotaId <= 0 then
    Exit;
  Cfg := CrmMailConfigOku(AConn, ASubeKodu);
  Baslik := CrmScalarStr(AConn,
    'SELECT ISNULL(BASLIK,'''') FROM dbo.CRM_ROTA_PLAN WITH(NOLOCK) WHERE ROTA_ID = ' + IntToStr(ARotaId));
  Konu := 'Rota onay bekliyor: ' + Baslik;
  if Length(Konu) > 200 then
    Konu := Copy(Konu, 1, 200);
  Govde := CrmRotaOnayOzetMetni(AConn, ARotaId);
  if Trim(Govde) = '' then
    Govde := 'Rota no ' + IntToStr(ARotaId) + ' onayinizi bekliyor.';

  Alicilar := TStringList.Create;
  try
    CrmRotaOnayAlicilariDoldur(AConn, ASubeKodu, Alicilar);
    if Alicilar.Count = 0 then
    begin
      CrmMailLogYaz(AConn, 0, ARotaId, '', Konu, 'ATLANDI', 'Onay alicisi yok (parametre/admin EPOSTA)');
      Exit;
    end;
    if not Cfg.Aktif then
    begin
      CrmMailLogYaz(AConn, 0, ARotaId, Alicilar.CommaText, Konu, 'ATLANDI', 'CRM mail kapali');
      Exit;
    end;
    for I := 0 to Alicilar.Count - 1 do
    begin
      Alici := Alicilar[I];
      if CrmMailGonder(Cfg, Alici, Konu, Govde, Hata) then
        CrmMailLogYaz(AConn, 0, ARotaId, Alici, Konu, 'OK', 'ROTA_ONAY')
      else
        CrmMailLogYaz(AConn, 0, ARotaId, Alici, Konu, 'HATA', Hata);
    end;
  finally
    Alicilar.Free;
  end;
end;

procedure CrmGorevAtamaMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  AGorevId, AAktiviteId: Int64; AYeniAtananKullaniciId, AAtayanKullaniciId: Integer);
var
  Cfg: TCrmMailConfig;
  Alici, Konu, Govde, Hata, Detay, AtayanAd: string;
begin
  if AYeniAtananKullaniciId <= 0 then
    Exit;
  Cfg := CrmMailConfigOku(AConn, ASubeKodu);
  Alici := CrmKullaniciEposta(AConn, AYeniAtananKullaniciId);
  Detay := CrmGorevDetayMetni(AConn, AGorevId, AAktiviteId);
  Konu := Trim(CrmGorevKonuOku(AConn, AGorevId, AAktiviteId));
  if Konu <> '' then
    Konu := 'Yeni g'#246'rev atand'#305': ' + Konu
  else
    Konu := 'Yeni g'#246'rev atand'#305;
  if Length(Konu) > 200 then
    Konu := Copy(Konu, 1, 200);

  if not Cfg.Aktif then
  begin
    CrmMailLogYaz(AConn, AGorevId, AAktiviteId, Alici, Konu, 'ATLANDI', 'CRM mail kapali');
    Exit;
  end;
  if Alici = '' then
  begin
    CrmMailLogYaz(AConn, AGorevId, AAktiviteId, '', Konu, 'ATLANDI', 'Atanan kullanicida EPOSTA yok');
    Exit;
  end;

  AtayanAd := CrmKullaniciAd(AConn, AAtayanKullaniciId);
  Govde := 'Size yeni bir CRM g'#246'revi atand'#305'.' + sLineBreak + sLineBreak + Detay;
  if AtayanAd <> '' then
    Govde := Govde + sLineBreak + 'Atayan: ' + AtayanAd + sLineBreak;
  Govde := Govde + sLineBreak + '---' + sLineBreak + 'Yucel CRM';

  if CrmMailGonder(Cfg, Alici, Konu, Govde, Hata) then
    CrmMailLogYaz(AConn, AGorevId, AAktiviteId, Alici, Konu, 'OK', '')
  else
    CrmMailLogYaz(AConn, AGorevId, AAktiviteId, Alici, Konu, 'HATA', Hata);
end;

procedure CrmTopluGorevAtamaOzetMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  const AKaynakTip: string; AKaynakId: Int64; AAtayanKullaniciId: Integer);
var
  Cfg: TCrmMailConfig;
  Q: TUniQuery;
  KaynakKolon, KaynakAd, Tag, AtayanAd: string;
  Alici, Konu, Govde, Hata, Firma, TarStr: string;
  KulId, SonKulId, Adet: Integer;
  Satirlar: TStringList;

  procedure GonderVeLogla;
  var
    Zaten: string;
  begin
    if (SonKulId <= 0) or (Adet = 0) then
      Exit;
    Alici := CrmKullaniciEposta(AConn, SonKulId);
    Konu := Format('CRM: %d yeni g'#246'rev atand'#305' (%s)', [Adet, KaynakAd]);
    if Length(Konu) > 200 then
      Konu := Copy(Konu, 1, 200);
    if Alici = '' then
    begin
      CrmMailLogYaz(AConn, 0, AKaynakId, '', Konu, 'ATLANDI',
        Tag + ' - kullanicida EPOSTA yok (KulID=' + IntToStr(SonKulId) + ')');
      Exit;
    end;
    { Ayni gun ayni kaynak + alici icin tekrar gonderme (soft idempotency) }
    Zaten := CrmScalarStr(AConn,
      'SELECT COUNT(*) FROM dbo.CRM_MAIL_LOG WITH(NOLOCK) ' +
      'WHERE DURUM = ''OK'' AND ALICI_EPOSTA = ' + QuotedStr(Copy(Alici, 1, 255)) +
      ' AND HATA_MESAJI = ' + QuotedStr(Tag) +
      ' AND CAST(GONDERIM_UTC AS date) = CAST(SYSUTCDATETIME() AS date)');
    if (Zaten <> '') and (StrToIntDef(Zaten, 0) > 0) then
      Exit;

    Govde := Format('Size %d adet yeni CRM g'#246'revi olu'#351'turulmu'#351' ve atanm'#305#351't'#305'r (%s).',
      [Adet, KaynakAd]) + sLineBreak + sLineBreak +
      'G'#246'rev listesi:' + sLineBreak + Satirlar.Text;
    if AtayanAd <> '' then
      Govde := Govde + sLineBreak + 'Atayan: ' + AtayanAd + sLineBreak;
    Govde := Govde + sLineBreak + 'Detaylar i'#231'in CRM > G'#246'rev Listesi / Takvim ekranlarina bakabilirsiniz.' +
      sLineBreak + '---' + sLineBreak + 'Yucel CRM';

    if CrmMailGonder(Cfg, Alici, Konu, Govde, Hata) then
      CrmMailLogYaz(AConn, 0, AKaynakId, Alici, Konu, 'OK', Tag)
    else
      CrmMailLogYaz(AConn, 0, AKaynakId, Alici, Konu, 'HATA', Tag + ' - ' + Hata);
  end;

begin
  if (AKaynakId <= 0) or (AConn = nil) or not AConn.Connected then
    Exit;
  if SameText(AKaynakTip, 'ISPLAN') then
  begin
    KaynakKolon := 'IS_PLAN_ID';
    KaynakAd := 'i'#351' plan'#305' #' + IntToStr(AKaynakId);
    Tag := 'ISPLAN_ATAMA_OZET:' + IntToStr(AKaynakId);
  end
  else
  begin
    KaynakKolon := 'ROTA_ID';
    KaynakAd := 'rota plan'#305' #' + IntToStr(AKaynakId);
    Tag := 'ROTA_ATAMA_OZET:' + IntToStr(AKaynakId);
  end;
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''' + KaynakKolon + ''') IS NULL THEN ''0'' ELSE ''1'' END') <> '1' then
    Exit;

  Cfg := CrmMailConfigOku(AConn, ASubeKodu);
  if not Cfg.Aktif then
  begin
    CrmMailLogYaz(AConn, 0, AKaynakId, '', 'Toplu gorev atama ozeti', 'ATLANDI',
      Tag + ' - CRM mail kapali');
    Exit;
  end;

  AtayanAd := CrmKullaniciAd(AConn, AAtayanKullaniciId);
  Satirlar := TStringList.Create;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT G.GOREV_ID, ISNULL(G.ATANAN_KULLANICI_ID, 0) AS KUL_ID, A.KONU, ' +
      'LTRIM(RTRIM(COALESCE(NULLIF(C.CARI_ISIM, ''''), NULLIF(P.FIRMA_UNVAN, ''''), A.CARI_KOD, ''''))) AS FIRMA, ' +
      'A.AKTIVITE_TARIHI, G.BITIS_TARIHI ' +
      'FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
      'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
      'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
      'WHERE A.' + KaynakKolon + ' = :KID AND ISNULL(G.ATANAN_KULLANICI_ID, 0) > 0 ' +
      'AND G.TAMAMLANDI = 0 ' +
      'ORDER BY ISNULL(G.ATANAN_KULLANICI_ID, 0), A.AKTIVITE_TARIHI, G.GOREV_ID';
    Q.ParamByName('KID').AsLargeInt := AKaynakId;
    Q.Open;
    SonKulId := 0;
    Adet := 0;
    while not Q.Eof do
    begin
      KulId := Q.FieldByName('KUL_ID').AsInteger;
      if KulId <> SonKulId then
      begin
        GonderVeLogla;
        SonKulId := KulId;
        Adet := 0;
        Satirlar.Clear;
      end;
      Firma := Trim(Q.FieldByName('FIRMA').AsString);
      if Q.FieldByName('AKTIVITE_TARIHI').IsNull then
        TarStr := '-'
      else
        TarStr := FormatDateTime('dd.mm.yyyy hh:nn', Q.FieldByName('AKTIVITE_TARIHI').AsDateTime);
      Inc(Adet);
      Satirlar.Add(Format('%d) %s | %s | Plan: %s',
        [Adet, Trim(Q.FieldByName('KONU').AsString), Firma, TarStr]));
      Q.Next;
    end;
    GonderVeLogla;
    Q.Close;
  finally
    Q.Free;
    Satirlar.Free;
  end;
end;

function CrmMailTestGonder(AConn: TUniConnection; ASubeKodu: Integer;
  const AAliciEposta: string; out AHata: string): Boolean;
var
  Cfg: TCrmMailConfig;
  Konu, Govde: string;
begin
  Cfg := CrmMailConfigOku(AConn, ASubeKodu);
  if not Cfg.Aktif then
  begin
    AHata := 'CRM mail gonderimi kapali.';
    Result := False;
    Exit;
  end;
  Konu := 'Yucel CRM - Test maili';
  Govde := 'Bu mesaj CRM mail ayarlarinin testidir.' + sLineBreak +
    'Gonderim zamani: ' + FormatDateTime('dd.mm.yyyy hh:nn:ss', Now);
  Result := CrmMailGonder(Cfg, AAliciEposta, Konu, Govde, AHata);
  if Result then
    CrmMailLogYaz(AConn, 0, 0, AAliciEposta, Konu, 'OK', 'TEST')
  else
    CrmMailLogYaz(AConn, 0, 0, AAliciEposta, Konu, 'HATA', AHata);
end;

procedure CrmOzetAlicilariDoldur(AConn: TUniConnection; ASubeKodu: Integer; AList: TStrings);
var
  ParamEposta, Part: string;
  I: Integer;
begin
  if AList = nil then
    Exit;
  AList.Clear;
  ParamEposta := '';
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_MAIL_ALICILAR'') IS NULL THEN ''0'' ELSE ''1'' END') = '1' then
    ParamEposta := CrmScalarStr(AConn,
      'SELECT ISNULL(CRM_OZET_MAIL_ALICILAR,'''') FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = ' + IntToStr(ASubeKodu));
  Part := StringReplace(ParamEposta, ';', ',', [rfReplaceAll]);
  for I := 1 to Length(Part) do
    if Part[I] = #9 then
      Part[I] := ',';
  for Part in Part.Split([',']) do
    if (Trim(Part) <> '') and (Pos('@', Part) > 0) and (AList.IndexOf(Trim(Part)) < 0) then
      AList.Add(Trim(Part));
  if AList.Count = 0 then
    CrmRotaOnayAlicilariDoldur(AConn, ASubeKodu, AList);
end;

function CrmGunlukOzetMailGonder(AConn: TUniConnection; ASubeKodu: Integer;
  AForce: Boolean; out AHata: string): Integer;
var
  Cfg: TCrmMailConfig;
  Q: TUniQuery;
  Aktif: Boolean;
  BaseUrl, Konu, Govde, Alici, SonHata: string;
  Alicilar: TStringList;
  Ozet: TCrmGunlukOzet;
  Bugun: TDateTime;
  SonGonderim: TDateTime;
begin
  Result := 0;
  AHata := '';
  if (AConn = nil) or not AConn.Connected then
  begin
    AHata := 'Veritabani baglantisi yok.';
    Exit;
  end;
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_MAIL_AKTIF'') IS NULL THEN ''0'' ELSE ''1'' END') <> '1' then
  begin
    AHata := 'CRM ozet mail kolonlari yok (sema v41).';
    Exit;
  end;

  Cfg := CrmMailConfigOku(AConn, ASubeKodu);
  if not Cfg.Aktif then
  begin
    AHata := 'CRM mail gonderimi kapali.';
    Exit;
  end;

  Aktif := False;
  BaseUrl := '';
  SonGonderim := 0;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT ISNULL(CRM_OZET_MAIL_AKTIF,0) AS AKTIF, ISNULL(CRM_APP_BASE_URL,'''') AS URL, ' +
      'CRM_OZET_SON_GONDERIM_TARIH FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = :SUBE';
    Q.ParamByName('SUBE').AsInteger := ASubeKodu;
    Q.Open;
    if not Q.IsEmpty then
    begin
      Aktif := Q.FieldByName('AKTIF').AsInteger = 1;
      BaseUrl := Trim(Q.FieldByName('URL').AsString);
      if not Q.FieldByName('CRM_OZET_SON_GONDERIM_TARIH').IsNull then
        SonGonderim := Trunc(Q.FieldByName('CRM_OZET_SON_GONDERIM_TARIH').AsDateTime);
    end;
    Q.Close;
  finally
    Q.Free;
  end;

  if (not AForce) and (not Aktif) then
  begin
    AHata := 'Gunluk ozet mail kapali.';
    Exit;
  end;

  Bugun := Trunc(Date);
  if (not AForce) and (SonGonderim = Bugun) then
  begin
    AHata := 'Bugun zaten gonderildi.';
    Exit;
  end;

  Alicilar := TStringList.Create;
  try
    CrmOzetAlicilariDoldur(AConn, ASubeKodu, Alicilar);
    if Alicilar.Count = 0 then
    begin
      AHata := 'Ozet mail alicisi tanimli degil. CRM Mail > Alicilar alanina e-posta girin ' +
        'veya Rota onay e-posta / Admin kullanici EPOSTA tanimlayin.';
      CrmMailLogYaz(AConn, 0, 0, '', 'CRM Gunluk Ozet', 'ATLANDI', AHata);
      Exit;
    end;

    if AForce then
      CrmGunlukOzetYukle(AConn, StartOfTheMonth(Bugun), Bugun, Ozet)
    else
      CrmGunlukOzetYukle(AConn, Bugun, Bugun, Ozet);
    if Trim(BaseUrl) <> '' then
    begin
      if (Length(BaseUrl) > 0) and (BaseUrl[Length(BaseUrl)] = '/') then
        Delete(BaseUrl, Length(BaseUrl), 1);
    end;
    if Ozet.Bas <> Ozet.Bit then
      Konu := 'CRM G'#252'nl'#252'k '#214'zet - ' + FormatDateTime('dd.mm.yyyy', Ozet.Bas) +
        ' - ' + FormatDateTime('dd.mm.yyyy', Ozet.Bit)
    else
      Konu := 'CRM G'#252'nl'#252'k '#214'zet - ' + FormatDateTime('dd.mm.yyyy', Ozet.Bas);
    Govde := CrmGunlukOzetHtml(Ozet, BaseUrl);

    SonHata := '';
    for Alici in Alicilar do
    begin
      if CrmMailGonder(Cfg, Alici, Konu, Govde, AHata, True) then
      begin
        Inc(Result);
        CrmMailLogYaz(AConn, 0, 0, Alici, Konu, 'OK', 'GUNLUK_OZET');
      end
      else
      begin
        SonHata := AHata;
        CrmMailLogYaz(AConn, 0, 0, Alici, Konu, 'HATA', AHata);
      end;
    end;

    if Result > 0 then
    begin
      Q := TUniQuery.Create(nil);
      try
        Q.Connection := AConn;
        Q.SQL.Text :=
          'UPDATE dbo.PARAMETRE SET CRM_OZET_SON_GONDERIM_TARIH = :TAR WHERE SUBE_KODU = :SUBE';
        Q.ParamByName('TAR').AsDateTime := Bugun;
        Q.ParamByName('SUBE').AsInteger := ASubeKodu;
        Q.Execute;
      finally
        Q.Free;
      end;
      AHata := '';
    end
    else if SonHata <> '' then
      AHata := SonHata
    else
      AHata := Format('Hicbir aliciya gonderilemedi. Denenen: %s', [Alicilar.CommaText]);
  finally
    Alicilar.Free;
  end;
end;

function CrmMailLogMetin(AConn: TUniConnection; AMaxKayit: Integer): string;
var
  Q: TUniQuery;
  SL: TStringList;
  Tarih, Durum, Alici, Konu, Hata: string;
begin
  Result := '';
  if (AConn = nil) or not AConn.Connected then
    Exit('Veritabani baglantisi yok.');
  if AMaxKayit <= 0 then
    AMaxKayit := 40;
  if CrmScalarStr(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_MAIL_LOG'',''U'') IS NULL THEN ''0'' ELSE ''1'' END') <> '1' then
    Exit('CRM_MAIL_LOG tablosu yok (sema v19+).');
  SL := TStringList.Create;
  try
    Q := TUniQuery.Create(nil);
    try
      Q.Connection := AConn;
      Q.SQL.Text :=
        'SELECT TOP (' + IntToStr(AMaxKayit) + ') GONDERIM_UTC, ALICI_EPOSTA, KONU, DURUM, HATA_MESAJI ' +
        'FROM dbo.CRM_MAIL_LOG ORDER BY LOG_ID DESC';
      Q.Open;
      while not Q.Eof do
      begin
        Tarih := FormatDateTime('dd.mm.yyyy hh:nn:ss', Q.FieldByName('GONDERIM_UTC').AsDateTime);
        Durum := Trim(Q.FieldByName('DURUM').AsString);
        Alici := Trim(Q.FieldByName('ALICI_EPOSTA').AsString);
        Konu := Trim(Q.FieldByName('KONU').AsString);
        Hata := Trim(Q.FieldByName('HATA_MESAJI').AsString);
        SL.Add(Format('[%s] %s | %s | %s', [Tarih, Durum, Alici, Konu]));
        if Hata <> '' then
          SL.Add('  -> ' + Hata);
        Q.Next;
      end;
      Q.Close;
    finally
      Q.Free;
    end;
    if SL.Count = 0 then
      Result := '(Henuz mail log kaydi yok.)'
    else
      Result := SL.Text;
  finally
    SL.Free;
  end;
end;

end.
