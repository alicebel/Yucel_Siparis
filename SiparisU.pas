unit SiparisU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniMultiItem, uniComboBox, uniDBComboBox,
  uniDBLookupComboBox, uniGUIBaseClasses, uniPanel, NetOpenX50_TLB, uniMemo,
  uniButton, uniPageControl, uniEdit, uniBasicGrid, uniDBGrid, Data.DB,
  DBAccess, Uni, MemDS, uniLabel, uniDateTimePicker, uniDBDateTimePicker,
  uniDBEdit, uniCheckBox, dxmdaset, uniDBText, frxClass, frxExportBaseDialog,
  frxExportPDF, uniSweetAlert, System.DateUtils, frCoreClasses, System.Math;

type
  TfrmSiparis = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    pnlButonUst: TUniPanel;
    bntKaydet: TUniButton;
    btnDuzenle: TUniButton;
    btnSil: TUniButton;
    btnKapat: TUniButton;
    UniPageControl1: TUniPageControl;
    tabCari: TUniTabSheet;
    UniPanel1: TUniPanel;
    UniDBGrid1: TUniDBGrid;
    edCariKod: TUniEdit;
    btnListele: TUniButton;
    UniButton1: TUniButton;
    tabBaslik: TUniTabSheet;
    pnlBaslik: TUniPanel;
    UniPanel5: TUniPanel;
    dTarih: TUniDBDateTimePicker;
    dovizTarih: TUniDBDateTimePicker;
    UniPanel6: TUniPanel;
    edFisNo: TUniDBEdit;
    UniDBEdit5: TUniDBEdit;
    Kod1Combo: TUniDBLookupComboBox;
    Kod2Combo: TUniDBLookupComboBox;
    projeCombo: TUniDBLookupComboBox;
    UniDBEdit6: TUniDBEdit;
    UniDBEdit7: TUniDBEdit;
    UniDBEdit8: TUniDBEdit;
    UniDBEdit9: TUniDBEdit;
    UniDBEdit10: TUniDBEdit;
    UniPanel7: TUniPanel;
    UniDBEdit13: TUniDBEdit;
    UniDBEdit14: TUniDBEdit;
    UniDBEdit15: TUniDBEdit;
    UniDBEdit16: TUniDBEdit;
    UniDBEdit17: TUniDBEdit;
    UniDBEdit18: TUniDBEdit;
    UniDBEdit11: TUniDBEdit;
    UniDBEdit12: TUniDBEdit;
    tabDetay: TUniTabSheet;
    UniPanel8: TUniPanel;
    UniDBGrid2: TUniDBGrid;
    qCari: TUniQuery;
    dsCari: TUniDataSource;
    qOzelKod1: TUniQuery;
    qOzelKod2: TUniQuery;
    qProjeKodu: TUniQuery;
    dProjeKodu: TUniDataSource;
    dOzelKod2: TUniDataSource;
    dOzelKod1: TUniDataSource;
    UniPanel3: TUniPanel;
    UniButton5: TUniButton;
    btnBaslikGeri: TUniButton;
    lblCariKod0: TUniLabel;
    lblCariAd0: TUniLabel;
    UniPanel9: TUniPanel;
    tutarPanel: TUniSimplePanel;
    UniSimplePanel9: TUniSimplePanel;
    edToplamBrut: TUniDBFormattedNumberEdit;
    edToplamIskonto: TUniDBFormattedNumberEdit;
    UniSimplePanel10: TUniSimplePanel;
    edToplamOtv: TUniDBFormattedNumberEdit;
    edToplamOiv: TUniDBFormattedNumberEdit;
    edToplamTevkifat: TUniDBFormattedNumberEdit;
    UniSimplePanel11: TUniSimplePanel;
    edToplamMatrah: TUniDBFormattedNumberEdit;
    edToplamKdv: TUniDBFormattedNumberEdit;
    edToplamGenel: TUniDBFormattedNumberEdit;
    UniButton6: TUniButton;
    UniPanel10: TUniPanel;
    dovizKurGrid: TUniDBGrid;
    UniHiddenPanel1: TUniHiddenPanel;
    UniDBLookupComboBox1: TUniDBLookupComboBox;
    UniDBEdit2: TUniDBEdit;
    UniPanel2: TUniPanel;
    lblSiparisNo: TUniLabel;
    lblCariKod: TUniLabel;
    lblCariAd: TUniLabel;
    lblDurumEtiket: TUniLabel;
    lblDurumAcikKapali: TUniLabel;
    lblKapanisEtiket: TUniLabel;
    lblKapanisTarihi: TUniLabel;
    qCariKAYNAK: TStringField;
    qCariVERGI_NUMARASI: TStringField;
    qCariCARI_KOD: TStringField;
    qCariCARI_ISIM: TStringField;
    qCariCARI_ADRES: TStringField;
    qCariCARI_IL: TStringField;
    qCariCARI_ILCE: TStringField;
    qCariEMAIL: TStringField;
    qCariCARI_TEL: TStringField;
    qCariKULLANICI_ADI: TStringField;
    qCariVERGI_DAIRESI: TStringField;
    qCariCM_BORCT: TFloatField;
    qCariCM_ALACT: TFloatField;
    qCariBAKIYE: TFloatField;
    qCariVADE_GUNU: TSmallintField;
    qCariISKONTO_ORANI: TFloatField;
    qCariRISKLIMITI: TFloatField;
    btnNetsisGonder: TUniButton;
    btnAcikKapali: TUniButton;
    ediskonto: TUniNumberEdit;
    iskSecCombo: TUniComboBox;
    UniSimplePanel1: TUniSimplePanel;
    btnUygula: TUniButton;
    UniLabel3: TUniLabel;
    edNetsisSipNo: TUniDBText;
    pnlDetayButon: TUniPanel;
    UniButton3: TUniButton;
    UniButton7: TUniButton;
    btnSatirFiyatUpdate: TUniButton;
    frxReport1: TfrxReport;
    frxPDFExport1: TfrxPDFExport;
    btnYazdir: TUniButton;
    saSor: TUniSweetAlert;
    saAcikKapaliSor: TUniSweetAlert;
    saSatirSor: TUniSweetAlert;
    saSilOk: TUniSweetAlert;
    saSatirSilOk: TUniSweetAlert;
    dTerminTarihi: TUniDBDateTimePicker;
    edVadeGunu: TUniDBEdit;
    btnKurGuncelle: TUniButton;
    btnYazdirDoviz: TUniButton;
    btnStokCariDetay: TUniButton;
    btnSatirGuncelle: TUniButton;
    UniButton4: TUniButton;
    tabParametreler: TUniTabSheet;
    UniPanel4: TUniPanel;
    UniSimplePanel2: TUniSimplePanel;
    UniComboBox2: TUniComboBox;
    UniNumberEdit1: TUniNumberEdit;
    UniSimplePanel3: TUniSimplePanel;
    UniLabel1: TUniLabel;
    UniButton2: TUniButton;
    UniSimplePanel4: TUniSimplePanel;
    UniDBFormattedNumberEdit1: TUniDBFormattedNumberEdit;
    UniDBFormattedNumberEdit2: TUniDBFormattedNumberEdit;
    UniSimplePanel5: TUniSimplePanel;
    UniDBFormattedNumberEdit3: TUniDBFormattedNumberEdit;
    UniDBFormattedNumberEdit4: TUniDBFormattedNumberEdit;
    UniDBFormattedNumberEdit5: TUniDBFormattedNumberEdit;
    UniSimplePanel6: TUniSimplePanel;
    UniDBFormattedNumberEdit6: TUniDBFormattedNumberEdit;
    UniDBFormattedNumberEdit7: TUniDBFormattedNumberEdit;
    UniDBFormattedNumberEdit8: TUniDBFormattedNumberEdit;
    kosulCombo: TUniDBLookupComboBox;
    qKosulKodu: TUniQuery;
    dKosulKodu: TUniDataSource;
    UniSimplePanel7: TUniSimplePanel;
    saFiyat1: TUniSweetAlert;
    procedure UniButton1Click(Sender: TObject);
    procedure UniButton3Click(Sender: TObject);
    procedure btnListeleClick(Sender: TObject);
    procedure bntKaydetClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
    procedure UniButton5Click(Sender: TObject);
    procedure UniDBGrid2ColumnSummary(Column: TUniDBGridColumn;
      GroupFieldValue: Variant);
    procedure UniDBGrid2ColumnSummaryResult(Column: TUniDBGridColumn;
      GroupFieldValue: Variant; Attribs: TUniCellAttribs; var Result: string);
    procedure UniFormCreate(Sender: TObject);
    procedure UniButton4Click(Sender: TObject);
    procedure btnBaslikGeriClick(Sender: TObject);
    procedure UniButton6Click(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure dovizTarihChange(Sender: TObject);
    procedure UniDBGrid2AjaxEvent(Sender: TComponent; EventName: string;
      Params: TUniStrings);
    procedure UniDBEdit2ChangeValue(Sender: TObject);
    procedure UniButton7Click(Sender: TObject);
    procedure Kod1ComboCloseUp(Sender: TObject);
    procedure Kod2ComboCloseUp(Sender: TObject);
    procedure projeComboCloseUp(Sender: TObject);
    procedure btnNetsisGonderClick(Sender: TObject);
    procedure btnAcikKapaliClick(Sender: TObject);
    procedure btnSatirFiyatUpdateClick(Sender: TObject);
    procedure btnUygulaClick(Sender: TObject);
    procedure edCariKodKeyPress(Sender: TObject; var Key: Char);
    procedure btnDuzenleClick(Sender: TObject);
    procedure btnYazdirClick(Sender: TObject);
    procedure btnSilClick(Sender: TObject);
    procedure saSorConfirm(Sender: TObject);
    procedure saAcikKapaliSorConfirm(Sender: TObject);
    procedure saSatirSorConfirm(Sender: TObject);
    procedure saSilOkConfirm(Sender: TObject);
    procedure edVadeGunuClick(Sender: TObject);
    procedure ediskontoClick(Sender: TObject);
    procedure ediskontoKeyPress(Sender: TObject; var Key: Char);
    procedure btnKurGuncelleClick(Sender: TObject);
    procedure btnYazdirDovizClick(Sender: TObject);
    procedure btnStokCariDetayClick(Sender: TObject);
    procedure btnSatirGuncelleClick(Sender: TObject);
    procedure kosulComboCloseUp(Sender: TObject);
    procedure saFiyat1Confirm(Sender: TObject);


  private
    { Private declarations }
    FAcikKapaliKapat: Boolean;
    function SiparisAcikMi: Boolean;
    procedure GuncelleAcikKapaliDurum;
    procedure UygulaKayitKilidi;
    procedure KurOku();
    var
    KdvYuzdeToplam : Real;
  public
    { Public declarations }
      Procedure NetsisBaglan();
      Procedure NetsisMusteriSiparisi();
      Procedure FaturaGoster;
      Function FisNoGetir:String;



  end;

function frmSiparis: TfrmSiparis;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, DMU, StokBulU, SiparisDMU, Main, Genel,
  NetsisEntegrasyon, DovizTLCevrimU, TmpU, StokCariDetayU,
  SiparisSatirGuncelleU, SiparisListesiU, CrmIptalNedenU, CrmIptalCascadeU, CrmIptalLogU,
  StrUtils;

function frmSiparis: TfrmSiparis;
begin
  Result := TfrmSiparis(UniMainModule.GetFormInstance(TfrmSiparis));
end;

procedure TfrmSiparis.UniButton3Click(Sender: TObject);
begin
  frmStokBul.Fis := lblSiparisNo.Text;
  frmStokBul.ShowModal();
end;

function TfrmSiparis.FisNoGetir:String;
var
  UretimNo : String;
  q1 : TUniQuery;
begin

  q1 := TUniQuery.Create(nil);
  q1.Connection := frmDM.conAsya;

  with q1 do
    begin
      Application.ProcessMessages;
      Close;
      SQL.Clear;
//      SQL.Add('Select dbo.NumaraSeriAl(''YUKLEMENO'',''YUK'') as YuklemeNo');
      SQL.Add(' Select dbo.NumaraSeriAl2(''TEKLIF'',''T'') as YuklemeNo ');
      Open;
      Application.ProcessMessages;
      UretimNo := FieldByName('YuklemeNo').AsString;

      Close;
      SQL.Clear;
      SQL.Add('Update NumaraSerileri Set SonrakiSayi = SonrakiSayi+1 Where Formati = ''T''');
      ExecSQL;
      Close;
      FreeAndNil(q1);

      Result := UretimNo;
    end;

end;


procedure TfrmSiparis.UniButton4Click(Sender: TObject);
begin
  if frmSiparisDM.qFisDetay.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisDetay.Post;
end;

procedure TfrmSiparis.UniButton5Click(Sender: TObject);
var
  qx :TUniQuery;
  Satir : integer;
begin

  qx := TUniQuery.Create(Self);
  qx.Connection := frmDM.conAsya;

  if Kod1Combo.ItemIndex = -1 then
    begin
      UniMainModule.saHata.Show('Kod 1 Se?ilmelidir.');
      Abort;
    end;

//  if Kod2Combo.ItemIndex = -1 then
//    begin
//      UniMainModule.saHata.Show('Kod 2 Se?ilmelidir.');
//      Abort;
//    end;

  if projeCombo.Text = '' then
    begin
      UniMainModule.saHata.Show('Proje Kodu Se?ilmelidir.');
      Abort;
    end;

  if kosulCombo.Text = '' then
    begin
      UniMainModule.saHata.Show('Ko?ul Kodu Se?ilmelidir.');
      Abort;
    end;

  lblSiparisNo.Caption := frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString;
  lblCariKod.Caption := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  lblCariAd.Caption := qCariCARI_ISIM.AsString;

  qx.Close;
  qx.SQL.Clear;
  qx.SQL.Add('SELECT FisNo, OzelKod5 FROM SIPARIS_BASLIK WHERE (FisNo =:Fis) AND (OzelKod5 is Not Null) AND (OzelKod5 <> :YeniKosul) ');
  qx.ParamByName('Fis').AsString := frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString;
  qx.ParamByName('YeniKosul').AsString := kosulCombo.KeyValue;
  qx.Open;

  if qx.RecordCount = 1 then
    begin
      // De?i?mi?
      frmSiparisDM.KosulGuncelle(frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString,kosulCombo.KeyValue);

      qx.Close;
      FreeAndNil(qx);
    end else
    begin
      // Devam
      qx.Close;
      FreeAndNil(qx);
    end;

  uniPageControl1.ActivePage:=tabDetay;
end;

procedure TfrmSiparis.UniButton6Click(Sender: TObject);
begin

  if frmSiparisDM.qFisDetay.RecordCount > 0 then
    begin
      btnKurGuncelle.Enabled := True;
    end else
    begin
      btnKurGuncelle.Enabled := False;
    end;

  uniPageControl1.ActivePage:=tabBaslik;
end;

procedure TfrmSiparis.UniButton7Click(Sender: TObject);
begin

  if edNetsisSipNo.Text <> '' then
    begin
      UniMainModule.saHata.Show('Netsis e g?nderilen sipari?in sat?r? silinemez.');
      Abort;
    end else
    begin
      saSatirSor.Show;
    end;

end;

procedure TfrmSiparis.btnUygulaClick(Sender: TObject);
var
  Satir:Integer;
  KDV,KdvOrani,GenelToplam,KdvMatrahi,Toplam,IskontoBul,IskontoYuzde:Double;
  SatirBrutFiyat, SatirKdv, SatirKdvMatrah, YuzdeIskonto : Real;
  I : Integer;
  bmk : TBookmark;
  q:TUniQuery;
begin

  if ediskonto.Value = null then ediskonto.Value := 0;

//  if frmSiparisDM.qFisDetay.RecordCount>0 then begin
//
//    if iskSecCombo.ItemIndex=0 then begin  // Oran iskontosu, direk isk3 e yaz?lacak.
//      frmSiparisDM.qFisDetay.First;
//        while not frmSiparisDM.qFisDetay.Eof do begin
//          frmSiparisDM.qFisDetay.Edit;
//          frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat:=edIskonto.Value;
//          frmSiparisDM.qFisDetay.Post;
//          frmSiparisDM.qFisDetay.Next;
//        end;
//    end;
//
//    if iskSecCombo.ItemIndex=1 then begin  // Tutar iskontosu - oran hesaplanarak isk3 e yaz?lacak.
////      YuzdeIskonto:= (edIskonto.Value / edToplamMatrah.Value) * 100;
//      YuzdeIskonto:= (edIskonto.Value / edToplamGenel.Value) * 100;
//       frmSiparisDM.qFisDetay.First;
//        while not frmSiparisDM.qFisDetay.Eof do begin
//          frmSiparisDM.qFisDetay.Edit;
//          frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat:=YuzdeIskonto;
//          frmSiparisDM.qFisDetay.Post;
//          frmSiparisDM.qFisDetay.Next;
//        end;
//    end;
//
//  end;


  // s?f?rlama hareketi
//  Satir:=frmSiparisDM.qFisDetay.RecordCount;
//  if Satir > 0 then begin
//    IskontoYuzde:= 0;
//       frmSiparisDM.qFisDetay.First;
//        while not frmSiparisDM.qFisDetay.Eof do begin
//          frmSiparisDM.qFisDetay.Edit;
//            frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat:=IskontoYuzde;
//          frmSiparisDM.qFisDetay.Post;
//          frmSiparisDM.qFisDetay.Next;
//        end;
//  end;
//
//  frmSiparisDM.qFisBaslik.RefreshRecord;
//  frmSiparisDM.qFisDetay.RefreshRecord;

// ?al??an K?s?md?r. - 2023-10-17 - Ali
//------------------------------------------------------------------
  Satir:=frmSiparisDM.qFisDetay.RecordCount;
  if Satir > 0 then begin
//    KDV:=gFaturaDB.DataController.Summary.FooterSummaryvalues[6] / Satir;
    KDV:=StrToFloat(UniLabel3.Caption) / Satir;
    if KDV >= 10  then KdvOrani:=strtofloat('1,'+Floattostr(KDV));
    if KDV < 10  then KdvOrani:=strtofloat('1,0'+Floattostr(KDV));
    GenelToplam:=edToplamGenel.Value;
    KdvMatrahi:= edToplamMatrah.Value;
    Toplam:=GenelToplam - ediskonto.Value;
    Toplam:=Toplam / KdvOrani;
//    cxcombobox1.ItemIndex:=1;
    IskontoBul:= KdvMatrahi - Toplam;

    IskontoYuzde:= ((IskontoBul / edToplamMatrah.Value) * 100);
       frmSiparisDM.qFisDetay.First;
        while not frmSiparisDM.qFisDetay.Eof do begin
          frmSiparisDM.qFisDetay.Edit;
            if edIskonto.Value = 0 then
              begin
                frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat:=0;
              end else
              begin
                frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat:=IskontoYuzde;
              end;
          frmSiparisDM.qFisDetay.Post;
          frmSiparisDM.qFisDetay.Next;
        end;
  end;

//    LogMemo.Lines.Add('Baslik kaydediliyor.');
      if frmSiparisDM.qFisBaslik.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisBaslik.Post;
//      frmSiparisDM.qFisBaslik.ApplyUpdates;
//    LogMemo.Lines.Add('Ba?l?k kaydediliyor.');
      if frmSiparisDM.qFisDetay.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisDetay.Post;
      frmSiparisDM.qFisDetay.ApplyUpdates;

      if frmSiparisDM.qEk.State IN [dsEdit,dsInsert] then frmSiparisDM.qEk.Post;
      frmSiparisDM.qEk.ApplyUpdates;

      UniMainModule.saKaydet.Show('Belge No : ' + lblSiparisNo.Text);

      try
        q :=TUniQuery.Create(Self);
        q.Connection := frmDM.conAsya;
        q.SQL.Clear;
        q.SQL.Add(' Update SIPARIS_BASLIK Set Kdv = Yeni_Kdv, GenelToplam = YeniGenelToplam ');
        q.SQL.Add(' From  HV_KDV_DUZELTME_TOPLAM_SIPARIS Where HV_KDV_DUZELTME_TOPLAM_SIPARIS.FisNo = SIPARIS_BASLIK.FisNo and SIPARIS_BASLIK.FisNo =:Fis ');
        q.ParamByName('Fis').AsString := lblSiparisNo.Text;

        q.ExecSQL;

        frmSiparisDM.qFisBaslik.RefreshRecord;

        q.Close;
        FreeAndNil(q);


      except
        On E:Exception do
          begin
            q.Close;
            FreeAndNil(q);
            ShowMessage('Hata : ' + E.Message);
//            LogMemo.Lines.Add('Hata : ');
//            LogMemo.Lines.Add(E.Message);
            Abort;
          end;

      end;


end;

procedure TfrmSiparis.btnSatirFiyatUpdateClick(Sender: TObject);
begin
//  Application.CreateForm(TfrmDovizTLCevrim,frmDovizTLCevrim); // Fatih e sorulacak.

  frmDovizTLCevrim.FisDetayID := frmSiparisDM.qFisDetay.FieldByName('FisDetayID').AsInteger;
  frmDovizTLCevrim.StokKodu := frmSiparisDM.qFisDetay.FieldByName('StokKod').AsString;

  frmDovizTLCevrim.DovizFiyat := frmSiparisDM.qFisDetay.FieldByName('BirimFiyat').AsFloat;
  frmDovizTLCevrim.Kur := frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat;
  frmDovizTLCevrim.TLFiyat := RoundTo(frmSiparisDM.qFisDetay.FieldByName('CariBirimFiyat').AsFloat,-2);

  frmDovizTLCevrim.ShowModal;

end;

procedure TfrmSiparis.btnSilClick(Sender: TObject);
var
  NetsisNo, FisNo: string;
  F: TfrmCrmIptalNeden;
begin
  if frmSiparisDM.qFisBaslik.Active and not frmSiparisDM.qFisBaslik.IsEmpty then
    NetsisNo := Trim(frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString)
  else
    NetsisNo := Trim(edNetsisSipNo.Text);
  if NetsisNo <> '' then
  begin
    UniMainModule.saHata.Show('Netsis e gonderilen siparis silinemez veya guncellenemez.');
    Exit;
  end;
  FisNo := '';
  if frmSiparisDM.qFisBaslik.Active and not frmSiparisDM.qFisBaslik.IsEmpty then
    FisNo := Trim(frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString);
  if FisNo = '' then
    FisNo := Trim(lblSiparisNo.Caption);
  if FisNo = '' then
  begin
    UniMainModule.saHata.Show('Kayit henuz kaydedilmemis. Silme yapilamaz.');
    Exit;
  end;
  if frmSiparisDM.qFisBaslik.State in [dsEdit, dsInsert] then
    frmSiparisDM.qFisBaslik.Cancel;
  if frmSiparisDM.qFisDetay.Active and (frmSiparisDM.qFisDetay.State in [dsEdit, dsInsert]) then
    frmSiparisDM.qFisDetay.Cancel;

  F := frmCrmIptalNeden;
  F.Caption := 'Teklif / siparis sil';
  F.lblBaslik.Caption := 'Kayit silinecek. Iptal nedenini yaziniz (' + FisNo + '):';
  F.mmNeden.Text := '';
  F.ShowModal(
    procedure(Sender: TComponent; AResult: Integer)
    var
      Neden: string;
    begin
      if AResult <> mrOk then
        Exit;
      Neden := Trim(F.Neden);
      if Neden = '' then
        Neden := Trim(F.mmNeden.Text);
      if Neden = '' then
      begin
        UniMainModule.saHata.Show('Iptal nedeni zorunludur.');
        Exit;
      end;
      try
        CrmSiparisBaslikSil(frmDM.conAsya, FisNo, Neden, Tmp.xKullaniciID);
        if frmSiparisDM.qFisDetay.Active then
          frmSiparisDM.qFisDetay.Close;
        if frmSiparisDM.qFisBaslik.Active then
          frmSiparisDM.qFisBaslik.Close;
        UniMainModule.saKaydet.Show('Teklif/siparis silindi: ' + FisNo);
        MainForm.NavPage.ActivePage.Close;
      except
        on E: Exception do
          UniMainModule.saHata.Show('Silme hatasi: ' + E.Message);
      end;
    end);
end;

procedure TfrmSiparis.btnStokCariDetayClick(Sender: TObject);
begin
  frmStokCariDetay.Stok := frmSiparisDM.qFisDetay.FieldByName('StokKod').AsString;
  frmStokCariDetay.Cari := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  frmStokCariDetay.Depo := IntToStr(tmp.xKullaniciDepo);
  frmStokCariDetay.ShowModal();
end;

procedure TfrmSiparis.UniDBEdit2ChangeValue(Sender: TObject);
begin
  if frmSiparisDM.qFisDetay.State IN[dsEdit,dsInsert] then
    begin
      if frmSiparisDM.qDoviz.Locate('SIRA',Trim(UniDBEdit2.Text),[]) = True then
        begin

          if Tmp.xDovizTakip = 1 then
            begin
              frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat := frmSiparisDM.qDoviz.FieldByName('DOV_SATIS').AsFloat;
            end else if tmp.xDovizTakip = 2 then
                     begin
                      frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat := frmSiparisDM.qDoviz.FieldByName('EFF_SATIS').AsFloat;
                     end;


          frmSiparisDM.qFisDetay.FieldByName('DovizAdi').AsString := frmSiparisDM.qDoviz.FieldByName('ISIM').AsString;
        end else
        begin
          frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat := 1;
        end;
    end;
end;

procedure TfrmSiparis.UniDBGrid2AjaxEvent(Sender: TComponent; EventName: string;
  Params: TUniStrings);
begin
//  if EventName = '_post' then
//  begin
//    if (UniDBGrid2.DataSource.DataSet.State in [dsEdit]) then
//      UniDBGrid2.DataSource.DataSet.Post;
//  end;
end;

procedure TfrmSiparis.UniDBGrid2ColumnSummary(Column: TUniDBGridColumn;
  GroupFieldValue: Variant);
begin
  if SameText(Column.FieldName, 'BrutToplam') then
  begin
    if Column.AuxValue=NULL then Column.AuxValue:=0;
    Column.AuxValue:=Column.AuxValue + Column.Field.AsFloat;
  end
  else
  if SameText(Column.FieldName, 'cIskToplam') then
  begin
    if Column.AuxValue=NULL then Column.AuxValue:=0;
    Column.AuxValue:=Column.AuxValue + Column.Field.AsFloat;
  end
  else
  if SameText(Column.FieldName, 'cNetToplam') then
  begin
    if Column.AuxValue=NULL then Column.AuxValue:=0;
    Column.AuxValue:=Column.AuxValue + Column.Field.AsFloat;
  end
  else
  if SameText(Column.FieldName, 'cKdvTutar') then
  begin
    if Column.AuxValue=NULL then Column.AuxValue:=0;
    Column.AuxValue:=Column.AuxValue + Column.Field.AsFloat;
  end
  else
  if SameText(Column.FieldName, 'Kdv') then
  begin
    if Column.AuxValue=NULL then Column.AuxValue:=0;
    Column.AuxValue:=Column.AuxValue + Column.Field.AsFloat;
  end
end;

procedure TfrmSiparis.UniDBGrid2ColumnSummaryResult(Column: TUniDBGridColumn;
  GroupFieldValue: Variant; Attribs: TUniCellAttribs; var Result: string);
Var
  BrutToplam, IskToplam, NetToplam, KdvTutar, Kdv : Real;
begin

  if frmSiparisDM.qFisBaslik.State IN [dsBrowse] then frmSiparisDM.qFisBaslik.Edit;
  if SameText(Column.FieldName, 'BrutToplam') then
  begin
    BrutToplam:=Column.AuxValue;
    Result:=FormatCurr('0,0.00 ', BrutToplam);
    Attribs.Font.Style:=[fsBold];
    Attribs.Font.Color:=$00061AD0;
    Attribs.Font.Size:=10;
    frmSiparisDM.qFisBaslik.FieldByName('BrutToplam').AsFloat:=BrutToplam;
  end
  else
  if SameText(Column.FieldName, 'cIskToplam') then
  begin
    IskToplam:=Column.AuxValue;
    Result:=FormatCurr('0,0.00 ', IskToplam);
    Attribs.Font.Style:=[fsBold];
    Attribs.Font.Color:=$00061AD0;
    Attribs.Font.Size:=10;
    frmSiparisDM.qFisBaslik.FieldByName('IskontoToplam').AsFloat:=IskToplam;
  end
  else
  if SameText(Column.FieldName, 'cNetToplam') then
  begin
    NetToplam:=Column.AuxValue;
    Result:=FormatCurr('0,0.00 ', NetToplam);
    Attribs.Font.Style:=[fsBold];
    Attribs.Font.Color:=$00061AD0;
    Attribs.Font.Size:=10;
    frmSiparisDM.qFisBaslik.FieldByName('KdvMatrah').AsFloat:=NetToplam;
  end
  else
  if SameText(Column.FieldName, 'cKdvTutar') then
  begin
    KdvTutar:=Column.AuxValue;
    Result:=FormatCurr('0,0.00 ', KdvTutar);
    Attribs.Font.Style:=[fsBold];
    Attribs.Font.Color:=$00061AD0;
    Attribs.Font.Size:=10;
    frmSiparisDM.qFisBaslik.FieldByName('Kdv').AsFloat:=KdvTutar;
  end
  else
  if SameText(Column.FieldName, 'Kdv') then
  begin
    Kdv:=Column.AuxValue;
    Result:=FormatCurr('0,0.00 ', Kdv);
    Attribs.Font.Style:=[fsBold];
    Attribs.Font.Color:=$00061AD0;
    Attribs.Font.Size:=10;
    KdvYuzdeToplam:=Kdv;
    Unilabel3.Caption:=floattostr(KdvYuzdeToplam);
  end;

  Column.AuxValue:=NULL;
  frmSiparisDM.qFisBaslik.FieldByName('GenelToplam').AsFloat:=
    frmSiparisDM.qFisBaslik.FieldByName('KdvMatrah').AsFloat + frmSiparisDM.qFisBaslik.FieldByName('Kdv').AsFloat;

end;

procedure TfrmSiparis.UniFormCreate(Sender: TObject);
begin
  TUniDBEdit(edToplamBrut).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamBrut).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamIskonto).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamIskonto).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamOtv).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamOtv).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamOiv).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamOiv).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamTevkifat).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamTevkifat).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamMatrah).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamMatrah).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamKdv).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamKdv).LayoutConfig.Margin:='3 3 3 3';
  TUniDBEdit(edToplamGenel).LayoutConfig.Width:='100%';
  TUniDBEdit(edToplamGenel).LayoutConfig.Margin:='3 3 3 3';
end;

procedure TfrmSiparis.UniFormShow(Sender: TObject);
begin

  if Tag=1 then begin
    FaturaGoster;
    KurOku;
  end else
  if Tag=70 then begin
      frmSiparisDM.qFisBaslik.Close;
//      frmSiparisDM.qFisBaslik2.Close;
      frmSiparisDM.qFisDetay.Close;
      frmSiparisDM.qEk.Close;
      frmSiparisDM.qStokSec.Close;
      frmSiparisDM.qDoviz.Close;
      uniPageControl1.ActivePage:=tabCari;
//      btnListele.Click;
  end;

  tabParametreler.TabVisible := False;

end;

procedure TfrmSiparis.saFiyat1Confirm(Sender: TObject);
begin
  UniMainModule.saFiyat.Text:='F?YAT BUL';
  UniMainModule.saFiyat.Show('Sat?? Fiyat? GENEL grubundan bulunmu?tur.');
end;

procedure TfrmSiparis.saSatirSorConfirm(Sender: TObject);
begin
  frmSiparisDM.qFisDetay.Delete;
  saSatirSilOk.Show;
end;

procedure TfrmSiparis.bntKaydetClick(Sender: TObject);
var
  Fark : String;
  q : TUniQuery;
  Satir : integer;
begin
  try

//    btnTutarHesapla.Click;

//    lblFisNo.Caption := qFisBaslik.FieldByName('FisNo').AsString;

//    Fark := FloatToStr(RoundTo(txtFark.EditValue,0));

//    if (acikKapaliCombo.Text = 'KAPALI') AND ((txtFark.EditValue <> 0) OR (txtFark.EditValue <> 0.00) OR (FloatToStr(txtFark.EditValue) <> '0,00')) then
//    if (acikKapaliCombo.Text = 'KAPALI') AND (Fark <> '0') then
//      begin
//        HataVar2('?deme bilgileri kayd? tamamlanmam??...','Kritik Hata');
//        Abort;
//      end;

      if frmSiparisDM.qFisDetay.RecordCount = 0 then
        begin
          UniMainModule.saHata.Show('Detay girilmemi?. Kay?t yap?lamaz. !!!');
          Abort;
        end;

      if frmSiparisDM.qFisDetay.RecordCount = 0 then
        begin
          UniMainModule.saHata.Show('Sat?rlar olu?mam??. Konrol ediniz...');
          Abort;
        end;

//    LogMemo.Lines.Add('Ba?l?k kaydediliyor.');
      if frmSiparisDM.qFisBaslik.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisBaslik.Post;
//      frmSiparisDM.qFisBaslik.ApplyUpdates;
//    LogMemo.Lines.Add('Ba?l?k kaydediliyor.');
      if frmSiparisDM.qFisDetay.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisDetay.Post;
      frmSiparisDM.qFisDetay.ApplyUpdates;

      if frmSiparisDM.qEk.State IN [dsEdit,dsInsert] then frmSiparisDM.qEk.Post;
      frmSiparisDM.qEk.ApplyUpdates;

      UniMainModule.saKaydet.Show('Belge No : ' + lblSiparisNo.Text);



      try
        q :=TUniQuery.Create(Self);
        q.Connection := frmDM.conAsya;
        q.SQL.Clear;
        q.SQL.Add(' Update SIPARIS_BASLIK Set Kdv = Yeni_Kdv, GenelToplam = YeniGenelToplam ');
        q.SQL.Add(' From  HV_KDV_DUZELTME_TOPLAM_SIPARIS Where HV_KDV_DUZELTME_TOPLAM_SIPARIS.FisNo = SIPARIS_BASLIK.FisNo and SIPARIS_BASLIK.FisNo =:Fis ');
        q.ParamByName('Fis').AsString := lblSiparisNo.Text;

        q.ExecSQL;

//        frmSiparisDM.qFisBaslik2.Close;
//        frmSiparisDM.qFisBaslik2.SQL.Clear;
//        frmSiparisDM.qFisBaslik2.SQL.Add('SELECT * FROM SIPARIS_BASLIK WHERE FisNo =:Fis');
//        frmSiparisDM.qFisBaslik2.ParamByName('Fis').AsString := lblSiparisNo.Text;
//        frmSiparisDM.qFisBaslik2.Open;

        frmSiparisDM.qFisBaslik.RefreshRecord;
//        frmSiparisDM.qFisBaslik2.RefreshRecord;

//        txtFaturaToplam.EditValue := q.FieldByName('GenelToplam').Value;
//        lblGercekToplam.Text := FloatToStr(frmSiparisDM.qFisBaslik2.FieldByName('GenelToplam').AsFloat);

        q.Close;
        FreeAndNil(q);


      except
        On E:Exception do
          begin
            q.Close;
            FreeAndNil(q);
            ShowMessage('Hata : ' + E.Message);
//            LogMemo.Lines.Add('Hata : ');
//            LogMemo.Lines.Add(E.Message);
            Abort;
          end;

      end;

      btnDuzenle.Enabled := True;
      btnNetsisGonder.Enabled := True;
      btnYazdir.Enabled := True;
      btnSil.Enabled := True;

  except
    On E:Exception do
      begin
        UniMainModule.saHata.Show('Kay?t s?ras?nda hata olu?tu.');
      end;

  end;

end;

procedure TfrmSiparis.Kod1ComboCloseUp(Sender: TObject);
begin
  Kod1Combo.SetFocus;
end;

procedure TfrmSiparis.Kod2ComboCloseUp(Sender: TObject);
begin
  Kod2Combo.SetFocus;
end;

procedure TfrmSiparis.kosulComboCloseUp(Sender: TObject);
begin
  edVadeGunu.Text := qKosulKodu.FieldByName('VADEGUNU').AsString;
  kosulCombo.SetFocus;
end;

procedure TfrmSiparis.KurOku();
var
  tar : string;
begin
  // D?viz Kurlar? bulunmas?

  tar := FormatDateTime('yyyy-mm-dd',dovizTarih.DateTime);

  frmSiparisDM.qDoviz.Close;
  frmSiparisDM.qDoviz.SQL.Clear;

  frmSiparisDM.qDoviz.SQL.Add(' SELECT D.*, K.BIRIM, K.ISIM, K.NETSISSIRA FROM NETSIS.DBO.DOVIZ D ');
  frmSiparisDM.qDoviz.SQL.Add(' LEFT JOIN NETSIS.DBO.KUR K WITH(NOLOCK) ON (K.SIRA = D.SIRA) ');
  frmSiparisDM.qDoviz.SQL.Add(' WHERE TARIH =:Tar ');
  frmSiparisDM.qDoviz.SQL.Add(' UNION ALL ');
  frmSiparisDM.qDoviz.SQL.Add(' SELECT '''',0,'''',1,'''',1,'''','''','''','''',1,''TL'',0 ');
//  frmSiparisDM.qDoviz.ParamByName('Tar').AsDate := dovizTarih.DateTime;
  frmSiparisDM.qDoviz.ParamByName('Tar').AsString := tar;
  frmSiparisDM.qDoviz.Open;

end;

procedure TfrmSiparis.projeComboCloseUp(Sender: TObject);
begin
  projeCombo.SetFocus;
end;

procedure TfrmSiparis.saSilOkConfirm(Sender: TObject);
begin
  MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmSiparis.saSorConfirm(Sender: TObject);
begin
  { Silme akisi btnSilClick + IptalNedenSilOnaylandi uzerinden yapilir. }
end;

procedure TfrmSiparis.btnKapatClick(Sender: TObject);
begin
    MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmSiparis.btnListeleClick(Sender: TObject);
  Var
    SQL : String;
begin

//  SQL:=' SELECT ''MUHTELIF'' AS ''KAYNAK'', VKN_TCKN,CARI_KODU,CARI_ISIM,CARI_ADRES,CARI_IL,CARI_ILCE,CARI_EPOSTA,CARI_TEL,KULLANICI_ADI,VERGI_DAIRESI '+
//  ' , 0 AS ''CM_BORCT'', 0 AS ''CM_ALACT'', 0 AS ''BAKIYE'', 0 as VADE_GUNU, 0 AS ISKONTO_ORANI, 0 AS ''RISKLIMITI'' '+
//  ' FROM PLT_CARIKAYDET '+
//  ' WHERE CARI_ISIM LIKE ''%' + edCariKod.Text + '%'' ';
//   SQL :=SQL+' UNION ';

//   SQL :=' SELECT ''CARIKART'' AS ''KAYNAK'' ';
//   SQL :=SQL+' , CASE WHEN VERGI_NUMARASI IS NULL THEN (SELECT E.TCKIMLIKNO FROM TBLCASABITEK E WHERE E.CARI_KOD = TBLCASABIT.CARI_KOD) ELSE VERGI_NUMARASI END ''VERGI_NUMARASI'' ';
//   SQL :=SQL+', CARI_KOD, CARI_ISIM, CARI_ADRES, CARI_IL, CARI_ILCE, EMAIL, CARI_TEL, '''' AS ''KULLANICI_ADI'', VERGI_DAIRESI ';
//   SQL :=SQL+' , CM_BORCT, CM_ALACT, (CM_BORCT-CM_ALACT) AS ''BAKIYE'', VADE_GUNU, ISKONTO_ORANI, ISNULL(R.RISKLIMITI,0) AS RISKLIMITI ';
//   SQL :=SQL+' FROM TBLCASABIT ';
//   SQL :=SQL+' 	LEFT JOIN TBLCARISK R WITH(NOLOCK) ON (R.CARIKOD = TBLCASABIT.CARI_KOD) ';
//   SQL :=SQL+' WHERE CARI_TIP = ''A'' ';
//   SQL :=SQL+' AND DBO.TRK(CARI_ISIM) LIKE ''%' + edCariKod.Text + '%'' ';

   SQL := 'SELECT * FROM HV_CARI_LISTESI ';
   SQL :=SQL+' WHERE ' + Genel.xTrkExpr(qCari.Connection, 'CARI_ISIM') + ' LIKE ''%' + edCariKod.Text + '%'' ';

   //   SQL :=SQL+' WHERE CARI_ISIM LIKE ''%' + edCariKod.Text + '%'' ';


  Genel.xTabloAc(qCari,SQL);

end;

procedure TfrmSiparis.NetsisBaglan;
var
  Kernel: IKernel;
  Sirket: ISirket;
begin

//  UniMainModule.saKaydet.Show('0.');

//  Kullanici:='egehayat';
//  Sifre:='Eh2210?!';
//  Firma:='XXYUCEL2022';
//  Sube := 0;

//  Kullanici:='NETSIS';
//  Sifre:='net1';
//  Firma:='TESTBOSSIRKET';
//  Sube := 0;
//
//  if Kernel = nil then
//    begin
//      try
//        Kernel:=CoKernel.Create;
//        Sirket := Kernel.yeniSirket(vtMSSQL, Firma, 'TemelSet', '', Kullanici, Sifre, Sube);
////        Sirket := Kernel.yeniSirket(vtMSSQL, txtSirket1.Text, 'TemelSet', '', 'BYS2', 'BYS3', 0);
//
//      except
//        On E:Exception do
//          begin
//            Screen.Cursor := crDefault;
//            UniMainModule.saKaydet.Show('Ba?lant? Hatas? -> ' + E.Message);
//            Abort;
//          end;
//      end;
//
//      UniMainModule.saKaydet.Show('1.');
//    end;


end;

procedure TfrmSiparis.NetsisMusteriSiparisi();
Var
  Kernel : IKernel;
  Sirket : ISirket;
  Siparis : IFatura;
  SipUst : IFatUst;
  SipKalem : IFatKalem;
  q:TUniQuery;
  NetsisSipNo : String;
Begin

  try

//    NetsisBaglan;

//    Kullanici:='NETSIS';
//    Sifre:='net1';
//    Firma:='TESTBOSSIRKET';
//    Sube := 0;

    Kullanici:= Tmp.xNetsisKullanici;
    Sifre:=Tmp.xNetsisSifre;
    Firma:=Tmp.xNetsisSirketKodu;
    Sube := Tmp.xSubeKodu;

    if Kernel = nil then
      begin
        try
          Kernel:=CoKernel.Create;
          Sirket := Kernel.yeniSirket(vtMSSQL, Firma, 'TemelSet', '', Kullanici, Sifre, Sube);
//          Sirket := Kernel.yeniSirket(vtMSSQL, 'YUCELTEST', 'TemelSet', '', 'NETSIS', 'net1', 0);

        except
          On E:Exception do
            begin
              Screen.Cursor := crDefault;
              UniMainModule.saKaydet.Show('Ba?lant? Hatas? -> ' + E.Message);
              Abort;
            end;
        end;
      end;

      try
        q := TUniQuery.Create(Self);
        q.Connection:= frmDM.conNetsis;
        q.Close;
        q.SQL.Clear;
//        q.SQL.Add('SELECT FISNO =''M2023''+RIGHT(''0000000000''+CONVERT(VARCHAR,((SELECT (MAX(SUBSTRING(FATIRS_NO,6,10))+1) FROM TBLSIPAMAS WHERE SUBE_KODU = 0 AND FTIRSIP = ''6'' AND FATIRS_NO LIKE ''M2023%''))),10) ');
//        q.SQL.Add('SELECT FISNO =''M2024''+RIGHT(''0000000000''+CONVERT(VARCHAR,((SELECT (MAX(SUBSTRING(FATIRS_NO,6,10))+1) FROM TBLSIPAMAS WHERE FTIRSIP = ''6'' AND FATIRS_NO LIKE ''M2024%''))),10) ');
        q.SQL.Add('SELECT FISNO = DBO.FISNOVER(' + IntToStr(YearOf(now)) + ')');     // 2024-01-01 de eklendi.
        q.ExecSQL;
        NetsisSipNo := q.FieldByName('FISNO').AsString;
        q.Close;
        FreeAndNil(q);
      except
        On E:Exception do
          begin
            Screen.Cursor := crDefault;
            UniMainModule.saKaydet.Show('Netsis Sipari? No al?namad? ! ' + E.Message);
            Abort;
          end;
      end;



    Siparis := Kernel.yeniFatura(Sirket,ftSSip);
    //Siparis Ust Bilgilerini Olustur
    SipUst := Siparis.Ust;
    SipUst.FATIRS_NO := NetsisSipNo;
    SipUst.TIPI := ft_Acik;
    SipUst.CariKod := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
    SipUst.TARIH := frmSiparisDM.qFisBaslik.FieldByName('Tarih').AsDateTime;
    SipUst.SIPARIS_TEST := frmSiparisDM.qFisBaslik.FieldByName('SevkTarihi').AsDateTime;
    SipUst.DovBazTarihi := frmSiparisDM.qFisBaslik.FieldByName('DovizTarih').AsDateTime;
    SipUst.FIYATTARIHI := frmSiparisDM.qFisBaslik.FieldByName('Tarih').AsDateTime;
    SipUst.PLA_KODU := Tmp.xNetsisPlasiyer;
    SipUst.KOD1 := frmSiparisDM.qFisBaslik.FieldByName('OzelKod').AsString;
    SipUst.KOD2 := frmSiparisDM.qFisBaslik.FieldByName('OzelKod2').AsString;
    SipUst.Proje_Kodu := frmSiparisDM.qFisBaslik.FieldByName('ProjeKodu').AsString;
    SipUst.Aciklama := frmSiparisDM.qFisBaslik.FieldByName('Aciklama').AsString;
    SipUst.ODEMEGUNU := frmSiparisDM.qFisBaslik.FieldByName('VadeGunu').AsInteger;

//    SipUst.KOSULKODU := frmSiparisDM.qFisBaslik.FieldByName('OzelKod5').AsString; //04.10.2023 eklentisi.
//    SipUst.KOSULTARIHI := frmSiparisDM.qFisBaslik.FieldByName('Tarih').AsDateTime;

    SipUst.EKACK1 := frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString; // Fi?in Hangi Netsis Sipari?ine Gitti?i ???  -  16.05 Musa.
//    SipUst.EKACK3 := frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString; // Fi?in Hangi Netsis Sipari?ine Gitti?i ???
    SipUst.EKACK4 := frmSiparisDM.qEk.FieldByName('ACIK4').AsString;
    SipUst.EKACK5 := frmSiparisDM.qEk.FieldByName('ACIK5').AsString;
    SipUst.EKACK6 := frmSiparisDM.qEk.FieldByName('ACIK6').AsString;
    SipUst.EKACK7 := frmSiparisDM.qEk.FieldByName('ACIK7').AsString;
    SipUst.EKACK8 := frmSiparisDM.qEk.FieldByName('ACIK8').AsString;
    SipUst.EKACK9 := frmSiparisDM.qEk.FieldByName('ACIK9').AsString;
    SipUst.EKACK10 := frmSiparisDM.qEk.FieldByName('ACIK10').AsString;
    SipUst.EKACK11 := frmSiparisDM.qEk.FieldByName('ACIK11').AsString;
    SipUst.EKACK12 := frmSiparisDM.qEk.FieldByName('ACIK12').AsString;
    SipUst.EKACK13 := frmSiparisDM.qEk.FieldByName('ACIK13').AsString;
    SipUst.EKACK14 := frmSiparisDM.qEk.FieldByName('ACIK14').AsString;
    SipUst.EKACK15 := frmSiparisDM.qEk.FieldByName('ACIK15').AsString;
    SipUst.EKACK16 := frmSiparisDM.qEk.FieldByName('ACIK16').AsString;

    frmSiparisDM.qFisDetay.First;
    while not frmSiparisDM.qFisDetay.Eof do
      begin
        SipKalem := Siparis.kalemYeni(frmSiparisDM.qFisDetay.FieldByName('StokKod').AsString);
        SipKalem.STra_GCMIK := frmSiparisDM.qFisDetay.FieldByName('Miktar').AsFloat;
        SipKalem.Olcubr := 1;
        SipKalem.CEVRIM := 0; // ?kinci Birim Netsis e getirilmeyecek.  //frmSiparisDM.qFisDetay.FieldByName('Carpan').AsFloat;
        SipKalem.STra_DOVTIP := StrToInt(frmSiparisDM.qFisDetay.FieldByName('ParaBirimi').AsString);

        if frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat <> 0 then
          begin
            // ?skonto gririlmi? ise hesaplama yap?lacak. D?vizFiyat=BirimFiyat/Kur
            SipKalem.STra_DOVFIAT := (frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat / frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat);
          end else
          begin
            // ?skonto girilmemi? ise aynen at?lacak.
//            SipKalem.STra_DOVFIAT := frmSiparisDM.qFisDetay.FieldByName('BirimFiyat').AsFloat;
            SipKalem.STra_DOVFIAT := (frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat / frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat);

          end;

        SipKalem.STra_KDV := frmSiparisDM.qFisDetay.FieldByName('Kdv').AsFloat;
        SipKalem.STra_BF := frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat;
        SipKalem.STra_SatIsk := 0;  //  frmSiparisDM.qFisDetay.FieldByName('IskYuzde_1').AsFloat;
        SipKalem.STra_SatIsk3 := 0; //  frmSiparisDM.qFisDetay.FieldByName('IskYuzde_3').AsFloat;  // Musa Test etsin. Faturadaki gibi mi yap?yor. 100.000 e b?lecekmiyiz.
        SipKalem.STra_NF := frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat;  //frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat;

//        SipKalem.STra_IAF := frmSiparisDM.qFisDetay.FieldByName('NetBirimFiyat').AsFloat; // DOLDUR BO?ALT

        SipKalem.DEPO_KODU :=  Tmp.xKullaniciDepo;

        SipKalem.D_YEDEK10 := SipUst.Tarih;
        SipKalem.STra_testar := SipUst.SIPARIS_TEST;
        SipKalem.Stra_FiyatTar := SipUst.Tarih;
        SipKalem.ProjeKodu := SipUst.Proje_Kodu;

        if frmSiparisDM.qFisDetay.FieldByName('Ozel1').AsString = 'OZEL' then SipKalem.Ekalan1 := 'OZEL';
        if frmSiparisDM.qFisDetay.FieldByName('Ozel2').AsString = 'OZEL' then SipKalem.Ekalan := 'OZEL';

        if frmSiparisDM.qFisDetay.FieldByName('SatirEK1').AsString <> 'BOS' then
            SipKalem.SatirBaziAcik[1] := frmSiparisDM.qFisDetay.FieldByName('SatirEK1').AsString;
        if frmSiparisDM.qFisDetay.FieldByName('SatirEK2').AsString <> 'BOS' then
            SipKalem.SatirBaziAcik[2] := frmSiparisDM.qFisDetay.FieldByName('SatirEK2').AsString;

//        SipKalem.C_Yedek6 := 'K';
        SipKalem.Irsaliyetar := frmSiparisDM.qFisBaslik.FieldByName('Tarih').AsDateTime;
//        SipKalem.Stra_KosulK := frmSiparisDM.qFisBaslik.FieldByName('OzelKod5').AsString; //04.10.2023 eklentisi.
//        SipKalem.Stra_KosTar := frmSiparisDM.qFisBaslik.FieldByName('Tarih').AsDateTime;

        SipKalem.S_Yedek2 := frmSiparisDM.qFisDetay.FieldByName('FisDetayID').AsString; // 29.12.2023 te eklendi. Ali - Musa.


        frmSiparisDM.qFisDetay.Next;
      end;

    //Kay?tlar? saklama
    Siparis.kayitYeni;

    // Fi?Ba?l?k Update
    frmSiparisDM.qFisBaslik.Edit;
    frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString := NetsisSipNo;
    frmSiparisDM.qFisBaslik.Post;

      try
        q := TUniQuery.Create(Self);
        q.Connection:= frmDM.conNetsis;
        q.Close;
        q.SQL.Clear;
//        q.SQL.Add('UPDATE TBLSIPATRA SET STHAR_BF = STHAR_IAF, STHAR_NF = STHAR_IAF, STHAR_IAF = 0 WHERE FISNO =:Fis ');
        q.SQL.Add('UPDATE TBLSIPATRA SET STHAR_NF = STHAR_BF WHERE FISNO =:Fis ');
        Q.ParamByName('Fis').AsString := NetsisSipNo;
        q.ExecSQL;



        q.Close;
        FreeAndNil(q);
      except
        On E:Exception do
          begin
            Screen.Cursor := crDefault;
            UniMainModule.saKaydet.Show('STHARNF = STHAR_BF e?itlemesi s?ras?nda hata olu?tu. ! ' + E.Message);
            Abort;
          end;
      end;


//    UniMainModule.saKaydet.Show('');
    UniMainModule.saKaydet.Show('Belge No : ' + lblSiparisNo.Text + #13 + 'Netsis No : ' + NetsisSipNo);


    SipKalem := nil;
    SipUst := nil;
    Siparis := nil;

    Sirket := nil;
    Kernel := nil;

  except
    On E:Exception do
      begin

        SipKalem := nil;
        SipUst := nil;
        Siparis := nil;


        Sirket := nil;
        Kernel := nil;

        UniMainModule.saHata.Show(E.Message);
      end;

  end;




end;

procedure TfrmSiparis.btnNetsisGonderClick(Sender: TObject);
var
  q:TUniQuery;
Begin
  // BURADAK? NETSIS ??RKET KODU ?ALI?ILAN YILAN A?T OLAN DATABASE OLARAK PARAMETRELERDEN GELECEK...
  q := TUniQuery.Create(Self);
  q.Connection := frmDM.conNetsis;
  q.Close;
  q.SQL.Clear;
  q.SQL.Add('SELECT FATIRSNO FROM TBLFATUEK WHERE FKOD = ''6'' AND ACIK3 =:Fis');
    q.ParamByName('Fis').AsString := frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString;
  q.ExecSQL;


  if q.RecordCount > 0 then
    begin
      UniMainModule.saHata.Show('Bu fi? daha ?nce Netsis e g?nderilmi?. Tekrar g?nderilemez. Netsis Sipari? No : ' + q.FieldByName('FATIRSNO').AsString);
      q.Close;
      FreeAndNil(q);
      Abort;
    end;

  q.Close;
  FreeAndNil(q);

  try
    NetsisBaglan;
    NetsisMusteriSiparisi;
    // Formu Kapat...
    MainForm.NavPage.ActivePage.Close;
  except
    On E:Exception do
      begin
        UniMainModule.saHata.Show(E.Message);
      end;
  end;


end;

procedure TfrmSiparis.dovizTarihChange(Sender: TObject);
begin
  KurOku();
end;

procedure TfrmSiparis.edCariKodKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
    begin
      btnListele.SetFocus;
      btnListele.Click;
    end;
end;

procedure TfrmSiparis.ediskontoClick(Sender: TObject);
begin
  ediskonto.SelectAll;
end;

procedure TfrmSiparis.ediskontoKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
    begin
      btnUygula.SetFocus;
      btnUygula.Click;
    end;
end;

procedure TfrmSiparis.edVadeGunuClick(Sender: TObject);
begin
  edVadeGunu.SelectAll;
end;

Procedure TfrmSiparis.FaturaGoster;
var
  q:TUniQuery;
begin

    frmSiparisDM.qFisBaslik.Close;
    frmSiparisDM.qFisBaslik.ParamByName('FisNo').AsString := Hint;
    frmSiparisDM.qFisBaslik.Open;

//    frmSiparisDM.qFisBaslik2.Close;
//    frmSiparisDM.qFisBaslik2.ParamByName('FisNo').AsString := Hint;
//    frmSiparisDM.qFisBaslik2.Open;

    frmSiparisDM.qFisDetay.Open;
    frmSiparisDM.qEk.Open;

    q := TUniQuery.Create(Self);
    q.Connection := frmDM.conNetsis;
    q.Close;
    q.SQL.Clear;
    q.SQL.Add('SELECT CARI_KOD, CARI_ISIM FROM TBLCASABIT WHERE CARI_KOD =:Cari');
    q.ParamByName('Cari').AsString := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
    q.Open;
    lblCariKod0.Caption := q.FieldByName('CARI_KOD').AsString;
    lblCariKod.Caption := q.FieldByName('CARI_KOD').AsString;
    lblCariAd0.Caption := q.FieldByName('CARI_ISIM').AsString;
    lblCariAd.Caption := q.FieldByName('CARI_ISIM').AsString;
    q.Close;
    FreeAndNil(q);

    qOzelKod1.Open;
    qOzelKod2.Open;
    qProjeKodu.Open;
    qKosulKodu.Open;

    btnBaslikGeri.Visible := False;

    GuncelleAcikKapaliDurum;
    UygulaKayitKilidi;

    uniPageControl1.ActivePage:=tabBaslik;


end;

procedure TfrmSiparis.UniButton1Click(Sender: TObject);
var
  q:TUniQuery;
  FisNo : String;
begin

  lblCariKod0.Caption := qCariCARI_KOD.AsString;
  lblCariAd0.Caption := qCariCARI_ISIM.AsString;

  if lblCariKod0.Caption = '' then
    begin
//      saHata.Show('Cari Hesap se?ilmemi? !!!');
      UniMainModule.saHata.Show('Cari Hesap se?ilmemi? !!!');
      Abort;
    end;


  qOzelKod1.Open;
  qOzelKod2.Open;
  qProjeKodu.Open;
  qKosulKodu.Open;

  Kod1Combo.ItemIndex := -1;
  Kod2Combo.ItemIndex := -1;
  projeCombo.ItemIndex := -1;
  kosulCombo.ItemIndex := -1;


  frmSiparisDM.YeniFatura;
  frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString := qCariCARI_KOD.AsString;
  frmSiparisDM.qFisBaslik.FieldByName('VadeGunu').AsInteger := qCariVADE_GUNU.AsInteger;


  // Belge numaras? al.
  // A?a??daki ?rnekler kullan?larak Teklif ve Sipari? numaralar? Netsis kaynakl? olarak al?nabilir.
  //
  // Teklif yani Fi? No Netsis TEKLIFMAS ve TEKLIFTRa dan al?nacak olursa bu ko kullan?labilir.
  //SELECT FISNO ='T2022'+RIGHT('0000000000'+CONVERT(VARCHAR,((SELECT COUNT(FATIRS_NO) FROM YUCEL2022.DBO.TBLTEKLIFMAS WHERE SUBE_KODU = 0 AND FATIRS_NO LIKE 'M2022%')+1)),10)
  // Sipari? Yani Netsis Sipari? No
  //SELECT FISNO ='M2022'+RIGHT('0000000000'+CONVERT(VARCHAR,((SELECT COUNT(FATIRS_NO) FROM YUCEL2022.DBO.TBLSIPAMAS WHERE SUBE_KODU = 0 AND FATIRS_NO LIKE 'M2022%')+1)),10)


  // Teklif No Yani Sipari?_Ba?l?k tablosuna al?nan kay?tlar?n Fi?No lar? buradan al?nacak. Bu TFisNo tablosundan ?al???yor.
//  q := TUniQuery.Create(Self);
//  q.Connection:= frmDM.conNetsis;
//  q.Close;
//  q.SQL.Clear;
//  q.SQL.Add('');
//  q.SQL.Add(' DECLARE @KAYIT_SAYISI INT ');
//  q.SQL.Add(' DECLARE @FISNO VARCHAR(50) ');
//  q.SQL.Add(' Update Tfisno Set FisNo=FisNo+1 where TabloAdi=''SIPARIS_BASLIK'' ');
//  q.SQL.Add(' select @KAYIT_SAYISI = FisNo From TFisNo where TabloAdi=''SIPARIS_BASLIK'' AND SUBE =:sube');
//  q.ParamByName('sube').Value := Tmp.xSubeKodu;
////  q.SQL.Add(' SET  @KAYIT_SAYISI = ISNULL((SELECT COUNT(*) FROM FisBaslik),0) ');
//  q.SQL.Add(' SELECT  FISNO =''T2023''+RIGHT(''0000000000''+CONVERT(VARCHAR,@KAYIT_SAYISI),10) ');
//  q.ExecSQL;
//  FisNo := q.FieldByName('FISNO').AsString;

  FisNo := FisNoGetir;

  frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString := FisNo;

  dTarih.DateTime := Date;
  dovizTarih.DateTime := Date;
  dTerminTarihi.DateTime := Date;


//  LogMemo.Lines.Add('dTarih - Date E?leme - ' + DateToStr(Date) + ' - ' + dTarih.Text);

  // Yeni Fatura Olu?tur.
  frmSiparisDM.qFisDetay.Open;
  frmSiparisDM.qEk.Open;

  qOzelKod1.Close;
  qOzelKod1.Open;
  kod1Combo.ItemIndex := 2;

  qOzelKod2.Close;
  qOzelKod2.Open;

  qProjeKodu.Close;
  qProjeKodu.Open;

  qKosulKodu.Close;
  qKosulKodu.Open;

  // Netsis ?ube Parametreleri
  frmSiparisDM.qNetsisSubeParametre.Close;
  frmSiparisDM.qNetsisSubeParametre.ParamByName('Sube').AsInteger := Tmp.xSubeKodu;
  frmSiparisDM.qNetsisSubeParametre.Open;

  Tmp.xNetsisProjeUygulamasi := frmSiparisDM.qNetsisSubeParametre.FieldByName('YEDEK11').AsString;

  if Tmp.xNetsisProjeUygulamasi = 'H' then
    begin
      projeCombo.Enabled := False;
    end else
    begin
      projeCombo.Enabled := True;
    end;


//  q.Close;
//  FreeAndNil(q);

  btnDuzenle.Enabled := False;
  btnNetsisGonder.Enabled := False;
  btnYazdir.Enabled := False;
  btnSil.Enabled := False;
  btnAcikKapali.Enabled := False;

  if frmSiparisDM.qFisDetay.RecordCount > 0 then
    begin
      btnKurGuncelle.Enabled := True;
    end else
    begin
      btnKurGuncelle.Enabled := False;
    end;


  uniPageControl1.ActivePage:=tabBaslik;

end;

procedure TfrmSiparis.btnSatirGuncelleClick(Sender: TObject);
begin
// Sat?r G?ncelle
  frmSiparisSatirGuncelle.FisDetayID := frmSiparisDM.qFisDetay.FieldByName('FisDetayID').AsInteger;
  frmSiparisSatirGuncelle.StokKodu := frmSiparisDM.qFisDetay.FieldByName('StokKod').AsString;
  frmSiparisSatirGuncelle.Birim := frmSiparisDM.qFisDetay.FieldByName('StokBirim').AsString;

  frmSiparisSatirGuncelle.DovizFiyat := frmSiparisDM.qFisDetay.FieldByName('BirimFiyat').AsFloat;
  frmSiparisSatirGuncelle.Kur := frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat;
  frmSiparisSatirGuncelle.TLFiyat := frmSiparisDM.qFisDetay.FieldByName('CariBirimFiyat').AsFloat;

  frmSiparisSatirGuncelle.Miktar := frmSiparisDM.qFisDetay.FieldByName('Miktar').AsFloat;
  frmSiparisSatirGuncelle.DovizSira := StrToInt(frmSiparisDM.qFisDetay.FieldByName('ParaBirimi').AsString);
  frmSiparisSatirGuncelle.isk1Oran := frmSiparisDM.qFisDetay.FieldByName('IskYuzde_1').AsFloat;


  frmSiparisSatirGuncelle.ShowModal;


end;

procedure TfrmSiparis.btnKurGuncelleClick(Sender: TObject);
var
  StokParaBirimi : String;
  Kur : Real;
begin
  KurOku();
  if frmSiparisDM.qFisDetay.RecordCount > 0 then
    begin
      frmSiparisDM.qFisDetay.First;
      while not frmSiparisDM.qFisDetay.Eof do
        begin

          StokParaBirimi := frmSiparisDM.qFisDetay.FieldByName('ParaBirimi').AsString;

          if frmSiparisDM.qDoviz.Locate('SIRA',StokParabirimi,[]) = True then
            begin

              if Tmp.xDovizTakip = 1 then
                begin
                  Kur := frmSiparisDM.qDoviz.FieldByName('DOV_SATIS').AsFloat;
                end else if tmp.xDovizTakip = 2 then
                         begin
                            Kur := frmSiparisDM.qDoviz.FieldByName('EFF_SATIS').AsFloat;
                         end;

            end else
            begin
              Kur := 1;
            end;

          frmSiparisDM.qFisDetay.Edit;
          frmSiparisDM.qFisDetay.FieldByName('SatisKur').AsFloat := Kur;
          frmSiparisDM.qFisDetayCalcFields(frmSiparisDM.qFisDetay);
          frmSiparisDM.qFisDetay.Post;

          frmSiparisDM.qFisDetay.Next;
        end;

    end;

end;

procedure TfrmSiparis.btnYazdirClick(Sender: TObject);
var
  dosya : String;
begin
  // Yazd?r - TL
  dosya := FormatDateTime('yymmdd_hhmmsszzz',now);
  frmSiparisDM.qCariDizayn.Close;
  frmSiparisDM.qCariDizayn.ParamByName('Cari').AsString := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  frmSiparisDM.qCariDizayn.Open;

  frmSiparisDM.qCariEKDizayn.Close;
  frmSiparisDM.qCariEKDizayn.ParamByName('Cari').AsString := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  frmSiparisDM.qCariEKDizayn.Open;

  frmSiparisDM.qCaRisk.Close;
  frmSiparisDM.qCaRisk.ParamByName('Cari').AsString := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  frmSiparisDM.qCaRisk.Open;

  xRaporGoster('Teklif_1',dosya,frmSiparisDM.frxSiparis,frmSiparisDM.frxPDFExport1);
end;

procedure TfrmSiparis.btnYazdirDovizClick(Sender: TObject);
var
  dosya : String;
begin
  // Yazd?r - D?viz
  dosya := FormatDateTime('yymmdd_hhmmsszzz',now);
  frmSiparisDM.qCariDizayn.Close;
  frmSiparisDM.qCariDizayn.ParamByName('Cari').AsString := frmSiparisDM.qFisBaslik.FieldByName('CariKod').AsString;
  frmSiparisDM.qCariDizayn.Open;
  xRaporGoster('Teklif_2',dosya,frmSiparisDM.frxSiparis,frmSiparisDM.frxPDFExport1);
end;


procedure TfrmSiparis.btnBaslikGeriClick(Sender: TObject);
begin
  uniPageControl1.ActivePage:=tabCari;
end;

function TfrmSiparis.SiparisAcikMi: Boolean;
begin
  Result := True;
  if not frmSiparisDM.qFisBaslik.Active or frmSiparisDM.qFisBaslik.IsEmpty then
    Exit;
  if frmSiparisDM.qFisBaslik.FieldByName('AcikKapali').IsNull then
    Exit;
  Result := frmSiparisDM.qFisBaslik.FieldByName('AcikKapali').AsInteger = 0;
end;

procedure TfrmSiparis.GuncelleAcikKapaliDurum;
var
  Kapali, NetsisDolu: Boolean;
  Tar: TDateTime;
begin
  if not frmSiparisDM.qFisBaslik.Active or frmSiparisDM.qFisBaslik.IsEmpty then
  begin
    lblDurumAcikKapali.Caption := '';
    lblKapanisTarihi.Caption := '-';
    btnAcikKapali.Caption := 'Kapat';
    btnAcikKapali.Enabled := False;
    Exit;
  end;

  btnAcikKapali.Enabled := True;
  Kapali := not SiparisAcikMi;
  NetsisDolu := Trim(frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString) <> '';

  if not Kapali then
  begin
    if NetsisDolu then
      lblDurumAcikKapali.Caption := 'Acik (Siparis)'
    else
      lblDurumAcikKapali.Caption := 'Acik (Teklif)';
    lblKapanisTarihi.Caption := '-';
    if NetsisDolu then
      btnAcikKapali.Caption := 'Siparisi Kapat'
    else
      btnAcikKapali.Caption := 'Teklifi Kapat';
  end
  else
  begin
    if NetsisDolu then
      lblDurumAcikKapali.Caption := 'Kapali Siparis'
    else
      lblDurumAcikKapali.Caption := 'Kapali Teklif';
    if (frmSiparisDM.qFisBaslik.FindField('AcikKapaliTarih') <> nil) and
       (not frmSiparisDM.qFisBaslik.FieldByName('AcikKapaliTarih').IsNull) then
    begin
      Tar := frmSiparisDM.qFisBaslik.FieldByName('AcikKapaliTarih').AsDateTime;
      lblKapanisTarihi.Caption := FormatDateTime('dd.mm.yyyy HH:mm', Tar);
    end
    else
      lblKapanisTarihi.Caption := '-';
    btnAcikKapali.Caption := 'Tekrar Ac';
  end;
end;

procedure TfrmSiparis.UygulaKayitKilidi;
var
  NetsisKilit, KapaliKilit: Boolean;
begin
  if not frmSiparisDM.qFisBaslik.Active or frmSiparisDM.qFisBaslik.IsEmpty then
    Exit;

  NetsisKilit := Trim(frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString) <> '';
  KapaliKilit := not SiparisAcikMi;

  pnlBaslik.Enabled := False;
  pnlDetayButon.Enabled := False;
  UniPanel9.Enabled := False;
  UniDBGrid2.Enabled := False;

  if NetsisKilit or KapaliKilit then
  begin
    bntKaydet.Enabled := False;
    btnDuzenle.Enabled := False;
    btnSil.Enabled := False;
    if NetsisKilit then
      btnNetsisGonder.Enabled := False;
  end
  else
  begin
    btnDuzenle.Enabled := True;
    btnSil.Enabled := True;
    btnNetsisGonder.Enabled := True;
  end;
end;

procedure TfrmSiparis.btnAcikKapaliClick(Sender: TObject);
begin
  if not frmSiparisDM.qFisBaslik.Active or frmSiparisDM.qFisBaslik.IsEmpty then
  begin
    UniMainModule.saHata.Show('Kayit bulunamadi.');
    Exit;
  end;

  if Trim(frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString) = '' then
  begin
    UniMainModule.saHata.Show('Fis numarasi yok.');
    Exit;
  end;

  FAcikKapaliKapat := SiparisAcikMi;
  if FAcikKapaliKapat then
  begin
    if Trim(frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString) <> '' then
      saAcikKapaliSor.Text := 'Siparis kapatilacak. Devam edilsin mi?'
    else
      saAcikKapaliSor.Text := 'Teklif kapatilacak. Devam edilsin mi?';
  end
  else
    saAcikKapaliSor.Text := 'Kayit tekrar acilacak. Devam edilsin mi?';
  saAcikKapaliSor.Show;
end;

procedure TfrmSiparis.saAcikKapaliSorConfirm(Sender: TObject);
var
  q: TUniQuery;
  FisNo, IptalNeden: string;
  SiparisMi: Boolean;
begin
  FisNo := Trim(frmSiparisDM.qFisBaslik.FieldByName('FisNo').AsString);
  SiparisMi := Trim(frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString) <> '';
  IptalNeden := '';
  if FAcikKapaliKapat then
  begin
    if not TfrmCrmIptalNeden.Sor(
      IfThen(SiparisMi, 'Siparis kapatma nedeni:', 'Teklif kapatma nedeni:'), IptalNeden) then
      Exit;
  end;

  q := TUniQuery.Create(Self);
  try
    q.Connection := frmDM.conAsya;
    q.SQL.Clear;
    if FAcikKapaliKapat then
    begin
      q.SQL.Add('UPDATE SIPARIS_BASLIK SET AcikKapali = 1, AcikKapaliTarih = GETDATE()');
      if Trim(IptalNeden) <> '' then
        q.SQL.Add(', IPTAL_NEDEN = :NEDEN');
      q.SQL.Add(' WHERE FisNo = :Fis');
    end
    else
      q.SQL.Add('UPDATE SIPARIS_BASLIK SET AcikKapali = NULL, AcikKapaliTarih = NULL, IPTAL_NEDEN = NULL WHERE FisNo = :Fis');
    q.ParamByName('Fis').AsString := FisNo;
    if FAcikKapaliKapat and (Trim(IptalNeden) <> '') then
      q.ParamByName('NEDEN').AsString := Trim(IptalNeden);
    q.ExecSQL;

    if FAcikKapaliKapat and (Trim(IptalNeden) <> '') then
    begin
      CrmIptalLogEkle(q, IfThen(SiparisMi, 'SIPARIS', 'TEKLIF'), 0, FisNo, Trim(IptalNeden), Tmp.xKullaniciID);
      CrmFisNoBagliKayitlariIptal(q, FisNo, Trim(IptalNeden), Tmp.xKullaniciID, SiparisMi);
    end;
  finally
    q.Free;
  end;

  frmSiparisDM.qFisBaslik.RefreshRecord;
  GuncelleAcikKapaliDurum;
  UygulaKayitKilidi;
  UniMainModule.saKaydet.Show('Islem tamamlandi.');
end;

procedure TfrmSiparis.btnDuzenleClick(Sender: TObject);
begin
  if not SiparisAcikMi then
    begin
      UniMainModule.saHata.Show('Kapali kayit duzenlenemez. Once Tekrar Ac yapin.');
      Exit;
    end;

  if frmSiparisDM.qFisBaslik.FieldByName('NetsisSiparisNo').AsString <> '' then
    begin
      UniMainModule.saHata.Show('Netsis e gonderilen siparis guncellenemez.');
      Exit;
    end;

    pnlBaslik.Enabled := True;
    pnlDetayButon.Enabled := True;
    UniPanel9.Enabled := True;
    UniDBGrid2.Enabled := True;

    if frmSiparisDM.qFisDetay.RecordCount > 0 then
      begin
        btnKurGuncelle.Enabled := True;
      end else
      begin
        btnKurGuncelle.Enabled := False;
      end;
end;

end.
