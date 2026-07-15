unit StokListesiU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniScreenMask, uniGUIBaseClasses, uniSweetAlert,
  Data.DB, uniGridExporters, uniBasicGrid, Vcl.Menus, uniMainMenu, DBAccess,
  Uni, MemDS, uniDBGrid, uniComboBox, uniMultiItem, uniDBComboBox,
  uniDBLookupComboBox, uniEdit, uniDateTimePicker, uniPanel, uniButton,
  uniBitBtn, uniMenuButton, uniMemo, unimMemo;

type
  TfrmStokListesi = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    UniPanel2: TUniPanel;
    UniMenuButton1: TUniMenuButton;
    UniButton2: TUniButton;
    UniPanel6: TUniPanel;
    btnKaydet: TUniButton;
    btnSil: TUniButton;
    UniPanel1: TUniPanel;
    UniSimplePanel3: TUniSimplePanel;
    UniDateTimePicker1: TUniDateTimePicker;
    UniDateTimePicker2: TUniDateTimePicker;
    edCariKod: TUniEdit;
    cbFaturaDurum: TUniComboBox;
    btnListele: TUniButton;
    UniSimplePanel2: TUniSimplePanel;
    UniDBGrid1: TUniDBGrid;
    qFisTip: TUniQuery;
    dsFisTip: TUniDataSource;
    popYazdir: TUniPopupMenu;
    btnHtml: TUniMenuItem;
    btnXls: TUniMenuItem;
    btnCsv: TUniMenuItem;
    UniGridHTMLExporter1: TUniGridHTMLExporter;
    UniGridExcelExporter1: TUniGridExcelExporter;
    UniGridCSVExporter1: TUniGridCSVExporter;
    saKaydet: TUniSweetAlert;
    UniScreenMask1: TUniScreenMask;
    saMesaj: TUniSweetAlert;
    UniButton1: TUniButton;
    qStokListesi: TUniQuery;
    dStokListesi: TUniDataSource;
    procedure btnListeleClick(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure UniButton1Click(Sender: TObject);
    procedure UniButton2Click(Sender: TObject);
  private
    { Private declarations }
    SQL : string;
  public
    { Public declarations }
  end;

function frmStokListesi: TfrmStokListesi;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, SiparisU, Genel, Main, TmpU;

function frmStokListesi: TfrmStokListesi;
begin
  Result := TfrmStokListesi(UniMainModule.GetFormInstance(TfrmStokListesi));
end;

procedure TfrmStokListesi.btnListeleClick(Sender: TObject);
Var
CariAdi :String;
SL: TStringList;
i:integer;

begin

  qStokListesi.Close;
  qStokListesi.SQL.Clear;

  SQL:= ' SELECT '
      +' S.STOK_KODU '
      +' ,S.STOK_ADI '
//      +' --,ISNULL(SH.DEPO_KODU,'''') AS DEPO_KODU '
//      +' --,SH.DEPO_KODU '
      +' ,ISNULL(SUM(CASE WHEN SH.DEPO_KODU=3 THEN (CASE WHEN STHAR_GCKOD=''G'' THEN STHAR_GCMIK ELSE -STHAR_GCMIK END) ELSE 0 END), 0) DEPO_3 '
      +' ,ISNULL(SUM(CASE WHEN SH.DEPO_KODU=100 THEN (CASE WHEN STHAR_GCKOD=''G'' THEN STHAR_GCMIK ELSE -STHAR_GCMIK END) ELSE 0 END), 0) DEPO_100 '
      +' ,ISNULL(SUM(CASE WHEN SH.DEPO_KODU=200 THEN (CASE WHEN STHAR_GCKOD=''G'' THEN STHAR_GCMIK ELSE -STHAR_GCMIK END) ELSE 0 END), 0) DEPO_200 '
      +' ,S.OLCU_BR1 '
      +' ,S.KDV_ORANI '
      +' ,ISNULL(SF.FIYATDOVIZTIPI,'''') FIYATDOVIZTIPI '
      +' ,ISNULL(SF.FIYAT1,''0'') FIYAT1 '
      +' ,ISNULL(SF.FIYAT2,''0'') FIYAT2 '
      +' ,ISNULL(SF.FIYAT3,''0'') FIYAT3 '
      +' ,ISNULL(SF.FIYAT4,''0'') FIYAT3 '
      +' ,S.DOV_SATIS_FIAT STOK_DOVIZFIYAT '
      +' ,S.SAT_DOV_TIP '
      +' ,S.URETICI_KODU '
      +' ,S.GRUP_KODU '
      +' ,ISNULL(S.KOD_1,'''') KOD_1 '
      +' ,ISNULL(S.KOD_2,'''') KOD_2 '
      +' ,ISNULL(S.KOD_3,'''') KOD_3 '
      +' ,ISNULL(S.KOD_4,'''') KOD_4 '
      +' ,ISNULL(S.KOD_5,'''') KOD_5 '
      +' FROM '
      +' TBLSTSABIT S WITH(NOLOCK) '
      +' LEFT JOIN TBLSTHAR SH WITH(NOLOCK) ON SH.STOK_KODU=S.STOK_KODU '
      +' OUTER APPLY (SELECT TOP 1 * FROM TBLSTOKFIAT SF WITH(NOLOCK) WHERE SF.STOKKODU=S.STOK_KODU AND SF.FIYATGRUBU=''GENEL''  AND BASTAR <= GETDATE() AND A_S = ''S'' ORDER BY INCKEYNO DESC) AS SF '
      +' WHERE (1=1) ';


//  SQL:=' SELECT S.SUBE_KODU,S.ISLETME_KODU,S.STOK_KODU,S.URETICI_KODU,S.STOK_ADI,S.GRUP_KODU,S.KOD_1,S.KOD_2,S.KOD_3,S.KOD_4,S.KOD_5,S.SATICI_KODU,S.OLCU_BR1,S.OLCU_BR2,S.PAY_1 '
//        +' ,S.PAYDA_1,S.OLCU_BR3,S.PAY2,S.PAYDA2,S.FIAT_BIRIMI,S.AZAMI_STOK,S.ASGARI_STOK,S.TEMIN_SURESI,S.KUL_MIK,S.RISK_SURESI,S.ZAMAN_BIRIMI,S.SATIS_FIAT1,S.SATIS_FIAT2,S.SATIS_FIAT3 '
//        +' ,S.SATIS_FIAT4,S.SAT_DOV_TIP,S.DOV_ALIS_FIAT,S.DOV_MAL_FIAT,S.DOV_SATIS_FIAT,S.MUH_DETAYKODU,S.BIRIM_AGIRLIK,S.NAKLIYET_TUT,S.KDV_ORANI,S.ALIS_DOV_TIP,S.DEPO_KODU,S.DOV_TUR '
//        +' ,S.URET_OLCU_BR,S.BILESENMI,S.MAMULMU,S.FORMUL_TOPLAMI,S.UPDATE_KODU,S.MAX_ISKONTO,S.ECZACI_KARI,S.MIKTAR,S.MAL_FAZLASI,S.KDV_TENZIL_ORAN,S.KILIT,S.ONCEKI_KOD,S.SONRAKI_KOD,S.BARKOD1 '
//        +' ,S.BARKOD2,S.BARKOD3,S.ALIS_KDV_KODU,S.ALIS_FIAT1,S.ALIS_FIAT2,S.ALIS_FIAT3,S.ALIS_FIAT4,S.LOT_SIZE,S.MIN_SIP_MIKTAR,S.SABIT_SIP_ARALIK,S.SIP_POLITIKASI,S.OZELLIK_KODU1,S.OZELLIK_KODU2 '
//        +' ,S.OZELLIK_KODU3,S.OZELLIK_KODU4,S.OZELLIK_KODU5,S.OPSIYON_KODU1,S.OPSIYON_KODU2,S.OPSIYON_KODU3,S.OPSIYON_KODU4,S.OPSIYON_KODU5,S.BILESEN_OP_KODU,S.SIP_VER_MAL,S.ELDE_BUL_MAL '
//        +' ,S.YIL_TAH_KUL_MIK,S.EKON_SIP_MIKTAR,S.ESKI_RECETE,S.OTOMATIK_URETIM,S.ALFKOD,S.SAFKOD,S.KODTURU,S.S_YEDEK1,S.S_YEDEK2,S.F_YEDEK3,S.F_YEDEK4,S.C_YEDEK5,S.C_YEDEK6,S.B_YEDEK7 '
//        +' ,S.I_YEDEK8,S.L_YEDEK9,S.D_YEDEK10,S.GIRIS_SERI,S.CIKIS_SERI,S.SERI_BAK,S.SERI_MIK,S.SERI_GIR_OT,S.SERI_CIK_OT,S.SERI_BASLANGIC,S.FIYATKODU,S.FIYATSIRASI,S.PLANLANACAK,S.LOT_SIZECUSTOMER '
//        +' ,S.MIN_SIP_MIKTARCUSTOMER,S.GUMRUKTARIFEKODU,S.ABCKODU,S.PERFORMANSKODU,S.SATICISIPKILIT,S.MUSTERISIPKILIT,S.SATINALMAKILIT,S.SATISKILIT,S.EN,S.BOY,S.GENISLIK,S.SIPLIMITVAR '
//        +' ,S.SONSTOKKODU,S.ONAYTIPI,S.ONAYNUM,S.FIKTIF_MAM,S.YAPILANDIR,S.SBOMVARMI,S.BAGLISTOKKOD,S.YAPKOD,S.ALISTALTEKKILIT,S.SATISTALTEKKILIT,S.S_YEDEK3,S.STOKMEVZUAT,S.OTVTEVKIFAT,S.SERIBARKOD '
//        +' ,ISNULL((SELECT MIKTAR1_BAKIYE FROM HV_STOK_DEPO_BAKIYE P WITH(NOLOCK) WHERE (P.SUBE_KODU = '''+ IntToStr(Tmp.xSubeKodu) +''') AND (P.STOK_KODU = S.STOK_KODU) AND (DEPO_KODU = 3)),0) AS DEPO_3 '
//        +' ,ISNULL((SELECT MIKTAR1_BAKIYE FROM HV_STOK_DEPO_BAKIYE P WITH(NOLOCK) WHERE (P.SUBE_KODU = '''+ IntToStr(Tmp.xSubeKodu) +''') AND (P.STOK_KODU = S.STOK_KODU) AND (DEPO_KODU = 100)),0) AS DEPO_100 '
//        +' ,ISNULL((SELECT MIKTAR1_BAKIYE FROM HV_STOK_DEPO_BAKIYE P WITH(NOLOCK) WHERE (P.SUBE_KODU = '''+ IntToStr(Tmp.xSubeKodu) +''') AND (P.STOK_KODU = S.STOK_KODU) AND (DEPO_KODU = 200)),0) AS DEPO_200 '
//        +' FROM TBLSTSABIT S where S.STOK_KODU = S.STOK_KODU ';
  SL := TStringList.Create;
  SL.Delimiter := ' ';//Bo�luk
  SL.DelimitedText := edCariKod.Text;

//  SQL:= SQL+' and ((S.SUBE_KODU = '''+ IntToStr(xSubeKodu) +''')) ';

      if edCariKod.Text <> '' then begin
        for i:=0 to SL.Count-1 do begin
          CariAdi:=SL.Strings[i];
          SQL:= SQL+' and ((S.STOK_KODU like''%'+CariAdi+'%'') OR (' + Genel.xTrkExpr(qStokListesi.Connection, 'S.STOK_ADI') + ' like''%'+CariAdi+'%'')) ';
        end;
      end;


      SQL:= SQL+' GROUP BY '
      +' S.STOK_KODU '
      +' ,S.STOK_ADI '
      +' ,SF.FIYATDOVIZTIPI '
      +' ,SF.FIYAT1 '
      +' ,SF.FIYAT2 '
      +' ,SF.FIYAT3 '
      +' ,SF.FIYAT4 '
      +' ,S.OLCU_BR1 '
      +' ,S.KDV_ORANI '
      +' ,S.URETICI_KODU '
      +' ,S.GRUP_KODU '
      +' ,S.DOV_SATIS_FIAT '
      +' ,S.SAT_DOV_TIP '
      +' ,S.KOD_1 '
      +' ,S.KOD_2 '
      +' ,S.KOD_3 '
      +' ,S.KOD_4 '
      +' ,S.KOD_5 '
      +' ORDER BY S.STOK_KODU ';


//   if cbFaturaDurum.ItemIndex = 1 then
//    SQL:= SQL+' and (NetsisSiparisNo Is Not Null OR NetsisSiparisNo <> '' '') ';
//   if cbFaturaDurum.ItemIndex = 2 then
//    SQL:= SQL+' and (NetsisSiparisNo Is Null OR NetsisSiparisNo = '' '') ';


  qStokListesi.SQL.Text:=SQL;
  qStokListesi.Open;
  SL.Free;

end;

procedure TfrmStokListesi.UniButton1Click(Sender: TObject);
begin
//  if qSiparisListesi.FieldByName('NetsisSiparisNo').AsString <> '' then
//    begin
//      UniMainModule.saHata.Show('Netsis e g�nderilen sipari� g�nellenemez.');
//      Abort;
//    end;
//
//  xFormShow(TfrmSiparis,'SatisSiparisi',1,qSiparisListesi.FieldByName('FisNo').AsString);
end;

procedure TfrmStokListesi.UniButton2Click(Sender: TObject);
begin
    MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmStokListesi.UniFormShow(Sender: TObject);
begin
//  UniDateTimePicker1.DateTime:=now-15;
//  UniDateTimePicker2.DateTime:=now;
end;

end.
