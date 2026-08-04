unit CrmGunlukIstatistikU;

{ Gunluk CRM KPI + personel ozet. Dashboard ve 18:00 mail ayni API'yi kullanir. }

interface

uses
  SysUtils, Classes, DBAccess, Uni;

type
  TCrmGunlukKpi = record
    AktiviteAcilan: Integer;
    AktiviteKapanan: Integer;
    GorevAcilan: Integer;
    GorevTamamlanan: Integer;
    GorevAcik: Integer;
    GorevGeciken: Integer;
    GorevTamamPct: Double;
    SipariseDonusen: Integer;
    RotaZiyaretToplam: Integer;
    RotaZiyaretTamam: Integer;
    RotaZiyaretPct: Double;
  end;

  TCrmGunlukPersonel = record
    KullaniciId: Integer;
    Personel: string;
    GorevToplam: Integer;
    GorevTamam: Integer;
    GorevAcik: Integer;
    GorevGeciken: Integer;
    GorevPct: Double;
    BugunKapatan: Integer;
    ZiyaretToplam: Integer;
    ZiyaretTamam: Integer;
    ZiyaretPct: Double;
  end;

  TCrmGunlukPersonelArr = array of TCrmGunlukPersonel;

  { Musteri istegi: gunluk raporda satir bazli islem listesi
    (NO / PLASIYER / FIRMA ADI / KONU / YAPILAN ISLEM-ALINAN AKSIYON) }
  TCrmGunlukIslem = record
    Plasiyer: string;
    Firma: string;
    Konu: string;
    Islem: string;
    IslemDetay: string;
    IslemZamani: TDateTime;
  end;

  TCrmGunlukIslemArr = array of TCrmGunlukIslem;

  TCrmGunlukOzet = record
    Bas: TDateTime;
    Bit: TDateTime;
    Kpi: TCrmGunlukKpi;
    Personel: TCrmGunlukPersonelArr;
    Islemler: TCrmGunlukIslemArr;
  end;

procedure CrmGunlukOzetYukle(AConn: TUniConnection; ABas, ABit: TDateTime;
  out AOzet: TCrmGunlukOzet);

function CrmGunlukOzetMetin(const AOzet: TCrmGunlukOzet): string;
function CrmGunlukOzetHtml(const AOzet: TCrmGunlukOzet; const ADashboardUrl: string): string;
function CrmGunlukChartHtml(const AOzet: TCrmGunlukOzet; const ACacheJsUrl: string = ''): string;

implementation

uses
  System.DateUtils, System.Math, StrUtils, CrmChartU;

function ScalarInt(AConn: TUniConnection; const ASQL: string;
  ABas, ABit: TDateTime): Integer;
var
  Q: TUniQuery;
begin
  Result := 0;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text := ASQL;
    if Q.Params.FindParam('BAS') <> nil then
      Q.ParamByName('BAS').AsDateTime := ABas;
    if Q.Params.FindParam('BIT') <> nil then
      Q.ParamByName('BIT').AsDateTime := ABit;
    Q.Open;
    if not Q.Fields[0].IsNull then
      Result := Q.Fields[0].AsInteger;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function Pct(ATamam, AToplam: Integer): Double;
begin
  if AToplam <= 0 then
    Result := 0
  else
    Result := RoundTo((ATamam * 100.0) / AToplam, -1);
end;

procedure CrmGunlukOzetYukle(AConn: TUniConnection; ABas, ABit: TDateTime;
  out AOzet: TCrmGunlukOzet);
var
  Q: TUniQuery;
  N: Integer;
  Bas, Bit: TDateTime;
begin
  FillChar(AOzet, SizeOf(AOzet), 0);
  Bas := Trunc(ABas);
  Bit := Trunc(ABit) + 1;
  AOzet.Bas := Bas;
  AOzet.Bit := Trunc(ABit);

  if (AConn = nil) or not AConn.Connected then
    Exit;

  AOzet.Kpi.AktiviteAcilan := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_AKTIVITE A WITH(NOLOCK) ' +
    'WHERE ISNULL(A.TIP,'''') <> ''TASK'' ' +
    'AND A.AKTIVITE_TARIHI >= :BAS AND A.AKTIVITE_TARIHI < :BIT', Bas, Bit);

  AOzet.Kpi.AktiviteKapanan := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_AKTIVITE A WITH(NOLOCK) ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
    'WHERE ISNULL(A.TIP,'''') <> ''TASK'' AND ISNULL(D.KAPANIS_MI, 0) = 1 ' +
    'AND ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC) >= :BAS ' +
    'AND ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC) < :BIT', Bas, Bit);

  AOzet.Kpi.GorevAcilan := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'WHERE A.OLUSTURMA_UTC >= :BAS AND A.OLUSTURMA_UTC < :BIT', Bas, Bit);

  AOzet.Kpi.GorevTamamlanan := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
    'WHERE (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) ' +
    'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) >= :BAS ' +
    'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) < :BIT', Bas, Bit);

  AOzet.Kpi.GorevAcik := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
    'WHERE G.BITIS_TARIHI >= :BAS AND G.BITIS_TARIHI < :BIT ' +
    'AND G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0', Bas, Bit);

  AOzet.Kpi.GorevGeciken := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
    'WHERE G.BITIS_TARIHI >= :BAS AND G.BITIS_TARIHI < :BIT ' +
    'AND G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0 ' +
    'AND G.BITIS_TARIHI < CAST(GETDATE() AS date)', Bas, Bit);

  AOzet.Kpi.GorevTamamPct := Pct(AOzet.Kpi.GorevTamamlanan,
    AOzet.Kpi.GorevTamamlanan + AOzet.Kpi.GorevAcik);

  AOzet.Kpi.SipariseDonusen := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.SIPARIS_BASLIK SB WITH(NOLOCK) ' +
    'WHERE ISNULL(SB.NetsisSiparisNo, '''') <> '''' ' +
    'AND ISNULL(SB.AcikKapaliTarih, SB.Tarih) >= :BAS ' +
    'AND ISNULL(SB.AcikKapaliTarih, SB.Tarih) < :BIT', Bas, Bit);

  AOzet.Kpi.RotaZiyaretToplam := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_ROTA_PLAN_DURAK D WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_ROTA_PLAN R ON R.ROTA_ID = D.ROTA_ID ' +
    'WHERE R.PLANLAMA_TARIHI >= :BAS AND R.PLANLAMA_TARIHI < :BIT ' +
    'AND R.DURUM IN (''ONAYLI'',''ONAY_BEKLIYOR'') AND D.GOREV_ID IS NOT NULL', Bas, Bit);

  AOzet.Kpi.RotaZiyaretTamam := ScalarInt(AConn,
    'SELECT COUNT(*) FROM dbo.CRM_ROTA_PLAN_DURAK D WITH(NOLOCK) ' +
    'INNER JOIN dbo.CRM_ROTA_PLAN R ON R.ROTA_ID = D.ROTA_ID ' +
    'INNER JOIN dbo.CRM_GOREV G ON G.GOREV_ID = D.GOREV_ID ' +
    'LEFT JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_DURUM AD ON AD.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
    'WHERE R.PLANLAMA_TARIHI >= :BAS AND R.PLANLAMA_TARIHI < :BIT ' +
    'AND R.DURUM IN (''ONAYLI'',''ONAY_BEKLIYOR'') ' +
    'AND (G.TAMAMLANDI = 1 OR ISNULL(AD.KAPANIS_MI, 0) = 1)', Bas, Bit);

  AOzet.Kpi.RotaZiyaretPct := Pct(AOzet.Kpi.RotaZiyaretTamam, AOzet.Kpi.RotaZiyaretToplam);

  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT ISNULL(G.ATANAN_KULLANICI_ID, 0) AS KUL_ID, ' +
      'ISNULL(K.KullaniciAd, CONVERT(varchar(20), G.ATANAN_KULLANICI_ID)) AS PERSONEL, ' +
      'COUNT(*) AS GOREV_TOPLAM, ' +
      'SUM(CASE WHEN (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) AS GOREV_TAMAM, ' +
      'SUM(CASE WHEN (G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0) THEN 1 ELSE 0 END) AS GOREV_ACIK, ' +
      'SUM(CASE WHEN (G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0) AND G.BITIS_TARIHI < CAST(GETDATE() AS date) THEN 1 ELSE 0 END) AS GOREV_GECIKEN, ' +
      'SUM(CASE WHEN (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) ' +
      'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) >= :BAS ' +
      'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) < :BIT THEN 1 ELSE 0 END) AS BUGUN_KAPATAN, ' +
      'SUM(CASE WHEN Z.GOREV_ID IS NOT NULL THEN 1 ELSE 0 END) AS ZIYARET_TOPLAM, ' +
      'SUM(CASE WHEN Z.GOREV_ID IS NOT NULL AND (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) AS ZIYARET_TAMAM ' +
      'FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
      'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
      'LEFT JOIN dbo.Kullanici K ON K.KullaniciID = G.ATANAN_KULLANICI_ID ' +
      'LEFT JOIN (SELECT DISTINCT RD.GOREV_ID FROM dbo.CRM_ROTA_PLAN_DURAK RD WITH(NOLOCK) ' +
      'INNER JOIN dbo.CRM_ROTA_PLAN RR WITH(NOLOCK) ON RR.ROTA_ID = RD.ROTA_ID ' +
      'WHERE RD.GOREV_ID IS NOT NULL AND RR.PLANLAMA_TARIHI >= :BAS AND RR.PLANLAMA_TARIHI < :BIT) Z ON Z.GOREV_ID = G.GOREV_ID ' +
      'WHERE G.BITIS_TARIHI >= :BAS AND G.BITIS_TARIHI < :BIT ' +
      'GROUP BY ISNULL(G.ATANAN_KULLANICI_ID, 0), ISNULL(K.KullaniciAd, CONVERT(varchar(20), G.ATANAN_KULLANICI_ID)) ' +
      'ORDER BY PERSONEL';
    Q.ParamByName('BAS').AsDateTime := Bas;
    Q.ParamByName('BIT').AsDateTime := Bit;
    Q.Open;
    N := 0;
    while not Q.Eof do
    begin
      SetLength(AOzet.Personel, N + 1);
      AOzet.Personel[N].KullaniciId := Q.FieldByName('KUL_ID').AsInteger;
      AOzet.Personel[N].Personel := Q.FieldByName('PERSONEL').AsString;
      AOzet.Personel[N].GorevToplam := Q.FieldByName('GOREV_TOPLAM').AsInteger;
      AOzet.Personel[N].GorevTamam := Q.FieldByName('GOREV_TAMAM').AsInteger;
      AOzet.Personel[N].GorevAcik := Q.FieldByName('GOREV_ACIK').AsInteger;
      AOzet.Personel[N].GorevGeciken := Q.FieldByName('GOREV_GECIKEN').AsInteger;
      AOzet.Personel[N].GorevPct := Pct(AOzet.Personel[N].GorevTamam, AOzet.Personel[N].GorevToplam);
      AOzet.Personel[N].BugunKapatan := Q.FieldByName('BUGUN_KAPATAN').AsInteger;
      AOzet.Personel[N].ZiyaretToplam := Q.FieldByName('ZIYARET_TOPLAM').AsInteger;
      AOzet.Personel[N].ZiyaretTamam := Q.FieldByName('ZIYARET_TAMAM').AsInteger;
      AOzet.Personel[N].ZiyaretPct := Pct(AOzet.Personel[N].ZiyaretTamam, AOzet.Personel[N].ZiyaretToplam);
      Inc(N);
      Q.Next;
    end;
    Q.Close;

    { Satir bazli islem listesi: o gun kapanan aktiviteler + tamamlanan gorevler }
    Q.SQL.Text :=
      'SELECT TOP 150 PLASIYER, FIRMA, KONU, ISLEM, ISLEM_DETAY, SIRA_TARIH FROM ( ' +
      'SELECT ISNULL(K.KullaniciAd, '''') AS PLASIYER, ' +
      'LTRIM(RTRIM(COALESCE(NULLIF(C.CARI_ISIM, ''''), NULLIF(P.FIRMA_UNVAN, ''''), A.CARI_KOD, ''''))) AS FIRMA, ' +
      'ISNULL(TK.ACIKLAMA, A.TIP) AS KONU, ' +
      'LEFT(ISNULL(NULLIF(LTRIM(RTRIM(A.ACIKLAMA)), ''''), A.KONU), 300) AS ISLEM, ' +
      'ISNULL(NULLIF(LTRIM(RTRIM(A.ACIKLAMA)), ''''), A.KONU) AS ISLEM_DETAY, ' +
      'ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC) AS SIRA_TARIH ' +
      'FROM dbo.CRM_AKTIVITE A WITH(NOLOCK) ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_TIP TK ON TK.TIP_ID = A.AKTIVITE_TIP_ID ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
      'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
      'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
      'LEFT JOIN dbo.Kullanici K ON K.KullaniciID = A.OLUSTURAN_KULLANICI_ID ' +
      'WHERE ISNULL(TK.KOD, A.TIP) <> ''TASK'' AND ISNULL(D.KAPANIS_MI, 0) = 1 ' +
      'AND ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC) >= :BAS ' +
      'AND ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC) < :BIT ' +
      'UNION ALL ' +
      'SELECT ISNULL(K.KullaniciAd, '''') AS PLASIYER, ' +
      'LTRIM(RTRIM(COALESCE(NULLIF(C.CARI_ISIM, ''''), NULLIF(P.FIRMA_UNVAN, ''''), A.CARI_KOD, ''''))) AS FIRMA, ' +
      'ISNULL(TK.ACIKLAMA, ''Gorev'') AS KONU, ' +
      'LEFT(ISNULL(NULLIF(LTRIM(RTRIM(A.ACIKLAMA)), ''''), A.KONU), 300) AS ISLEM, ' +
      'ISNULL(NULLIF(LTRIM(RTRIM(A.ACIKLAMA)), ''''), A.KONU) AS ISLEM_DETAY, ' +
      'ISNULL(G.TAMAMLANMA_UTC, ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC)) AS SIRA_TARIH ' +
      'FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
      'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_TIP TK ON TK.TIP_ID = A.AKTIVITE_TIP_ID ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
      'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
      'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
      'LEFT JOIN dbo.Kullanici K ON K.KullaniciID = G.ATANAN_KULLANICI_ID ' +
      'WHERE (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) ' +
      'AND ISNULL(G.TAMAMLANMA_UTC, ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC)) >= :BAS ' +
      'AND ISNULL(G.TAMAMLANMA_UTC, ISNULL(A.GUNCELLEME_UTC, A.OLUSTURMA_UTC)) < :BIT ' +
      ') X ORDER BY PLASIYER, SIRA_TARIH';
    Q.ParamByName('BAS').AsDateTime := Bas;
    Q.ParamByName('BIT').AsDateTime := Bit;
    Q.Open;
    N := 0;
    while not Q.Eof do
    begin
      SetLength(AOzet.Islemler, N + 1);
      AOzet.Islemler[N].Plasiyer := Q.FieldByName('PLASIYER').AsString;
      AOzet.Islemler[N].Firma := Q.FieldByName('FIRMA').AsString;
      AOzet.Islemler[N].Konu := Q.FieldByName('KONU').AsString;
      AOzet.Islemler[N].Islem := Q.FieldByName('ISLEM').AsString;
      AOzet.Islemler[N].IslemDetay := Q.FieldByName('ISLEM_DETAY').AsString;
      AOzet.Islemler[N].IslemZamani := Q.FieldByName('SIRA_TARIH').AsDateTime;
      Inc(N);
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmGunlukOzetMetin(const AOzet: TCrmGunlukOzet): string;
var
  SL: TStringList;
  I: Integer;
  P: TCrmGunlukPersonel;
  Donem: string;
begin
  SL := TStringList.Create;
  try
    Donem := FormatDateTime('dd.mm.yyyy', AOzet.Bas);
    if AOzet.Bas <> AOzet.Bit then
      Donem := Donem + ' - ' + FormatDateTime('dd.mm.yyyy', AOzet.Bit);
    SL.Add('CRM G'#252'nl'#252'k '#214'zet - ' + Donem);
    SL.Add('');
    SL.Add('=== Bug'#252'n ne oldu? ===');
    SL.Add(Format('Aktivite a'#231#305'lan: %d', [AOzet.Kpi.AktiviteAcilan]));
    SL.Add(Format('Aktivite kapanan: %d', [AOzet.Kpi.AktiviteKapanan]));
    SL.Add(Format('G'#246'rev a'#231#305'lan: %d', [AOzet.Kpi.GorevAcilan]));
    SL.Add(Format('G'#246'rev tamamlanan: %d', [AOzet.Kpi.GorevTamamlanan]));
    SL.Add(Format('G'#246'rev a'#231#305'k (plan): %d', [AOzet.Kpi.GorevAcik]));
    SL.Add(Format('G'#246'rev geciken: %d', [AOzet.Kpi.GorevGeciken]));
    SL.Add(Format('G'#246'rev tamamlanma: %.1f%%', [AOzet.Kpi.GorevTamamPct]));
    SL.Add(Format('Teklif -> Netsis sipari'#351': %d', [AOzet.Kpi.SipariseDonusen]));
    SL.Add(Format('Rota ziyaret tamam: %d / %d (%.1f%%)',
      [AOzet.Kpi.RotaZiyaretTamam, AOzet.Kpi.RotaZiyaretToplam, AOzet.Kpi.RotaZiyaretPct]));
    SL.Add('');
    SL.Add('=== Yapilan islemler ===');
    for I := 0 to High(AOzet.Islemler) do
      SL.Add(Format('%d | %s | %s | %s | %s | %s',
        [I + 1, AOzet.Islemler[I].Plasiyer, AOzet.Islemler[I].Firma,
         AOzet.Islemler[I].Konu, FormatDateTime('dd.mm.yyyy hh:nn', AOzet.Islemler[I].IslemZamani), AOzet.Islemler[I].Islem]));
    if Length(AOzet.Islemler) = 0 then
      SL.Add('(Bu donemde kapanan islem yok)');
    SL.Add('');
    SL.Add('=== Plasiyer bazinda ===');
    for I := 0 to High(AOzet.Personel) do
    begin
      P := AOzet.Personel[I];
      SL.Add(Format(
        '%s | G'#246'rev %d/%d (%.0f%%) | A'#231#305'k: %d | Geciken: %d | Bug'#252'n kapatt'#305': %d | Ziyaret %d/%d (%.0f%%)',
        [P.Personel, P.GorevTamam, P.GorevToplam, P.GorevPct, P.GorevAcik, P.GorevGeciken,
         P.BugunKapatan, P.ZiyaretTamam, P.ZiyaretToplam, P.ZiyaretPct]));
    end;
    if Length(AOzet.Personel) = 0 then
      SL.Add('(Plasiyer kayd'#305' yok)');
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

function HtmlEsc(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function CrmGunlukOzetHtml(const AOzet: TCrmGunlukOzet; const ADashboardUrl: string): string;
var
  SL: TStringList;
  I: Integer;
  P: TCrmGunlukPersonel;
  Url, Donem: string;
begin
  SL := TStringList.Create;
  try
    Donem := FormatDateTime('dd.mm.yyyy', AOzet.Bas);
    if AOzet.Bas <> AOzet.Bit then
      Donem := Donem + ' - ' + FormatDateTime('dd.mm.yyyy', AOzet.Bit);
    SL.Add('<!DOCTYPE html><html><head><meta charset="utf-8"></head><body style="font-family:Segoe UI,Arial,sans-serif;font-size:14px;color:#222">');
    SL.Add('<h2 style="color:#315b7d">CRM G'#252'nl'#252'k '#214'zet - ' + HtmlEsc(Donem) + '</h2>');
    Url := Trim(ADashboardUrl);
    if Url <> '' then
      SL.Add('<p><a href="' + HtmlEsc(Url) +
        '" style="background:#315b7d;color:#fff;padding:8px 14px;text-decoration:none;border-radius:4px">' +
        'Uygulamayi a'#231' &rarr; G'#252'nl'#252'k '#214'zet</a></p>' +
        '<p style="color:#666;font-size:12px">Giri'#351' yapt'#305'ktan sonra: <b>CRM</b> men'#252' &gt; <b>G'#252'nl'#252'k '#214'zet</b> ' +
        '(grafikler ve plasiyer tablosu)</p>');
    if AOzet.Bas <> AOzet.Bit then
      SL.Add('<h3 style="color:#315b7d">D'#246'nem '#246'zeti</h3>')
    else
      SL.Add('<h3 style="color:#315b7d">Bug'#252'n ne oldu?</h3>');
    SL.Add('<table cellpadding="6" cellspacing="0" border="1" style="border-collapse:collapse;margin:12px 0">');
    SL.Add('<tr style="background:#eee"><th align="left">Metrik</th><th align="right">De'#287'er</th></tr>');
    SL.Add(Format('<tr><td>Aktivite a'#231#305'lan</td><td align="right">%d</td></tr>', [AOzet.Kpi.AktiviteAcilan]));
    SL.Add(Format('<tr><td>Aktivite kapanan</td><td align="right">%d</td></tr>', [AOzet.Kpi.AktiviteKapanan]));
    SL.Add(Format('<tr><td>G'#246'rev a'#231#305'lan</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevAcilan]));
    SL.Add(Format('<tr><td>G'#246'rev tamamlanan</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevTamamlanan]));
    SL.Add(Format('<tr><td>G'#246'rev a'#231#305'k</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevAcik]));
    if AOzet.Kpi.GorevGeciken > 0 then
      SL.Add(Format('<tr style="background:#ffebee"><td><b>G'#246'rev geciken</b></td><td align="right"><b>%d</b></td></tr>',
        [AOzet.Kpi.GorevGeciken]))
    else
      SL.Add(Format('<tr><td>G'#246'rev geciken</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevGeciken]));
    SL.Add(Format('<tr><td>G'#246'rev tamamlanma %%</td><td align="right">%.1f</td></tr>', [AOzet.Kpi.GorevTamamPct]));
    SL.Add(Format('<tr><td>Teklif &rarr; Netsis sipari'#351'</td><td align="right">%d</td></tr>', [AOzet.Kpi.SipariseDonusen]));
    SL.Add(Format('<tr><td>Rota ziyaret</td><td align="right">%d / %d (%.1f%%)</td></tr>',
      [AOzet.Kpi.RotaZiyaretTamam, AOzet.Kpi.RotaZiyaretToplam, AOzet.Kpi.RotaZiyaretPct]));
    SL.Add('</table>');
    SL.Add('<h3 style="color:#315b7d">Yap'#305'lan i'#351'lemler</h3>');
    SL.Add('<table cellpadding="6" cellspacing="0" border="1" style="border-collapse:collapse;width:100%;font-size:13px">');
    SL.Add('<tr style="background:#eee"><th>NO</th><th>PLAS'#304'YER</th><th>F'#304'RMA ADI</th><th>KONU</th>' +
      '<th>ZAMAN</th><th>YAPILAN '#304#350'LEM / ALINAN AKS'#304'YON</th><th>DETAY</th></tr>');
    for I := 0 to High(AOzet.Islemler) do
      SL.Add(Format(
        '<tr><td align="center">%d</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>',
        [I + 1, HtmlEsc(AOzet.Islemler[I].Plasiyer), HtmlEsc(AOzet.Islemler[I].Firma),
         HtmlEsc(AOzet.Islemler[I].Konu), HtmlEsc(FormatDateTime('dd.mm.yyyy hh:nn', AOzet.Islemler[I].IslemZamani)),
         HtmlEsc(AOzet.Islemler[I].Islem), HtmlEsc(LeftStr(AOzet.Islemler[I].IslemDetay, 400))]));
    if Length(AOzet.Islemler) = 0 then
      SL.Add('<tr><td colspan="7">(Bu d'#246'nemde kapanan i'#351'lem yok)</td></tr>');
    SL.Add('</table>');
    SL.Add('<h3 style="color:#315b7d">Plasiyer bazinda</h3>');
    SL.Add('<table cellpadding="6" cellspacing="0" border="1" style="border-collapse:collapse;width:100%;font-size:13px">');
    SL.Add('<tr style="background:#eee"><th>Plasiyer</th><th>G'#246'rev</th><th>%</th><th>A'#231#305'k</th><th>Geciken</th>' +
      '<th>Bug'#252'n kapatt'#305'</th><th>Ziyaret</th><th>Ziy.%</th></tr>');
    for I := 0 to High(AOzet.Personel) do
    begin
      P := AOzet.Personel[I];
      if P.GorevGeciken > 0 then
        SL.Add(Format(
          '<tr style="background:#ffebee"><td>%s</td><td>%d/%d</td><td>%.0f</td><td>%d</td><td><b>%d</b></td><td>%d</td><td>%d/%d</td><td>%.0f</td></tr>',
          [HtmlEsc(P.Personel), P.GorevTamam, P.GorevToplam, P.GorevPct, P.GorevAcik, P.GorevGeciken,
           P.BugunKapatan, P.ZiyaretTamam, P.ZiyaretToplam, P.ZiyaretPct]))
      else
        SL.Add(Format(
          '<tr><td>%s</td><td>%d/%d</td><td>%.0f</td><td>%d</td><td>%d</td><td>%d</td><td>%d/%d</td><td>%.0f</td></tr>',
          [HtmlEsc(P.Personel), P.GorevTamam, P.GorevToplam, P.GorevPct, P.GorevAcik, P.GorevGeciken,
           P.BugunKapatan, P.ZiyaretTamam, P.ZiyaretToplam, P.ZiyaretPct]));
    end;
    if Length(AOzet.Personel) = 0 then
      SL.Add('<tr><td colspan="8">(Plasiyer kayd'#305' yok)</td></tr>');
    SL.Add('</table></body></html>');
    Result := SL.Text;
  finally
    SL.Free;
  end;
end;

function JsNum(const V: Double): string;
begin
  Result := StringReplace(FormatFloat('0.##', V), ',', '.', []);
end;

function CrmGunlukChartHtml(const AOzet: TCrmGunlukOzet; const ACacheJsUrl: string): string;
var
  Labels, PctData, JsUrl: string;
  I, RotaKalan: Integer;
  P: TCrmGunlukPersonel;
begin
  Labels := '';
  PctData := '';
  for I := 0 to High(AOzet.Personel) do
  begin
    P := AOzet.Personel[I];
    if Labels <> '' then
    begin
      Labels := Labels + ',';
      PctData := PctData + ',';
    end;
    Labels := Labels + '"' + StringReplace(P.Personel, '"', '', [rfReplaceAll]) + '"';
    PctData := PctData + JsNum(P.GorevPct);
  end;
  if Labels = '' then
  begin
    Labels := '"-"';
    PctData := '0';
  end;

  RotaKalan := AOzet.Kpi.RotaZiyaretToplam - AOzet.Kpi.RotaZiyaretTamam;
  if RotaKalan < 0 then
    RotaKalan := 0;

  JsUrl := Trim(ACacheJsUrl);
  if JsUrl = '' then
    JsUrl := '/files/js/chart.umd.min.js';

  Result :=
    '<!DOCTYPE html><html><head><meta charset="utf-8">' +
    CrmChartJsLoaderScript(JsUrl) +
    '<style>html,body{margin:0;padding:10px;box-sizing:border-box;font-family:Segoe UI,sans-serif;background:#f7f8fa;height:100%}' +
    '.row{display:flex;gap:12px;height:calc(100% - 12px);align-items:stretch;flex-wrap:nowrap}' +
    '.box{flex:1;min-width:0;background:#fff;border:1px solid #ddd;border-radius:8px;padding:10px;box-sizing:border-box;display:flex;flex-direction:column}' +
    'h3{margin:0 0 8px;font-size:14px;font-weight:600;color:#315b7d}.cwrap{position:relative;width:100%;flex:1;min-height:240px}' +
    '.cwrap canvas{width:100%!important;height:100%!important}' +
    '#wait{padding:12px;color:#666;font-size:14px}</style></head><body>' +
    '<div id="wait">Grafikler yukleniyor...</div>' +
    '<div class="row">' +
    '<div class="box box-pie"><h3>G'#246'rev durumu</h3><div class="cwrap"><canvas id="c1"></canvas></div></div>' +
    '<div class="box box-rota"><h3>Rota ziyaret</h3><div class="cwrap"><canvas id="c3"></canvas></div></div>' +
    '<div class="box box-bar"><h3>Plasiyer tamamlanma %</h3><div class="cwrap"><canvas id="c2"></canvas></div></div>' +
    '</div><script>' +
    'var crmValueLabels={id:"crmValueLabels",afterDatasetsDraw:function(chart){' +
    'var ctx=chart.ctx;chart.data.datasets.forEach(function(ds,dsi){' +
    'var meta=chart.getDatasetMeta(dsi);if(meta.hidden)return;' +
    'meta.data.forEach(function(el,idx){var val=ds.data[idx];' +
    'if(val===null||val===undefined)return;var txt=String(val);' +
    'if(chart.config.type==="bar")txt=Math.round(Number(val))+"%";' +
    'if(chart.config.type==="doughnut"&&Number(val)===0)return;' +
    'var p=el.tooltipPosition();ctx.save();' +
    'if(chart.config.type==="doughnut"){ctx.fillStyle="#fff";ctx.font="bold 14px Segoe UI";' +
    'ctx.textAlign="center";ctx.textBaseline="middle";ctx.fillText(txt,p.x,p.y);}' +
    'else{var bar=el,h=Math.abs(bar.base-bar.y);if(h<3)return;' +
    'ctx.font="bold 12px Segoe UI";ctx.textAlign="center";' +
    'if(h>=18){ctx.fillStyle="#fff";ctx.textBaseline="middle";ctx.fillText(txt,bar.x,bar.y+h/2);}' +
    'else{ctx.fillStyle="#222";ctx.textBaseline="bottom";ctx.fillText(txt,bar.x,bar.y-4);}}' +
    'ctx.restore();});});}};' +
    'function draw(){crmLoadChart(function(ok){' +
    'var w=document.getElementById("wait");if(w)w.style.display="none";' +
    'if(!ok){document.body.innerHTML=''<div style="padding:20px;color:#c62828;font-family:Segoe UI,sans-serif">Chart.js yuklenemedi. files/js veya internet (CDN) kontrol edin.</div>'';return;}' +
    'Chart.register(crmValueLabels);' +
    'new Chart(document.getElementById("c1"),{type:"doughnut",data:{labels:["Tamamlanan","Acik","Geciken"],' +
    'datasets:[{data:[' + IntToStr(AOzet.Kpi.GorevTamamlanan) + ',' + IntToStr(AOzet.Kpi.GorevAcik) + ',' +
    IntToStr(AOzet.Kpi.GorevGeciken) + '],backgroundColor:["#2e7d32","#f9a825","#c62828"]}]},' +
    'options:{responsive:true,maintainAspectRatio:false,layout:{padding:{top:4,bottom:4}},' +
    'plugins:{legend:{position:"bottom",labels:{boxWidth:12,padding:8,font:{size:12}}},tooltip:{enabled:true}}}});' +
    'new Chart(document.getElementById("c3"),{type:"doughnut",data:{labels:["Tamamlanan","Kalan"],' +
    'datasets:[{data:[' + IntToStr(AOzet.Kpi.RotaZiyaretTamam) + ',' + IntToStr(RotaKalan) +
    '],backgroundColor:["#1565c0","#b0bec5"]}]},' +
    'options:{responsive:true,maintainAspectRatio:false,layout:{padding:{top:4,bottom:4}},' +
    'plugins:{legend:{position:"bottom",labels:{boxWidth:12,padding:8,font:{size:12}}},tooltip:{enabled:true}}}});' +
    'new Chart(document.getElementById("c2"),{type:"bar",data:{labels:[' + Labels + '],' +
    'datasets:[{label:"Tamamlanma %",data:[' + PctData + '],backgroundColor:"#315b7d"}]},' +
    'options:{responsive:true,maintainAspectRatio:false,layout:{padding:{top:8,bottom:8,left:4,right:4}},' +
    'scales:{x:{ticks:{maxRotation:45,minRotation:45,autoSkip:false,font:{size:11}}},' +
    'y:{beginAtZero:true,max:100,ticks:{stepSize:25,font:{size:11}}}},' +
    'plugins:{legend:{display:false},tooltip:{enabled:true}}}});});}' +
    'if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",draw);else draw();' +
    '</script></body></html>';
end;

end.
