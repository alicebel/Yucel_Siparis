unit YuklemeTalebi2U;
interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniDBEdit, uniRadioGroup, uniBasicGrid, uniDBGrid,
  uniCheckBox, uniEdit, uniDateTimePicker, uniPanel, uniButton, uniBitBtn,
  uniMenuButton, uniGUIBaseClasses, Data.DB, MemDS, DBAccess, Uni, dxmdaset,
  uniSweetAlert, uniMemo;

type
  TfrmYuklemeTalebi2 = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    UniPanel2: TUniPanel;
    UniMenuButton1: TUniMenuButton;
    UniButton2: TUniButton;
    btnSecilenlerYukleme_Kalan: TUniButton;
    UniButton4: TUniButton;
    UniPanel6: TUniPanel;
    UniPanel1: TUniPanel;
    UniSimplePanel3: TUniSimplePanel;
    UniDateTimePicker1: TUniDateTimePicker;
    UniDateTimePicker2: TUniDateTimePicker;
    edCariKod: TUniEdit;
    btnListele: TUniButton;
    UniSimplePanel2: TUniSimplePanel;
    UniPanel3: TUniPanel;
    btnYuklemeEsitKalan: TUniButton;
    rgirsFat: TUniRadioGroup;
    rgOdeme: TUniRadioGroup;
    rgDoviz: TUniRadioGroup;
    txtVadeGunu: TUniDBEdit;
    mSiparis: TdxMemData;
    mSiparisFISNO: TStringField;
    mSiparisSTHAR_TARIH: TDateTimeField;
    mSiparisSTOK_KODU: TStringField;
    mSiparisSTOK_ADI: TStringField;
    mSiparisSTHAR_GCMIK: TFloatField;
    mSiparisSTHAR_GCMIK2: TFloatField;
    mSiparisMIKTAR1: TFloatField;
    mSiparisOLCU_BR1: TStringField;
    mSiparisMIKTAR2: TFloatField;
    mSiparisOLCU_BR2: TStringField;
    mSiparisMIKTAR3: TFloatField;
    mSiparisOLCU_BR3: TStringField;
    mSiparisDETAY1: TStringField;
    mSiparisDETAY2: TStringField;
    mSiparisDETAY3: TStringField;
    mSiparisDETAY4: TStringField;
    mSiparisDETAY5: TStringField;
    mSiparisDETAY6: TStringField;
    mSiparisDETAY7: TStringField;
    mSiparisDETAY8: TStringField;
    mSiparisDETAY9: TStringField;
    mSiparisDETAY10: TStringField;
    mSiparisCEVRIM: TFloatField;
    mSiparisSTHAR_GCKOD: TStringField;
    mSiparisSTHAR_NF: TFloatField;
    mSiparisSTHAR_BF: TFloatField;
    mSiparisSTHAR_IAF: TFloatField;
    mSiparisSTHAR_KDV: TFloatField;
    mSiparisDEPO_KODU: TSmallintField;
    mSiparisSTHAR_ACIKLAMA: TStringField;
    mSiparisCARI_ISIM: TStringField;
    mSiparisSTHAR_SATISK: TFloatField;
    mSiparisSTHAR_MALFISK: TFloatField;
    mSiparisSTHAR_FTIRSIP: TStringField;
    mSiparisSTHAR_SATISK2: TFloatField;
    mSiparisLISTE_FIAT: TByteField;
    mSiparisSTHAR_HTUR: TStringField;
    mSiparisSTHAR_DOVTIP: TByteField;
    mSiparisSTHAR_DOVFIAT: TFloatField;
    mSiparisSTHAR_ODEGUN: TSmallintField;
    mSiparisSTRA_SATISK3: TFloatField;
    mSiparisSTRA_SATISK4: TFloatField;
    mSiparisSTRA_SATISK5: TFloatField;
    mSiparisSTRA_SATISK6: TFloatField;
    mSiparisSTHAR_BGTIP: TStringField;
    mSiparisSTHAR_KOD1: TStringField;
    mSiparisSTHAR_KOD2: TStringField;
    mSiparisSTHAR_SIPNUM: TStringField;
    mSiparisSTHAR_CARIKOD: TStringField;
    mSiparisSTHAR_SIP_TURU: TStringField;
    mSiparisPLASIYER_KODU: TStringField;
    mSiparisEKALAN_NEDEN: TStringField;
    mSiparisEKALAN: TStringField;
    mSiparisEKALAN1: TStringField;
    mSiparisREDMIK: TFloatField;
    mSiparisREDNEDEN: TByteField;
    mSiparisSIRA: TSmallintField;
    mSiparisSTRA_SIPKONT: TSmallintField;
    mSiparisAMBAR_KABULNO: TStringField;
    mSiparisFIRMA_DOVTIP: TByteField;
    mSiparisFIRMA_DOVMAL: TFloatField;
    mSiparisUPDATE_KODU: TStringField;
    mSiparisIRSALIYE_NO: TStringField;
    mSiparisIRSALIYE_TARIH: TDateTimeField;
    mSiparisKOSULKODU: TStringField;
    mSiparisSTHAR_TESTAR: TDateTimeField;
    mSiparisOLCUBR: TByteField;
    mSiparisINCKEYNO: TIntegerField;
    mSiparisVADE_TARIHI: TDateTimeField;
    mSiparisLISTE_NO: TStringField;
    mSiparisBAGLANTI_NO: TIntegerField;
    mSiparisSUBE_KODU: TSmallintField;
    mSiparisPROJE_KODU: TStringField;
    mSiparisFIYATTARIHI: TDateTimeField;
    mSiparisKOSULTARIHI: TDateTimeField;
    mSiparisSTRA_IRSKONT: TSmallintField;
    mSiparisGRUP_KODU: TStringField;
    mSiparisKOD_1: TStringField;
    mSiparisKOD_2: TStringField;
    mSiparisKOD_3: TStringField;
    mSiparisKOD_4: TStringField;
    mSiparisKOD_5: TStringField;
    mSiparisTARIH_YIL: TIntegerField;
    mSiparisTARIH_AY: TIntegerField;
    mSiparisTARIH_GUN: TIntegerField;
    mSiparisTESLIMTARIH_YIL: TIntegerField;
    mSiparisTESLIMTARIH_AY: TIntegerField;
    mSiparisTESLIMTARIH_GUN: TIntegerField;
    mSiparisBASLIK_KOD1: TStringField;
    mSiparisBASLIK_KOD2: TStringField;
    mSiparisODEKOD: TStringField;
    mSiparisBASLIKTESLIM_TARIHI: TDateTimeField;
    mSiparisBASLIK_KOSULKODU: TStringField;
    mSiparisBASLIK_FIYATTARIHI: TDateTimeField;
    mSiparisGEN_ISK1T: TFloatField;
    mSiparisGEN_ISK2T: TFloatField;
    mSiparisGEN_ISK3T: TFloatField;
    mSiparisGEN_ISK1O: TFloatField;
    mSiparisGEN_ISK2O: TFloatField;
    mSiparisGEN_ISK3O: TFloatField;
    mSiparisBRUTTUTAR: TFloatField;
    mSiparisKDV_DAHIL_BRUT_TOP: TFloatField;
    mSiparisGENELTOPLAM: TFloatField;
    mSiparisTOPLAM_MIK: TFloatField;
    mSiparisFIRMA_DOVTUT: TFloatField;
    mSiparisSIP_KALAN: TFloatField;
    mSiparisKAPALI_YUKLEME_MIKTAR: TIntegerField;
    mSiparisACIK_YUKLEME_MIKTAR: TFloatField;
    mSiparisODEMEGUNU: TSmallintField;
    mSiparisvYUKLEME_MIKTAR: TFloatField;
    mSiparisSEC: TByteField;
    dSiparis: TUniDataSource;
    qSiparis: TUniQuery;
    UniSimplePanel1: TUniSimplePanel;
    UniDBGrid1: TUniDBGrid;
    UniDBGrid2: TUniDBGrid;
    qSiparisTemp: TUniQuery;
    dSiparisTemp: TUniDataSource;
    btnYuklemeEkle: TUniButton;
    chkDovizliBasim: TUniCheckBox;
    btnYuklemeOlustur: TUniButton;
    btnSatirSil: TUniButton;
    rgTeslimSekli: TUniRadioGroup;
    saSor: TUniSweetAlert;
    tmpinckey: TUniDBEdit;
    UniMemo1: TUniMemo;
    procedure btnListeleClick(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure btnYuklemeEsitKalanClick(Sender: TObject);
    procedure btnYuklemeEkleClick(Sender: TObject);
    procedure btnYuklemeOlusturClick(Sender: TObject);
    Function YuklemeNoGetir:String;
    procedure btnSatirSilClick(Sender: TObject);
    procedure saSorConfirm(Sender: TObject);
    procedure UniButton2Click(Sender: TObject);
  private
    { Private declarations }
    SQL : string;
    procedure SiparisFazlaTeslimatOran;

  public
    { Public declarations }
  end;

function frmYuklemeTalebi2: TfrmYuklemeTalebi2;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, Genel, DMU, TmpU, Main;

function frmYuklemeTalebi2: TfrmYuklemeTalebi2;
begin
  Result := TfrmYuklemeTalebi2(UniMainModule.GetFormInstance(TfrmYuklemeTalebi2));
end;

function TfrmYuklemeTalebi2.YuklemeNoGetir:String;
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
      SQL.Add(' Select dbo.NumaraSeriAl2(''YUKLEMENO'',''YUK'') as YuklemeNo ');
      Open;
      Application.ProcessMessages;
      UretimNo := FieldByName('YuklemeNo').AsString;

      Close;
      SQL.Clear;
      SQL.Add('Update NumaraSerileri Set SonrakiSayi = SonrakiSayi+1 Where Formati = ''YUK''');
      ExecSQL;
      Close;
      FreeAndNil(q1);

      Result := UretimNo;
    end;

end;

procedure TfrmYuklemeTalebi2.btnYuklemeEsitKalanClick(Sender: TObject);
begin
  with qSiparisTemp do
    begin
      First;
      while not eof do
        begin
          Edit;
            FieldByName('YUKLEME_MIKTAR').Value := FieldByName('MIKTAR1').Value;
          Post;
          next;
        end;
      First;
      Refresh;
    end;
end;

procedure TfrmYuklemeTalebi2.btnYuklemeOlusturClick(Sender: TObject);
var
  I: Integer;
  B : TBookmark;
  q:TUniQuery;
  StokKodu, StokAdi, inckey, SiparisNo: Variant;
  TeslimMiktar, SipKalan, KapaliYukleme, AcikYukleme, YuklemeMiktar, SiparisSube, SiparisDepo : Variant;
  YuklemeNo, Cumleinckey, CumleCariKod : String;
  AcikMiktar, AktifYuklemeMiktar : Real;
  VadeGun : Integer;

begin


  if rgirsFat.ItemIndex = -1 then
    begin
      UniMainModule.saHata.Show('Belge [�RSAL�YE / FATURA] se�imi yap�lmal�d�r.');
      Abort;
    end;

  if rgDoviz.ItemIndex = -1 then
    begin
      UniMainModule.saHata.show('D�viz Kuru Sabit se�imi yap�lmal�d�r.');
      Abort;
    end;

  if rgTeslimSekli.ItemIndex = -1 then
    begin
      UniMainModule.saHata.show('Teslim �ekli se�imi yap�lmal�d�r.');
      Abort;
    end;

  qSiparisTemp.First;
  while not qSiparisTemp.Eof do
    begin
//-------------  kontrol rutini   ---------------------------------------------------------------------------------------------------
      // Gridde inckeyno lar�n al�n�p kontrollerinyap�ld��� b�l�md�.
      qSiparisTemp.First;
      while not qSiparisTemp.Eof do
        begin

          begin

              try
                if VarIsNull(qSiparisTemp.FieldByName('INCKEYNO').Value) = True then
                  begin
                    incKey := 0;
                  end else
                  begin
                    incKey := qSiparisTemp.FieldByName('INCKEYNO').Value;
                  end;

              finally

              end;

            if qSiparisTemp.RecordCount = 1 then
              begin
                Cumleinckey := '(' + IntToStr(inckey) + ')';
                CumleCariKod := '(' + qSiparisTemp.FieldByName('STHAR_ACIKLAMA').Asstring + ')';
              end else
              begin
                if qSiparisTemp.RecNo = 1 then
                  begin
                    Cumleinckey := '(' + IntToStr(inckey) + ',';
                    CumleCariKod := '(' + qSiparisTemp.FieldByName('STHAR_ACIKLAMA').Asstring + ',';
                  end else if qSiparisTemp.RecNo = qSiparisTemp.RecordCount then  // sona gelme durumu
                    begin
                      Cumleinckey := Cumleinckey + IntToStr(inckey) + ')';
                      CumleCariKod := CumleCariKod + qSiparisTemp.FieldByName('STHAR_ACIKLAMA').Asstring + ')';
                    end else
                      begin
                        Cumleinckey := Cumleinckey + IntToStr(inckey) + ',';
                        CumleCariKod := CumleCariKod + qSiparisTemp.FieldByName('STHAR_ACIKLAMA').Asstring + ',';
                      end;
              end;

            if VarIsNull(qSiparisTemp.FieldByName('YUKLEME_MIKTAR').AsFloat) = True then
              begin
                YuklemeMiktar := 0;
              end else
              begin
                YuklemeMiktar := qSiparisTemp.FieldByName('YUKLEME_MIKTAR').AsFloat;
              end;

            if YuklemeMiktar = 0 then
              begin
                Screen.Cursor := crDefault;
                UniMainModule.saHata.Show('Y�kleme Miktar� girilmelidir.');
                qSiparis.EnableControls;
                Abort;
              end;

              begin
                AcikMiktar := (mSiparisSIP_KALAN.AsFloat - mSiparisACIK_YUKLEME_MIKTAR.AsFloat);
                AcikMiktar := AcikMiktar + ((AcikMiktar * xSiparisFazlaTeslimatOrani) / 100);

                if (mSiparisvYUKLEME_MIKTAR.Value > AcikMiktar) then
                  begin
                    UniMainModule.saHata.Show('Y�klenecek Miktar Kalan Miktardan b�y�kt�r.. - ��LEM DEVAM EDEMEZ.');
                    mSiparisvYUKLEME_MIKTAR.Value := 0;
                    mSiparis.Refresh;
                    Abort;
                  end;
              end;

          end;


          qSiparisTemp.Next;
        end;


      // Se�ilen sat�rlarda birden fazla cari ve Teslim Carinin kayd� var m�? Var ise Abort;
        q := TUniQuery.Create(nil);
        q.Connection := frmDM.conAsya;

        q.Close;
        q.SQL.Clear;
        q.SQL.Add(' SELECT (STHAR_ACIKLAMA + STHAR_CARIKOD) AS ''CARIKOD'' ');
//        q.SQL.Add(' FROM YUCEL2022.DBO.TBLSIPATRA WHERE INCKEYNO IN ' + Cumleinckey); //(''11697'',''11706'',''11700'',''11703'',''12135'') ');
        q.SQL.Add(' FROM ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSIPATRA WHERE INCKEYNO IN ' + Cumleinckey); //(''11697'',''11706'',''11700'',''11703'',''12135'') ');
        q.SQL.Add(' GROUP BY (STHAR_ACIKLAMA + STHAR_CARIKOD) ');
        q.Open;
        if q.RecordCount > 1 then
          begin
            qSiparis.EnableControls;
            UniMainModule.saHata.Show('Se�ilen sat�rlarda farkl� m��terilerin sipari�leri mevcuttur... - Y�KLEME TALEB� OLU�TURULAMAZ...');
            q.Close;
            FreeAndNil(q);
            Abort;
          end;

//

      qSiparisTemp.Next;
    end;

//-------------  kontrol rutini sonu  ---------------------------------------------------------------------------------------------------


  // Kay�tlar�n ger�ekleti�i b�l�md�r.

    YuklemeNo := YuklemeNoGetir;

    // Vade G�n� Sabit olarak ekrandaki all�n�yor...  // 25.08.20202
    if txtVadeGunu.Text = '' then
      begin
        VadeGun := 0;
      end else
      begin
        VadeGun := StrToInt(txtVadeGunu.Text);
      end;

    qSiparisTemp.First;
    while not qSiparisTemp.Eof do
      begin
        try
          if VarIsNull(qSiparisTemp.FieldByName('INCKEYNO').Value) = True then
            begin
              incKey := 0;
            end else
            begin
              incKey := qSiparisTemp.FieldByName('INCKEYNO').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('FIRMA_DOVTUT').Value) = True then
            begin
              TeslimMiktar := 0;
            end else
            begin
              TeslimMiktar := qSiparisTemp.FieldByName('FIRMA_DOVTUT').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('SIP_KALAN').Value) = True then
            begin
              SipKalan := 0;
            end else
            begin
              SipKalan := qSiparisTemp.FieldByName('SIP_KALAN').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('KAPALI_YUKLEME_MIKTAR').Value) = True then
            begin
              KapaliYukleme := 0;
            end else
            begin
              KapaliYukleme := qSiparisTemp.FieldByName('KAPALI_YUKLEME_MIKTAR').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('ACIK_YUKLEME_MIKTAR').Value) = True then
            begin
              AcikYukleme := 0;
            end else
            begin
              AcikYukleme := qSiparisTemp.FieldByName('ACIK_YUKLEME_MIKTAR').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('YUKLEME_MIKTAR').Value) = True then
            begin
              YuklemeMiktar := 0;
            end else
            begin
              YuklemeMiktar := qSiparisTemp.FieldByName('YUKLEME_MIKTAR').Value;
//              YuklemeMiktar := (SipKalan - AcikYukleme);
            end;

          if VarIsNull(qSiparisTemp.FieldByName('STOK_KODU').Value) = True then
            begin
              StokKodu := '';
            end else
            begin
              StokKodu := qSiparisTemp.FieldByName('STOK_KODU').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('STOK_ADI').Value) = True then
            begin
              StokAdi := 0;
            end else
            begin
              StokAdi := qSiparisTemp.FieldByName('STOK_ADI').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('FISNO').Value) = True then
            begin
              SiparisNo := 0;
            end else
            begin
              SiparisNo := qSiparisTemp.FieldByName('FISNO').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('SUBE_KODU').Value) = True then
            begin
              SiparisSube := 0;
            end else
            begin
              SiparisSube := qSiparisTemp.FieldByName('SUBE_KODU').Value;
            end;

          if VarIsNull(qSiparisTemp.FieldByName('DEPO_KODU').Value) = True then
            begin
              SiparisDepo := 0;
            end else
            begin
              SiparisDepo := qSiparisTemp.FieldByName('DEPO_KODU').Value;
            end;

          q.Close;
          q.SQL.Clear;
          q.SQL.Add('');
          q.SQL.Add(' INSERT INTO dbo.YUKLEME ');
          q.SQL.Add('(YUKLEMENO ');
          q.SQL.Add(',STOKKODU ');
          q.SQL.Add(',MIKTAR1 ');
          q.SQL.Add(',ADET1 ');
          q.SQL.Add(',MIKTAR2 ');
          q.SQL.Add(',ADET2 ');
          q.SQL.Add(',OLUSTURMATARIHI ');
          q.SQL.Add(',OLUSTURANKUL ');
          q.SQL.Add(',YUKLEMEDURUMU ');
          q.SQL.Add(',YUKLEMETARIHI ');
          q.SQL.Add(',YUKLEYENKUL ');
          q.SQL.Add(',DUZELTMETARIHI ');
          q.SQL.Add(',GONDERILDI ');
          q.SQL.Add(',GONDERILMETARIHI ');
          q.SQL.Add(',AKTIF ');
          q.SQL.Add(',SUBE_KODU ');
          q.SQL.Add(',DEPO_KODU ');
          q.SQL.Add(',DEPO_KONUM ');
          q.SQL.Add(',ISLEM_ACIKLAMA ');
          q.SQL.Add(',GENEL_ACIKLAMA ');
          q.SQL.Add(',SATIR_ADET ');
          q.SQL.Add(',ARACPLAKASI ');
          q.SQL.Add(',SIPARISNO ');
          q.SQL.Add(',IRSALIYENO ');
          q.SQL.Add(',YUKLEMEPLANLAMATARIHI ');
          q.SQL.Add(',SIPINCKEY ');
          q.SQL.Add(',SOFOR_ADI ');
          q.SQL.Add(',ALT_STOKKOD1 ');
          q.SQL.Add(',DATNO ');
          q.SQL.Add(',CARIKODU ');
          q.SQL.Add(',SIPARIS_DEPO ');
          q.SQL.Add(',DORSE_PLAKA ');
          q.SQL.Add(',SOFOR_TC ');
          q.SQL.Add(',ACIK_KAPALI ');
          q.SQL.Add(',IRSALIYE_FATURA ');
          q.SQL.Add(',VADEGUNU ');
          q.SQL.Add(',BOLUNEN_MIKTAR ');
          q.SQL.Add(',DOVIZ_KURU_SABIT ');
          q.SQL.Add(',DOVIZLI_BASIM ');
          q.SQL.Add(',TESLIM_SEKLI ');
          q.SQL.Add(',KAYNAK_PRG) ');
              q.SQL.Add('VALUES( ');
              q.SQL.Add(':vYUKLEMENO,');
              q.SQL.Add(':vSTOKKODU,');
//                  q.SQL.Add(':vSERINO,');
//                  q.SQL.Add(':vPALETNO,');
//                  q.SQL.Add(':vLOTNO,');
              q.SQL.Add(':vMIKTAR1,');
              q.SQL.Add(':vADET1,');
              q.SQL.Add(':vMIKTAR2,');
              q.SQL.Add(':vADET2,');
              q.SQL.Add(':vOLUSTURMATARIHI,');
              q.SQL.Add(':vOLUSTURANKUL,');
              q.SQL.Add(':vYUKLEMEDURUMU,');
              q.SQL.Add(':vYUKLEMETARIHI,');
              q.SQL.Add(':vYUKLEYENKUL,');
              q.SQL.Add(':vDUZELTMETARIHI,');
              q.SQL.Add(':vGONDERILDI,');
              q.SQL.Add(':vGONDERILMETARIHI,');
              q.SQL.Add(':vAKTIF,');
              q.SQL.Add(':vSUBE_KODU,');
              q.SQL.Add(':vDEPO_KODU,');
              q.SQL.Add(':vDEPO_KONUM,');
              q.SQL.Add(':vISLEM_ACIKLAMA,');
              q.SQL.Add(':vGENEL_ACIKLAMA,');
              q.SQL.Add(':vSATIR_ADET,');
              q.SQL.Add(':vARACPLAKASI,');
              q.SQL.Add(':vSIPARISNO,');
              q.SQL.Add(':vIRSALIYENO,');
              q.SQL.Add(':vYUKLEMEPLANLAMATARIHI,');
              q.SQL.Add(':vSIPINCKEY,');
              q.SQL.Add(':vSOFOR_ADI,');
              q.SQL.Add(':vALT_STOKKOD1,');
              q.SQL.Add(':vDATNO,');
              q.SQL.Add(':vCARIKODU,');
              q.SQL.Add(':vSIPARIS_DEPO,');
              q.SQL.Add(':vDORSE_PLAKA,');
              q.SQL.Add(':vSOFOR_TC,');
              q.SQL.Add(':vACIK_KAPALI,');
              q.SQL.Add(':vIRSALIYE_FATURA,');
              q.SQL.Add(':vVADEGUNU, ');
              q.SQL.Add(':vBOLUNEN_MIKTAR, ');
              q.SQL.Add(':vDOVIZ_KURU_SABIT, ');
              q.SQL.Add(':vDOVIZLI_BASIM, ');
              q.SQL.Add(':vTESLIM_SEKLI, ');
              q.SQL.Add(':vKAYNAK_PRG) ');
                  q.ParamByName('vYUKLEMENO').AsString := YuklemeNo;
                  q.ParamByName('vSTOKKODU').AsString := StokKodu;
//                      q.ParamByName('vSERINO').Value := '';
//                      q.ParamByName('vPALETNO').Value := '';
//                      q.ParamByName('vLOTNO').Value := '';
                  q.ParamByName('vMIKTAR1').AsFloat := YuklemeMiktar;
                  q.ParamByName('vADET1').AsInteger := 0;
                  q.ParamByName('vMIKTAR2').AsFloat := 0;
                  q.ParamByName('vADET2').AsInteger := 0;
                  q.ParamByName('vOLUSTURMATARIHI').AsDateTime := Now;
                  q.ParamByName('vOLUSTURANKUL').AsString := Tmp.xKullaniciAdi;
                  q.ParamByName('vYUKLEMEDURUMU').AsInteger := 0;
                  q.ParamByName('vYUKLEMETARIHI').AsDateTime := now;
                  q.ParamByName('vYUKLEYENKUL').AsString := '';
                  q.ParamByName('vDUZELTMETARIHI').AsString := '1899-12-30';
                  q.ParamByName('vGONDERILDI').AsInteger := 0;
                  q.ParamByName('vGONDERILMETARIHI').Value := '1899-12-30';
                  q.ParamByName('vAKTIF').AsInteger := 0;
                  q.ParamByName('vSUBE_KODU').AsInteger := SiparisSube;
                  q.ParamByName('vDEPO_KODU').AsInteger := 0;
                  q.ParamByName('vDEPO_KONUM').AsString := '';
                  q.ParamByName('vISLEM_ACIKLAMA').AsString := '';
                  q.ParamByName('vGENEL_ACIKLAMA').AsString := '';
                  q.ParamByName('vSATIR_ADET').AsInteger := 0;
                  q.ParamByName('vARACPLAKASI').AsString := '';
                  q.ParamByName('vSIPARISNO').AsString := '';
                  q.ParamByName('vIRSALIYENO').AsString := '';
                  q.ParamByName('vYUKLEMEPLANLAMATARIHI').AsString := '1899-12-30';
                  q.ParamByName('vSIPINCKEY').Value := inckey;
                  q.ParamByName('vSOFOR_ADI').AsString := '';
                  q.ParamByName('vALT_STOKKOD1').AsString := '';
                  q.ParamByName('vDATNO').AsString := '';
                  q.ParamByName('vCARIKODU').AsString := '';
                  q.ParamByName('vSIPARIS_DEPO').AsInteger := SiparisDepo;
                  q.ParamByName('vDORSE_PLAKA').AsString := '';
                  q.ParamByName('vSOFOR_TC').AsString := '';

                  // A��k / Kapal� Olma Durumu
                  if rgOdeme.ItemIndex = 0 then q.ParamByName('vACIK_KAPALI').AsInteger := 2;
                  if rgOdeme.ItemIndex = 1 then q.ParamByName('vACIK_KAPALI').AsInteger := 1;

                  // �rsaliye / Fatura olma durumu
//                      q.ParamByName('vIRSALIYE_FATURA').AsInteger := -1;
                  if rgirsFat.ItemIndex = 0 then
                    q.ParamByName('vIRSALIYE_FATURA').AsInteger := 0 // �rsaliye
                    else
                    q.ParamByName('vIRSALIYE_FATURA').AsInteger := 1;

                  q.ParamByName('vVADEGUNU').AsInteger := VadeGun;
                  q.ParamByName('vBOLUNEN_MIKTAR').AsFloat := YuklemeMiktar;

                 if rgDoviz.ItemIndex = 0 then
                    q.ParamByName('vDOVIZ_KURU_SABIT').AsInteger := 1 // EVET demektir. Sabit olarak uygulanacak. Kur hesaplamas� yap�lmayacak alanlar flu olacak.
                    else
                    q.ParamByName('vDOVIZ_KURU_SABIT').AsInteger := 0;

                 if chkDovizliBasim.Checked = True then
                    q.ParamByName('vDOVIZLI_BASIM').AsString := 'E'
                    else
                    q.ParamByName('vDOVIZLI_BASIM').AsString := 'H';

                 if rgTeslimSekli.ItemIndex = -1 then
                  begin
                    UniMainModule.saHata.Show('Teslim �ekli se�ilmemi�. ��lem devam edemez...');
                    Abort;
                    q.ParamByName('vTESLIM_SEKLI').AsInteger := -1;
                  end else
                  begin
                    q.ParamByName('vTESLIM_SEKLI').AsInteger := rgTeslimSekli.ItemIndex;
                  end;

                  q.ParamByName('vKAYNAK_PRG').AsString := 'T';

          q.Execute;
        except
          On E:Exception do
            begin
              q.Close;
              FreeAndNil(q);
              Abort;
            end;

        end;

        qSiparisTemp.next;
      end;


      try
        q.Close;
        q.SQL.Clear;
        q.SQL.Add(' INSERT INTO dbo.FISBASLIK_EK ');
        q.SQL.Add(' (FATIRSNO,ACIK1,ACIK2,ACIK3,ACIK4,ACIK5,ACIK6,ACIK7,ACIK8,ACIK9,ACIK10,ACIK11,ACIK12,ACIK13,ACIK14,ACIK15,ACIK16,TIP,CARIKOD,SUBEKODU,YUKLEMENO) ');
        q.SQL.Add(' SELECT FATIRSNO,ACIK1,ACIK2,ACIK3,ACIK4,ACIK5,ACIK6,ACIK7,ACIK8,ACIK9,ACIK10,ACIK11,ACIK12,ACIK13,ACIK14,ACIK15,ACIK16,FKOD,CKOD,SUBE_KODU, :Yuk ');
        q.SQL.Add(' FROM ' + Tmp.xNetsisSirketKodu + '.DBO.TBLFATUEK ');
        q.SQL.Add(' WHERE FKOD = ''6'' AND FATIRSNO IN( ');
        q.SQL.Add(' SELECT FISNO FROM ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSIPATRA WHERE FISNO = FATIRSNO AND INCKEYNO IN( ');
        q.SQL.Add(' select TOP 1 MIN(SIPINCKEY) from YUKLEME WHERE YUKLEMENO =:Yuk )) ');  // Y�klemedeki ilk inckey in sipari� ba�l�k bilgileri al�n�yor.
        q.ParamByName('Yuk').AsString := YuklemeNo;
        q.ExecSQL;
      except
          On E:Exception do
            begin
              q.Close;
              FreeAndNil(q);
              Abort;
            end;
      end;

    qSiparisTemp.Close;
    rgirsFat.ItemIndex := -1;
    rgOdeme.ItemIndex := 1; // 2024-08-12 de son yap�lan tleplerde de�i�tirildi. Ali.
    rgDoviz.ItemIndex := -1;

    btnListele.Click;

    UniMainModule.saKaydet.Show('��lem Tamam ' + YuklemeNo);

    rgirsFat.Enabled := True;
    rgirsFat.ItemIndex := -1;

    rgOdeme.Enabled := False;    // 2024-08-12 de son yap�lan tleplerde de�i�tirildi. Ali.
    rgOdeme.ItemIndex := 1;     // 2024-08-12 de son yap�lan tleplerde de�i�tirildi. Ali.

    rgDoviz.Enabled := True;
    rgDoviz.ItemIndex := -1;

    chkDovizliBasim.Checked := False;

    rgTeslimSekli.ItemIndex := -1;


end;

procedure TfrmYuklemeTalebi2.saSorConfirm(Sender: TObject);
begin
//  xUpdateTablo('DELETE FROM SIPARIS_DETAY WHERE FISNO =''' + edFisNo.Text + '''');
//  xUpdateTablo('DELETE FROM SIPARIS_BASLIK WHERE FISNO =''' + edFisNo.Text + '''');
//  UniMainModule.saKaydet.Text:='S�L';
//  UniMainModule.saKaydet.Show('Silme ��lemi tamamland�.');
//  MainForm.NavPage.ActivePage.Close;

end;

procedure TfrmYuklemeTalebi2.SiparisFazlaTeslimatOran;
var
  q: TUniQuery;
begin
  q := TUniQuery.Create(self);
  q.Connection := frmDM.conNetsis;
  q.Close;
  q.SQL.Clear;
  q.SQL.Add('SELECT FAZTESORAN  FROM TBLSFATUPRM');
  q.Open;
  xSiparisFazlaTeslimatOrani := q.FieldByName('FAZTESORAN').AsFloat;
  q.Close;
  FreeAndNil(q);
end;

procedure TfrmYuklemeTalebi2.UniButton2Click(Sender: TObject);
begin
    MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmYuklemeTalebi2.UniFormShow(Sender: TObject);
begin
  UniDateTimePicker1.DateTime:=StrToDate('01.01.2023');
  UniDateTimePicker2.DateTime:=now;
end;

procedure TfrmYuklemeTalebi2.btnSatirSilClick(Sender: TObject);
var
  q:TUniQuery;
begin
  // qSiparisTemp.Delete;
  if tmpinckey.Text = '' then
    begin
      // se�im yok  - hata ver..
    end else
    begin
      try

        q := TUniQuery.Create(nil);
        q.Connection := frmDM.conAsya;
        q.Close;
        q.SQL.Clear;
        q.SQL.Add('DELETE FROM SIPARIS_TEMP WHERE INCKEYNO =:inc ');
        q.ParamByName('inc').Value := tmpinckey.Text;
        q.ExecSQL;

        qSiparisTemp.Refresh;

        q.Close;
        FreeAndNil(q);

        ShowMessage('Sat�r Silme Ba�ar�l�');

      except
        On E:Exception do
          begin
            q.Close;
            FreeAndNil(q);
            ShowMessage('Hata olu�tu Silme yap�lamad�. ' + E.Message);
          end;
      end;

    end;

end;

procedure TfrmYuklemeTalebi2.btnYuklemeEkleClick(Sender: TObject);
var
  Sipinckey: Integer;
  Kul : String;
  YuklemeMiktar : Real;
begin
  UniMemo1.Lines.Clear;
  UniMemo1.Lines.Add('Temizlendi.');
  UniMemo1.Lines.Add('Kontrol 1');

  if qSiparis.RecordCount = 0 then
    begin
      ShowMessage('�nce listeleme yap�n�z...');
      Abort;
    end;

  if mSiparis.IsEmpty then
    begin
      ShowMessage('�nce sat�r se�iniz...');
      Abort;
    end;

  Kul := Tmp.xKullaniciAdi;

  UniMemo1.Lines.Add('Kontrol 2');

  // AYNI CARI KONTROLU
  qSiparisTemp.Close;
  qSiparisTemp.SQL.Clear;
  qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul ');
    qSiparisTemp.ParamByName('Kul').AsString := Tmp.xKullaniciAdi;
  qSiparisTemp.Open;

  qSiparisTemp.First;
  while not qSiparisTemp.Eof do
    begin
      if qSiparisTemp.FieldByName('STHAR_ACIKLAMA').AsString <> mSiparis.FieldByName('STHAR_ACIKLAMA').AsString then
        begin
          ShowMessage('Farkl� Cari Hesap');
          Abort;
        end;
      qSiparisTemp.Next;
    end;

  UniMemo1.Lines.Add('Kontrol 3');

  // AYNI INCKEYNO KONTROLU
  qSiparisTemp.Close;
  qSiparisTemp.SQL.Clear;
  qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul AND INCKEYNO =:inc ');
    qSiparisTemp.ParamByName('Kul').AsString := Tmp.xKullaniciAdi;
    qSiparisTemp.ParamByName('inc').AsString := mSiparis.FieldByName('INCKEYNO').Value;
  qSiparisTemp.Open;
  if qSiparisTemp.RecordCount = 1 then
    begin
      ShowMessage('Bu sat�r eklenmi�.');

      qSiparisTemp.Close;
      qSiparisTemp.SQL.Clear;
      qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul');
        qSiparisTemp.ParamByName('Kul').AsString :=  Tmp.xKullaniciAdi;
      qSiparisTemp.Open;

      Abort;
    end;


  UniMemo1.Lines.Add('Kontrol 4');

  qSiparisTemp.Close;
  qSiparisTemp.SQL.Clear;
  qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul');
    qSiparisTemp.ParamByName('Kul').AsString :=  Tmp.xKullaniciAdi;
  qSiparisTemp.Open;


  mSiparis.DisableControls;
  try
    try
      UniMemo1.Lines.Add('Kontrol 5');

      // Griddeki aktif mSiparis satiri kullanilir.
      // Eski kod: SelectedRows[I] — I atanmadigi icin Access Violation.

      qSiparisTemp.Append;
      qSiparisTemp.CopyFields(mSiparis);
      qSiparisTemp.Post;

      qSiparisTemp.DisableControls;
      qSiparisTemp.Close;
      qSiparisTemp.SQL.Clear;
      qSiparisTemp.SQL.Add('SELECT TOP 1 * FROM SIPARIS_TEMP ORDER BY TARIHSAAT DESC');
      qSiparisTemp.Open;
      Sipinckey := qSiparisTemp.FieldByName('INCKEYNO').Value;
      YuklemeMiktar := qSiparisTemp.FieldByName('SIP_KALAN').Value - qSiparisTemp.FieldByName('ACIK_YUKLEME_MIKTAR').Value;

      UniMemo1.Lines.Add('Kontrol 6');

      qSiparisTemp.Close;
      qSiparisTemp.SQL.Clear;
      qSiparisTemp.SQL.Add('UPDATE SIPARIS_TEMP SET KULLANICI =:Kul, YUKLEME_MIKTAR =:Yuk WHERE INCKEYNO =:inc');
      qSiparisTemp.ParamByName('Kul').AsString := Kul;
      qSiparisTemp.ParamByName('inc').Value := Sipinckey;
      qSiparisTemp.ParamByName('yUK').Value := YuklemeMiktar;
      qSiparisTemp.ExecSQL;
      qSiparisTemp.EnableControls;

    except
      On E:Exception do
        begin
          ShowMessage('Hata Olu�tu' + #13 + E.Message);
          Abort;
        end;
    end;
  finally
    mSiparis.EnableControls;
  end;

  UniMemo1.Lines.Add('Kontrol 7');

  UniDBGrid1.RefreshCurrentRow(True);

  UniMemo1.Lines.Add('Kontrol 8');

  qSiparisTemp.Close;
  qSiparisTemp.SQL.Clear;
  qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul');
    qSiparisTemp.ParamByName('Kul').AsString :=  Tmp.xKullaniciAdi;
  qSiparisTemp.Open;

  UniMemo1.Lines.Add('Kontrol 9');

  UniDBGrid2.Refresh;


end;

procedure TfrmYuklemeTalebi2.btnListeleClick(Sender: TObject);
Var
CariAdi :String;
SL: TStringList;
i:integer;

begin

  chkDovizliBasim.Checked := False;

  qSiparis.Close;
  qSiparis.SQL.Clear;
  SQL:='SELECT '
  +' FISNO '
  +' ,S.STHAR_TARIH '
  +' ,S.STOK_KODU, ST.STOK_ADI '
  +' ,S.STHAR_GCMIK '
  +' ,S.STHAR_GCMIK2 '
  +' ,S.STHAR_GCMIK AS MIKTAR1 '
  +' ,ST.OLCU_BR1 '
  +' ,S.STHAR_GCMIK * (ST.PAY_1/ST.PAYDA_1) AS MIKTAR2 '
  +' ,ST.OLCU_BR2 '
  +' ,S.STHAR_GCMIK * (ST.PAY2/ST.PAYDA2) AS MIKTAR3 '
  +' ,ST.OLCU_BR3 '
  +' ,T.ACIKLAMA1 AS DETAY1 '
  +' ,T.ACIKLAMA2 AS DETAY2 '
  +' ,T.ACIKLAMA3 AS DETAY3 '
  +' ,T.ACIKLAMA4 AS DETAY4 '
  +' ,T.ACIKLAMA5 AS DETAY5 '
  +' ,T.ACIKLAMA6 AS DETAY6 '
  +' ,T.ACIKLAMA7 AS DETAY7 '
  +' ,T.ACIKLAMA8 AS DETAY8 '
  +' ,T.ACIKLAMA9 AS DETAY9 '
  +' ,T.ACIKLAMA10 AS DETAY10 '
  +' ,S.CEVRIM '
  +' ,S.STHAR_GCKOD '
  +' ,ISNULL(S.STHAR_NF,0) AS STHAR_NF '
  +' ,ISNULL(S.STHAR_BF,0) AS STHAR_BF '
  +' ,ISNULL(S.STHAR_IAF,0) AS STHAR_IAF '
  +' ,S.STHAR_KDV '
  +' ,S.DEPO_KODU '
  +' ,S.STHAR_ACIKLAMA, C.CARI_ISIM '
  +' ,S.STHAR_SATISK '
  +' ,S.STHAR_MALFISK '
  +' ,S.STHAR_FTIRSIP '
  +' ,S.STHAR_SATISK2 '
  +' ,S.LISTE_FIAT '
  +' ,S.STHAR_HTUR '
  +' ,S.STHAR_DOVTIP '
  +' ,S.STHAR_DOVFIAT '
  +' ,S.STHAR_ODEGUN '
  +' ,S.STRA_SATISK3 '
  +' ,S.STRA_SATISK4 '
  +' ,S.STRA_SATISK5 '
  +' ,S.STRA_SATISK6 '
  +' ,S.STHAR_BGTIP '
  +' ,S.STHAR_KOD1 '
  +' ,S.STHAR_KOD2 '
  +' ,S.STHAR_SIPNUM '
  +' ,S.STHAR_CARIKOD '
  +' ,S.STHAR_SIP_TURU '
  +' ,S.PLASIYER_KODU '
  +' ,S.EKALAN_NEDEN '
  +' ,S.EKALAN '
  +' ,S.EKALAN1 '
  +' ,S.REDMIK '
  +' ,S.REDNEDEN '
  +' ,S.SIRA '
  +' ,S.STRA_SIPKONT '
  +' ,S.AMBAR_KABULNO '
  +' ,S.FIRMA_DOVTIP '
  +' ,S.FIRMA_DOVMAL '
  +' ,S.UPDATE_KODU '
  +' ,S.IRSALIYE_NO '
  +' ,S.IRSALIYE_TARIH '
  +' ,S.KOSULKODU '
  +' ,S.STHAR_TESTAR '
  +' ,S.OLCUBR '
  +' ,S.INCKEYNO '
  +' ,S.VADE_TARIHI '
  +' ,S.LISTE_NO '
  +' ,S.BAGLANTI_NO '
  +' ,S.SUBE_KODU '
  +' ,S.PROJE_KODU '
  +' ,S.FIYATTARIHI '
  +' ,S.KOSULTARIHI '
  +' ,S.STRA_IRSKONT '
  +' ,ST.GRUP_KODU '
  +' ,ST.KOD_1 '
  +' ,ST.KOD_2 '
  +' ,ST.KOD_3 '
  +' ,ST.KOD_4 '
  +' ,ST.KOD_5 '
  +' ,YEAR(STHAR_TARIH) AS TARIH_YIL '
  +' ,MONTH(STHAR_TARIH) AS TARIH_AY '
  +' ,DAY(STHAR_TARIH) AS TARIH_GUN '
  +' ,YEAR(STHAR_TESTAR) AS TESLIMTARIH_YIL '
  +' ,MONTH(STHAR_TESTAR) AS TESLIMTARIH_AY '
  +' ,DAY(STHAR_TESTAR) AS TESLIMTARIH_GUN '
  +' ,M.KOD1 AS BASLIK_KOD1, M.KOD2 AS BASLIK_KOD2, M.ODEKOD, M.SIPARIS_TEST AS BASLIKTESLIM_TARIHI, M.KOSULKODU AS BASLIK_KOSULKODU, M.FIYATTARIHI AS BASLIK_FIYATTARIHI '
  +' ,M.GEN_ISK1T, M.GEN_ISK2T, M.GEN_ISK3T, M.GEN_ISK1O, M.GEN_ISK2O, M.GEN_ISK3O, BRUTTUTAR, M.KDV_DAHIL_BRUT_TOP, M.GENELTOPLAM, M.TOPLAM_MIK '
  +' ,S.FIRMA_DOVTUT, (S.STHAR_GCMIK - S.FIRMA_DOVTUT) AS ''SIP_KALAN'' '
  +' ,0 AS ''KAPALI_YUKLEME_MIKTAR'' '
  +' , Y.MIKTAR AS ''ACIK_YUKLEME_MIKTAR'' '
  +' , M.ODEMEGUNU '
  +' FROM ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSIPATRA S  WITH(NOLOCK,NOWAIT) '
  +' LEFT OUTER JOIN ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSSATIRAC T WITH(NOLOCK,NOWAIT) ON (T.INCKEYNO = S.INCKEYNO) AND (T.SIRANO = S.SIRA) AND (BGTIP = S.STHAR_FTIRSIP) '
  +' LEFT OUTER JOIN ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSTSABIT ST WITH(NOLOCK,NOWAIT) ON (ST.STOK_KODU = S.STOK_KODU) '
  +' LEFT OUTER JOIN ' + Tmp.xNetsisSirketKodu + '.DBO.TBLCASABIT C WITH(NOLOCK,NOWAIT) ON (C.CARI_KOD = S.STHAR_ACIKLAMA) '
  +' LEFT OUTER JOIN ' + Tmp.xNetsisSirketKodu + '.DBO.TBLSIPAMAS M WITH(NOLOCK,NOWAIT) ON (M.SUBE_KODU = S.SUBE_KODU) AND (M.FATIRS_NO = S.FISNO) '
  +' LEFT OUTER JOIN ASYA_ENTEGRE.DBO.HV_INCKEY_MIKTAR Y WITH(NOLOCK) ON (Y.SIPINCKEY = S.INCKEYNO) '
  +' WHERE (S.STHAR_FTIRSIP = ''6'') AND (S.STHAR_HTUR <> ''K'') AND (S.SUBE_KODU =:Sub) AND (S.DEPO_KODU =:Dep)'
  +' AND (S.STHAR_TARIH BETWEEN :t1 AND :t2)';

  SL := TStringList.Create;
  SL.Delimiter := ' ';//Bo�luk
  SL.DelimitedText := edCariKod.Text;

   if edCariKod.Text <> '' then begin
        for i:=0 to SL.Count-1 do begin
          CariAdi:=SL.Strings[i];
          SQL:= SQL+' and ((S.STHAR_ACIKLAMA like''%'+CariAdi+'%'') or (' + Genel.xTrkExpr(qSiparis.Connection, 'C.CARI_ISIM') + ' like''%'+CariAdi+'%'') or (S.FISNO like''%'+CariAdi+'%'')) ';
        end;

        //   SQL :=SQL+' WHERE DBO.TRK(CARI_ISIM) LIKE ''%' + edCariKod.Text + '%'' ';

   end;

//  if not chkSipKalan.Checked = True then
//    begin
//      SQL:= SQL+' AND ((S.STHAR_GCMIK - S.FIRMA_DOVTUT) > 0) ';
//    end;

  qSiparis.SQL.Text:=SQL;
  qSiparis.ParamByName('t1').Value:=UniDateTimePicker1.DateTime;
  qSiparis.ParamByName('t2').Value:=UniDateTimePicker2.DateTime;
  qSiparis.ParamByName('Sub').AsInteger := Tmp.xSubeKodu;
  qSiparis.ParamByName('Dep').AsInteger := Tmp.xKullaniciDepo;
  qSiparis.SQL.Add('ORDER BY S.FISNO, S.INCKEYNO ASC');

  qSiparis.Open;
  SL.Free;

  mSiparis.Close;
  mSiparis.Open;
  mSiparis.DisableControls;
  mSiparis.LoadFromDataSet(qSiparis);
  mSiparis.EnableControls;

  rgirsFat.Enabled := True;
  rgirsFat.ItemIndex := -1;

  rgOdeme.Enabled := False; // 2024-08-12 de son yap�lan tleplerde de�i�tirildi. Ali.
  rgOdeme.ItemIndex := 1;  // 2024-08-12 de son yap�lan tleplerde de�i�tirildi. Ali.

  rgDoviz.Enabled := True;
  rgDoviz.ItemIndex := -1;

  qSiparisTemp.Close;
  qSiparisTemp.SQL.Clear;
  qSiparisTemp.SQL.Add('SELECT * FROM SIPARIS_TEMP WHERE KULLANICI =:Kul');
    qSiparisTemp.ParamByName('Kul').AsString :=  Tmp.xKullaniciAdi;
  qSiparisTemp.Open;
  if  qSiparisTemp.RecordCount > 0 then
    begin
      qSiparisTemp.Close;
      qSiparisTemp.SQL.Clear;
      qSiparisTemp.SQL.Add('DELETE FROM SIPARIS_TEMP WHERE KULLANICI =:Kul');
        qSiparisTemp.ParamByName('Kul').AsString :=  Tmp.xKullaniciAdi;
      qSiparisTemp.ExecSQL;
    end;



end;


end.
