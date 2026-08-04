unit CrmIsPlanListeU;

{ Is/Gorev plani listesi - rota listesi benzeri (haritasiz). }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniEdit, uniButton, uniSweetAlert, uniComboBox, uniDateTimePicker,
  uniBasicGrid, uniDBGrid, Data.DB, MemDS, DBAccess, Uni;

type
  TfrmCrmIsPlanListe = class(TUniForm)
    rootPanel: TUniPanel;
    pnlToolbar: TUniPanel;
    btnListele: TUniButton;
    btnYeni: TUniButton;
    btnAc: TUniButton;
    btnSil: TUniButton;
    btnKapat: TUniButton;
    panFilt: TUniPanel;
    lblFiltBaslik: TUniLabel;
    edFiltBaslik: TUniEdit;
    lblFiltDurum: TUniLabel;
    cbFiltDurum: TUniComboBox;
    lblFiltTarih: TUniLabel;
    dtFiltBas: TUniDateTimePicker;
    dtFiltBit: TUniDateTimePicker;
    grd: TUniDBGrid;
    qList: TUniQuery;
    dsList: TUniDataSource;
    qExec: TUniQuery;
    saSil: TUniSweetAlert;
    saSilOk: TUniSweetAlert;
    procedure UniFormShow(Sender: TObject);
    procedure btnListeleClick(Sender: TObject);
    procedure btnYeniClick(Sender: TObject);
    procedure btnAcClick(Sender: TObject);
    procedure btnSilClick(Sender: TObject);
    procedure btnKapatClick(Sender: TObject);
    procedure grdAjaxEvent(Sender: TComponent; EventName: string; Params: TUniStrings);
    procedure saSilConfirm(Sender: TObject);
  private
    procedure AcKayit;
    procedure SilSeciliKayit;
  public
  end;

function frmCrmIsPlanListe: TfrmCrmIsPlanListe;

implementation

{$R *.dfm}

uses
  uniGUIApplication, MainModule, DMU, Main, Genel, TmpU, CrmIsPlanU, CrmIsPlanGorevU;

function frmCrmIsPlanListe: TfrmCrmIsPlanListe;
begin
  Result := TfrmCrmIsPlanListe(UniMainModule.GetFormInstance(TfrmCrmIsPlanListe));
end;

procedure TfrmCrmIsPlanListe.AcKayit;
begin
  if not qList.Active or qList.IsEmpty then
  begin
    UniMainModule.saHata.Show(#214'nce listele yap'#305'n ve bir sat'#305'r se'#231'in.');
    Exit;
  end;
  if qList.FieldByName('IS_PLAN_ID').IsNull then
    Exit;
  xFormShow(TfrmCrmIsPlan, 'CrmIsPlan', 1, qList.FieldByName('IS_PLAN_ID').AsString);
end;

procedure TfrmCrmIsPlanListe.SilSeciliKayit;
var
  PlanId: Int64;
  Baslik: string;
begin
  if not qList.Active or qList.IsEmpty then
  begin
    UniMainModule.saHata.Show(#214'nce listele yap'#305'n ve bir sat'#305'r se'#231'in.');
    Exit;
  end;
  if qList.FieldByName('IS_PLAN_ID').IsNull then
    Exit;

  PlanId := qList.FieldByName('IS_PLAN_ID').AsLargeInt;
  Baslik := Trim(qList.FieldByName('BASLIK').AsString);

  try
    CrmIsPlanGorevleriniIptal(qExec, PlanId, True);

    qExec.Close;
    qExec.SQL.Text :=
      'UPDATE dbo.CRM_AKTIVITE SET IS_PLAN_ID = NULL, IS_PLAN_DETAY_ID = NULL WHERE IS_PLAN_ID = :P';
    qExec.ParamByName('P').AsLargeInt := PlanId;
    qExec.Execute;

    qExec.Close;
    qExec.SQL.Text := 'DELETE FROM dbo.CRM_IS_PLAN WHERE IS_PLAN_ID = :P';
    qExec.ParamByName('P').AsLargeInt := PlanId;
    qExec.Execute;

    if Baslik <> '' then
      saSilOk.Show(#304#351' plan'#305' silindi: ' + Baslik + '. Ba'#287'l'#305' g'#246'revler iptal edildi.')
    else
      saSilOk.Show(#304#351' plan'#305' silindi. Ba'#287'l'#305' g'#246'revler iptal edildi.');
    btnListeleClick(nil);
  except
    on E: Exception do
    begin
      if Trim(E.Message) <> '' then
        UniMainModule.saHata.Show('Silme islemi basarisiz.'#13#10 + E.Message)
      else
        UniMainModule.saHata.Show('Silme islemi basarisiz.');
    end;
  end;
end;

procedure TfrmCrmIsPlanListe.btnAcClick(Sender: TObject);
begin
  AcKayit;
end;

procedure TfrmCrmIsPlanListe.btnSilClick(Sender: TObject);
begin
  if not qList.Active or qList.IsEmpty then
  begin
    UniMainModule.saHata.Show(#214'nce listele yap'#305'n ve bir sat'#305'r se'#231'in.');
    Exit;
  end;
  saSil.Show;
end;

procedure TfrmCrmIsPlanListe.saSilConfirm(Sender: TObject);
begin
  SilSeciliKayit;
end;

procedure TfrmCrmIsPlanListe.btnYeniClick(Sender: TObject);
begin
  xFormShow(TfrmCrmIsPlan, 'CrmIsPlan', 1, '0');
end;

procedure TfrmCrmIsPlanListe.btnKapatClick(Sender: TObject);
begin
  xNavListeKapat(Self);
end;

procedure TfrmCrmIsPlanListe.btnListeleClick(Sender: TObject);
begin
  qList.Close;
  qList.SQL.Text :=
    'SELECT P.IS_PLAN_ID, P.BASLIK, P.DURUM, P.PLAN_TARIHI, P.ARAMA_SURE_DK, P.OLUSTURMA_UTC, ' +
    'ISNULL(KO.KullaniciAd, '''') AS OLUSTURAN, ISNULL(KA.KullaniciAd, '''') AS ATANAN, ' +
    '(SELECT COUNT(*) FROM dbo.CRM_IS_PLAN_DETAY D WHERE D.IS_PLAN_ID = P.IS_PLAN_ID) AS MUSTERI_SAY, ' +
    '(SELECT COUNT(*) FROM dbo.CRM_IS_PLAN_DETAY D WHERE D.IS_PLAN_ID = P.IS_PLAN_ID AND D.GOREV_ID IS NOT NULL) AS GOREV_SAY ' +
    'FROM dbo.CRM_IS_PLAN P ' +
    'LEFT JOIN dbo.Kullanici KO ON KO.KullaniciID = P.OLUSTURAN_KULLANICI_ID ' +
    'LEFT JOIN dbo.Kullanici KA ON KA.KullaniciID = P.ATANAN_KULLANICI_ID WHERE 1 = 1';
  if Tmp.xKullaniciAdmin <> 1 then
    qList.SQL.Text := qList.SQL.Text +
      ' AND (P.ATANAN_KULLANICI_ID = :KUL OR P.OLUSTURAN_KULLANICI_ID = :KUL2)';
  if Trim(edFiltBaslik.Text) <> '' then
    qList.SQL.Text := qList.SQL.Text + ' AND P.BASLIK LIKE :BAS';
  if (cbFiltDurum.ItemIndex > 0) and (cbFiltDurum.ItemIndex < cbFiltDurum.Items.Count) then
    qList.SQL.Text := qList.SQL.Text + ' AND P.DURUM = :DURUM';
  qList.SQL.Text := qList.SQL.Text + ' AND CAST(P.PLAN_TARIHI AS date) >= CAST(:TBAS AS date) AND CAST(P.PLAN_TARIHI AS date) <= CAST(:TBIT AS date)';
  qList.SQL.Text := qList.SQL.Text + ' ORDER BY P.IS_PLAN_ID DESC';
  if Tmp.xKullaniciAdmin <> 1 then
  begin
    qList.ParamByName('KUL').AsInteger := Tmp.xKullaniciID;
    qList.ParamByName('KUL2').AsInteger := Tmp.xKullaniciID;
  end;
  if Trim(edFiltBaslik.Text) <> '' then
    qList.ParamByName('BAS').AsString := '%' + Trim(edFiltBaslik.Text) + '%';
  if (cbFiltDurum.ItemIndex > 0) and (cbFiltDurum.ItemIndex < cbFiltDurum.Items.Count) then
    qList.ParamByName('DURUM').AsString := cbFiltDurum.Items[cbFiltDurum.ItemIndex];
  qList.ParamByName('TBAS').AsDate := Trunc(dtFiltBas.DateTime);
  qList.ParamByName('TBIT').AsDate := Trunc(dtFiltBit.DateTime);
  qList.Open;
end;

procedure TfrmCrmIsPlanListe.grdAjaxEvent(Sender: TComponent; EventName: string;
  Params: TUniStrings);
begin
  if SameText(EventName, 'celldblclick') then
    AcKayit;
end;

procedure TfrmCrmIsPlanListe.UniFormShow(Sender: TObject);
begin
  if cbFiltDurum.Items.Count = 0 then
  begin
    cbFiltDurum.Items.Add('(T'#252'm'#252')');
    cbFiltDurum.Items.Add('TASLAK');
    cbFiltDurum.Items.Add('ONAY_BEKLIYOR');
    cbFiltDurum.Items.Add('ONAYLI');
    cbFiltDurum.Items.Add('IPTAL');
    if Tmp.xKullaniciAdmin = 1 then
      cbFiltDurum.ItemIndex := 2
    else
      cbFiltDurum.ItemIndex := 0;
  end;
  dtFiltBas.DateTime := Trunc(Now) - 7;
  dtFiltBit.DateTime := Trunc(Now);
  btnListeleClick(Sender);
end;

end.
