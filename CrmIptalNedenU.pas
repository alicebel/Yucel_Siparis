unit CrmIptalNedenU;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, uniGUITypes, uniGUIAbstractClasses,
  uniGUIClasses, uniGUIForm, uniGUIBaseClasses, uniPanel, uniLabel,
  uniMemo, uniButton;

type
  TCrmMetinProc = reference to procedure(const AMetin: string);
  TCrmProc = reference to procedure;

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
    FBosMesaj: string;
  public
    property Neden: string read FNeden;
    class function Sor(const ABaslik: string; out ANeden: string): Boolean;
    class procedure SorAsync(const ACaption, ABaslik, ABosMesaj, AMevcut: string;
      AOnOk: TCrmMetinProc; AOnKapat: TCrmProc = nil);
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
  frmCrmIptalNeden.FBosMesaj := 'Iptal nedeni zorunludur.';
  frmCrmIptalNeden.mmNeden.Text := '';
  frmCrmIptalNeden.FNeden := '';
  if frmCrmIptalNeden.ShowModal = mrOk then
  begin
    ANeden := Trim(frmCrmIptalNeden.FNeden);
    Result := ANeden <> '';
  end;
end;

class procedure TfrmCrmIptalNeden.SorAsync(const ACaption, ABaslik, ABosMesaj, AMevcut: string;
  AOnOk: TCrmMetinProc; AOnKapat: TCrmProc);
var
  F: TfrmCrmIptalNeden;
begin
  F := frmCrmIptalNeden;
  if ACaption <> '' then
    F.Caption := ACaption
  else
    F.Caption := ABaslik;
  F.lblBaslik.Caption := ABaslik;
  if ABosMesaj <> '' then
    F.FBosMesaj := ABosMesaj
  else
    F.FBosMesaj := 'Bu alan zorunludur.';
  F.mmNeden.Text := AMevcut;
  F.FNeden := '';
  F.ShowModal(
    procedure(Sender: TComponent; AResult: Integer)
    var
      Neden: string;
    begin
      if AResult <> mrOk then
      begin
        if Assigned(AOnKapat) then
          AOnKapat;
        Exit;
      end;
      Neden := Trim(F.Neden);
      if Neden = '' then
        Neden := Trim(F.mmNeden.Text);
      if Neden = '' then
      begin
        if Assigned(AOnKapat) then
          AOnKapat;
        UniMainModule.saHata.Show(F.FBosMesaj);
        Exit;
      end;
      if Assigned(AOnOk) then
        AOnOk(Neden);
    end);
end;

procedure TfrmCrmIptalNeden.btnTamamClick(Sender: TObject);
begin
  FNeden := Trim(mmNeden.Text);
  if FNeden = '' then
  begin
    if FBosMesaj = '' then
      UniMainModule.saHata.Show('Iptal nedeni zorunludur.')
    else
      UniMainModule.saHata.Show(FBosMesaj);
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
