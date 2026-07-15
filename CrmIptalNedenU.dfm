object frmCrmIptalNeden: TfrmCrmIptalNeden
  Left = 0
  Top = 0
  ClientHeight = 280
  ClientWidth = 480
  Caption = 'Iptal nedeni'
  BorderStyle = bsDialog
  OldCreateOrder = False
  MonitoredKeys.Keys = <>
  TextHeight = 15
  object rootPanel: TUniPanel
    Left = 0
    Top = 0
    Width = 480
    Height = 280
    Hint = ''
    Align = alClient
    TabOrder = 0
    object lblBaslik: TUniLabel
      Left = 16
      Top = 16
      Width = 448
      Height = 32
      Hint = ''
      AutoSize = False
      Caption = 'Iptal nedenini yaziniz:'
      TabOrder = 0
    end
    object mmNeden: TUniMemo
      Left = 16
      Top = 56
      Width = 448
      Height = 160
      Hint = ''
      TabOrder = 1
    end
    object panBtn: TUniPanel
      Left = 0
      Top = 232
      Width = 480
      Height = 48
      Hint = ''
      Align = alBottom
      TabOrder = 2
      object btnTamam: TUniButton
        Left = 272
        Top = 8
        Width = 90
        Height = 32
        Hint = ''
        Caption = 'Tamam'
        TabOrder = 0
        OnClick = btnTamamClick
      end
      object btnVazgec: TUniButton
        Left = 374
        Top = 8
        Width = 90
        Height = 32
        Hint = ''
        Caption = 'Vazgec'
        TabOrder = 1
        OnClick = btnVazgecClick
      end
    end
  end
end
