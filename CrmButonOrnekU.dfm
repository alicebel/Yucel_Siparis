object frmCrmButonOrnek: TfrmCrmButonOrnek
  Left = 0
  Top = 0
  ClientHeight = 420
  ClientWidth = 720
  Caption = 'Buton Stili Ornegi'
  BorderStyle = bsNone
  OldCreateOrder = False
  MonitoredKeys.Keys = <>
  AlignmentControl = uniAlignmentClient
  Layout = 'fit'
  TextHeight = 15
  object rootPanel: TUniPanel
    Left = 0
    Top = 0
    Width = 720
    Height = 420
    Hint = ''
    Align = alClient
    TabOrder = 0
    BorderStyle = ubsNone
    Caption = ''
    Color = clWhite
    Layout = 'vbox'
    LayoutConfig.Width = '100%'
    LayoutConfig.Height = '100%'
    object lblBaslik: TUniLabel
      Left = 16
      Top = 12
      Width = 400
      Height = 20
      Hint = ''
      Caption = 'Buton stilleri: Eski (kare) vs Yeni (8px yuvarlak, italic yok)'
      ParentFont = False
      Font.Height = -15
      Font.Style = [fsBold]
      TabOrder = 0
      LayoutConfig.Width = '100%'
      LayoutConfig.Margin = '12 12 8 12'
    end
    object lblEski: TUniLabel
      Left = 16
      Top = 44
      Width = 120
      Height = 15
      Hint = ''
      Caption = 'Eski stil (kare)'
      TabOrder = 1
      LayoutConfig.Margin = '12 4 4 12'
    end
    object panEski: TUniPanel
      Left = 16
      Top = 68
      Width = 680
      Height = 48
      Hint = ''
      TabOrder = 2
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      Layout = 'hbox'
      LayoutConfig.Width = '100%'
      LayoutConfig.Margin = '8 12 8 12'
      object btnEskiYeni: TUniButton
        Left = 8
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Yeni'
        TabOrder = 0
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnOrnekEskiYeni";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnEskiKaydet: TUniButton
        Left = 116
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kaydet'
        TabOrder = 1
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnOrnekEskiKaydet";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnEskiSil: TUniButton
        Left = 224
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Sil'
        TabOrder = 2
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnOrnekEskiSil";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnEskiKapat: TUniButton
        Left = 332
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kapat'
        TabOrder = 3
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnOrnekEskiKapat";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
    end
    object lblYeni: TUniLabel
      Left = 16
      Top = 128
      Width = 160
      Height = 15
      Hint = ''
      Caption = 'Yeni stil (yuvarlak 8px)'
      TabOrder = 3
      LayoutConfig.Margin = '12 4 4 12'
    end
    object panYeni: TUniPanel
      Left = 16
      Top = 152
      Width = 680
      Height = 48
      Hint = ''
      TabOrder = 4
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      Layout = 'hbox'
      LayoutConfig.Width = '100%'
      LayoutConfig.Margin = '8 12 8 12'
      object btnYeniYeni: TUniButton
        Left = 8
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Yeni'
        TabOrder = 0
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnYeni";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnYeniKaydet: TUniButton
        Left = 116
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kaydet'
        TabOrder = 1
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnKaydet";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnYeniSil: TUniButton
        Left = 224
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Sil'
        TabOrder = 2
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnSil";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
      object btnYeniKapat: TUniButton
        Left = 332
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kapat'
        TabOrder = 3
        ClientEvents.UniEvents.Strings = (
          'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnKapat";'#13#10'}')
        LayoutConfig.Margin = '8 8 8 8'
      end
    end
    object btnKapat: TUniButton
      Left = 16
      Top = 220
      Width = 120
      Height = 32
      Hint = ''
      Caption = 'Kapat'
      TabOrder = 5
      ClientEvents.UniEvents.Strings = (
        'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.cls="btnKapat";'#13#10'}')
      LayoutConfig.Margin = '12 12 12 12'
      OnClick = btnKapatClick
    end
  end
end
