unit CariListesiU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniScreenMask, uniGUIBaseClasses, uniSweetAlert,
  Data.DB, uniGridExporters, uniBasicGrid, Vcl.Menus, uniMainMenu, DBAccess,
  Uni, MemDS, uniDBGrid, uniComboBox, uniMultiItem, uniDBComboBox,
  uniDBLookupComboBox, uniEdit, uniDateTimePicker, uniPanel, uniButton,
  uniBitBtn, uniMenuButton, uniMemo, uniLabel, uniDBText;

type
  TfrmCariListesi = class(TUniForm)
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
    qCariListesi: TUniQuery;
    dCariListesi: TUniDataSource;
    qCariListesiSUBE_KODU: TSmallintField;
    qCariListesiISLETME_KODU: TSmallintField;
    qCariListesiCARI_KOD: TStringField;
    qCariListesiCARI_TEL: TStringField;
    qCariListesiCARI_IL: TStringField;
    qCariListesiULKE_KODU: TStringField;
    qCariListesiCARI_ISIM: TStringField;
    qCariListesiCARI_TIP: TStringField;
    qCariListesiGRUP_KODU: TStringField;
    qCariListesiRAPOR_KODU1: TStringField;
    qCariListesiRAPOR_KODU2: TStringField;
    qCariListesiRAPOR_KODU3: TStringField;
    qCariListesiRAPOR_KODU4: TStringField;
    qCariListesiRAPOR_KODU5: TStringField;
    qCariListesiCARI_ADRES: TStringField;
    qCariListesiCARI_ILCE: TStringField;
    qCariListesiVERGI_DAIRESI: TStringField;
    qCariListesiVERGI_NUMARASI: TStringField;
    qCariListesiFAX: TStringField;
    qCariListesiPOSTAKODU: TStringField;
    qCariListesiDETAY_KODU: TSmallintField;
    qCariListesiNAKLIYE_KATSAYISI: TFloatField;
    qCariListesiRISK_SINIRI: TFloatField;
    qCariListesiTEMINATI: TFloatField;
    qCariListesiCARISK: TFloatField;
    qCariListesiCCRISK: TFloatField;
    qCariListesiSARISK: TFloatField;
    qCariListesiSCRISK: TFloatField;
    qCariListesiCM_BORCT: TFloatField;
    qCariListesiCM_ALACT: TFloatField;
    qCariListesiCM_RAP_TARIH: TDateTimeField;
    qCariListesiKOSULKODU: TStringField;
    qCariListesiISKONTO_ORANI: TFloatField;
    qCariListesiVADE_GUNU: TSmallintField;
    qCariListesiLISTE_FIATI: TByteField;
    qCariListesiACIK1: TStringField;
    qCariListesiACIK2: TStringField;
    qCariListesiACIK3: TStringField;
    qCariListesiM_KOD: TStringField;
    qCariListesiDOVIZ_TIPI: TByteField;
    qCariListesiDOVIZ_TURU: TByteField;
    qCariListesiHESAPTUTMASEKLI: TStringField;
    qCariListesiDOVIZLIMI: TStringField;
    qCariListesiUPDATE_KODU: TStringField;
    qCariListesiPLASIYER_KODU: TStringField;
    qCariListesiLOKALDEPO: TSmallintField;
    qCariListesiEMAIL: TStringField;
    qCariListesiWEB: TStringField;
    qCariListesiKURFARKIBORC: TStringField;
    qCariListesiKURFARKIALAC: TStringField;
    qCariListesiS_YEDEK1: TStringField;
    qCariListesiS_YEDEK2: TStringField;
    qCariListesiF_YEDEK1: TFloatField;
    qCariListesiF_YEDEK2: TFloatField;
    qCariListesiC_YEDEK1: TStringField;
    qCariListesiC_YEDEK2: TStringField;
    qCariListesiB_YEDEK1: TByteField;
    qCariListesiI_YEDEK1: TSmallintField;
    qCariListesiL_YEDEK1: TIntegerField;
    qCariListesiFIYATGRUBU: TStringField;
    qCariListesiKAYITYAPANKUL: TStringField;
    qCariListesiKAYITTARIHI: TDateTimeField;
    qCariListesiDUZELTMEYAPANKUL: TStringField;
    qCariListesiDUZELTMETARIHI: TDateTimeField;
    qCariListesiODEMETIPI: TByteField;
    qCariListesiONAYTIPI: TStringField;
    qCariListesiONAYNUM: TIntegerField;
    qCariListesiMUSTERIBAZIKDV: TStringField;
    qCariListesiAGIRLIK_ISK: TFloatField;
    qCariListesiCARI_TEL2: TStringField;
    qCariListesiCARI_TEL3: TStringField;
    qCariListesiFAX2: TStringField;
    qCariListesiGSM1: TStringField;
    qCariListesiGSM2: TStringField;
    qCariListesiGEKAPHESAPLANMASIN: TStringField;
    qCariListesiONCEKI_KOD: TStringField;
    qCariListesiSONRAKI_KOD: TStringField;
    qCariListesiSONCARIKODU: TStringField;
    qCariListesiTESLIMCARIBAGLIMI: TStringField;
    qCariListesiBAGLICARIKOD: TStringField;
    qCariListesiFABRIKA_KODU: TStringField;
    qCariListesiKULL1N: TFloatField;
    qCariListesiKULL2N: TFloatField;
    qCariListesiKULL3N: TFloatField;
    qCariListesiKULL4N: TFloatField;
    qCariListesiKULL5N: TFloatField;
    qCariListesiKULL6N: TFloatField;
    qCariListesiKULL7N: TFloatField;
    qCariListesiKULL8N: TFloatField;
    qCariListesiKULL1S: TStringField;
    qCariListesiKULL2S: TStringField;
    qCariListesiKULL3S: TStringField;
    qCariListesiKULL4S: TStringField;
    qCariListesiKULL5S: TStringField;
    qCariListesiKULL6S: TStringField;
    qCariListesiKULL7S: TStringField;
    qCariListesiKULL8S: TStringField;
    qCariListesiSALES_VOLUME: TFloatField;
    qCariListesiPRIM: TFloatField;
    qCariListesiCIRO_TARIHI: TStringField;
    qCariListesiESKI_YENI: TStringField;
    qCariListesiODEKOD: TStringField;
    qCariListesiTCKIMLIKNO: TStringField;
    qCariListesiCARIALIAS: TStringField;
    qCariListesiCARIKOMTIP: TStringField;
    qCariListesiCARIEIRSALIAS: TStringField;
    qCariListesiDOVIZ_CEVRIM: TByteField;
    qCariListesiEIRSSABLONKOD: TStringField;
    qCariListesiMUHASEBAT: TStringField;
    qCariListesiCARIRISK: TStringField;
    qCariListesiEFAT_DZNADI: TStringField;
    qCariListesiEARS_DZNADI: TStringField;
    qCariListesiEIRS_DZNADI: TStringField;
    qCariListesiEMUST_DZNADI: TStringField;
    qCariListesiEARS_INT_DZNADI: TStringField;
    qCariListesiBAKIYE: TFloatField;
    qCariListesiRISKLIMITI: TFloatField;
    procedure btnListeleClick(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure UniButton2Click(Sender: TObject);
    procedure UniButton1Click(Sender: TObject);
  private
    { Private declarations }
    SQL : string;
  public
    { Public declarations }
  end;

function frmCariListesi: TfrmCariListesi;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, SiparisU, Genel, Main, CariDetayU;

function frmCariListesi: TfrmCariListesi;
begin
  Result := TfrmCariListesi(UniMainModule.GetFormInstance(TfrmCariListesi));
end;

procedure TfrmCariListesi.btnListeleClick(Sender: TObject);
Var
CariAdi :String;
SL: TStringList;
i:integer;

begin

  qCariListesi.Close;
  qCariListesi.SQL.Clear;
//  SQL:='SELECT C.*, CE.* '
//        +' , (C.CM_BORCT - C.CM_ALACT) AS BAKIYE '
//        +' FROM TBLCASABIT C INNER JOIN TBLCASABITEK CE WITH(NOLOCK) ON (C.CARI_KOD = CE.CARI_KOD) '
//        +' WHERE (C.CARI_TIP = ''A'') ';

   SQL := 'SELECT * FROM HV_CARI_LISTESI2 WHERE CARI_KOD = CARI_KOD ';

  SL := TStringList.Create;
  SL.Delimiter := ' ';//Bo�luk
  SL.DelimitedText := edCariKod.Text;

   if edCariKod.Text <> '' then begin
        for i:=0 to SL.Count-1 do begin
          CariAdi:=SL.Strings[i];
//          SQL:= SQL+' WHERE (DBO.TRK(C.CARI_KOD like''%'+edCariKod.Text+'%'')) or (DBO.TRK(C.CARI_ISIM) like''%'+edCariKod.Text+'%'') ';
          SQL :=SQL+' AND ' + Genel.xTrkExpr(qCariListesi.Connection, 'CARI_ISIM') + ' LIKE ''%' + edCariKod.Text + '%'' ';

//         SQL := 'SELECT * FROM HV_CARI_LISTESI ';
//         SQL :=SQL+'  WHERE DBO.TRK(CARI_ISIM) LIKE ''%' + edCariKod.Text + '%'' ';

        end;
   end;

//   if cbFaturaDurum.ItemIndex = 1 then
//    SQL:= SQL+' and (NetsisSiparisNo Is Not Null OR NetsisSiparisNo <> '' '') ';
//   if cbFaturaDurum.ItemIndex = 2 then
//    SQL:= SQL+' and (NetsisSiparisNo Is Null OR NetsisSiparisNo = '' '') ';


  qCariListesi.SQL.Text:=SQL;
  qCariListesi.Open;
  SL.Free;

  {

   SQL := 'SELECT * FROM HV_CARI_LISTESI ';
   SQL :=SQL+' WHERE DBO.TRK(CARI_ISIM) LIKE ''%' + edCariKod.Text + '%'' ';
//   SQL :=SQL+' WHERE CARI_ISIM LIKE ''%' + edCariKod.Text + '%'' ';


  }

end;

procedure TfrmCariListesi.UniButton1Click(Sender: TObject);
begin

  frmCariDetay.CariKod := qCariListesi.FieldByName('CARI_KOD').AsString;
  frmCariDetay.Caption := 'Cari Detay - ' + qCariListesi.FieldByName('CARI_KOD').AsString + ' - ' + qCariListesi.FieldByName('CARI_ISIM').AsString;
  frmCariDetay.ShowModal();

end;

procedure TfrmCariListesi.UniButton2Click(Sender: TObject);
begin
    MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmCariListesi.UniFormShow(Sender: TObject);
begin
//  UniDateTimePicker1.DateTime:=now-15;
//  UniDateTimePicker2.DateTime:=now;
end;

end.
