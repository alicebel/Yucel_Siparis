unit ParametrelerU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniBasicGrid, uniDBGrid, uniDBEdit, uniMultiItem,
  uniComboBox, uniDBComboBox, uniDBLookupComboBox, uniPageControl, uniPanel,
  uniCheckBox, uniDBCheckBox, uniBitBtn, uniSpeedButton, uniEdit, uniButton, uniLabel,
  uniGUIBaseClasses, Data.DB, MemDS, DBAccess, Uni, uniSweetAlert, uniMemo;

type
  TfrmParametreler = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    UniPanel2: TUniPanel;
    bntKaydet: TUniButton;
    btnDuzenle: TUniButton;
    btnKapat: TUniButton;
    UniPanel1: TUniPanel;
    btnGenel: TUniSpeedButton;
    btnYetkili: TUniSpeedButton;
    btnCrmMail: TUniSpeedButton;
    btnBanka: TUniSpeedButton;
    UniSimplePanel4: TUniSimplePanel;
    UniPageControl1: TUniPageControl;
    tabGenel: TUniTabSheet;
    tabCrmMail: TUniTabSheet;
    TabFatura: TUniTabSheet;
    tabBanka: TUniTabSheet;
    UniPanel5: TUniPanel;
    UniButton1: TUniButton;
    UniButton2: TUniButton;
    UniButton3: TUniButton;
    UniDBGrid2: TUniDBGrid;
    UniSimplePanel2: TUniSimplePanel;
    UniDBCheckBox2: TUniDBCheckBox;
    UniDBCheckBox3: TUniDBCheckBox;
    UniSimplePanel1: TUniSimplePanel;
    panCrmMail: TUniSimplePanel;
    edCariKod: TUniDBEdit;
    UniDBEdit1: TUniDBEdit;
    edCariNo: TUniEdit;
    edStokNo: TUniEdit;
    lcParaBirimi: TUniDBLookupComboBox;
    UniSimplePanel3: TUniSimplePanel;
    UniDBCheckBox4: TUniDBCheckBox;
    UniDBCheckBox5: TUniDBCheckBox;
    UniSimplePanel5: TUniSimplePanel;
    UniDBCheckBox6: TUniDBCheckBox;
    UniDBEdit3: TUniDBEdit;
    UniDBEdit4: TUniDBEdit;
    edFaturaSeriNo: TUniEdit;
    UniDBEdit5: TUniDBEdit;
    UniDBEdit6: TUniDBEdit;
    edEFaturaSeriNo: TUniEdit;
    UniDBEdit7: TUniDBEdit;
    UniDBEdit8: TUniDBEdit;
    edEArsivSeriNo: TUniEdit;
    saSor: TUniSweetAlert;
    UniDBComboBox1: TUniDBComboBox;
    UniDBComboBox2: TUniDBComboBox;
    edParamGpsX: TUniEdit;
    edParamGpsY: TUniEdit;
    btnParamHaritaGps: TUniButton;
    lblRotaGpsBaslik: TUniLabel;
    lblRotaGorevBaslik: TUniLabel;
    cbParamOnayGorev: TUniComboBox;
    cbParamGorevZaman: TUniComboBox;
    edParamGorevBasSaat: TUniEdit;
    edParamGorevDurakDk: TUniEdit;
    edParamGorevMesaiBitSaat: TUniEdit;
    edParamGorevHizKmh: TUniEdit;
    edParamRotaOnayEposta: TUniEdit;
    lblCrmMailBaslik: TUniLabel;
    chkParamMailAktif: TUniCheckBox;
    chkParamMailTls: TUniCheckBox;
    edParamMailHost: TUniEdit;
    edParamMailPort: TUniEdit;
    edParamMailKullanici: TUniEdit;
    edParamMailSifre: TUniEdit;
    edParamMailGonderenAd: TUniEdit;
    btnParamMailTest: TUniButton;
    lblCrmOzetBaslik: TUniLabel;
    chkParamOzetMailAktif: TUniCheckBox;
    edParamOzetMailSaat: TUniEdit;
    edParamOzetMailAlicilar: TUniEdit;
    edParamAppBaseUrl: TUniEdit;
    btnParamOzetMailTest: TUniButton;
    lblCrmMailLog: TUniLabel;
    btnCrmMailLogYenile: TUniButton;
    mmCrmMailLog: TUniMemo;
    qExec: TUniQuery;
    procedure UniFormShow(Sender: TObject);
    procedure btnGenelClick(Sender: TObject);
    procedure btnYetkiliClick(Sender: TObject);
    procedure btnCrmMailClick(Sender: TObject);
    procedure edEArsivSeriNoTriggerEvent(Sender: TUniFormControl;
      AButtonId: Integer);
    procedure edCariNoTriggerEvent(Sender: TUniFormControl; AButtonId: Integer);
    procedure saSorConfirm(Sender: TObject);
    procedure edStokNoTriggerEvent(Sender: TUniFormControl; AButtonId: Integer);
    procedure edFaturaSeriNoTriggerEvent(Sender: TUniFormControl;
      AButtonId: Integer);
    procedure edEFaturaSeriNoTriggerEvent(Sender: TUniFormControl;
      AButtonId: Integer);
    procedure bntKaydetClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
    procedure btnDuzenleClick(Sender: TObject);
    procedure btnParamHaritaGpsClick(Sender: TObject);
    procedure btnParamMailTestClick(Sender: TObject);
    procedure btnParamOzetMailTestClick(Sender: TObject);
    procedure btnCrmMailLogYenileClick(Sender: TObject);
  private
    function ParseGpsDec(const S: string): Double;
    function GpsDecToText(const V: Double): string;
    procedure RotaGpsYukle;
    procedure RotaGpsKaydet;
    procedure RotaGorevParamDoldur;
    procedure RotaGorevYukle;
    procedure RotaGorevKaydet;
    procedure CrmMailYukle;
    procedure CrmMailKaydet;
    procedure CrmOzetMailYukle;
    procedure CrmOzetMailKaydet;
    procedure CrmMailLogYukle;
  public
  end;

function frmParametreler: TfrmParametreler;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, DMU, Genel, Main, TmpU, CrmHaritaSecU, CrmRotaGorevU, CrmMailU;

function frmParametreler: TfrmParametreler;
begin
  Result := TfrmParametreler(UniMainModule.GetFormInstance(TfrmParametreler));
end;

procedure TfrmParametreler.bntKaydetClick(Sender: TObject);
begin
  RotaGpsKaydet;
  RotaGorevKaydet;
  CrmMailKaydet;
  CrmOzetMailKaydet;
  UniMainModule.saKaydet.Show('Parametreler kaydedildi.');
end;

procedure TfrmParametreler.RotaGorevParamDoldur;
begin
  if cbParamOnayGorev.Items.Count = 0 then
  begin
    cbParamOnayGorev.Items.Add('Kapal'#305' (manuel)');
    cbParamOnayGorev.Items.Add('Onayda sor');
    cbParamOnayGorev.Items.Add('Her zaman otomatik');
  end;
  if cbParamGorevZaman.Items.Count = 0 then
  begin
    cbParamGorevZaman.Items.Add('Ayn'#305' g'#252'n');
    cbParamGorevZaman.Items.Add('Ayn'#305' g'#252'n + saat slotu');
  end;
end;

function TfrmParametreler.ParseGpsDec(const S: string): Double;
var
  T: string;
  FS: TFormatSettings;
begin
  T := Trim(StringReplace(S, ',', '.', [rfReplaceAll]));
  FS := TFormatSettings.Invariant;
  Result := StrToFloatDef(T, 0, FS);
end;

function TfrmParametreler.GpsDecToText(const V: Double): string;
begin
  if Abs(V) < 1E-12 then
    Result := ''
  else
    Result := FormatFloat('0.########', V, TFormatSettings.Invariant);
end;

procedure TfrmParametreler.RotaGpsYukle;
var
  Gx, Gy: Double;
begin
  edParamGpsX.Text := '';
  edParamGpsY.Text := '';
  qExec.Close;
  qExec.SQL.Text := 'SELECT GPSX, GPSY FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  qExec.Open;
  if qExec.IsEmpty then
  begin
    qExec.Close;
    Exit;
  end;
  Gx := 0;
  Gy := 0;
  if (qExec.FindField('GPSX') <> nil) and not qExec.FieldByName('GPSX').IsNull then
    Gx := qExec.FieldByName('GPSX').AsFloat;
  if (qExec.FindField('GPSY') <> nil) and not qExec.FieldByName('GPSY').IsNull then
    Gy := qExec.FieldByName('GPSY').AsFloat;
  qExec.Close;
  edParamGpsX.Text := GpsDecToText(Gx);
  edParamGpsY.Text := GpsDecToText(Gy);
end;

procedure TfrmParametreler.RotaGpsKaydet;
var
  Gx, Gy: Double;
begin
  Gx := ParseGpsDec(edParamGpsX.Text);
  Gy := ParseGpsDec(edParamGpsY.Text);
  qExec.Close;
  qExec.SQL.Text :=
    'UPDATE dbo.PARAMETRE SET GPSX = :GX, GPSY = :GY WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  if Abs(Gx) < 1E-12 then
    qExec.ParamByName('GX').Clear
  else
    qExec.ParamByName('GX').AsFloat := Gx;
  if Abs(Gy) < 1E-12 then
    qExec.ParamByName('GY').Clear
  else
    qExec.ParamByName('GY').AsFloat := Gy;
  qExec.Execute;
end;

procedure TfrmParametreler.RotaGorevYukle;
var
  Ayar: TRotaGorevAyar;
begin
  RotaGorevParamDoldur;
  Ayar := CrmRotaGorevAyarOku(frmDM.conAsya, Tmp.xSubeKodu);
  if (Ayar.OnayGorevOto >= 0) and (Ayar.OnayGorevOto <= 2) then
    cbParamOnayGorev.ItemIndex := Ayar.OnayGorevOto
  else
    cbParamOnayGorev.ItemIndex := ROTA_GOREV_OTO_SOR;
  if Ayar.ZamanMod = ROTA_GOREV_ZAMAN_GUN_SAAT then
    cbParamGorevZaman.ItemIndex := 1
  else
    cbParamGorevZaman.ItemIndex := 0;
  edParamGorevBasSaat.Text := Ayar.BasSaat;
  edParamGorevMesaiBitSaat.Text := Ayar.BitSaat;
  edParamGorevDurakDk.Text := IntToStr(Ayar.DurakDakika);
  edParamGorevHizKmh.Text := IntToStr(Ayar.HizKmh);
  edParamRotaOnayEposta.Text := '';
  qExec.Close;
  qExec.SQL.Text := 'SELECT ISNULL(ROTA_ONAY_EPOSTA,'''') AS EPOSTA FROM dbo.PARAMETRE WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  qExec.Open;
  if not qExec.IsEmpty then
    edParamRotaOnayEposta.Text := Trim(qExec.FieldByName('EPOSTA').AsString);
  qExec.Close;
end;

procedure TfrmParametreler.RotaGorevKaydet;
var
  Oto, Zaman, Dk, Hiz, MesaiDk: Integer;
  BasSaat, BitSaat: string;
begin
  Oto := cbParamOnayGorev.ItemIndex;
  if (Oto < 0) or (Oto > 2) then
    Oto := ROTA_GOREV_OTO_SOR;
  Zaman := cbParamGorevZaman.ItemIndex;
  if Zaman < 0 then
    Zaman := 0;
  if Zaman > 1 then
    Zaman := 1;
  Dk := StrToIntDef(Trim(edParamGorevDurakDk.Text), 45);
  if Dk <= 0 then
    Dk := 45;
  Hiz := StrToIntDef(Trim(edParamGorevHizKmh.Text), 50);
  if Hiz <= 0 then
    Hiz := 50;
  BasSaat := Trim(edParamGorevBasSaat.Text);
  if BasSaat = '' then
    BasSaat := '09:00';
  BitSaat := Trim(edParamGorevMesaiBitSaat.Text);
  if BitSaat = '' then
    BitSaat := '18:00';
  MesaiDk := CrmMesaiDakikaHesapla(BasSaat, BitSaat, 480);
  qExec.Close;
  qExec.SQL.Text :=
    'UPDATE dbo.PARAMETRE SET ROTA_ONAYDA_GOREV_OTO = :OTO, ROTA_GOREV_ZAMAN_MOD = :ZM, ' +
    'ROTA_GOREV_BAS_SAAT = :BS, ROTA_GOREV_BIT_SAAT = :BIT, ROTA_GOREV_DURAK_DK = :DK, ' +
    'ROTA_GOREV_MESAI_DK = :MDK, ROTA_GOREV_HIZ_KMH = :HZ, ROTA_ONAY_EPOSTA = :ROTAEP WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  qExec.ParamByName('OTO').AsInteger := Oto;
  qExec.ParamByName('ZM').AsInteger := Zaman;
  qExec.ParamByName('BS').AsString := BasSaat;
  qExec.ParamByName('BIT').AsString := BitSaat;
  qExec.ParamByName('DK').AsInteger := Dk;
  qExec.ParamByName('MDK').AsInteger := MesaiDk;
  qExec.ParamByName('HZ').AsInteger := Hiz;
  qExec.ParamByName('ROTAEP').AsString := Trim(edParamRotaOnayEposta.Text);
  qExec.Execute;
end;

procedure TfrmParametreler.CrmMailYukle;
var
  Cfg: TCrmMailConfig;
begin
  Cfg := CrmMailConfigOku(frmDM.conAsya, Tmp.xSubeKodu);
  chkParamMailAktif.Checked := Cfg.Aktif;
  chkParamMailTls.Checked := Cfg.UseTls;
  edParamMailHost.Text := Cfg.SmtpHost;
  edParamMailPort.Text := IntToStr(Cfg.SmtpPort);
  edParamMailKullanici.Text := Cfg.Kullanici;
  edParamMailSifre.Text := Cfg.Sifre;
  edParamMailGonderenAd.Text := Cfg.GonderenAd;
end;

procedure TfrmParametreler.CrmMailKaydet;
var
  Port: Integer;
  Sifre: string;
begin
  Port := StrToIntDef(Trim(edParamMailPort.Text), 587);
  if Port <= 0 then
    Port := 587;
  Sifre := edParamMailSifre.Text;
  qExec.Close;
  if Trim(Sifre) <> '' then
    qExec.SQL.Text :=
      'UPDATE dbo.PARAMETRE SET CRM_MAIL_AKTIF = :AKTIF, CRM_MAIL_SMTP_HOST = :HOST, ' +
      'CRM_MAIL_SMTP_PORT = :PORT, CRM_MAIL_KULLANICI = :KUL, CRM_MAIL_SIFRE = :SIFRE, ' +
      'CRM_MAIL_GONDEREN_AD = :GAD, CRM_MAIL_USE_TLS = :TLS WHERE SUBE_KODU = :SUBE'
  else
    qExec.SQL.Text :=
      'UPDATE dbo.PARAMETRE SET CRM_MAIL_AKTIF = :AKTIF, CRM_MAIL_SMTP_HOST = :HOST, ' +
      'CRM_MAIL_SMTP_PORT = :PORT, CRM_MAIL_KULLANICI = :KUL, ' +
      'CRM_MAIL_GONDEREN_AD = :GAD, CRM_MAIL_USE_TLS = :TLS WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  if chkParamMailAktif.Checked then
    qExec.ParamByName('AKTIF').AsInteger := 1
  else
    qExec.ParamByName('AKTIF').AsInteger := 0;
  qExec.ParamByName('HOST').AsString := Trim(edParamMailHost.Text);
  qExec.ParamByName('PORT').AsInteger := Port;
  qExec.ParamByName('KUL').AsString := Trim(edParamMailKullanici.Text);
  if Trim(Sifre) <> '' then
    qExec.ParamByName('SIFRE').AsString := Sifre;
  qExec.ParamByName('GAD').AsString := Trim(edParamMailGonderenAd.Text);
  if chkParamMailTls.Checked then
    qExec.ParamByName('TLS').AsInteger := 1
  else
    qExec.ParamByName('TLS').AsInteger := 0;
  qExec.Execute;
end;

procedure TfrmParametreler.CrmOzetMailYukle;
begin
  chkParamOzetMailAktif.Checked := False;
  edParamOzetMailSaat.Text := '18:00';
  edParamOzetMailAlicilar.Text := '';
  edParamAppBaseUrl.Text := '';
  qExec.Close;
  qExec.SQL.Text :=
    'SELECT ISNULL(CRM_OZET_MAIL_AKTIF,0) AS AKTIF, ISNULL(CRM_OZET_MAIL_SAAT,''18:00'') AS SAAT, ' +
    'ISNULL(CRM_OZET_MAIL_ALICILAR,'''') AS ALICI, ISNULL(CRM_APP_BASE_URL,'''') AS URL ' +
    'FROM dbo.PARAMETRE WITH(NOLOCK) WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  try
    qExec.Open;
    if not qExec.IsEmpty then
    begin
      chkParamOzetMailAktif.Checked := qExec.FieldByName('AKTIF').AsInteger = 1;
      edParamOzetMailSaat.Text := Trim(qExec.FieldByName('SAAT').AsString);
      if edParamOzetMailSaat.Text = '' then
        edParamOzetMailSaat.Text := '18:00';
      edParamOzetMailAlicilar.Text := Trim(qExec.FieldByName('ALICI').AsString);
      edParamAppBaseUrl.Text := Trim(qExec.FieldByName('URL').AsString);
    end;
    qExec.Close;
  except
    qExec.Close;
  end;
end;

procedure TfrmParametreler.CrmOzetMailKaydet;
var
  Saat: string;
begin
  Saat := Trim(edParamOzetMailSaat.Text);
  if Saat = '' then
    Saat := '18:00';
  qExec.Close;
  qExec.SQL.Text :=
    'UPDATE dbo.PARAMETRE SET CRM_OZET_MAIL_AKTIF = :AKTIF, CRM_OZET_MAIL_SAAT = :SAAT, ' +
    'CRM_OZET_MAIL_ALICILAR = :ALICI, CRM_APP_BASE_URL = :URL WHERE SUBE_KODU = :SUBE';
  qExec.ParamByName('SUBE').AsInteger := Tmp.xSubeKodu;
  if chkParamOzetMailAktif.Checked then
    qExec.ParamByName('AKTIF').AsInteger := 1
  else
    qExec.ParamByName('AKTIF').AsInteger := 0;
  qExec.ParamByName('SAAT').AsString := Saat;
  qExec.ParamByName('ALICI').AsString := Trim(edParamOzetMailAlicilar.Text);
  qExec.ParamByName('URL').AsString := Trim(edParamAppBaseUrl.Text);
  try
    qExec.Execute;
  except
  end;
end;

procedure TfrmParametreler.CrmMailLogYukle;
begin
  mmCrmMailLog.Lines.Text := CrmMailLogMetin(frmDM.conAsya, 50);
end;

procedure TfrmParametreler.btnCrmMailLogYenileClick(Sender: TObject);
begin
  CrmMailLogYukle;
end;

procedure TfrmParametreler.btnParamMailTestClick(Sender: TObject);
var
  Alici, Hata: string;
begin
  CrmMailKaydet;
  qExec.Close;
  qExec.SQL.Text := 'SELECT ISNULL(EPOSTA,'''') AS EPOSTA FROM dbo.Kullanici WHERE KullaniciID = :ID';
  qExec.ParamByName('ID').AsInteger := Tmp.xKullaniciID;
  qExec.Open;
  if qExec.IsEmpty or (Trim(qExec.FieldByName('EPOSTA').AsString) = '') then
  begin
    qExec.Close;
    UniMainModule.saHata.Show('Test maili icin kullanici kartiniza EPOSTA girin.');
    Exit;
  end;
  Alici := Trim(qExec.FieldByName('EPOSTA').AsString);
  qExec.Close;
  if CrmMailTestGonder(frmDM.conAsya, Tmp.xSubeKodu, Alici, Hata) then
    UniMainModule.saKaydet.Show('Test maili gonderildi: ' + Alici)
  else
    UniMainModule.saHata.Show('Test maili gonderilemedi: ' + Hata);
  CrmMailLogYukle;
end;

procedure TfrmParametreler.btnParamOzetMailTestClick(Sender: TObject);
var
  Hata: string;
  OkCount: Integer;
  LogEk: string;
begin
  CrmOzetMailKaydet;
  OkCount := CrmGunlukOzetMailGonder(frmDM.conAsya, Tmp.xSubeKodu, True, Hata);
  if OkCount > 0 then
    UniMainModule.saKaydet.Show(Format('G'#252'nl'#252'k '#246'zet maili g'#246'nderildi (%d alici).', [OkCount]))
  else if Trim(Hata) <> '' then
    UniMainModule.saHata.Show('G'#252'nl'#252'k '#246'zet maili g'#246'nderilemedi: ' + Hata)
  else
    UniMainModule.saHata.Show('G'#252'nl'#252'k '#246'zet maili g'#246'nderilemedi (alici/SMTP kontrol edin).');
  CrmMailLogYukle;
  LogEk := FormatDateTime('hh:nn:ss', Now) + ' Test gunluk ozet: ';
  if OkCount > 0 then
    LogEk := LogEk + Format('OK (%d alici)', [OkCount])
  else
    LogEk := LogEk + 'HATA - ' + Hata;
  if mmCrmMailLog.Lines.Text <> '' then
    mmCrmMailLog.Lines.Text := LogEk + sLineBreak + mmCrmMailLog.Lines.Text;
end;

procedure TfrmParametreler.btnParamHaritaGpsClick(Sender: TObject);
begin
  frmCrmHaritaSec.MerkezAyarla(ParseGpsDec(edParamGpsX.Text), ParseGpsDec(edParamGpsY.Text));
  frmCrmHaritaSec.HedefEnlemEdit := edParamGpsX;
  frmCrmHaritaSec.HedefBoylamEdit := edParamGpsY;
  frmCrmHaritaSec.ShowModal;
end;

procedure TfrmParametreler.btnDuzenleClick(Sender: TObject);
begin
    tabGenel.Enabled:=True;
    TabFatura.Enabled:=True;
    tabCrmMail.Enabled:=True;
end;

procedure TfrmParametreler.btnGenelClick(Sender: TObject);
begin
  UniPageControl1.ActivePage:=tabGenel;
end;

procedure TfrmParametreler.btnKapatClick(Sender: TObject);
begin
    MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmParametreler.btnYetkiliClick(Sender: TObject);
begin
  UniPageControl1.ActivePage:=TabFatura;
end;

procedure TfrmParametreler.btnCrmMailClick(Sender: TObject);
begin
  UniPageControl1.ActivePage := tabCrmMail;
  CrmMailYukle;
  CrmOzetMailYukle;
  CrmMailLogYukle;
end;

procedure TfrmParametreler.edCariNoTriggerEvent(Sender: TUniFormControl;
  AButtonId: Integer);
begin
  if AButtonId=0 then begin
    saSor.Tag:=1;
    saSor.Show();
  end;
end;

procedure TfrmParametreler.edEArsivSeriNoTriggerEvent(Sender: TUniFormControl;
  AButtonId: Integer);
begin
  if AButtonId=0 then begin
    saSor.Tag:=5;
    saSor.Show();
  end;
end;

procedure TfrmParametreler.edEFaturaSeriNoTriggerEvent(Sender: TUniFormControl;
  AButtonId: Integer);
begin
  if AButtonId=0 then begin
    saSor.Tag:=4;
    saSor.Show();
  end;
end;

procedure TfrmParametreler.edFaturaSeriNoTriggerEvent(Sender: TUniFormControl;
  AButtonId: Integer);
begin
  if AButtonId=0 then begin
    saSor.Tag:=3;
    saSor.Show();
  end;
end;

procedure TfrmParametreler.edStokNoTriggerEvent(Sender: TUniFormControl;
  AButtonId: Integer);
begin
  if AButtonId=0 then begin
    saSor.Tag:=2;
    saSor.Show();
  end;
end;

procedure TfrmParametreler.saSorConfirm(Sender: TObject);
begin
if saSor.Tag=1 then xUpdateTablo('Update FisNo set FisNo='''+edCariNo.Text+''' where TabloAdi=''CariKart'' ');
if saSor.Tag=2 then xUpdateTablo('Update FisNo set FisNo='''+edStokNo.Text+''' where TabloAdi=''StokKart'' ');
if saSor.Tag=3 then xUpdateTablo('Update FisNo set FisNo='''+edFaturaSeriNo.Text+''' where TabloAdi=''KFatura'' ');
if saSor.Tag=4 then xUpdateTablo('Update FisNo set FisNo='''+edEFaturaSeriNo.Text+''' where TabloAdi=''EFatura'' ');
if saSor.Tag=5 then xUpdateTablo('Update FisNo set FisNo='''+edEArsivSeriNo.Text+''' where TabloAdi=''EArsiv'' ');
end;

procedure TfrmParametreler.UniFormShow(Sender: TObject);
begin
  RotaGpsYukle;
  RotaGorevYukle;
  CrmMailYukle;
  CrmOzetMailYukle;
end;

end.
