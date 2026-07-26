unit CrmMenuU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniButton, uniPanel, uniGUIBaseClasses;

type
  TfrmCrmMenu = class(TUniForm)
    UniContainerPanel1: TUniContainerPanel;
    UniSimplePanel1: TUniSimplePanel;
    UniPanel1: TUniPanel;
    btnYeniAktivite: TUniButton;
    btnYeniGorev: TUniButton;
    UniSimplePanel2: TUniSimplePanel;
    UniPanel2: TUniPanel;
    btnAktiviteListesi: TUniButton;
    btnGorevListesi: TUniButton;
    UniSimplePanel3: TUniSimplePanel;
    UniPanel3: TUniPanel;
    btnYeniTeklif: TUniButton;
    btnYeniPotansiyel: TUniButton;
    btnYeniRotaPlan: TUniButton;
    btnYeniIsPlan: TUniButton;
    btnIsPlanListe: TUniButton;
    btnTeklifListesi: TUniButton;
    btnPotansiyelListesi: TUniButton;
    btnTanimliRota: TUniButton;
    btnCariOzet: TUniButton;
    btnCariGpsListe: TUniButton;
    btnSoruSeti: TUniButton;
    btnKontrolRapor: TUniButton;
    btnTakvim: TUniButton;
    btnAktiviteRapor: TUniButton;
    btnAktiviteTarihce: TUniButton;
    btnRotaKmRapor: TUniButton;
    btnPersonelPerformans: TUniButton;
    btnGunlukOzet: TUniButton;
    procedure btnYeniAktiviteClick(Sender: TObject);
    procedure btnYeniGorevClick(Sender: TObject);
    procedure btnAktiviteListesiClick(Sender: TObject);
    procedure btnGorevListesiClick(Sender: TObject);
    procedure btnYeniTeklifClick(Sender: TObject);
    procedure btnYeniPotansiyelClick(Sender: TObject);
    procedure btnTeklifListesiClick(Sender: TObject);
    procedure btnPotansiyelListesiClick(Sender: TObject);
    procedure btnTanimliRotaClick(Sender: TObject);
    procedure btnYeniRotaPlanClick(Sender: TObject);
    procedure btnYeniIsPlanClick(Sender: TObject);
    procedure btnIsPlanListeClick(Sender: TObject);
    procedure btnCariOzetClick(Sender: TObject);
    procedure btnCariGpsListeClick(Sender: TObject);
    procedure btnSoruSetiClick(Sender: TObject);
    procedure btnKontrolRaporClick(Sender: TObject);
    procedure btnTakvimClick(Sender: TObject);
    procedure btnAktiviteRaporClick(Sender: TObject);
    procedure btnAktiviteTarihceClick(Sender: TObject);
    procedure btnRotaKmRaporClick(Sender: TObject);
    procedure btnPersonelPerformansClick(Sender: TObject);
    procedure btnGunlukOzetClick(Sender: TObject);
  private
  public
  end;

function frmCrmMenu: TfrmCrmMenu;

implementation

{$R *.dfm}

uses
  MainModule, uniGUIApplication, Genel, CrmAktiviteU, CrmGorevU,
  CrmAktiviteListeU, CrmGorevListeU, CrmTeklifU, CrmTeklifListeU, CrmCariOzetU,
  CrmPotansiyelU, CrmPotansiyelListeU, CrmRotaListeU, CrmRotaU, CrmIsPlanU, CrmIsPlanListeU, CrmCariGpsListeU,
  CrmSoruSetiU, CrmKontrolRaporU, CrmTakvimU, CrmAktiviteRaporU, CrmAktiviteTarihceU, CrmRotaKmRaporU,
  CrmPersonelPerformansRaporU, CrmGunlukOzetU;

function frmCrmMenu: TfrmCrmMenu;
begin
  Result := TfrmCrmMenu(UniMainModule.GetFormInstance(TfrmCrmMenu));
end;

procedure TfrmCrmMenu.btnYeniAktiviteClick(Sender: TObject);
begin
  xFormShow(TfrmCrmAktivite, 'CrmYeniAktivite', 1, '');
end;

procedure TfrmCrmMenu.btnYeniGorevClick(Sender: TObject);
begin
  xFormShow(TfrmCrmGorev, 'CrmYeniGorev', 1, '');
end;

procedure TfrmCrmMenu.btnAktiviteListesiClick(Sender: TObject);
begin
  xFormShow(TfrmCrmAktiviteListe, 'CrmAktiviteListesi', 1, '');
end;

procedure TfrmCrmMenu.btnGorevListesiClick(Sender: TObject);
begin
  xFormShow(TfrmCrmGorevListe, 'CrmGorevListesi', 1, '');
end;

procedure TfrmCrmMenu.btnYeniTeklifClick(Sender: TObject);
begin
  xFormShow(TfrmCrmTeklif, 'CrmYeniTeklif', 1, '');
end;

procedure TfrmCrmMenu.btnYeniPotansiyelClick(Sender: TObject);
begin
  xFormShow(TfrmCrmPotansiyel, 'CrmYeniPotansiyel', 1, '0');
end;

procedure TfrmCrmMenu.btnTeklifListesiClick(Sender: TObject);
begin
  xFormShow(TfrmCrmTeklifListe, 'CrmTeklifListesi', 1, '');
end;

procedure TfrmCrmMenu.btnPotansiyelListesiClick(Sender: TObject);
begin
  xFormShow(TfrmCrmPotansiyelListe, 'CrmPotansiyelListesi', 1, '');
end;

procedure TfrmCrmMenu.btnTanimliRotaClick(Sender: TObject);
begin
  xFormShow(TfrmCrmRotaListe, 'CrmRotaListesi', 1, '');
end;

procedure TfrmCrmMenu.btnYeniRotaPlanClick(Sender: TObject);
begin
  xFormShow(TfrmCrmRotaPlan, 'CrmRotaPlan', 1, '0');
end;

procedure TfrmCrmMenu.btnYeniIsPlanClick(Sender: TObject);
begin
  xFormShow(TfrmCrmIsPlan, 'CrmIsPlan', 1, '0');
end;

procedure TfrmCrmMenu.btnIsPlanListeClick(Sender: TObject);
begin
  xFormShow(TfrmCrmIsPlanListe, 'CrmIsPlanListe', 1, '');
end;

procedure TfrmCrmMenu.btnCariOzetClick(Sender: TObject);
begin
  xFormShow(TfrmCrmCariOzet, 'CrmCariOzet', 1, '');
end;

procedure TfrmCrmMenu.btnCariGpsListeClick(Sender: TObject);
begin
  xFormShow(TfrmCrmCariGpsListe, 'CrmCariGpsListe', 1, '');
end;

procedure TfrmCrmMenu.btnSoruSetiClick(Sender: TObject);
begin
  xFormShow(TfrmCrmSoruSeti, 'CrmSoruSeti', 1, '');
end;

procedure TfrmCrmMenu.btnKontrolRaporClick(Sender: TObject);
begin
  xFormShow(TfrmCrmKontrolRapor, 'CrmKontrolRapor', 1, '');
end;

procedure TfrmCrmMenu.btnTakvimClick(Sender: TObject);
begin
  xFormShow(TfrmCrmTakvim, 'CrmTakvim', 1, '');
end;

procedure TfrmCrmMenu.btnAktiviteRaporClick(Sender: TObject);
begin
  xFormShow(TfrmCrmAktiviteRapor, 'CrmAktiviteRapor', 1, '');
end;

procedure TfrmCrmMenu.btnAktiviteTarihceClick(Sender: TObject);
begin
  xFormShow(TfrmCrmAktiviteTarihce, 'CrmAktiviteTarihce', 1, '');
end;

procedure TfrmCrmMenu.btnRotaKmRaporClick(Sender: TObject);
begin
  xFormShow(TfrmCrmRotaKmRapor, 'CrmRotaKmRapor', 1, '');
end;

procedure TfrmCrmMenu.btnGunlukOzetClick(Sender: TObject);
begin
  xFormShow(TfrmCrmGunlukOzet, 'CrmGunlukOzet', 1, '');
end;

procedure TfrmCrmMenu.btnPersonelPerformansClick(Sender: TObject);
begin
  xFormShow(TfrmCrmPersonelPerformansRapor, 'CrmPersonelPerformansRapor', 1, '');
end;

end.
