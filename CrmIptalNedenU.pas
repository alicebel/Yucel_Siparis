unit CrmIptalNedenU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniMemo, uniButton;

type
  TfrmCrmIptalNeden = class(TUniForm)
    rootPanel: TUniPanel;
    lblBaslik: TUniLabel;
    mmNeden: TUniMemo;
    panBtn: TUniPanel;
    btnTamam: TUniButton;
    btnVazgec: TUniButton;
    procedure btnTamamClick(Sender: TObject);
    procedure btnVazgecClick(Sender: TObject);
  private
    FNeden: string;
  public
    property Neden: string read FNeden;
    class function Sor(const ABaslik: string; out ANeden: string): Boolean;
  end;

function frmCrmIptalNeden: TfrmCrmIptalNeden;

implementation

{$R *.dfm}

uses
  uniGUIApplication, MainModule;

function frmCrmIptalNeden: TfrmCrmIptalNeden;
begin
  Result := TfrmCrmIptalNeden(UniMainModule.GetFormInstance(TfrmCrmIptalNeden));
end;

class function TfrmCrmIptalNeden.Sor(const ABaslik: string; out ANeden: string): Boolean;
begin
  Result := False;
  ANeden := '';
  frmCrmIptalNeden.Caption := 'Iptal nedeni';
  frmCrmIptalNeden.lblBaslik.Caption := ABaslik;
  frmCrmIptalNeden.mmNeden.Text := '';
  frmCrmIptalNeden.FNeden := '';
  if frmCrmIptalNeden.ShowModal = mrOk then
  begin
    ANeden := Trim(frmCrmIptalNeden.FNeden);
    Result := ANeden <> '';
  end;
end;

procedure TfrmCrmIptalNeden.btnTamamClick(Sender: TObject);
begin
  FNeden := Trim(mmNeden.Text);
  if FNeden = '' then
  begin
    UniMainModule.saHata.Show('Iptal nedeni zorunludur.');
    Exit;
  end;
  ModalResult := mrOk;
end;

procedure TfrmCrmIptalNeden.btnVazgecClick(Sender: TObject);
begin
  FNeden := '';
  ModalResult := mrCancel;
end;

end.
