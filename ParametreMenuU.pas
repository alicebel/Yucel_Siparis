unit ParametreMenuU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniButton, uniPanel, uniGUIBaseClasses;

type
  TfrmParametreMenu = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    UniSimplePanel1: TUniSimplePanel;
    UniPanel1: TUniPanel;
    UniButton1: TUniButton;
    UniButton2: TUniButton;
    UniButton4: TUniButton;
    UniButton7: TUniButton;
    UniSimplePanel2: TUniSimplePanel;
    UniPanel2: TUniPanel;
    UniButton3: TUniButton;
    UniSimplePanel3: TUniSimplePanel;
    UniPanel3: TUniPanel;
    UniButton5: TUniButton;
    UniButton6: TUniButton;
    UniButton8: TUniButton;
    UniButton9: TUniButton;
    UniButton10: TUniButton;
    UniButton11: TUniButton;
    UniButton12: TUniButton;
    UniButton13: TUniButton;
    UniButton14: TUniButton;
    UniButton15: TUniButton;
    UniButton16: TUniButton;
    UniButton17: TUniButton;
    procedure UniButton4Click(Sender: TObject);
    procedure UniButton2Click(Sender: TObject);
    procedure UniButton1Click(Sender: TObject);
    procedure UniButton7Click(Sender: TObject);
    procedure UniButton8Click(Sender: TObject);
    procedure UniButton9Click(Sender: TObject);
    procedure UniButton10Click(Sender: TObject);
    procedure UniButton11Click(Sender: TObject);
    procedure UniButton12Click(Sender: TObject);
    procedure UniButton13Click(Sender: TObject);
    procedure UniButton14Click(Sender: TObject);
    procedure UniButton15Click(Sender: TObject);
    procedure UniButton16Click(Sender: TObject);
    procedure UniButton17Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

function frmParametreMenu: TfrmParametreMenu;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication,   Genel, ParametrelerU, KullaniciGrupU,
  KullanicilarU, CrmParamAktiviteTipU, CrmParamAktiviteDurumU, CrmParamTeklifDurumU,
  CrmParamPotansiyelDurumU, CrmParamBaglantiDurumU, CrmParamRotaGpsU, CrmButonOrnekU;

//  EFaturaTanimU, SiparisBayiU, BayiTanimU, KurlarU;

function frmParametreMenu: TfrmParametreMenu;
begin
  Result := TfrmParametreMenu(UniMainModule.GetFormInstance(TfrmParametreMenu));
end;

procedure TfrmParametreMenu.UniButton10Click(Sender: TObject);
begin
//  xFormShowModal(TfrmKurlar,'Kurlar',0,'');
end;

procedure TfrmParametreMenu.UniButton1Click(Sender: TObject);
begin
  xFormShow(TfrmKullanicilar,'Kullanici',0,'');
end;

procedure TfrmParametreMenu.UniButton2Click(Sender: TObject);
begin
  xFormShow(TfrmKullaniciGrup,'KullaniciGrup',0,'');
end;

procedure TfrmParametreMenu.UniButton4Click(Sender: TObject);
begin
  xFormShow(TfrmParametreler,'Parametreler',0,'');
end;

procedure TfrmParametreMenu.UniButton7Click(Sender: TObject);
begin
//  xFormShowModal(TfrmEFaturaTanim,'EFaturaTanim',0,'');
end;

procedure TfrmParametreMenu.UniButton8Click(Sender: TObject);
begin
//  xFormShowModal(TfrmSiparisBayi,'SiparisBayi',0,'');
end;

procedure TfrmParametreMenu.UniButton9Click(Sender: TObject);
begin
//  xFormShowModal(TfrmBayiTanim,'BayiTanim',0,'');
end;

procedure TfrmParametreMenu.UniButton11Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamAktiviteTip, 'CrmParamAktiviteTip', 0, '');
end;

procedure TfrmParametreMenu.UniButton12Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamAktiviteDurum, 'CrmParamAktiviteDurum', 0, '');
end;

procedure TfrmParametreMenu.UniButton13Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamTeklifDurum, 'CrmParamTeklifDurum', 0, '');
end;

procedure TfrmParametreMenu.UniButton14Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamPotansiyelDurum, 'CrmParamPotansiyelDurum', 0, '');
end;

procedure TfrmParametreMenu.UniButton16Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamRotaGps, 'CrmParamRotaGps', 0, '');
end;

procedure TfrmParametreMenu.UniButton15Click(Sender: TObject);
begin
  xFormShow(TfrmCrmParamBaglantiDurum, 'CrmParamBaglantiDurum', 0, '');
end;

procedure TfrmParametreMenu.UniButton17Click(Sender: TObject);
begin
  xFormShow(TfrmCrmButonOrnek, 'CrmButonOrnek', 0, '');
end;

end.
