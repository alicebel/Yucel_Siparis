object frmCrmIsPlan: TfrmCrmIsPlan
  Left = 0
  Top = 0
  ClientHeight = 640
  ClientWidth = 1180
  Caption = 'CRM - Is/Gorev Plani'
  OnShow = UniFormShow
  BorderStyle = bsNone
  OldCreateOrder = False
  MonitoredKeys.Keys = <>
  OnCreate = UniFormCreate
  OnDestroy = UniFormDestroy
  AlignmentControl = uniAlignmentClient
  Layout = 'fit'
  TextHeight = 15
  object rootPanel: TUniPanel
    Left = 0
    Top = 0
    Width = 1180
    Height = 640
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
      Width = 1180
      Height = 128
      Hint = ''
      TabOrder = 0
      BorderStyle = ubsNone
      Caption = ''
      Color = 15790320
      LayoutConfig.Width = '100%'
      object lblBaslik: TUniLabel
        Left = 12
        Top = 14
        Width = 34
        Height = 15
        Hint = ''
        Caption = 'Baslik'
        TabOrder = 0
      end
      object edBaslik: TUniEdit
        Left = 60
        Top = 10
        Width = 300
        Height = 24
        Hint = ''
        Text = ''
        TabOrder = 1
      end
      object lblPlanTar: TUniLabel
        Left = 378
        Top = 14
        Width = 55
        Height = 15
        Hint = ''
        Caption = 'Plan tarihi'
        TabOrder = 2
      end
      object dtPlan: TUniDateTimePicker
        Left = 442
        Top = 10
        Width = 110
        Height = 24
        Hint = ''
        DateTime = 46109.000000000000000000
        DateFormat = 'dd/MM/yyyy'
        TimeFormat = 'HH:mm:ss'
        TabOrder = 3
        DisabledDates = <>
      end
      object lblPersonel: TUniLabel
        Left = 570
        Top = 14
        Width = 47
        Height = 15
        Hint = ''
        Caption = 'Personel'
        TabOrder = 4
      end
      object lkPersonel: TUniDBLookupComboBox
        Left = 628
        Top = 10
        Width = 190
        Height = 24
        Hint = ''
        ListField = 'KullaniciAd'
        ListSource = dsKullanici
        KeyField = 'KullaniciID'
        ListFieldIndex = 0
        TabOrder = 5
        Color = clWindow
      end
      object lblDurum: TUniLabel
        Left = 840
        Top = 14
        Width = 100
        Height = 15
        Hint = ''
        Caption = 'Durum: TASLAK'
        ParentFont = False
        Font.Height = -12
        Font.Style = [fsBold]
        TabOrder = 6
      end
      object lblSoruSet: TUniLabel
        Left = 12
        Top = 52
        Width = 47
        Height = 15
        Hint = ''
        Caption = 'Soru seti'
        TabOrder = 7
      end
      object cbSoruSet: TUniComboBox
        Left = 60
        Top = 48
        Width = 300
        Height = 24
        Hint = ''
        Style = csDropDownList
        Text = ''
        TabOrder = 8
      end
      object lblSure: TUniLabel
        Left = 378
        Top = 52
        Width = 90
        Height = 15
        Hint = ''
        Caption = 'Arama suresi (dk)'
        TabOrder = 9
      end
      object edSureDk: TUniEdit
        Left = 478
        Top = 48
        Width = 50
        Height = 24
        Hint = ''
        Text = '15'
        TabOrder = 10
      end
      object lblMesai: TUniLabel
        Left = 570
        Top = 52
        Width = 90
        Height = 15
        Hint = ''
        Caption = 'Mesai (bas / bit)'
        TabOrder = 11
      end
      object edMesaiBas: TUniEdit
        Left = 668
        Top = 48
        Width = 55
        Height = 24
        Hint = ''
        Text = '09:00'
        TabOrder = 12
      end
      object edMesaiBit: TUniEdit
        Left = 728
        Top = 48
        Width = 55
        Height = 24
        Hint = ''
        Text = '18:00'
        TabOrder = 13
      end
      object lblMola: TUniLabel
        Left = 810
        Top = 52
        Width = 85
        Height = 15
        Hint = ''
        Caption = 'Mola (bas / bit)'
        TabOrder = 14
      end
      object edMolaBas: TUniEdit
        Left = 902
        Top = 48
        Width = 55
        Height = 24
        Hint = ''
        Text = '12:30'
        TabOrder = 15
      end
      object edMolaBit: TUniEdit
        Left = 962
        Top = 48
        Width = 55
        Height = 24
        Hint = ''
        Text = '13:30'
        TabOrder = 16
      end
      object lblAktiviteTip: TUniLabel
        Left = 12
        Top = 90
        Width = 65
        Height = 15
        Hint = ''
        Caption = 'Aktivite tipi'
        TabOrder = 17
      end
      object cbAktiviteTip: TUniComboBox
        Left = 90
        Top = 86
        Width = 270
        Height = 24
        Hint = 'Olusturulacak gorevin aktivite tipi'
        Style = csDropDownList
        Text = ''
        TabOrder = 18
        OnChange = cbAktiviteTipChange
      end
    end
    object pnlToolbar: TUniPanel
      Left = 0
      Top = 92
      Width = 1180
      Height = 48
      Hint = ''
      TabOrder = 1
      BorderStyle = ubsNone
      Caption = ''
      Color = 10865101
      LayoutConfig.Width = '100%'
      object btnCariEkle: TUniButton
        Left = 12
        Top = 8
        Width = 120
        Height = 32
        Hint = ''
        Caption = 'Cari ekle'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 0
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnCariEkleClick
      end
      object btnPotEkle: TUniButton
        Left = 140
        Top = 8
        Width = 130
        Height = 32
        Hint = ''
        Caption = 'Potansiyel ekle'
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
        OnClick = btnPotEkleClick
      end
      object btnSatirSil: TUniButton
        Left = 278
        Top = 8
        Width = 90
        Height = 32
        Hint = ''
        Caption = 'Satir sil'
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
        OnClick = btnSatirSilClick
      end
      object btnZamanHesapla: TUniButton
        Left = 376
        Top = 8
        Width = 130
        Height = 32
        Hint = 'Personelin mevcut gorevleri, mesai, mola ve hafta sonu dikkate alinir'
        Caption = 'Zaman hesapla'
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
        OnClick = btnZamanHesaplaClick
      end
      object btnKaydet: TUniButton
        Left = 514
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Kaydet'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 4
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'primary'#39';'#13#10'}')
        OnClick = btnKaydetClick
      end
      object btnOnayaGonder: TUniButton
        Left = 622
        Top = 8
        Width = 130
        Height = 32
        Hint = ''
        Caption = 'Onaya gonder'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 5
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'primary'#39';'#13#10'}')
        OnClick = btnOnayaGonderClick
      end
      object btnOnayla: TUniButton
        Left = 760
        Top = 8
        Width = 100
        Height = 32
        Hint = ''
        Caption = 'Onayla'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 6
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'primary'#39';'#13#10'}')
        OnClick = btnOnaylaClick
      end
      object btnGorevOlustur: TUniButton
        Left = 868
        Top = 8
        Width = 130
        Height = 32
        Hint = ''
        Caption = 'Gorevleri olustur'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 7
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'primary'#39';'#13#10'}')
        OnClick = btnGorevOlusturClick
      end
      object btnKapat: TUniButton
        Left = 1068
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
        TabOrder = 8
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      sender.' +
            'xtype = '#39'button'#39';'#13#10'      sender.ui = '#39'secondary'#39';'#13#10'}')
        OnClick = btnKapatClick
      end
    end
    object grd: TUniDBGrid
      Left = 0
      Top = 140
      Width = 1180
      Height = 500
      Hint = ''
      DataSource = dsGrid
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgAutoRefreshRow]
      ReadOnly = True
      WebOptions.Paged = False
      WebOptions.FetchAll = True
      LoadMask.Message = 'Yukleniyor...'
      LayoutConfig.Flex = 1
      LayoutConfig.Width = '100%'
      LayoutConfig.Height = '100%'
      TabOrder = 2
      Columns = <
        item
          FieldName = 'SIRA'
          Title.Caption = 'Sira'
          Width = 45
        end
        item
          FieldName = 'TIP'
          Title.Caption = 'Tip'
          Width = 80
        end
        item
          FieldName = 'KOD'
          Title.Caption = 'Kod'
          Width = 100
        end
        item
          FieldName = 'UNVAN'
          Title.Caption = 'Unvan'
          Width = 320
        end
        item
          FieldName = 'TELEFON'
          Title.Caption = 'Telefon'
          Width = 120
        end
        item
          FieldName = 'PLAN_BAS'
          Title.Caption = 'Plan baslangic'
          Width = 130
        end
        item
          FieldName = 'PLAN_BIT'
          Title.Caption = 'Plan bitis'
          Width = 130
        end
        item
          FieldName = 'GOREV'
          Title.Caption = 'Gorev no'
          Width = 80
        end>
    end
  end
  object qGrid: TUniQuery
    Connection = frmDM.conAsya
    Left = 900
    Top = 400
  end
  object dsGrid: TUniDataSource
    DataSet = qGrid
    Left = 932
    Top = 400
  end
  object qExec: TUniQuery
    Connection = frmDM.conAsya
    Left = 964
    Top = 400
  end
  object qTmp: TUniQuery
    Connection = frmDM.conAsya
    Left = 996
    Top = 400
  end
  object qKullanici: TUniQuery
    Connection = frmDM.conAsya
    Left = 1028
    Top = 400
  end
  object dsKullanici: TUniDataSource
    DataSet = qKullanici
    Left = 1060
    Top = 400
  end
  object saOnayGorev: TUniSweetAlert
    Title = 'Gorev olustur'
    Text = 'Gorevler olusturulsun mu?'
    ConfirmButtonText = 'Evet, olustur'
    CancelButtonText = 'Simdi degil'
    AlertType = atQuestion
    Padding = 20
    ShowCancelButton = True
    OnConfirm = saOnayGorevConfirm
    Left = 868
    Top = 400
  end
end
