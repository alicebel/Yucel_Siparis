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

  TCrmGunlukOzet = record
    Bas: TDateTime;
    Bit: TDateTime;
    Kpi: TCrmGunlukKpi;
    Personel: TCrmGunlukPersonelArr;
  end;

procedure CrmGunlukOzetYukle(AConn: TUniConnection; ABas, ABit: TDateTime;
  out AOzet: TCrmGunlukOzet);

function CrmGunlukOzetMetin(const AOzet: TCrmGunlukOzet): string;
function CrmGunlukOzetHtml(const AOzet: TCrmGunlukOzet; const ADashboardUrl: string): string;
function CrmGunlukChartHtml(const AOzet: TCrmGunlukOzet): string;

implementation

uses
  System.DateUtils, System.Math, StrUtils;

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
  finally
    Q.Free;
  end;
end;

function CrmGunlukOzetMetin(const AOzet: TCrmGunlukOzet): string;
var
  SL: TStringList;
  I: Integer;
  P: TCrmGunlukPersonel;
begin
  SL := TStringList.Create;
  try
    SL.Add('CRM Gunluk Ozet — ' + FormatDateTime('dd.mm.yyyy', AOzet.Bas));
    SL.Add('');
    SL.Add('=== Bugun ne oldu? ===');
    SL.Add(Format('Aktivite acilan: %d', [AOzet.Kpi.AktiviteAcilan]));
    SL.Add(Format('Aktivite kapanan: %d', [AOzet.Kpi.AktiviteKapanan]));
    SL.Add(Format('Gorev acilan: %d', [AOzet.Kpi.GorevAcilan]));
    SL.Add(Format('Gorev tamamlanan: %d', [AOzet.Kpi.GorevTamamlanan]));
    SL.Add(Format('Gorev acik (plan bugun): %d', [AOzet.Kpi.GorevAcik]));
    SL.Add(Format('Gorev geciken: %d', [AOzet.Kpi.GorevGeciken]));
    SL.Add(Format('Gorev tamamlanma: %.1f%%', [AOzet.Kpi.GorevTamamPct]));
    SL.Add(Format('Teklif -> Netsis siparis: %d', [AOzet.Kpi.SipariseDonusen]));
    SL.Add(Format('Rota ziyaret tamam: %d / %d (%.1f%%)',
      [AOzet.Kpi.RotaZiyaretTamam, AOzet.Kpi.RotaZiyaretToplam, AOzet.Kpi.RotaZiyaretPct]));
    SL.Add('');
    SL.Add('=== Personel ===');
    for I := 0 to High(AOzet.Personel) do
    begin
      P := AOzet.Personel[I];
      SL.Add(Format('%s | Gorev %d/%d (%.0f%%) | Bugun kapatti: %d | Ziyaret %d/%d (%.0f%%)',
        [P.Personel, P.GorevTamam, P.GorevToplam, P.GorevPct, P.BugunKapatan,
         P.ZiyaretTamam, P.ZiyaretToplam, P.ZiyaretPct]));
    end;
    if Length(AOzet.Personel) = 0 then
      SL.Add('(Personel kaydi yok)');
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
  Url: string;
begin
  SL := TStringList.Create;
  try
    SL.Add('<html><body style="font-family:Segoe UI,Arial,sans-serif;font-size:14px;color:#222">');
    SL.Add('<h2 style="color:#315b7d">CRM Gunluk Ozet — ' +
      FormatDateTime('dd.mm.yyyy', AOzet.Bas) + '</h2>');
    Url := Trim(ADashboardUrl);
    if Url <> '' then
      SL.Add('<p><a href="' + HtmlEsc(Url) +
        '" style="background:#315b7d;color:#fff;padding:8px 14px;text-decoration:none;border-radius:4px">' +
        'Gunluk Ozet Dashboard</a></p>' +
        '<p style="color:#666;font-size:12px">Giris yaptiktan sonra: CRM menü &gt; Günlük Özet</p>');
    SL.Add('<table cellpadding="6" cellspacing="0" border="1" style="border-collapse:collapse;margin:12px 0">');
    SL.Add('<tr style="background:#eee"><th align="left">Metrik</th><th align="right">Deger</th></tr>');
    SL.Add(Format('<tr><td>Aktivite acilan</td><td align="right">%d</td></tr>', [AOzet.Kpi.AktiviteAcilan]));
    SL.Add(Format('<tr><td>Aktivite kapanan</td><td align="right">%d</td></tr>', [AOzet.Kpi.AktiviteKapanan]));
    SL.Add(Format('<tr><td>Gorev acilan</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevAcilan]));
    SL.Add(Format('<tr><td>Gorev tamamlanan</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevTamamlanan]));
    SL.Add(Format('<tr><td>Gorev acik</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevAcik]));
    SL.Add(Format('<tr><td>Gorev geciken</td><td align="right">%d</td></tr>', [AOzet.Kpi.GorevGeciken]));
    SL.Add(Format('<tr><td>Gorev tamamlanma %%</td><td align="right">%.1f</td></tr>', [AOzet.Kpi.GorevTamamPct]));
    SL.Add(Format('<tr><td>Teklif → Netsis siparis</td><td align="right">%d</td></tr>', [AOzet.Kpi.SipariseDonusen]));
    SL.Add(Format('<tr><td>Rota ziyaret</td><td align="right">%d / %d (%.1f%%)</td></tr>',
      [AOzet.Kpi.RotaZiyaretTamam, AOzet.Kpi.RotaZiyaretToplam, AOzet.Kpi.RotaZiyaretPct]));
    SL.Add('</table>');
    SL.Add('<h3>Personel</h3>');
    SL.Add('<table cellpadding="6" cellspacing="0" border="1" style="border-collapse:collapse;width:100%">');
    SL.Add('<tr style="background:#eee"><th>Personel</th><th>Gorev</th><th>%</th><th>Bugun kapatti</th><th>Ziyaret</th><th>%</th></tr>');
    for I := 0 to High(AOzet.Personel) do
    begin
      P := AOzet.Personel[I];
      SL.Add(Format(
        '<tr><td>%s</td><td>%d/%d</td><td>%.0f</td><td>%d</td><td>%d/%d</td><td>%.0f</td></tr>',
        [HtmlEsc(P.Personel), P.GorevTamam, P.GorevToplam, P.GorevPct, P.BugunKapatan,
         P.ZiyaretTamam, P.ZiyaretToplam, P.ZiyaretPct]));
    end;
    if Length(AOzet.Personel) = 0 then
      SL.Add('<tr><td colspan="6">(kayit yok)</td></tr>');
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

function CrmGunlukChartHtml(const AOzet: TCrmGunlukOzet): string;
var
  Labels, PctData: string;
  I: Integer;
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

  Result :=
    '<!DOCTYPE html><html><head><meta charset="utf-8">' +
    '<meta http-equiv="Content-Security-Policy" content="default-src ''self'' https: data: ''unsafe-inline'' ''unsafe-eval''">' +
    '<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>' +
    '<style>html,body{height:100%;margin:0;padding:8px;box-sizing:border-box;font-family:Segoe UI,sans-serif;background:#f7f8fa}' +
    '.row{display:flex;gap:12px;flex-wrap:wrap;height:calc(100% - 8px)}.box{flex:1;min-width:260px;min-height:240px;background:#fff;border:1px solid #ddd;border-radius:8px;padding:12px;box-sizing:border-box}' +
    'h3{margin:0 0 8px;font-size:14px;color:#315b7d}.box canvas{width:100%!important;height:200px!important}</style></head><body>' +
    '<div class="row">' +
    '<div class="box"><h3>Gorev durumu (plan gunu)</h3><canvas id="c1"></canvas></div>' +
    '<div class="box"><h3>Personel tamamlanma %</h3><canvas id="c2"></canvas></div>' +
    '</div><script>' +
    'function draw(){if(typeof Chart==="undefined"){document.body.innerHTML=''<div style="padding:20px;color:#c62828">Chart.js yuklenemedi (CDN/ag). KPI ve grid yine de calisir.</div>'';return;}' +
    'new Chart(document.getElementById("c1"),{type:"doughnut",data:{labels:["Tamamlanan","Acik","Geciken"],' +
    'datasets:[{data:[' + IntToStr(AOzet.Kpi.GorevTamamlanan) + ',' + IntToStr(AOzet.Kpi.GorevAcik) + ',' +
    IntToStr(AOzet.Kpi.GorevGeciken) + '],backgroundColor:["#2e7d32","#f9a825","#c62828"]}]},' +
    'options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:"bottom"}}}});' +
    'new Chart(document.getElementById("c2"),{type:"bar",data:{labels:[' + Labels + '],' +
    'datasets:[{label:"Tamamlanma %",data:[' + PctData + '],backgroundColor:"#315b7d"}]},' +
    'options:{responsive:true,maintainAspectRatio:false,scales:{y:{beginAtZero:true,max:100}},plugins:{legend:{display:false}}}});}' +
    'if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",draw);else draw();' +
    '</script></body></html>';
end;

end.
