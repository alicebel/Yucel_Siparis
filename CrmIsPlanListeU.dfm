object frmCrmIsPlanListe: TfrmCrmIsPlanListe
  Left = 0
  Top = 0
  ClientHeight = 560
  ClientWidth = 1000
  Caption = 'CRM - Is plani listesi'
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
    Width = 1000
    Height = 560
    Hint = ''
    Align = alClient
    TabOrder = 0
    BorderStyle = ubsNone
    Caption = ''
    Layout = 'vbox'
    object pnlToolbar: TUniPanel
      Left = 0
      Top = 0
      Width = 1000
      Height = 48
      Hint = ''
      TabOrder = 0
      BorderStyle = ubsNone
      Caption = ''
      Color = 10865101
      LayoutConfig.Width = '100%'
      object btnListele: TUniButton
        Left = 12
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Listele'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 0
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'primary'#39';'#13#10'}')
        OnClick = btnListeleClick
      end
      object btnYeni: TUniButton
        Left = 120
        Top = 8
        Width = 120
        Height = 32
        Hint = ''
        Caption = 'Yeni is plani'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 1
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnYeniClick
      end
      object btnAc: TUniButton
        Left = 248
        Top = 8
        Width = 120
        Height = 32
        Hint = ''
        Caption = 'Kayd'#305' a'#231
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 2
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnAcClick
      end
      object btnSil: TUniButton
        Left = 376
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Sil'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 3
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnSilClick
      end
      object btnKapat: TUniButton
        Left = 888
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kapat'
        Align = alRight
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 4
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnKapatClick
      end
    end
    object panFilt: TUniPanel
      Left = 0
      Top = 48
      Width = 1000
      Height = 64
      Hint = ''
      TabOrder = 1
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      LayoutConfig.Width = '100%'
      object lblFiltBaslik: TUniLabel
        Left = 12
        Top = 16
        Width = 80
        Height = 17
        Hint = ''
        Caption = 'Ba'#351'l'#305'k filtre'
        TabOrder = 0
      end
      object edFiltBaslik: TUniEdit
        Left = 96
        Top = 12
        Width = 280
        Height = 27
        Hint = ''
        Text = ''
        TabOrder = 1
      end
      object lblFiltDurum: TUniLabel
        Left = 392
        Top = 16
        Width = 34
        Height = 17
        Hint = ''
        Caption = 'Durum'
        TabOrder = 2
      end
      object cbFiltDurum: TUniComboBox
        Left = 440
        Top = 12
        Width = 160
        Height = 27
        Hint = ''
        Style = csDropDownList
        Text = ''
        TabOrder = 3
      end
      object lblFiltTarih: TUniLabel
        Left = 616
        Top = 16
        Width = 31
        Height = 17
        Hint = ''
        Caption = 'Tarih'
        TabOrder = 4
      end
      object dtFiltBas: TUniDateTimePicker
        Left = 656
        Top = 12
        Width = 110
        Height = 27
        Hint = ''
        DateTime = 45972.000000000000000000
        DateFormat = 'dd/MM/yyyy'
        TimeFormat = 'HH:mm:ss'
        TabOrder = 5
      end
      object dtFiltBit: TUniDateTimePicker
        Left = 774
        Top = 12
        Width = 110
        Height = 27
        Hint = ''
        DateTime = 45972.000000000000000000
        DateFormat = 'dd/MM/yyyy'
        TimeFormat = 'HH:mm:ss'
        TabOrder = 6
      end
    end
    object grd: TUniDBGrid
      Left = 0
      Top = 112
      Width = 1000
      Height = 448
      Hint = ''
      DataSource = dsList
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgTabs, dgCancelOnExit, dgAutoRefreshRow]
      ReadOnly = True
      WebOptions.Paged = False
      WebOptions.FetchAll = True
      LoadMask.Message = 'Y'#252'kleniyor...'
      LayoutConfig.Flex = 1
      LayoutConfig.Height = '100%'
      LayoutConfig.Width = '100%'
      ClientEvents.UniEvents.Strings = (
        
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.force' +
            'Fit = true;'#13#10'}')
      TabOrder = 2
      OnAjaxEvent = grdAjaxEvent
      Columns = <
        item
          FieldName = 'IS_PLAN_ID'
          Title.Caption = 'ID'
          Width = 55
        end
        item
          FieldName = 'BASLIK'
          Title.Caption = 'Ba'#351'l'#305'k'
          Width = 260
        end
        item
          FieldName = 'DURUM'
          Title.Caption = 'Durum'
          Width = 100
        end
        item
          FieldName = 'PLAN_TARIHI'
          Title.Caption = 'Plan tarihi'
          Width = 100
        end
        item
          FieldName = 'ATANAN'
          Title.Caption = 'Atanan'
          Width = 120
        end
        item
          FieldName = 'OLUSTURAN'
          Title.Caption = 'Olu'#351'turan'
          Width = 100
        end
        item
          FieldName = 'MUSTERI_SAY'
          Title.Caption = 'M'#252#351'teri'
          Width = 60
        end
        item
          FieldName = 'GOREV_SAY'
          Title.Caption = 'G'#246'rev'
          Width = 60
        end
        item
          FieldName = 'ARAMA_SURE_DK'
          Title.Caption = 'S'#252're (dk)'
          Width = 65
        end
        item
          FieldName = 'OLUSTURMA_UTC'
          Title.Caption = 'Olu'#351'turma'
          Width = 130
        end>
    end
  end
  object qList: TUniQuery
    Connection = frmDM.conAsya
    Left = 840
    Top = 360
  end
  object dsList: TUniDataSource
    DataSet = qList
    Left = 872
    Top = 360
  end
  object qExec: TUniQuery
    Connection = frmDM.conAsya
    Left = 808
    Top = 360
  end
  object saSil: TUniSweetAlert
    Title = 'Is plani sil'
    Text = 'Se'#231'ili is plani silinecek; ba'#287'l'#305' g'#246'revler IPTAL durumuna al'#305'nacak. Emin misiniz?'
    ConfirmButtonText = 'Evet, sil'
    CancelButtonText = #304'ptal'
    AlertType = atQuestion
    Padding = 20
    ShowCancelButton = True
    OnConfirm = saSilConfirm
    Left = 776
    Top = 360
  end
  object saSilOk: TUniSweetAlert
    Title = 'Title'
    TitleText = 'Silme '#304#351'lemi Ba'#351'ar'#305'l'#305'.'
    ConfirmButtonText = 'Tamam'
    CancelButtonText = 'Cancel'
    Padding = 20
    Left = 744
    Top = 360
  end
end
