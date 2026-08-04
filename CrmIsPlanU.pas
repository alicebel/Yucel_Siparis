unit CrmIsPlanU;

{ Is/Gorev Planlama: rota planlamanin haritasiz benzeri.
  Amac: bir pazarlama personeline secilen cari/potansiyel musteriler icin
  secilen aktivite tipinde (Telefon, Ziyaret, Toplanti vb.) gorevler planlamak.
  Secilen tipe bagli soru setlerinden biri gorev icin secilebilir.
  Plan onaylaninca her satir icin CRM_AKTIVITE (TIP='TASK', task semantigi korunur)
  + CRM_GOREV uretilir, personelin takviminde gorunur. Konu etiketi ve soru seti
  secilen aktivite tipine gore belirlenir.
  Zamanlama: personelin mevcut gorev yuku + mesai + mola + hafta sonu dikkate alinir. }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  System.Contnrs,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniEdit, uniButton, uniDateTimePicker, uniComboBox, uniMultiItem,
  uniDBLookupComboBox, uniSweetAlert,
  uniBasicGrid, uniDBGrid, Data.DB, MemDS, DBAccess, Uni,
  CrmIsPlanGorevU;

type
  TIsPlanDetayItem = class
  public
    DetayId: Int64;
    Sira: Integer;
    KaynakTip: string;   // 'C' cari, 'P' potansiyel
    CariKod: string;
    PotId: Int64;
    Unvan: string;
    Telefon: string;
    PlanBas: TDateTime;
    PlanBit: TDateTime;
    AktiviteId: Int64;
    GorevId: Int64;
  end;

  TfrmCrmIsPlan = class(TUniForm)
    rootPanel: TUniPanel;
    panTop: TUniPanel;
    lblBaslik: TUniLabel;
    edBaslik: TUniEdit;
    lblPlanTar: TUniLabel;
    dtPlan: TUniDateTimePicker;
    lblPersonel: TUniLabel;
    lkPersonel: TUniDBLookupComboBox;
    lblDurum: TUniLabel;
    lblSoruSet: TUniLabel;
    cbSoruSet: TUniComboBox;
    lblAktiviteTip: TUniLabel;
    cbAktiviteTip: TUniComboBox;
    lblSure: TUniLabel;
    edSureDk: TUniEdit;
    lblMesai: TUniLabel;
    edMesaiBas: TUniEdit;
    edMesaiBit: TUniEdit;
    lblMola: TUniLabel;
    edMolaBas: TUniEdit;
    edMolaBit: TUniEdit;
    pnlToolbar: TUniPanel;
    btnCariEkle: TUniButton;
    btnPotEkle: TUniButton;
    btnSatirSil: TUniButton;
    btnZamanHesapla: TUniButton;
    btnKaydet: TUniButton;
    btnOnayaGonder: TUniButton;
    btnOnayla: TUniButton;
    btnGorevOlustur: TUniButton;
    btnKapat: TUniButton;
    grd: TUniDBGrid;
    qGrid: TUniQuery;
    dsGrid: TUniDataSource;
    qExec: TUniQuery;
    qTmp: TUniQuery;
    qKullanici: TUniQuery;
    dsKullanici: TUniDataSource;
    saOnayGorev: TUniSweetAlert;
    procedure UniFormCreate(Sender: TObject);
    procedure UniFormDestroy(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure btnCariEkleClick(Sender: TObject);
    procedure btnPotEkleClick(Sender: TObject);
    procedure btnSatirSilClick(Sender: TObject);
    procedure btnZamanHesaplaClick(Sender: TObject);
    procedure btnKaydetClick(Sender: TObject);
    procedure btnOnayaGonderClick(Sender: TObject);
    procedure btnOnaylaClick(Sender: TObject);
    procedure btnGorevOlusturClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
    procedure saOnayGorevConfirm(Sender: TObject);
    procedure cbAktiviteTipChange(Sender: TObject);
  private
    FIsPlanId: Int64;
    FKayitDurum: string;
    FDetaylar: TObjectList;
    procedure EnsureDetayList;
    procedure KullanicilariAc;
    procedure AktiviteTipleriYukle;
    function AktiviteTipId: Int64;
    procedure AktiviteTipSecById(ATipId: Int64);
    function SeciliTipAdi: string;
    procedure SoruSetleriYukle;
    function SoruSetId: Int64;
    procedure SoruSetSecById(ASetId: Int64);
    procedure YeniKayit;
    procedure YukleKayit;
    procedure DetaylariYukle;
    procedure GridYenile;
    procedure DurumYetkiUygula;
    function AyarOku: TIsPlanAyar;
    function AtananKullaniciId: Integer;
    procedure ZamanHesaplaUygula;
    function PlanKaydet(const AYeniDurum: string): Boolean;
    procedure PersistDetaylar;
    function CariUnvanOku(const ACariKod: string): string;
    procedure PotBilgiOku(APotId: Int64; out AUnvan, ATelefon: string);
    procedure InternalAddCari(const ACariKod: string);
    procedure InternalAddPot(APotId: Int64);
    procedure CariSecildi(Sender: TObject; const ACariKod: string);
    procedure CariSecildiCoklu(Sender: TObject; ACariKodlar: TStringList);
    procedure PotSecildi(Sender: TObject; APotId: Int64);
    procedure PotSecildiCoklu(Sender: TObject; APotIds: TStringList);
    function MukerrerCari(const ACariKod: string): Boolean;
    function MukerrerPot(APotId: Int64): Boolean;
    function GorevTipId: Int64;
    function GorevOlusturVeyaGuncelle(AIt: TIsPlanDetayItem): Int64;
    function TumDetaylarIcinGorevOlustur: Integer;
    function SeciliDetayIndeks: Integer;
  public
  end;

function frmCrmIsPlan: TfrmCrmIsPlan;

implementation

{$R *.dfm}

uses
  System.DateUtils, System.Math, StrUtils,
  uniGUIApplication, MainModule, DMU, TmpU, Main, Genel,
  CrmCariSecU, CrmPotSecU, CrmRotaGorevU, CrmMailU;

function frmCrmIsPlan: TfrmCrmIsPlan;
begin
  Result := TfrmCrmIsPlan(UniMainModule.GetFormInstance(TfrmCrmIsPlan));
end;

procedure TfrmCrmIsPlan.EnsureDetayList;
begin
  if FDetaylar = nil then
    FDetaylar := TObjectList.Create(True);
end;

procedure TfrmCrmIsPlan.UniFormCreate(Sender: TObject);
begin
  EnsureDetayList;
end;

procedure TfrmCrmIsPlan.UniFormDestroy(Sender: TObject);
begin
  FreeAndNil(FDetaylar);
end;

procedure TfrmCrmIsPlan.KullanicilariAc;
begin
  qKullanici.Close;
  qKullanici.SQL.Text := 'SELECT KullaniciID, KullaniciAd FROM dbo.Kullanici ORDER BY KullaniciAd';
  qKullanici.Open;
end;

procedure TfrmCrmIsPlan.AktiviteTipleriYukle;
begin
  cbAktiviteTip.Items.Clear;
  cbAktiviteTip.Items.AddObject('(Tip secilmedi)', TObject(0));
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT TIP_ID, ISNULL(NULLIF(LTRIM(RTRIM(ACIKLAMA)), N''''), KOD) AS AD ' +
    'FROM dbo.CRM_AKTIVITE_TIP WHERE AKTIF = 1 AND KOD <> ''TASK'' ORDER BY SIRA, TIP_ID';
  qTmp.Open;
  while not qTmp.Eof do
  begin
    cbAktiviteTip.Items.AddObject(Trim(qTmp.FieldByName('AD').AsString),
      TObject(qTmp.FieldByName('TIP_ID').AsInteger));
    qTmp.Next;
  end;
  qTmp.Close;
  cbAktiviteTip.ItemIndex := 0;
end;

function TfrmCrmIsPlan.AktiviteTipId: Int64;
begin
  Result := 0;
  if (cbAktiviteTip.ItemIndex > 0) and (cbAktiviteTip.ItemIndex < cbAktiviteTip.Items.Count) then
    Result := Int64(cbAktiviteTip.Items.Objects[cbAktiviteTip.ItemIndex]);
end;

procedure TfrmCrmIsPlan.AktiviteTipSecById(ATipId: Int64);
var
  I: Integer;
begin
  cbAktiviteTip.ItemIndex := 0;
  if ATipId <= 0 then
    Exit;
  for I := 1 to cbAktiviteTip.Items.Count - 1 do
    if Int64(cbAktiviteTip.Items.Objects[I]) = ATipId then
    begin
      cbAktiviteTip.ItemIndex := I;
      Exit;
    end;
end;

function TfrmCrmIsPlan.SeciliTipAdi: string;
begin
  Result := '';
  if (cbAktiviteTip.ItemIndex > 0) and (cbAktiviteTip.ItemIndex < cbAktiviteTip.Items.Count) then
    Result := Trim(cbAktiviteTip.Items[cbAktiviteTip.ItemIndex]);
end;

procedure TfrmCrmIsPlan.cbAktiviteTipChange(Sender: TObject);
var
  Onceki: Int64;
begin
  { Tip degisince o tipe bagli soru setleri gelsin; mevcut secim korunmaya calisilir. }
  Onceki := SoruSetId;
  SoruSetleriYukle;
  if Onceki > 0 then
    SoruSetSecById(Onceki);
end;

procedure TfrmCrmIsPlan.SoruSetleriYukle;
var
  TipId: Int64;
begin
  cbSoruSet.Items.Clear;
  cbSoruSet.Items.AddObject('(Soru seti yok)', TObject(0));
  TipId := AktiviteTipId;
  qTmp.Close;
  if TipId > 0 then
  begin
    { Secilen aktivite tipine bagli soru setleri (CRM_TIP_SORU_SETI). }
    qTmp.SQL.Text :=
      'SELECT S.SET_ID, S.BASLIK FROM dbo.CRM_TIP_SORU_SETI A ' +
      'INNER JOIN dbo.CRM_SORU_SETI S ON S.SET_ID = A.SET_ID AND S.AKTIF = 1 ' +
      'WHERE A.AKTIVITE_TIP_ID = :TID AND A.AKTIF = 1 ORDER BY S.SIRA, S.BASLIK';
    qTmp.ParamByName('TID').AsLargeInt := TipId;
  end
  else
    qTmp.SQL.Text :=
      'SELECT SET_ID, BASLIK FROM dbo.CRM_SORU_SETI WHERE AKTIF = 1 ORDER BY BASLIK';
  qTmp.Open;
  while not qTmp.Eof do
  begin
    cbSoruSet.Items.AddObject(Trim(qTmp.FieldByName('BASLIK').AsString),
      TObject(qTmp.FieldByName('SET_ID').AsInteger));
    qTmp.Next;
  end;
  qTmp.Close;
  cbSoruSet.ItemIndex := 0;
end;

function TfrmCrmIsPlan.SoruSetId: Int64;
begin
  Result := 0;
  if (cbSoruSet.ItemIndex > 0) and (cbSoruSet.ItemIndex < cbSoruSet.Items.Count) then
    Result := Int64(cbSoruSet.Items.Objects[cbSoruSet.ItemIndex]);
end;

procedure TfrmCrmIsPlan.SoruSetSecById(ASetId: Int64);
var
  I: Integer;
begin
  cbSoruSet.ItemIndex := 0;
  if ASetId <= 0 then
    Exit;
  for I := 1 to cbSoruSet.Items.Count - 1 do
    if Int64(cbSoruSet.Items.Objects[I]) = ASetId then
    begin
      cbSoruSet.ItemIndex := I;
      Exit;
    end;
end;

function TfrmCrmIsPlan.AtananKullaniciId: Integer;
begin
  Result := 0;
  if not (VarIsNull(lkPersonel.KeyValue) or VarIsEmpty(lkPersonel.KeyValue)) then
    Result := lkPersonel.KeyValue;
end;

function TfrmCrmIsPlan.AyarOku: TIsPlanAyar;
begin
  Result := CrmIsPlanAyarVarsayilan;
  Result.AramaSureDk := StrToIntDef(Trim(edSureDk.Text), 15);
  if Result.AramaSureDk <= 0 then
    Result.AramaSureDk := 15;
  Result.MesaiBas := Trim(edMesaiBas.Text);
  Result.MesaiBit := Trim(edMesaiBit.Text);
  Result.MolaBas := Trim(edMolaBas.Text);
  Result.MolaBit := Trim(edMolaBit.Text);
end;

procedure TfrmCrmIsPlan.UniFormShow(Sender: TObject);
begin
  Caption := 'CRM - '#304#351'/G'#246'rev Plan'#305;
  EnsureDetayList;
  KullanicilariAc;
  AktiviteTipleriYukle;
  SoruSetleriYukle;
  FIsPlanId := StrToInt64Def(Trim(Hint), 0);
  if FIsPlanId > 0 then
    YukleKayit
  else
    YeniKayit;
  DurumYetkiUygula;
  GridYenile;
end;

procedure TfrmCrmIsPlan.YeniKayit;
var
  Ayar: TIsPlanAyar;
begin
  FIsPlanId := 0;
  FKayitDurum := 'TASLAK';
  FDetaylar.Clear;
  edBaslik.Text := '';
  dtPlan.DateTime := Date + 1;
  lkPersonel.KeyValue := Null;
  Ayar := CrmIsPlanAyarVarsayilan;
  edSureDk.Text := IntToStr(Ayar.AramaSureDk);
  edMesaiBas.Text := Ayar.MesaiBas;
  edMesaiBit.Text := Ayar.MesaiBit;
  edMolaBas.Text := Ayar.MolaBas;
  edMolaBit.Text := Ayar.MolaBit;
  AktiviteTipSecById(0);
  SoruSetleriYukle;
  cbSoruSet.ItemIndex := 0;
  lblDurum.Caption := 'Durum: TASLAK';
end;

procedure TfrmCrmIsPlan.YukleKayit;
var
  TipId, SetId: Int64;
  AtananId, SureDk: Integer;
  Baslik, MesaiBas, MesaiBit, MolaBas, MolaBit: string;
  PlanTar: TDateTime;
  fldTip: TField;
begin
  EnsureDetayList;
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT * FROM dbo.CRM_IS_PLAN WHERE IS_PLAN_ID = :P';
  qTmp.ParamByName('P').AsLargeInt := FIsPlanId;
  qTmp.Open;
  if qTmp.IsEmpty then
  begin
    qTmp.Close;
    YeniKayit;
    Exit;
  end;
  { qTmp SoruSetleriYukle / DetaylariYukle ile yeniden acilir; degerleri once oku. }
  Baslik := qTmp.FieldByName('BASLIK').AsString;
  PlanTar := qTmp.FieldByName('PLAN_TARIHI').AsDateTime;
  FKayitDurum := Trim(qTmp.FieldByName('DURUM').AsString);
  if qTmp.FieldByName('ATANAN_KULLANICI_ID').IsNull then
    AtananId := 0
  else
    AtananId := qTmp.FieldByName('ATANAN_KULLANICI_ID').AsInteger;
  TipId := 0;
  fldTip := qTmp.FindField('AKTIVITE_TIP_ID');
  if (fldTip <> nil) and (not fldTip.IsNull) then
    TipId := fldTip.AsLargeInt;
  if qTmp.FieldByName('SORU_SET_ID').IsNull then
    SetId := 0
  else
    SetId := qTmp.FieldByName('SORU_SET_ID').AsLargeInt;
  SureDk := qTmp.FieldByName('ARAMA_SURE_DK').AsInteger;
  MesaiBas := Trim(qTmp.FieldByName('MESAI_BAS').AsString);
  MesaiBit := Trim(qTmp.FieldByName('MESAI_BIT').AsString);
  MolaBas := Trim(qTmp.FieldByName('MOLA_BAS').AsString);
  MolaBit := Trim(qTmp.FieldByName('MOLA_BIT').AsString);
  qTmp.Close;

  edBaslik.Text := Baslik;
  dtPlan.DateTime := PlanTar;
  if AtananId <= 0 then
    lkPersonel.KeyValue := Null
  else
    lkPersonel.KeyValue := AtananId;
  AktiviteTipSecById(TipId);
  SoruSetleriYukle;
  SoruSetSecById(SetId);
  edSureDk.Text := IntToStr(SureDk);
  edMesaiBas.Text := MesaiBas;
  edMesaiBit.Text := MesaiBit;
  edMolaBas.Text := MolaBas;
  edMolaBit.Text := MolaBit;
  lblDurum.Caption := 'Durum: ' + FKayitDurum;
  DetaylariYukle;
end;

procedure TfrmCrmIsPlan.DetaylariYukle;
var
  It: TIsPlanDetayItem;
begin
  FDetaylar.Clear;
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT * FROM dbo.CRM_IS_PLAN_DETAY WHERE IS_PLAN_ID = :P ORDER BY SIRA, DETAY_ID';
  qTmp.ParamByName('P').AsLargeInt := FIsPlanId;
  qTmp.Open;
  while not qTmp.Eof do
  begin
    It := TIsPlanDetayItem.Create;
    It.DetayId := qTmp.FieldByName('DETAY_ID').AsLargeInt;
    It.Sira := qTmp.FieldByName('SIRA').AsInteger;
    It.KaynakTip := Trim(qTmp.FieldByName('KAYNAK_TIP').AsString);
    It.CariKod := Trim(qTmp.FieldByName('NETSIS_CARI_KOD').AsString);
    if qTmp.FieldByName('POTANSIYEL_ID').IsNull then
      It.PotId := 0
    else
      It.PotId := qTmp.FieldByName('POTANSIYEL_ID').AsLargeInt;
    It.Unvan := Trim(qTmp.FieldByName('UNVAN').AsString);
    It.Telefon := Trim(qTmp.FieldByName('TELEFON').AsString);
    if not qTmp.FieldByName('PLAN_BAS').IsNull then
      It.PlanBas := qTmp.FieldByName('PLAN_BAS').AsDateTime;
    if not qTmp.FieldByName('PLAN_BIT').IsNull then
      It.PlanBit := qTmp.FieldByName('PLAN_BIT').AsDateTime;
    if not qTmp.FieldByName('AKTIVITE_ID').IsNull then
      It.AktiviteId := qTmp.FieldByName('AKTIVITE_ID').AsLargeInt;
    if not qTmp.FieldByName('GOREV_ID').IsNull then
      It.GorevId := qTmp.FieldByName('GOREV_ID').AsLargeInt;
    FDetaylar.Add(It);
    qTmp.Next;
  end;
  qTmp.Close;
end;

procedure TfrmCrmIsPlan.GridYenile;
var
  Sql: string;
  I: Integer;
  It: TIsPlanDetayItem;

  function Q(const S: string): string;
  begin
    Result := 'N''' + StringReplace(S, '''', '''''', [rfReplaceAll]) + '''';
  end;

  function Fdt(const Dt: TDateTime): string;
  begin
    if (Dt <= 0) or (YearOf(Dt) < 2000) then
      Result := 'CAST(NULL AS NVARCHAR(20))'
    else
      Result := 'N''' + FormatDateTime('dd.mm.yyyy hh:nn', Dt) + '''';
  end;

begin
  qGrid.Close;
  if FDetaylar.Count = 0 then
  begin
    qGrid.SQL.Text := 'SELECT CAST(NULL AS INT) AS SIRA WHERE 0 = 1';
    qGrid.Open;
    Exit;
  end;
  Sql := '';
  for I := 0 to FDetaylar.Count - 1 do
  begin
    It := TIsPlanDetayItem(FDetaylar[I]);
    if Sql <> '' then
      Sql := Sql + ' UNION ALL ';
    Sql := Sql + Format(
      'SELECT %d AS SIRA, %s AS TIP, %s AS KOD, %s AS UNVAN, %s AS TELEFON, ' +
      '%s AS PLAN_BAS, %s AS PLAN_BIT, %s AS GOREV',
      [It.Sira,
       Q(IfThen(It.KaynakTip = 'P', 'Potansiyel', 'Cari')),
       Q(IfThen(It.KaynakTip = 'P', IntToStr(It.PotId), It.CariKod)),
       Q(It.Unvan), Q(It.Telefon), Fdt(It.PlanBas), Fdt(It.PlanBit),
       Q(IfThen(It.GorevId > 0, IntToStr(It.GorevId), '-'))]);
  end;
  qGrid.SQL.Text := 'SELECT * FROM (' + Sql + ') T ORDER BY SIRA';
  qGrid.Open;
end;

procedure TfrmCrmIsPlan.DurumYetkiUygula;
var
  Duzenlenebilir: Boolean;
begin
  Duzenlenebilir := SameText(FKayitDurum, 'TASLAK') or (Tmp.xKullaniciAdmin = 1);
  edBaslik.Enabled := Duzenlenebilir;
  dtPlan.Enabled := Duzenlenebilir;
  lkPersonel.Enabled := Duzenlenebilir;
  cbAktiviteTip.Enabled := Duzenlenebilir;
  cbSoruSet.Enabled := Duzenlenebilir;
  edSureDk.Enabled := Duzenlenebilir;
  edMesaiBas.Enabled := Duzenlenebilir;
  edMesaiBit.Enabled := Duzenlenebilir;
  edMolaBas.Enabled := Duzenlenebilir;
  edMolaBit.Enabled := Duzenlenebilir;
  btnCariEkle.Enabled := Duzenlenebilir;
  btnPotEkle.Enabled := Duzenlenebilir;
  btnSatirSil.Enabled := Duzenlenebilir;
  btnZamanHesapla.Enabled := Duzenlenebilir;
  btnKaydet.Enabled := Duzenlenebilir;
  btnOnayaGonder.Visible := SameText(FKayitDurum, 'TASLAK');
  btnOnayla.Visible := (Tmp.xKullaniciAdmin = 1) and SameText(FKayitDurum, 'ONAY_BEKLIYOR');
  btnGorevOlustur.Visible := (Tmp.xKullaniciAdmin = 1) and SameText(FKayitDurum, 'ONAYLI');
  lblDurum.Caption := 'Durum: ' + FKayitDurum;
end;

function TfrmCrmIsPlan.CariUnvanOku(const ACariKod: string): string;
begin
  Result := '';
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT CARI_ISIM FROM YUCEL..HV_CARI_LISTESI WITH(NOLOCK) WHERE CARI_KOD = :CK';
  qTmp.ParamByName('CK').AsString := ACariKod;
  qTmp.Open;
  if not qTmp.IsEmpty then
    Result := Trim(qTmp.FieldByName('CARI_ISIM').AsString);
  qTmp.Close;
end;

procedure TfrmCrmIsPlan.PotBilgiOku(APotId: Int64; out AUnvan, ATelefon: string);
begin
  AUnvan := '';
  ATelefon := '';
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT FIRMA_UNVAN, ISNULL(NULLIF(LTRIM(RTRIM(TELEFON_SABIT)), ''''), ' +
    'ISNULL(NULLIF(LTRIM(RTRIM(TELEFON_CEPTEL)), ''''), '''')) AS TEL ' +
    'FROM dbo.CRM_POTANSIYEL_MUSTERI WHERE POTANSIYEL_ID = :P';
  qTmp.ParamByName('P').AsLargeInt := APotId;
  qTmp.Open;
  if not qTmp.IsEmpty then
  begin
    AUnvan := Trim(qTmp.FieldByName('FIRMA_UNVAN').AsString);
    ATelefon := Trim(qTmp.FieldByName('TEL').AsString);
  end;
  qTmp.Close;
end;

function TfrmCrmIsPlan.MukerrerCari(const ACariKod: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to FDetaylar.Count - 1 do
    if SameText(TIsPlanDetayItem(FDetaylar[I]).CariKod, ACariKod) then
      Exit(True);
end;

function TfrmCrmIsPlan.MukerrerPot(APotId: Int64): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to FDetaylar.Count - 1 do
    if TIsPlanDetayItem(FDetaylar[I]).PotId = APotId then
      Exit(True);
end;

procedure TfrmCrmIsPlan.InternalAddCari(const ACariKod: string);
var
  It: TIsPlanDetayItem;
begin
  It := TIsPlanDetayItem.Create;
  It.Sira := FDetaylar.Count + 1;
  It.KaynakTip := 'C';
  It.CariKod := ACariKod;
  It.Unvan := CariUnvanOku(ACariKod);
  FDetaylar.Add(It);
end;

procedure TfrmCrmIsPlan.InternalAddPot(APotId: Int64);
var
  It: TIsPlanDetayItem;
  Unvan, Tel: string;
begin
  PotBilgiOku(APotId, Unvan, Tel);
  It := TIsPlanDetayItem.Create;
  It.Sira := FDetaylar.Count + 1;
  It.KaynakTip := 'P';
  It.PotId := APotId;
  It.Unvan := Unvan;
  It.Telefon := Tel;
  FDetaylar.Add(It);
end;

procedure TfrmCrmIsPlan.CariSecildi(Sender: TObject; const ACariKod: string);
begin
  if Trim(ACariKod) = '' then
    Exit;
  if MukerrerCari(Trim(ACariKod)) then
  begin
    UniMainModule.saHata.Show('Bu cari zaten planda.');
    Exit;
  end;
  InternalAddCari(Trim(ACariKod));
  GridYenile;
end;

procedure TfrmCrmIsPlan.CariSecildiCoklu(Sender: TObject; ACariKodlar: TStringList);
var
  I, Ekl, Muk: Integer;
  Ck: string;
begin
  Ekl := 0;
  Muk := 0;
  try
    if ACariKodlar <> nil then
      for I := 0 to ACariKodlar.Count - 1 do
      begin
        Ck := Trim(ACariKodlar[I]);
        if Ck = '' then
          Continue;
        if MukerrerCari(Ck) then
          Inc(Muk)
        else
        begin
          InternalAddCari(Ck);
          Inc(Ekl);
        end;
      end;
  finally
    ACariKodlar.Free;
  end;
  GridYenile;
  if Ekl > 0 then
    UniMainModule.saKaydet.Show(Format('%d cari eklendi (%d m'#252'kerrer atland'#305').', [Ekl, Muk]))
  else
    UniMainModule.saHata.Show('Yeni cari eklenmedi.');
end;

procedure TfrmCrmIsPlan.PotSecildi(Sender: TObject; APotId: Int64);
begin
  if APotId <= 0 then
    Exit;
  if MukerrerPot(APotId) then
  begin
    UniMainModule.saHata.Show('Bu potansiyel zaten planda.');
    Exit;
  end;
  InternalAddPot(APotId);
  GridYenile;
end;

procedure TfrmCrmIsPlan.PotSecildiCoklu(Sender: TObject; APotIds: TStringList);
var
  I, Ekl, Muk: Integer;
  PotId: Int64;
begin
  Ekl := 0;
  Muk := 0;
  try
    if APotIds <> nil then
      for I := 0 to APotIds.Count - 1 do
      begin
        PotId := StrToInt64Def(Trim(APotIds[I]), 0);
        if PotId <= 0 then
          Continue;
        if MukerrerPot(PotId) then
          Inc(Muk)
        else
        begin
          InternalAddPot(PotId);
          Inc(Ekl);
        end;
      end;
  finally
    APotIds.Free;
  end;
  GridYenile;
  if Ekl > 0 then
    UniMainModule.saKaydet.Show(Format('%d potansiyel eklendi (%d m'#252'kerrer atland'#305').', [Ekl, Muk]))
  else
    UniMainModule.saHata.Show('Yeni potansiyel eklenmedi.');
end;

procedure TfrmCrmIsPlan.btnCariEkleClick(Sender: TObject);
begin
  UniMainModule.CrmRotaCariSecimHazirla(CariSecildi, CariSecildiCoklu);
  frmCrmCariSec.HedefCariEdit := nil;
  frmCrmCariSec.HedefCariAdLabel := nil;
  frmCrmCariSec.OnCariSecildi := UniMainModule.CrmRotaBridgeCariSecildi;
  frmCrmCariSec.OnCariSecildiCoklu := UniMainModule.CrmRotaBridgeCariSecildiCoklu;
  frmCrmCariSec.CokluSecimModu := True;
  frmCrmCariSec.SecimToolbarYenile;
  frmCrmCariSec.edArama.Text := '';
  frmCrmCariSec.ShowModal;
end;

procedure TfrmCrmIsPlan.btnPotEkleClick(Sender: TObject);
begin
  UniMainModule.CrmRotaPotSecimHazirla(PotSecildi, PotSecildiCoklu);
  frmCrmPotSec.HedefPotansiyelIdEdit := nil;
  frmCrmPotSec.HedefPotansiyelUnvanLabel := nil;
  frmCrmPotSec.OnPotansiyelSecildi := UniMainModule.CrmRotaBridgePotSecildi;
  frmCrmPotSec.OnPotansiyelSecildiCoklu := UniMainModule.CrmRotaBridgePotSecildiCoklu;
  frmCrmPotSec.SecimModuHazirla(True);
  frmCrmPotSec.edArama.Text := '';
  frmCrmPotSec.ShowModal;
end;

function TfrmCrmIsPlan.SeciliDetayIndeks: Integer;
var
  Sr, I: Integer;
begin
  Result := -1;
  if not qGrid.Active or qGrid.IsEmpty then
    Exit;
  Sr := qGrid.FieldByName('SIRA').AsInteger;
  for I := 0 to FDetaylar.Count - 1 do
    if TIsPlanDetayItem(FDetaylar[I]).Sira = Sr then
      Exit(I);
end;

procedure TfrmCrmIsPlan.btnSatirSilClick(Sender: TObject);
var
  Idx, I: Integer;
  It: TIsPlanDetayItem;
begin
  Idx := SeciliDetayIndeks;
  if Idx < 0 then
  begin
    UniMainModule.saHata.Show(#214'nce sat'#305'r se'#231'in.');
    Exit;
  end;
  It := TIsPlanDetayItem(FDetaylar[Idx]);
  if It.GorevId > 0 then
    CrmGorevIptalById(qExec, It.GorevId);
  if It.DetayId > 0 then
  begin
    qExec.Close;
    qExec.SQL.Text := 'DELETE FROM dbo.CRM_IS_PLAN_DETAY WHERE DETAY_ID = :D';
    qExec.ParamByName('D').AsLargeInt := It.DetayId;
    qExec.Execute;
  end;
  FDetaylar.Delete(Idx);
  for I := 0 to FDetaylar.Count - 1 do
    TIsPlanDetayItem(FDetaylar[I]).Sira := I + 1;
  GridYenile;
end;

procedure TfrmCrmIsPlan.ZamanHesaplaUygula;
var
  Slots: TArray<TIsPlanSlot>;
  I: Integer;
begin
  if FDetaylar.Count = 0 then
  begin
    UniMainModule.saHata.Show(#214'nce cari veya potansiyel ekleyin.');
    Exit;
  end;
  if AtananKullaniciId <= 0 then
  begin
    UniMainModule.saHata.Show('Personel se'#231'iniz.');
    Exit;
  end;
  Slots := CrmIsPlanZamanSlotlariHesapla(frmDM.conAsya, AtananKullaniciId,
    dtPlan.DateTime, FDetaylar.Count, AyarOku, FIsPlanId);
  for I := 0 to FDetaylar.Count - 1 do
    if I < Length(Slots) then
    begin
      TIsPlanDetayItem(FDetaylar[I]).PlanBas := Slots[I].BasZaman;
      TIsPlanDetayItem(FDetaylar[I]).PlanBit := Slots[I].BitZaman;
    end;
  GridYenile;
end;

procedure TfrmCrmIsPlan.btnZamanHesaplaClick(Sender: TObject);
begin
  ZamanHesaplaUygula;
end;

function TfrmCrmIsPlan.PlanKaydet(const AYeniDurum: string): Boolean;
begin
  Result := False;
  if Trim(edBaslik.Text) = '' then
  begin
    UniMainModule.saHata.Show('Ba'#351'l'#305'k giriniz.');
    Exit;
  end;
  if AtananKullaniciId <= 0 then
  begin
    UniMainModule.saHata.Show('Personel se'#231'iniz.');
    Exit;
  end;

  if FIsPlanId <= 0 then
  begin
    qExec.Close;
    qExec.SQL.Text :=
      'INSERT INTO dbo.CRM_IS_PLAN (BASLIK, PLAN_TARIHI, DURUM, ATANAN_KULLANICI_ID, SORU_SET_ID, ' +
      'AKTIVITE_TIP_ID, ARAMA_SURE_DK, MESAI_BAS, MESAI_BIT, MOLA_BAS, MOLA_BIT, OLUSTURAN_KULLANICI_ID) ' +
      'OUTPUT INSERTED.IS_PLAN_ID ' +
      'VALUES (:BASLIK, :TAR, :DURUM, :ATAN, :SSET, :ATIP, :SURE, :MB, :MT, :LB, :LT, :KUL)';
  end
  else
  begin
    qExec.Close;
    qExec.SQL.Text :=
      'UPDATE dbo.CRM_IS_PLAN SET BASLIK = :BASLIK, PLAN_TARIHI = :TAR, DURUM = :DURUM, ' +
      'ATANAN_KULLANICI_ID = :ATAN, SORU_SET_ID = :SSET, AKTIVITE_TIP_ID = :ATIP, ARAMA_SURE_DK = :SURE, ' +
      'MESAI_BAS = :MB, MESAI_BIT = :MT, MOLA_BAS = :LB, MOLA_BIT = :LT, ' +
      'GUNCELLEME_UTC = SYSUTCDATETIME() WHERE IS_PLAN_ID = :PID';
    qExec.ParamByName('PID').AsLargeInt := FIsPlanId;
  end;
  qExec.ParamByName('BASLIK').AsString := Trim(edBaslik.Text);
  qExec.ParamByName('TAR').AsDateTime := Trunc(dtPlan.DateTime);
  qExec.ParamByName('DURUM').AsString := AYeniDurum;
  qExec.ParamByName('ATAN').AsInteger := AtananKullaniciId;
  if SoruSetId > 0 then
    qExec.ParamByName('SSET').AsLargeInt := SoruSetId
  else
    qExec.ParamByName('SSET').Clear;
  if AktiviteTipId > 0 then
    qExec.ParamByName('ATIP').AsLargeInt := AktiviteTipId
  else
    qExec.ParamByName('ATIP').Clear;
  qExec.ParamByName('SURE').AsInteger := StrToIntDef(Trim(edSureDk.Text), 15);
  qExec.ParamByName('MB').AsString := Trim(edMesaiBas.Text);
  qExec.ParamByName('MT').AsString := Trim(edMesaiBit.Text);
  qExec.ParamByName('LB').AsString := Trim(edMolaBas.Text);
  qExec.ParamByName('LT').AsString := Trim(edMolaBit.Text);
  if FIsPlanId <= 0 then
  begin
    qExec.ParamByName('KUL').AsInteger := Tmp.xKullaniciID;
    qExec.Open;
    if not qExec.Fields[0].IsNull then
      FIsPlanId := qExec.Fields[0].AsLargeInt;
    qExec.Close;
  end
  else
    qExec.Execute;

  if FIsPlanId <= 0 then
  begin
    UniMainModule.saHata.Show('Plan kaydedilemedi.');
    Exit;
  end;
  FKayitDurum := AYeniDurum;
  Hint := IntToStr(FIsPlanId);
  PersistDetaylar;
  Result := True;
end;

procedure TfrmCrmIsPlan.PersistDetaylar;
var
  I: Integer;
  It: TIsPlanDetayItem;

  procedure BindOrtak;
  begin
    qExec.ParamByName('SIRA').AsInteger := It.Sira;
    qExec.ParamByName('KT').AsString := It.KaynakTip;
    if It.KaynakTip = 'C' then
    begin
      qExec.ParamByName('CK').AsString := It.CariKod;
      qExec.ParamByName('PID').Clear;
    end
    else
    begin
      qExec.ParamByName('CK').Clear;
      qExec.ParamByName('PID').AsLargeInt := It.PotId;
    end;
    qExec.ParamByName('UNVAN').AsString := Copy(It.Unvan, 1, 200);
    qExec.ParamByName('TEL').AsString := Copy(It.Telefon, 1, 50);
    if YearOf(It.PlanBas) >= 2000 then
      qExec.ParamByName('PB').AsDateTime := It.PlanBas
    else
      qExec.ParamByName('PB').Clear;
    if YearOf(It.PlanBit) >= 2000 then
      qExec.ParamByName('PT').AsDateTime := It.PlanBit
    else
      qExec.ParamByName('PT').Clear;
  end;

begin
  if FIsPlanId <= 0 then
    Exit;
  for I := 0 to FDetaylar.Count - 1 do
  begin
    It := TIsPlanDetayItem(FDetaylar[I]);
    if It.DetayId > 0 then
    begin
      qExec.Close;
      qExec.SQL.Text :=
        'UPDATE dbo.CRM_IS_PLAN_DETAY SET SIRA = :SIRA, KAYNAK_TIP = :KT, NETSIS_CARI_KOD = :CK, ' +
        'POTANSIYEL_ID = :PID, UNVAN = :UNVAN, TELEFON = :TEL, PLAN_BAS = :PB, PLAN_BIT = :PT ' +
        'WHERE DETAY_ID = :DID';
      qExec.ParamByName('DID').AsLargeInt := It.DetayId;
      BindOrtak;
      qExec.Execute;
    end
    else
    begin
      qExec.Close;
      qExec.SQL.Text :=
        'INSERT INTO dbo.CRM_IS_PLAN_DETAY (IS_PLAN_ID, SIRA, KAYNAK_TIP, NETSIS_CARI_KOD, ' +
        'POTANSIYEL_ID, UNVAN, TELEFON, PLAN_BAS, PLAN_BIT) OUTPUT INSERTED.DETAY_ID ' +
        'VALUES (:PLANID, :SIRA, :KT, :CK, :PID, :UNVAN, :TEL, :PB, :PT)';
      qExec.ParamByName('PLANID').AsLargeInt := FIsPlanId;
      BindOrtak;
      qExec.Open;
      if not qExec.Fields[0].IsNull then
        It.DetayId := qExec.Fields[0].AsLargeInt;
      qExec.Close;
    end;
  end;
end;

procedure TfrmCrmIsPlan.btnKaydetClick(Sender: TObject);
begin
  if PlanKaydet(FKayitDurum) then
  begin
    DurumYetkiUygula;
    UniMainModule.saKaydet.Show('Plan kaydedildi.');
  end;
end;

procedure TfrmCrmIsPlan.btnOnayaGonderClick(Sender: TObject);
begin
  if FDetaylar.Count = 0 then
  begin
    UniMainModule.saHata.Show('Onaya g'#246'ndermeden '#246'nce en az bir m'#252#351'teri ekleyin.');
    Exit;
  end;
  if PlanKaydet('ONAY_BEKLIYOR') then
  begin
    qExec.Close;
    qExec.SQL.Text :=
      'UPDATE dbo.CRM_IS_PLAN SET ONAY_TALEP_UTC = SYSUTCDATETIME() WHERE IS_PLAN_ID = :P';
    qExec.ParamByName('P').AsLargeInt := FIsPlanId;
    qExec.Execute;
    DurumYetkiUygula;
    UniMainModule.saKaydet.Show('Plan onaya g'#246'nderildi.');
  end;
end;

procedure TfrmCrmIsPlan.btnOnaylaClick(Sender: TObject);
begin
  if Tmp.xKullaniciAdmin <> 1 then
    Exit;
  if PlanKaydet('ONAYLI') then
  begin
    qExec.Close;
    qExec.SQL.Text :=
      'UPDATE dbo.CRM_IS_PLAN SET ONAY_UTC = SYSUTCDATETIME(), ONAYLAYAN_KULLANICI_ID = :K ' +
      'WHERE IS_PLAN_ID = :P';
    qExec.ParamByName('K').AsInteger := Tmp.xKullaniciID;
    qExec.ParamByName('P').AsLargeInt := FIsPlanId;
    qExec.Execute;
    DurumYetkiUygula;
    saOnayGorev.Text := Format(
      'Plan onayland'#305'. %d m'#252#351'teri i'#231'in "%s" g'#246'revleri olu'#351'turulsun mu?',
      [FDetaylar.Count, IfThen(SeciliTipAdi <> '', SeciliTipAdi, 'Telefon ile Arama')]);
    saOnayGorev.Show;
  end;
end;

procedure TfrmCrmIsPlan.saOnayGorevConfirm(Sender: TObject);
begin
  btnGorevOlusturClick(nil);
end;

function TfrmCrmIsPlan.GorevTipId: Int64;
begin
  Result := 0;
  qTmp.Close;
  qTmp.SQL.Text :=
    'SELECT TOP 1 TIP_ID FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''TASK'' AND AKTIF = 1 ORDER BY TIP_ID';
  qTmp.Open;
  if not qTmp.IsEmpty then
    Result := qTmp.Fields[0].AsLargeInt;
  qTmp.Close;
end;

function TfrmCrmIsPlan.GorevOlusturVeyaGuncelle(AIt: TIsPlanDetayItem): Int64;
var
  TaskTid, DurId, Aid: Int64;
  Konu, Acik, TipAd: string;
  AktTar, Bitis: TDateTime;

  procedure BindCariPot;
  begin
    if AIt.KaynakTip = 'C' then
    begin
      qExec.ParamByName('CK').AsString := Trim(AIt.CariKod);
      qExec.ParamByName('PID').Clear;
    end
    else
    begin
      qExec.ParamByName('CK').Clear;
      qExec.ParamByName('PID').AsLargeInt := AIt.PotId;
    end;
  end;

begin
  Result := 0;
  if AIt = nil then
    Exit;
  if FIsPlanId <= 0 then
    raise Exception.Create(#214'nce plan'#305' kaydedin.');
  TaskTid := GorevTipId;
  DurId := CrmAktiviteDurumIdByKod(frmDM.conAsya, 'ACIK');
  if TaskTid <= 0 then
    raise Exception.Create('CRM TASK aktivite tipi bulunamad'#305'.');
  if DurId <= 0 then
    raise Exception.Create('CRM ACIK durum kayd'#305' bulunamad'#305'.');

  AktTar := AIt.PlanBas;
  if YearOf(AktTar) < 2000 then
    AktTar := DateOf(dtPlan.DateTime) + EncodeTime(9, 0, 0, 0);
  Bitis := AIt.PlanBit;
  if YearOf(Bitis) < 2000 then
    Bitis := IncMinute(AktTar, StrToIntDef(Trim(edSureDk.Text), 15));

  TipAd := SeciliTipAdi;
  if TipAd = '' then
    TipAd := 'Telefon ile Arama';
  Konu := Format('%s - %s', [TipAd, Trim(AIt.Unvan)]);
  Acik := Format(#304#351' plan'#305' "%s" (#%d) - %s.', [Trim(edBaslik.Text), FIsPlanId, TipAd]);
  if Trim(AIt.Telefon) <> '' then
    Acik := Acik + ' Tel: ' + Trim(AIt.Telefon);

  { Mevcut gorev varsa guncelle (idempotent) }
  if AIt.GorevId > 0 then
  begin
    Aid := 0;
    qTmp.Close;
    qTmp.SQL.Text := 'SELECT AKTIVITE_ID FROM dbo.CRM_GOREV WHERE GOREV_ID = :G';
    qTmp.ParamByName('G').AsLargeInt := AIt.GorevId;
    qTmp.Open;
    if qTmp.IsEmpty then
      AIt.GorevId := 0
    else
      Aid := qTmp.Fields[0].AsLargeInt;
    qTmp.Close;
    if Aid > 0 then
    begin
      qExec.Close;
      qExec.SQL.Text :=
        'UPDATE dbo.CRM_AKTIVITE SET KONU = :KONU, ACIKLAMA = :ACIK, CARI_KOD = :CK, POTANSIYEL_ID = :PID, ' +
        'AKTIVITE_TARIHI = :TAR, AKTIVITE_BITIS_TARIHI = :ABITIS, DURUM = ''ACIK'', AKTIVITE_DURUM_ID = :DID, ' +
        'IS_PLAN_ID = :PLANID, IS_PLAN_DETAY_ID = :DETID, GUNCELLEME_UTC = SYSUTCDATETIME() ' +
        'WHERE AKTIVITE_ID = :AID AND TIP = ''TASK''';
      qExec.ParamByName('KONU').AsString := Konu;
      qExec.ParamByName('ACIK').AsString := Acik;
      BindCariPot;
      qExec.ParamByName('TAR').AsDateTime := AktTar;
      qExec.ParamByName('ABITIS').AsDateTime := Bitis;
      qExec.ParamByName('DID').AsLargeInt := DurId;
      qExec.ParamByName('PLANID').AsLargeInt := FIsPlanId;
      qExec.ParamByName('DETID').AsLargeInt := AIt.DetayId;
      qExec.ParamByName('AID').AsLargeInt := Aid;
      qExec.Execute;
      qExec.Close;
      qExec.SQL.Text :=
        'UPDATE dbo.CRM_GOREV SET ATANAN_KULLANICI_ID = :ATAN, BITIS_TARIHI = :BITIS, ONCELIK = ''NORMAL'', ' +
        'TAMAMLANDI = 0, TAMAMLANMA_UTC = NULL WHERE GOREV_ID = :G';
      qExec.ParamByName('ATAN').AsInteger := AtananKullaniciId;
      qExec.ParamByName('BITIS').AsDateTime := Bitis;
      qExec.ParamByName('G').AsLargeInt := AIt.GorevId;
      qExec.Execute;
      AIt.AktiviteId := Aid;
      Result := AIt.GorevId;
      Exit;
    end;
  end;

  qExec.Close;
  qExec.SQL.Text :=
    'INSERT INTO dbo.CRM_AKTIVITE (TIP, KONU, ACIKLAMA, CARI_KOD, POTANSIYEL_ID, AKTIVITE_TARIHI, ' +
    'AKTIVITE_BITIS_TARIHI, DURUM, OLUSTURAN_KULLANICI_ID, AKTIVITE_TIP_ID, AKTIVITE_DURUM_ID, ' +
    'IS_PLAN_ID, IS_PLAN_DETAY_ID) OUTPUT INSERTED.AKTIVITE_ID ' +
    'VALUES (''TASK'', :KONU, :ACIK, :CK, :PID, :TAR, :ABITIS, ''ACIK'', :KUL, :TID, :DID, :PLANID, :DETID)';
  qExec.ParamByName('KONU').AsString := Konu;
  qExec.ParamByName('ACIK').AsString := Acik;
  BindCariPot;
  qExec.ParamByName('TAR').AsDateTime := AktTar;
  qExec.ParamByName('ABITIS').AsDateTime := Bitis;
  qExec.ParamByName('KUL').AsInteger := Tmp.xKullaniciID;
  qExec.ParamByName('TID').AsLargeInt := TaskTid;
  qExec.ParamByName('DID').AsLargeInt := DurId;
  qExec.ParamByName('PLANID').AsLargeInt := FIsPlanId;
  qExec.ParamByName('DETID').AsLargeInt := AIt.DetayId;
  qExec.Open;
  if qExec.Fields[0].IsNull then
    Aid := 0
  else
    Aid := qExec.Fields[0].AsLargeInt;
  qExec.Close;
  if Aid <= 0 then
    raise Exception.Create('G'#246'rev aktivitesi olu'#351'turulamad'#305'.');

  qExec.Close;
  qExec.SQL.Text :=
    'INSERT INTO dbo.CRM_GOREV (AKTIVITE_ID, ATANAN_KULLANICI_ID, BITIS_TARIHI, ONCELIK, TAMAMLANDI) ' +
    'OUTPUT INSERTED.GOREV_ID VALUES (:AID, :ATAN, :BITIS, ''NORMAL'', 0)';
  qExec.ParamByName('AID').AsLargeInt := Aid;
  qExec.ParamByName('ATAN').AsInteger := AtananKullaniciId;
  qExec.ParamByName('BITIS').AsDateTime := Bitis;
  qExec.Open;
  if not qExec.Fields[0].IsNull then
    AIt.GorevId := qExec.Fields[0].AsLargeInt;
  qExec.Close;
  AIt.AktiviteId := Aid;

  qExec.Close;
  qExec.SQL.Text :=
    'UPDATE dbo.CRM_IS_PLAN_DETAY SET AKTIVITE_ID = :A, GOREV_ID = :G WHERE DETAY_ID = :D';
  qExec.ParamByName('A').AsLargeInt := Aid;
  qExec.ParamByName('G').AsLargeInt := AIt.GorevId;
  qExec.ParamByName('D').AsLargeInt := AIt.DetayId;
  qExec.Execute;

  Result := AIt.GorevId;
end;

function TfrmCrmIsPlan.TumDetaylarIcinGorevOlustur: Integer;
var
  I: Integer;
  It: TIsPlanDetayItem;
begin
  Result := 0;
  if (FIsPlanId <= 0) or (FDetaylar.Count = 0) then
    Exit;
  if AtananKullaniciId <= 0 then
    raise Exception.Create('Personel se'#231'iniz.');
  { Zaman hesaplanmamis satir varsa once hesapla }
  for I := 0 to FDetaylar.Count - 1 do
    if YearOf(TIsPlanDetayItem(FDetaylar[I]).PlanBas) < 2000 then
    begin
      ZamanHesaplaUygula;
      Break;
    end;
  PersistDetaylar;
  for I := 0 to FDetaylar.Count - 1 do
  begin
    It := TIsPlanDetayItem(FDetaylar[I]);
    if GorevOlusturVeyaGuncelle(It) > 0 then
      Inc(Result);
  end;
  GridYenile;
  { Tekil mail yerine atanan kullanici basina TEK ozet mail }
  if Result > 0 then
    try
      CrmTopluGorevAtamaOzetMailGonder(frmDM.conAsya, Tmp.xSubeKodu, 'ISPLAN',
        FIsPlanId, Tmp.xKullaniciID);
    except
      on E: Exception do
        UniMainModule.saHata.Show('Atama '#246'zet maili g'#246'nderilemedi: ' + E.Message);
    end;
end;

procedure TfrmCrmIsPlan.btnGorevOlusturClick(Sender: TObject);
var
  N: Integer;
begin
  MainForm.ShowMask('G'#246'revler olu'#351'turuluyor...');
  try
    try
      N := TumDetaylarIcinGorevOlustur;
      UniMainModule.saKaydet.Show(Format('%d m'#252#351'teri i'#231'in g'#246'rev olu'#351'turuldu veya g'#252'ncellendi.', [N]));
    except
      on E: Exception do
        UniMainModule.saHata.Show('G'#246'rev olu'#351'turma hatas'#305': ' + E.Message);
    end;
  finally
    MainForm.HideMask;
  end;
end;

procedure TfrmCrmIsPlan.btnKapatClick(Sender: TObject);
begin
  MainForm.NavPage.ActivePage.Close;
end;

end.
