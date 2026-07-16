object frmCrmGunlukOzet: TfrmCrmGunlukOzet
  Left = 0
  Top = 0
  ClientHeight = 700
  ClientWidth = 1100
  Caption = 'CRM - Gunluk Ozet'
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
    Width = 1100
    Height = 700
    Hint = ''
    Align = alClient
    TabOrder = 0
    BorderStyle = ubsNone
    Caption = ''
    Layout = 'vbox'
    LayoutConfig.Width = '100%'
    LayoutConfig.Height = '100%'
    object panTop: TUniPanel
      Left = 0
      Top = 0
      Width = 1100
      Height = 52
      Hint = ''
      TabOrder = 0
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      LayoutConfig.Width = '100%'
      object lblBas: TUniLabel
        Left = 12
        Top = 16
        Width = 55
        Height = 13
        Hint = ''
        Caption = 'Baslangic'
        TabOrder = 0
      end
      object dtBas: TUniDateTimePicker
        Left = 80
        Top = 12
        Width = 110
        Height = 24
        Hint = ''
        DateTime = 46109.000000000000000000
        DateFormat = 'dd/MM/yyyy'
        TimeFormat = 'HH:mm:ss'
        TabOrder = 1
        DisabledDates = <>
      end
      object lblBit: TUniLabel
        Left = 200
        Top = 16
        Width = 22
        Height = 13
        Hint = ''
        Caption = 'Bitis'
        TabOrder = 2
      end
      object dtBit: TUniDateTimePicker
        Left = 232
        Top = 12
        Width = 110
        Height = 24
        Hint = ''
        DateTime = 46109.000000000000000000
        DateFormat = 'dd/MM/yyyy'
        TimeFormat = 'HH:mm:ss'
        TabOrder = 3
        DisabledDates = <>
      end
      object btnGetir: TUniButton
        Left = 360
        Top = 10
        Width = 90
        Height = 30
        Hint = ''
        Caption = 'Getir'
        TabOrder = 4
        OnClick = btnGetirClick
      end
      object btnBugun: TUniButton
        Left = 460
        Top = 10
        Width = 90
        Height = 30
        Hint = ''
        Caption = 'Bugun'
        TabOrder = 5
        OnClick = btnBugunClick
      end
      object btnKapat: TUniButton
        Left = 560
        Top = 10
        Width = 90
        Height = 30
        Hint = ''
        Caption = 'Kapat'
        TabOrder = 6
        OnClick = btnKapatClick
      end
    end
    object panKpi: TUniPanel
      Left = 0
      Top = 52
      Width = 1100
      Height = 88
      Hint = ''
      TabOrder = 1
      BorderStyle = ubsNone
      Caption = ''
      Color = clWhite
      LayoutConfig.Width = '100%'
      LayoutConfig.Height = '88'
      object lblKpi1: TUniLabel
        Left = 16
        Top = 10
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Aktivite: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 0
      end
      object lblKpi2: TUniLabel
        Left = 360
        Top = 10
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Gorev: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 1
      end
      object lblKpi3: TUniLabel
        Left = 700
        Top = 10
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Plan: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 2
      end
      object lblKpi4: TUniLabel
        Left = 16
        Top = 40
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Tamamlanma: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 3
      end
      object lblKpi5: TUniLabel
        Left = 360
        Top = 40
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Netsis siparis: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 4
      end
      object lblKpi6: TUniLabel
        Left = 700
        Top = 40
        Width = 320
        Height = 18
        Hint = ''
        Caption = 'Rota ziyaret: -'
        ParentFont = False
        Font.Height = -13
        Font.Style = [fsBold]
        TabOrder = 5
      end
    end
    object pgc: TUniPageControl
      Left = 0
      Top = 140
      Width = 1100
      Height = 560
      Hint = ''
      ActivePage = tsGrafikler
      TabOrder = 2
      LayoutConfig.Flex = 1
      LayoutConfig.Width = '100%'
      LayoutConfig.Height = '100%'
      object tsGrafikler: TUniTabSheet
        Hint = ''
        Caption = 'Grafikler'
        Layout = 'fit'
        object urlChart: TUniURLFrame
          Left = 0
          Top = 0
          Width = 1092
          Height = 532
          Hint = ''
          TabOrder = 0
          ParentColor = False
          Color = clBtnFace
          LayoutConfig.Width = '100%'
          LayoutConfig.Height = '100%'
          ClientEvents.UniEvents.Strings = (
            
              'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'  config.name' +
              ' = '#39'urlChart'#39';'#13#10'}')
        end
      end
      object tsTablo: TUniTabSheet
        Hint = ''
        Caption = 'Plasiyer tablosu'
        Layout = 'fit'
        object grdPersonel: TUniDBGrid
          Left = 0
          Top = 0
          Width = 1092
          Height = 532
          Hint = ''
          DataSource = dsPersonel
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgConfirmDelete, dgAutoRefreshRow]
          WebOptions.Paged = False
          WebOptions.FetchAll = True
          LoadMask.Message = 'Yukleniyor...'
          LayoutConfig.Width = '100%'
          LayoutConfig.Height = '100%'
          TabOrder = 0
          Columns = <
            item
              FieldName = 'PERSONEL'
              Title.Caption = 'Personel'
              Width = 160
            end
            item
              FieldName = 'GOREV_TOPLAM'
              Title.Caption = 'Gorev'
              Width = 70
            end
            item
              FieldName = 'GOREV_TAMAM'
              Title.Caption = 'Tamam'
              Width = 70
            end
            item
              FieldName = 'GOREV_ACIK'
              Title.Caption = 'Acik'
              Width = 60
            end
            item
              FieldName = 'GOREV_GECIKEN'
              Title.Caption = 'Geciken'
              Width = 70
            end
            item
              FieldName = 'GOREV_PCT'
              Title.Caption = '%'
              Width = 60
            end
            item
              FieldName = 'BUGUN_KAPATAN'
              Title.Caption = 'Bugun kapatti'
              Width = 100
            end
            item
              FieldName = 'ZIYARET_TOPLAM'
              Title.Caption = 'Ziyaret'
              Width = 70
            end
            item
              FieldName = 'ZIYARET_TAMAM'
              Title.Caption = 'Ziy. tamam'
              Width = 80
            end
            item
              FieldName = 'ZIYARET_PCT'
              Title.Caption = 'Ziy. %'
              Width = 60
            end>
        end
      end
    end
  end
  object qPersonel: TUniQuery
    Left = 48
    Top = 480
  end
  object dsPersonel: TUniDataSource
    DataSet = qPersonel
    Left = 120
    Top = 480
  end
end
