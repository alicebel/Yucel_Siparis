object frmCrmMusteriGecmis: TfrmCrmMusteriGecmis
  Left = 0
  Top = 0
  ClientHeight = 680
  ClientWidth = 1180
  Caption = 'CRM - Musteri/Potansiyel Gecmis'
  OnShow = UniFormShow
  BorderStyle = bsNone
  OldCreateOrder = False
  MonitoredKeys.Keys = <>
  AlignmentControl = uniAlignmentClient
  Layout = 'fit'
  TextHeight = 15
  object rootPanel: TUniPanel
    Left = 0
    Top = 0
    Width = 1180
    Height = 680
    Hint = ''
    Align = alClient
    TabOrder = 0
    BorderStyle = ubsNone
    Caption = ''
    Layout = 'vbox'
    object pnlTop: TUniPanel
      Left = 0
      Top = 0
      Width = 1180
      Height = 56
      Hint = ''
      TabOrder = 0
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      LayoutConfig.Width = '100%'
      object lblCari: TUniLabel
        Left = 12
        Top = 18
        Width = 53
        Height = 17
        Hint = ''
        Caption = 'Cari Kod'
        TabOrder = 1
      end
      object edCariKod: TUniEdit
        Left = 72
        Top = 14
        Width = 150
        Height = 27
        Hint = ''
        Text = ''
        TabOrder = 2
      end
      object lblPot: TUniLabel
        Left = 238
        Top = 18
        Width = 82
        Height = 17
        Hint = ''
        Caption = 'Potansiyel ID'
        TabOrder = 3
      end
      object edPotansiyelId: TUniEdit
        Left = 326
        Top = 14
        Width = 90
        Height = 27
        Hint = ''
        Text = ''
        TabOrder = 4
      end
      object btnListele: TUniButton
        Left = 430
        Top = 12
        Width = 100
        Height = 30
        Hint = ''
        Caption = 'Listele'
        TabOrder = 5
        OnClick = btnListeleClick
      end
      object btnAc: TUniButton
        Left = 536
        Top = 12
        Width = 100
        Height = 30
        Hint = ''
        Caption = 'Kaydi Ac'
        TabOrder = 6
        OnClick = btnAcClick
      end
      object btnKapat: TUniButton
        Left = 1080
        Top = 0
        Width = 100
        Height = 56
        Hint = ''
        Caption = 'Kapat'
        Align = alRight
        TabOrder = 7
        OnClick = btnKapatClick
      end
    end
    object pcMain: TUniPageControl
      Left = 0
      Top = 56
      Width = 1180
      Height = 624
      Hint = ''
      ActivePage = tabAktivite
      Align = alClient
      TabOrder = 1
      object tabAktivite: TUniTabSheet
        Hint = ''
        Caption = 'Aktivite Gecmisi'
        object grdAkt: TUniDBGrid
          Left = 0
          Top = 0
          Width = 1172
          Height = 593
          Hint = ''
          DataSource = dsAkt
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgTabs, dgCancelOnExit]
          ReadOnly = True
          WebOptions.Paged = False
          WebOptions.FetchAll = True
          Align = alClient
          TabOrder = 0
          OnAjaxEvent = grdAktAjaxEvent
        end
      end
      object tabGorev: TUniTabSheet
        Hint = ''
        Caption = 'Gorev Gecmisi'
        object grdGorev: TUniDBGrid
          Left = 0
          Top = 0
          Width = 1172
          Height = 593
          Hint = ''
          DataSource = dsGorev
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgTabs, dgCancelOnExit]
          ReadOnly = True
          WebOptions.Paged = False
          WebOptions.FetchAll = True
          Align = alClient
          TabOrder = 0
          OnAjaxEvent = grdGorevAjaxEvent
        end
      end
      object tabLog: TUniTabSheet
        Hint = ''
        Caption = 'Degisim Tarihcesi'
        object grdLog: TUniDBGrid
          Left = 0
          Top = 0
          Width = 1172
          Height = 593
          Hint = ''
          DataSource = dsLog
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgTabs, dgCancelOnExit]
          ReadOnly = True
          WebOptions.Paged = False
          WebOptions.FetchAll = True
          Align = alClient
          TabOrder = 0
          OnAjaxEvent = grdLogAjaxEvent
        end
      end
      object tabRef: TUniTabSheet
        Hint = ''
        Caption = 'Teklif/Siparis Ref.'
        object grdRef: TUniDBGrid
          Left = 0
          Top = 0
          Width = 1172
          Height = 593
          Hint = ''
          DataSource = dsRef
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgTabs, dgCancelOnExit]
          ReadOnly = True
          WebOptions.Paged = False
          WebOptions.FetchAll = True
          Align = alClient
          TabOrder = 0
          OnAjaxEvent = grdRefAjaxEvent
        end
      end
    end
  end
  object qAkt: TUniQuery
    Connection = frmDM.conAsya
    Left = 752
    Top = 112
  end
  object qGorev: TUniQuery
    Connection = frmDM.conAsya
    Left = 784
    Top = 112
  end
  object qLog: TUniQuery
    Connection = frmDM.conAsya
    Left = 816
    Top = 112
  end
  object qRef: TUniQuery
    Connection = frmDM.conAsya
    Left = 848
    Top = 112
  end
  object dsAkt: TUniDataSource
    DataSet = qAkt
    Left = 752
    Top = 144
  end
  object dsGorev: TUniDataSource
    DataSet = qGorev
    Left = 784
    Top = 144
  end
  object dsLog: TUniDataSource
    DataSet = qLog
    Left = 816
    Top = 144
  end
  object dsRef: TUniDataSource
    DataSet = qRef
    Left = 848
    Top = 144
  end
end

