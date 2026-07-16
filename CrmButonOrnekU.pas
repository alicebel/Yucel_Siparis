unit CrmButonOrnekU;

{ Buton stili ornegi: eski (kare) vs yeni (yuvarlak 8px, italic yok). }

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniButton;

type
  TfrmCrmButonOrnek = class(TUniForm)
    rootPanel: TUniPanel;
    lblBaslik: TUniLabel;
    lblEski: TUniLabel;
    panEski: TUniPanel;
    btnEskiYeni: TUniButton;
    btnEskiKaydet: TUniButton;
    btnEskiSil: TUniButton;
    btnEskiKapat: TUniButton;
    lblYeni: TUniLabel;
    panYeni: TUniPanel;
    btnYeniYeni: TUniButton;
    btnYeniKaydet: TUniButton;
    btnYeniSil: TUniButton;
    btnYeniKapat: TUniButton;
    btnKapat: TUniButton;
    procedure btnKapatClick(Sender: TObject);
  public
  end;

function frmCrmButonOrnek: TfrmCrmButonOrnek;

implementation

{$R *.dfm}

uses
  uniGUIApplication, MainModule, Main, Genel;

function frmCrmButonOrnek: TfrmCrmButonOrnek;
begin
  Result := TfrmCrmButonOrnek(UniMainModule.GetFormInstance(TfrmCrmButonOrnek));
end;

procedure TfrmCrmButonOrnek.btnKapatClick(Sender: TObject);
begin
  xNavListeKapat(Self);
end;

end.
