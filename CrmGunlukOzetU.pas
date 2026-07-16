unit CrmGunlukOzetU;

{ CRM gunluk ozet dashboard: KPI + sekmeler (grafik / tablo) }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniButton, uniDateTimePicker, uniBasicGrid, uniDBGrid, uniURLFrame,
  uniPageControl, uniMultiItem,
  Data.DB, MemDS, DBAccess, Uni, CrmGunlukIstatistikU;

type
  TfrmCrmGunlukOzet = class(TUniForm)
    rootPanel: TUniPanel;
    panTop: TUniPanel;
    lblBas: TUniLabel;
    dtBas: TUniDateTimePicker;
    lblBit: TUniLabel;
    dtBit: TUniDateTimePicker;
    btnGetir: TUniButton;
    btnBugun: TUniButton;
    btnKapat: TUniButton;
    panKpi: TUniPanel;
    lblKpi1: TUniLabel;
    lblKpi2: TUniLabel;
    lblKpi3: TUniLabel;
    lblKpi4: TUniLabel;
    lblKpi5: TUniLabel;
    lblKpi6: TUniLabel;
    pgc: TUniPageControl;
    tsGrafikler: TUniTabSheet;
    urlChart: TUniURLFrame;
    tsTablo: TUniTabSheet;
    grdPersonel: TUniDBGrid;
    qPersonel: TUniQuery;
    dsPersonel: TUniDataSource;
    procedure UniFormShow(Sender: TObject);
    procedure btnGetirClick(Sender: TObject);
    procedure btnBugunClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
  private
    FOzet: TCrmGunlukOzet;
    procedure OzetYukle;
    procedure KpiGoster;
    procedure ChartGoster;
    procedure PersonelGridYukle;
  public
  end;

function frmCrmGunlukOzet: TfrmCrmGunlukOzet;

implementation

{$R *.dfm}

uses
  System.IOUtils, System.DateUtils,
  uniGUIApplication, MainModule, DMU, Main, Genel, ServerModule, CrmChartU;

function frmCrmGunlukOzet: TfrmCrmGunlukOzet;
begin
  Result := TfrmCrmGunlukOzet(UniMainModule.GetFormInstance(TfrmCrmGunlukOzet));
end;

procedure TfrmCrmGunlukOzet.UniFormShow(Sender: TObject);
begin
  Caption := 'CRM - G'#252'nl'#252'k '#214'zet';
  dtBas.DateTime := Date;
  dtBit.DateTime := Date;
  pgc.ActivePage := tsGrafikler;
  try
    OzetYukle;
  except
    on E: Exception do
      ShowMessage('Gunluk ozet yuklenemedi: ' + E.Message);
  end;
end;

procedure TfrmCrmGunlukOzet.btnBugunClick(Sender: TObject);
begin
  dtBas.DateTime := Date;
  dtBit.DateTime := Date;
  OzetYukle;
end;

procedure TfrmCrmGunlukOzet.btnGetirClick(Sender: TObject);
begin
  OzetYukle;
end;

procedure TfrmCrmGunlukOzet.btnKapatClick(Sender: TObject);
begin
  xNavListeKapat(Self);
end;

procedure TfrmCrmGunlukOzet.OzetYukle;
begin
  CrmGunlukOzetYukle(frmDM.conAsya, Trunc(dtBas.DateTime), Trunc(dtBit.DateTime), FOzet);
  KpiGoster;
  PersonelGridYukle;
  ChartGoster;
end;

procedure TfrmCrmGunlukOzet.KpiGoster;
begin
  lblKpi1.Caption := Format('Aktivite: %d acildi / %d kapandi',
    [FOzet.Kpi.AktiviteAcilan, FOzet.Kpi.AktiviteKapanan]);
  lblKpi2.Caption := Format('Gorev: %d acildi / %d tamamlandi',
    [FOzet.Kpi.GorevAcilan, FOzet.Kpi.GorevTamamlanan]);
  lblKpi3.Caption := Format('Plan gunu: %d acik / %d geciken',
    [FOzet.Kpi.GorevAcik, FOzet.Kpi.GorevGeciken]);
  lblKpi4.Caption := Format('Tamamlanma: %.1f%%', [FOzet.Kpi.GorevTamamPct]);
  lblKpi5.Caption := Format('Netsis siparis: %d', [FOzet.Kpi.SipariseDonusen]);
  lblKpi6.Caption := Format('Rota ziyaret: %d / %d (%.1f%%)',
    [FOzet.Kpi.RotaZiyaretTamam, FOzet.Kpi.RotaZiyaretToplam, FOzet.Kpi.RotaZiyaretPct]);
end;

procedure TfrmCrmGunlukOzet.ChartGoster;
var
  Fn, FullPath, Html, ChartUrl, JsCacheUrl, EncUrl: string;
  Sl: TStringList;
begin
  if not CrmChartJsDosyaVar then
    Exit;
  CrmChartJsCacheKopyala(UniServerModule.LocalCachePath);
  JsCacheUrl := UniServerModule.LocalCacheURL + CrmChartJsCacheAdi;
  Html := CrmGunlukChartHtml(FOzet, JsCacheUrl);
  Fn := Format('crm_gunluk_%s.html', [FormatDateTime('yyyymmddhhnnsszzz', Now)]);
  FullPath := TPath.Combine(UniServerModule.LocalCachePath, Fn);
  Sl := TStringList.Create;
  try
    Sl.Text := Html;
    ForceDirectories(UniServerModule.LocalCachePath);
    Sl.SaveToFile(FullPath, TEncoding.UTF8);
  finally
    Sl.Free;
  end;
  ChartUrl := UniServerModule.LocalCacheURL + Fn;
  urlChart.URL := '';
  urlChart.URL := ChartUrl;
  if UniSession <> nil then
  begin
    EncUrl := StringReplace(ChartUrl, '\', '\\', [rfReplaceAll]);
    EncUrl := StringReplace(EncUrl, '"', '\"', [rfReplaceAll]);
    UniSession.AddJS(
      'setTimeout(function(){try{' +
      'var cmp=Ext.ComponentQuery.query("[name=urlChart]")[0];' +
      'if(cmp&&cmp.load){cmp.load("' + EncUrl + '");}' +
      'else if(cmp&&cmp.getFrame&&cmp.getFrame()){cmp.getFrame().dom.src="' + EncUrl + '";}' +
      '}catch(e){}},200);');
  end;
end;

procedure TfrmCrmGunlukOzet.PersonelGridYukle;
var
  Bas, Bit: TDateTime;
begin
  Bas := Trunc(dtBas.DateTime);
  Bit := Trunc(dtBit.DateTime) + 1;
  qPersonel.Close;
  qPersonel.Connection := frmDM.conAsya;
  qPersonel.SQL.Text :=
    'SELECT ISNULL(G.ATANAN_KULLANICI_ID, 0) AS KUL_ID, ' +
    'ISNULL(K.KullaniciAd, CONVERT(varchar(20), G.ATANAN_KULLANICI_ID)) AS PERSONEL, ' +
    'COUNT(*) AS GOREV_TOPLAM, ' +
    'SUM(CASE WHEN (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) AS GOREV_TAMAM, ' +
    'SUM(CASE WHEN (G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0) THEN 1 ELSE 0 END) AS GOREV_ACIK, ' +
    'SUM(CASE WHEN (G.TAMAMLANDI = 0 AND ISNULL(D.KAPANIS_MI, 0) = 0) AND G.BITIS_TARIHI < CAST(GETDATE() AS date) THEN 1 ELSE 0 END) AS GOREV_GECIKEN, ' +
    'CASE WHEN COUNT(*) = 0 THEN 0 ELSE ' +
    'ROUND(100.0 * SUM(CASE WHEN (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) / COUNT(*), 1) END AS GOREV_PCT, ' +
    'SUM(CASE WHEN (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) ' +
    'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) >= :BAS ' +
    'AND ISNULL(G.TAMAMLANMA_UTC, A.GUNCELLEME_UTC) < :BIT THEN 1 ELSE 0 END) AS BUGUN_KAPATAN, ' +
    'SUM(CASE WHEN Z.GOREV_ID IS NOT NULL THEN 1 ELSE 0 END) AS ZIYARET_TOPLAM, ' +
    'SUM(CASE WHEN Z.GOREV_ID IS NOT NULL AND (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) AS ZIYARET_TAMAM, ' +
    'CASE WHEN SUM(CASE WHEN Z.GOREV_ID IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 0 ELSE ' +
    'ROUND(100.0 * SUM(CASE WHEN Z.GOREV_ID IS NOT NULL AND (G.TAMAMLANDI = 1 OR ISNULL(D.KAPANIS_MI, 0) = 1) THEN 1 ELSE 0 END) / ' +
    'NULLIF(SUM(CASE WHEN Z.GOREV_ID IS NOT NULL THEN 1 ELSE 0 END), 0), 1) END AS ZIYARET_PCT ' +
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
  qPersonel.ParamByName('BAS').AsDateTime := Bas;
  qPersonel.ParamByName('BIT').AsDateTime := Bit;
  qPersonel.Open;
end;

end.
