unit CrmMusteriGecmisU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniEdit, uniButton, uniPageControl, uniBasicGrid, uniDBGrid, Data.DB,
  MemDS, DBAccess, Uni;

type
  TfrmCrmMusteriGecmis = class(TUniForm)
    rootPanel: TUniPanel;
    pnlTop: TUniPanel;
    lblCari: TUniLabel;
    edCariKod: TUniEdit;
    lblPot: TUniLabel;
    edPotansiyelId: TUniEdit;
    btnListele: TUniButton;
    btnAc: TUniButton;
    btnKapat: TUniButton;
    pcMain: TUniPageControl;
    tabAktivite: TUniTabSheet;
    tabGorev: TUniTabSheet;
    tabLog: TUniTabSheet;
    tabRef: TUniTabSheet;
    grdAkt: TUniDBGrid;
    grdGorev: TUniDBGrid;
    grdLog: TUniDBGrid;
    grdRef: TUniDBGrid;
    qAkt: TUniQuery;
    qGorev: TUniQuery;
    qLog: TUniQuery;
    qRef: TUniQuery;
    dsAkt: TUniDataSource;
    dsGorev: TUniDataSource;
    dsLog: TUniDataSource;
    dsRef: TUniDataSource;
    procedure btnListeleClick(Sender: TObject);
    procedure btnAcClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
    procedure UniFormShow(Sender: TObject);
    procedure grdAktAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
    procedure grdGorevAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
    procedure grdLogAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
    procedure grdRefAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
  private
    procedure Yukle;
    procedure AcAktivite;
    procedure AcGorev;
    procedure AcLogKaydi;
    procedure AcReferans;
  public
  end;

function frmCrmMusteriGecmis: TfrmCrmMusteriGecmis;

implementation

{$R *.dfm}

uses
  uniGUIApplication, MainModule, DMU, Main, Genel, CrmAktiviteU, CrmGorevU, CrmTeklifU;

function frmCrmMusteriGecmis: TfrmCrmMusteriGecmis;
begin
  Result := TfrmCrmMusteriGecmis(UniMainModule.GetFormInstance(TfrmCrmMusteriGecmis));
end;

procedure TfrmCrmMusteriGecmis.UniFormShow(Sender: TObject);
begin
  pcMain.ActivePage := tabAktivite;
end;

procedure TfrmCrmMusteriGecmis.Yukle;
var
  Ck: string;
  PotId: Integer;
begin
  Ck := Trim(edCariKod.Text);
  PotId := StrToIntDef(Trim(edPotansiyelId.Text), 0);
  if (Ck = '') and (PotId <= 0) then
  begin
    UniMainModule.saHata.Show('Cari kod veya Potansiyel ID giriniz.');
    Exit;
  end;

  qAkt.Close;
  qAkt.SQL.Text :=
    'SELECT TOP 200 A.AKTIVITE_ID, ISNULL(TK.KOD, A.TIP) AS TIP_GORUNEN, A.KONU, ' +
    'LEFT(CONVERT(nvarchar(2000), ISNULL(A.ACIKLAMA, N'''')), 2000) AS ACIKLAMA, ' +
    'A.AKTIVITE_TARIHI, ISNULL(K.KullaniciAd, '''') AS KULLANICI, ISNULL(C.CARI_ISIM, '''') AS CARI_ISIM, ISNULL(P.FIRMA_UNVAN, '''') AS POT_UNVAN ' +
    'FROM dbo.CRM_AKTIVITE A ' +
    'LEFT JOIN dbo.CRM_AKTIVITE_TIP TK ON TK.TIP_ID = A.AKTIVITE_TIP_ID ' +
    'LEFT JOIN dbo.Kullanici K ON K.KullaniciID = A.OLUSTURAN_KULLANICI_ID ' +
    'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
    'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
    'WHERE ((:CK = '''') OR (A.CARI_KOD = :CK)) AND ((:PID = 0) OR (A.POTANSIYEL_ID = :PID)) ' +
    'ORDER BY A.AKTIVITE_TARIHI DESC, A.AKTIVITE_ID DESC';
  qAkt.ParamByName('CK').AsString := Ck;
  qAkt.ParamByName('PID').AsInteger := PotId;
  qAkt.Open;

  qGorev.Close;
  qGorev.SQL.Text :=
    'SELECT TOP 200 G.GOREV_ID, A.AKTIVITE_ID, A.KONU, ' +
    'LEFT(CONVERT(nvarchar(2000), ISNULL(A.ACIKLAMA, N'''')), 2000) AS ACIKLAMA, G.BITIS_TARIHI, G.TAMAMLANDI, ' +
    'ISNULL(KA.KullaniciAd, '''') AS ATANAN, ISNULL(KO.KullaniciAd, '''') AS OLUSTURAN ' +
    'FROM dbo.CRM_GOREV G ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
    'LEFT JOIN dbo.Kullanici KA ON KA.KullaniciID = G.ATANAN_KULLANICI_ID ' +
    'LEFT JOIN dbo.Kullanici KO ON KO.KullaniciID = A.OLUSTURAN_KULLANICI_ID ' +
    'WHERE ((:CK = '''') OR (A.CARI_KOD = :CK)) AND ((:PID = 0) OR (A.POTANSIYEL_ID = :PID)) ' +
    'ORDER BY G.GOREV_ID DESC';
  qGorev.ParamByName('CK').AsString := Ck;
  qGorev.ParamByName('PID').AsInteger := PotId;
  qGorev.Open;

  qLog.Close;
  qLog.SQL.Text :=
    'SELECT TOP 300 L.LOG_ID, L.AKTIVITE_ID, CONVERT(varchar(19), L.ISLEM_UTC, 120) AS ISLEM_ZAMANI, ' +
    'ISNULL(K.KullaniciAd, '''') AS KULLANICI, L.KAYNAK, L.ISLEM, L.ALAN_ADI, L.ESKI_DEGER, L.YENI_DEGER, ' +
    'A.KONU, ISNULL(C.CARI_ISIM, '''') AS CARI_ISIM, ISNULL(P.FIRMA_UNVAN, '''') AS POT_UNVAN ' +
    'FROM dbo.CRM_AKTIVITE_DEGISIM_LOG L ' +
    'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = L.AKTIVITE_ID ' +
    'LEFT JOIN dbo.Kullanici K ON K.KullaniciID = L.KULLANICI_ID ' +
    'LEFT JOIN YUCEL..HV_CARI_LISTESI C WITH(NOLOCK) ON C.CARI_KOD = A.CARI_KOD ' +
    'LEFT JOIN dbo.CRM_POTANSIYEL_MUSTERI P ON P.POTANSIYEL_ID = A.POTANSIYEL_ID ' +
    'WHERE ((:CK = '''') OR (A.CARI_KOD = :CK)) AND ((:PID = 0) OR (A.POTANSIYEL_ID = :PID)) ' +
    'ORDER BY L.LOG_ID DESC';
  qLog.ParamByName('CK').AsString := Ck;
  qLog.ParamByName('PID').AsInteger := PotId;
  qLog.Open;

  qRef.Close;
  qRef.SQL.Text :=
    'SELECT TOP 200 A.AKTIVITE_ID, ISNULL(T.TEKLIF_ID, 0) AS TEKLIF_ID, ISNULL(T.TEKLIF_NO, '''') AS TEKLIF_NO, ISNULL(A.SIPARIS_NO, '''') AS SIPARIS_NO, ' +
    'A.KONU, A.AKTIVITE_TARIHI, ISNULL(T.DURUM, '''') AS TEKLIF_DURUM, ISNULL(T.TOPLAM_NET, 0) AS TOPLAM_NET ' +
    'FROM dbo.CRM_AKTIVITE A ' +
    'LEFT JOIN dbo.CRM_TEKLIF T ON T.TEKLIF_ID = A.TEKLIF_ID ' +
    'WHERE ((:CK = '''') OR (A.CARI_KOD = :CK)) AND ((:PID = 0) OR (A.POTANSIYEL_ID = :PID)) ' +
    'AND (ISNULL(T.TEKLIF_NO, '''') <> '''' OR ISNULL(A.SIPARIS_NO, '''') <> '''') ' +
    'ORDER BY A.AKTIVITE_TARIHI DESC, A.AKTIVITE_ID DESC';
  qRef.ParamByName('CK').AsString := Ck;
  qRef.ParamByName('PID').AsInteger := PotId;
  qRef.Open;
end;

procedure TfrmCrmMusteriGecmis.btnListeleClick(Sender: TObject);
begin
  Yukle;
end;

procedure TfrmCrmMusteriGecmis.AcAktivite;
begin
  if qAkt.Active and (not qAkt.IsEmpty) then
    xFormShow(TfrmCrmAktivite, 'CrmYeniAktivite', 1, qAkt.FieldByName('AKTIVITE_ID').AsString);
end;

procedure TfrmCrmMusteriGecmis.AcGorev;
begin
  if qGorev.Active and (not qGorev.IsEmpty) then
    xFormShow(TfrmCrmGorev, 'CrmYeniGorev', 1, qGorev.FieldByName('AKTIVITE_ID').AsString);
end;

procedure TfrmCrmMusteriGecmis.AcLogKaydi;
var
  Tip: string;
begin
  if not (qLog.Active and (not qLog.IsEmpty)) then
    Exit;
  Tip := qLog.FieldByName('KAYNAK').AsString;
  if SameText(Tip, 'GOREV') then
    xFormShow(TfrmCrmGorev, 'CrmYeniGorev', 1, qLog.FieldByName('AKTIVITE_ID').AsString)
  else
    xFormShow(TfrmCrmAktivite, 'CrmYeniAktivite', 1, qLog.FieldByName('AKTIVITE_ID').AsString);
end;

procedure TfrmCrmMusteriGecmis.AcReferans;
begin
  if not (qRef.Active and (not qRef.IsEmpty)) then
    Exit;
  if qRef.FieldByName('TEKLIF_ID').AsInteger > 0 then
    xFormShow(TfrmCrmTeklif, 'CrmYeniTeklif', 1, qRef.FieldByName('TEKLIF_ID').AsString)
  else
    xFormShow(TfrmCrmAktivite, 'CrmYeniAktivite', 1, qRef.FieldByName('AKTIVITE_ID').AsString);
end;

procedure TfrmCrmMusteriGecmis.btnAcClick(Sender: TObject);
begin
  if pcMain.ActivePage = tabAktivite then
    AcAktivite
  else if pcMain.ActivePage = tabGorev then
    AcGorev
  else if pcMain.ActivePage = tabLog then
    AcLogKaydi
  else
    AcReferans;
end;

procedure TfrmCrmMusteriGecmis.btnKapatClick(Sender: TObject);
begin
  MainForm.NavPage.ActivePage.Close;
end;

procedure TfrmCrmMusteriGecmis.grdAktAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
begin
  if SameText(EventName, 'celldblclick') then
    AcAktivite;
end;

procedure TfrmCrmMusteriGecmis.grdGorevAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
begin
  if SameText(EventName, 'celldblclick') then
    AcGorev;
end;

procedure TfrmCrmMusteriGecmis.grdLogAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
begin
  if SameText(EventName, 'celldblclick') then
    AcLogKaydi;
end;

procedure TfrmCrmMusteriGecmis.grdRefAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
begin
  if SameText(EventName, 'celldblclick') then
    AcReferans;
end;

end.

