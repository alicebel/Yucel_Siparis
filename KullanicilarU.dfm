object frmKullanicilar: TfrmKullanicilar
  Left = 0
  Top = 0
  ClientHeight = 770
  ClientWidth = 1168
  Caption = 'frmKullanicilar'
  OnShow = UniFormShow
  BorderStyle = bsNone
  OldCreateOrder = False
  MonitoredKeys.Keys = <>
  AlignmentControl = uniAlignmentClient
  Layout = 'fit'
  PixelsPerInch = 96
  TextHeight = 13
  object UniContainerPanel1: TUniContainerPanel
    Left = -6
    Top = 8
    Width = 1151
    Height = 705
    Hint = ''
    ParentColor = False
    TabOrder = 0
    Layout = 'vbox'
    object UniPanel2: TUniPanel
      Left = 31
      Top = 11
      Width = 938
      Height = 32
      Hint = ''
      TabOrder = 1
      BorderStyle = ubsNone
      Caption = ''
      Color = 6309686
      Layout = 'hbox'
      LayoutConfig.Width = '100%'
      object UniButton1: TUniButton
        Left = 20
        Top = 4
        Width = 110
        Height = 25
        Hint = ''
        Caption = 'Yeni Kullan'#305'c'#305
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 2
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnYeni";'#13#10'}')
        LayoutConfig.Margin = '3 5 3 3'
        OnClick = UniButton1Click
      end
      object bntKaydet: TUniButton
        Left = 136
        Top = 3
        Width = 100
        Height = 25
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
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnKaydet";'#13#10'}')
        ScreenMask.Enabled = True
        LayoutConfig.Margin = '3 5 3 3'
        OnClick = bntKaydetClick
      end
      object btnDuzenle: TUniButton
        Left = 251
        Top = 3
        Width = 100
        Height = 25
        Hint = ''
        Caption = 'D'#252'zenle'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 5
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnDuzenle";'#13#10'}')
        LayoutConfig.Margin = '3 5 3 3'
        OnClick = btnDuzenleClick
      end
      object btnSil: TUniButton
        Left = 389
        Top = 4
        Width = 100
        Height = 25
        Hint = ''
        Caption = 'Kullan'#305'c'#305' Sil'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 3
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnSil";'#13#10'}')
        ScreenMask.Enabled = True
        LayoutConfig.Margin = '3 5 3 3'
        OnClick = btnSilClick
      end
      object UniButton2: TUniButton
        Left = 608
        Top = 3
        Width = 100
        Height = 25
        Hint = ''
        Caption = 'Kapat'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 1
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnKapat";'#13#10'}')
        LayoutConfig.Margin = '3 5 3 3'
        OnClick = UniButton2Click
      end
    end
    object UniPanel1: TUniPanel
      Left = 31
      Top = 60
      Width = 938
      Height = 100
      Hint = ''
      Visible = False
      TabOrder = 3
      Title = 'Arama'
      Caption = ''
      Collapsible = True
      Layout = 'hbox'
      LayoutConfig.Width = '100%'
      object edRenkKod: TUniEdit
        Left = 20
        Top = 40
        Width = 250
        Hint = ''
        Text = ''
        TabOrder = 1
        ClearButton = True
        FieldLabel = 'Fi'#351' Grup Kodu, Renk Kodu, Renk Ad'#305
        FieldLabelAlign = laTop
        LayoutConfig.Margin = '2 3 1 10'
      end
      object btnListele: TUniButton
        Left = 307
        Top = 19
        Width = 100
        Height = 50
        Hint = ''
        Caption = 'Listele'
        ParentFont = False
        Font.Charset = TURKISH_CHARSET
        Font.Color = clWhite
        Font.Height = -13
        Font.Name = 'Segoe UI Semibold'
        Font.Style = [fsBold]
        TabOrder = 2
        ClientEvents.UniEvents.Strings = (
          
            'beforeInit=function beforeInit(sender, config)'#13#10'{'#13#10'      config.' +
            'cls="btnListele";'#13#10'}')
        LayoutConfig.Margin = '5 5 3 10'
      end
      object UniSimplePanel4: TUniSimplePanel
        Left = 429
        Top = 19
        Width = 170
        Height = 59
        Hint = ''
        ParentColor = False
        TabOrder = 3
        Layout = 'vbox'
        LayoutConfig.Margin = '0 0 0 75'
        object cbGrupla: TUniComboBox
          Left = 3
          Top = 16
          Width = 145
          Hint = ''
          Text = ''
          Items.Strings = (
            'Fi'#351' Grup Kodu'
            'Liste')
          ItemIndex = 1
          TabOrder = 1
          LayoutConfig.Width = '100%'
          LayoutConfig.Margin = '2 3 1 3'
          FieldLabel = 'Grup Ad'#305
          FieldLabelAlign = laTop
          IconItems = <>
        end
      end
    end
    object UniSimplePanel2: TUniSimplePanel
      Left = 31
      Top = 185
      Width = 1082
      Height = 472
      Hint = ''
      ParentColor = False
      TabOrder = 2
      Layout = 'hbox'
      LayoutConfig.Flex = 1
      LayoutConfig.Height = '100%'
      LayoutConfig.Width = '100%'
      object UniDBGrid1: TUniDBGrid
        Left = 32
        Top = 32
        Width = 993
        Height = 409
        Hint = ''
        ClientEvents.ExtEvents.Strings = (
          
            'edit=function edit(editor, context, eOpts)'#13#10'{'#13#10'  function _post ' +
            '() {    '#13#10'    ajaxRequest(editor.grid, '#39'_post'#39', []);'#13#10'  }'#13#10'  set' +
            'Timeout(_post, 200);'#13#10'}'
          
            'reconfigure=function reconfigure(sender, store, columns, oldStor' +
            'e, oldColumns, eOpts)'#13#10'{'#13#10'  columns[2].renderer = function(v) {'#13 +
            #10'    return "*********"'#13#10'  }'#13#10'}')
        ClicksToEdit = 1
        DataSource = dsKullanici
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgConfirmDelete, dgTabs, dgCancelOnExit, dgAutoRefreshRow]
        WebOptions.Paged = False
        Grouping.ShowCaption = False
        LoadMask.Message = 'Loading data...'
        LayoutConfig.Flex = 1
        LayoutConfig.Height = '100%'
        LayoutConfig.Width = '100%'
        LayoutConfig.Margin = '3 3 3 3'
        TabOrder = 1
        Summary.Enabled = True
        Summary.GrandTotal = True
        Summary.GrandTotalAlign = taBottom
        Columns = <
          item
            FieldName = 'KullaniciID'
            Title.Caption = 'ID'
            Width = 41
            ReadOnly = True
          end
          item
            FieldName = 'KullaniciAd'
            Title.Caption = 'Kullan'#305'c'#305' Ad'#305
            Width = 100
          end
          item
            FieldName = 'KullaniciSifre'
            Title.Caption = #350'ifre'
            Width = 100
          end
          item
            FieldName = 'LKullaniciGrup'
            Title.Caption = 'Kullan'#305'c'#305' Grubu'
            Width = 120
          end
          item
            FieldName = 'KullaniciDepoID'
            Title.Caption = 'Kullan'#305'c'#305' Depo'
            Width = 120
          end
          item
            FieldName = 'NetsisSirketKodu'
            Title.Caption = 'Netsis '#350'irket Kodu'
            Width = 130
          end
          item
            FieldName = 'NetsisSubeKodu'
            Title.Caption = 'Netsis '#350'ube'
            Width = 75
          end
          item
            FieldName = 'NetsisDepoKodu'
            Title.Caption = 'Netsis Depo'
            Width = 75
          end
          item
            FieldName = 'Skin'
            Title.Caption = 'Skin'
            Width = 100
          end
          item
            FieldName = 'NetsisPlasiyerKodu'
            Title.Caption = 'Netsis Pla. Kodu'
            Width = 100
          end
          item
            FieldName = 'DovizTakipHangisi'
            Title.Caption = 'DovizTakipHangisi'
            Width = 89
          end
          item
            FieldName = 'EPOSTA'
            Title.Caption = 'E-Posta'
            Width = 180
          end
          item
            FieldName = 'LUstYonetici'
            Title.Caption = #220'st Y'#246'netici'
            Width = 140
            Editor = cmbUstYonetici
          end>
      end
    end
  end
  object UniHiddenPanel1: TUniHiddenPanel
    Left = 816
    Top = 304
    Width = 184
    Height = 297
    Hint = ''
    Visible = True
    object edSifre: TUniDBEdit
      Left = 24
      Top = 27
      Width = 121
      Height = 22
      Hint = ''
      DataField = 'KullaniciSifre'
      DataSource = dsKullanici
      PasswordChar = '*'
      TabOrder = 1
    end
    object UniDBLookupComboBox1: TUniDBLookupComboBox
      Left = 16
      Top = 72
      Width = 145
      Hint = ''
      ListField = 'KullaniciGrupAd'
      ListSource = dsKullaniciGrup
      KeyField = 'KullaniciGrupID'
      ListFieldIndex = 0
      TabOrder = 2
      Color = clWindow
    end
    object cmbUstYonetici: TUniDBLookupComboBox
      Left = 16
      Top = 112
      Width = 145
      Hint = ''
      DataField = 'UST_YONETICI_ID'
      DataSource = dsKullanici
      ListField = 'KullaniciAd'
      ListSource = dsUstYonetici
      KeyField = 'KullaniciID'
      ListFieldIndex = 0
      TabOrder = 3
      Color = clWindow
    end
  end
  object qKullanici: TUniQuery
    Connection = frmDM.conAsya
    SQL.Strings = (
      'select KullaniciID, KullaniciAd, KullaniciSifre, KullaniciGrupID, KullaniciDepoID,'
      'Skin, NetsisSirketKodu, NetsisSubeKodu, NetsisDepoKodu, NetsisPlasiyerKodu,'
      'DovizTakipHangisi, EPOSTA, UST_YONETICI_ID'
      'from Kullanici')
    Left = 168
    Top = 304
    object qKullaniciKullaniciID: TIntegerField
      AutoGenerateValue = arAutoInc
      FieldName = 'KullaniciID'
      ReadOnly = True
      Required = True
    end
    object qKullaniciKullaniciAd: TStringField
      FieldName = 'KullaniciAd'
      Required = True
      Size = 50
    end
    object qKullaniciKullaniciSifre: TStringField
      FieldName = 'KullaniciSifre'
      Required = True
      Size = 50
    end
    object qKullaniciKullaniciGrupID: TIntegerField
      FieldName = 'KullaniciGrupID'
      Required = True
    end
    object qKullaniciKullaniciDepoID: TIntegerField
      FieldName = 'KullaniciDepoID'
    end
    object qKullaniciSkin: TStringField
      FieldName = 'Skin'
      Size = 255
    end
    object qKullaniciNetsisSirketKodu: TStringField
      FieldName = 'NetsisSirketKodu'
      Size = 50
    end
    object qKullaniciNetsisSubeKodu: TIntegerField
      FieldName = 'NetsisSubeKodu'
    end
    object qKullaniciNetsisDepoKodu: TIntegerField
      FieldName = 'NetsisDepoKodu'
    end
    object qKullaniciLKullaniciGrup: TStringField
      FieldKind = fkLookup
      FieldName = 'LKullaniciGrup'
      LookupDataSet = qKullaniciGrup
      LookupKeyFields = 'KullaniciGrupID'
      LookupResultField = 'KullaniciGrupAd'
      KeyFields = 'KullaniciGrupID'
      Lookup = True
    end
    object qKullaniciNetsisPlasiyerKodu: TStringField
      FieldName = 'NetsisPlasiyerKodu'
      Size = 50
    end
    object qKullaniciDovizTakipHangisi: TSmallintField
      FieldName = 'DovizTakipHangisi'
    end
    object qKullaniciEPOSTA: TStringField
      FieldName = 'EPOSTA'
      Size = 255
    end
    object qKullaniciUST_YONETICI_ID: TIntegerField
      FieldName = 'UST_YONETICI_ID'
    end
    object qKullaniciLUstYonetici: TStringField
      FieldKind = fkLookup
      FieldName = 'LUstYonetici'
      LookupDataSet = qUstYonetici
      LookupKeyFields = 'KullaniciID'
      LookupResultField = 'KullaniciAd'
      KeyFields = 'UST_YONETICI_ID'
      Lookup = True
    end
  end
  object dsKullanici: TUniDataSource
    DataSet = qKullanici
    Left = 168
    Top = 360
  end
  object qKullaniciGrup: TUniQuery
    Connection = frmDM.conAsya
    SQL.Strings = (
      'select * from KullaniciGrup')
    Active = True
    Left = 256
    Top = 368
    object qKullaniciGrupKullaniciGrupID: TIntegerField
      AutoGenerateValue = arAutoInc
      FieldName = 'KullaniciGrupID'
      ReadOnly = True
      Required = True
    end
    object qKullaniciGrupKullaniciGrupAd: TStringField
      FieldName = 'KullaniciGrupAd'
      Required = True
      Size = 50
    end
  end
  object dsKullaniciGrup: TUniDataSource
    DataSet = qKullaniciGrup
    Left = 256
    Top = 424
  end
  object qUstYonetici: TUniQuery
    Connection = frmDM.conAsya
    SQL.Strings = (
      'SELECT KullaniciID, KullaniciAd FROM dbo.Kullanici ORDER BY KullaniciAd')
    Left = 400
    Top = 368
  end
  object dsUstYonetici: TUniDataSource
    DataSet = qUstYonetici
    Left = 400
    Top = 424
  end
  object qDepo: TUniQuery
    Connection = frmDM.conAsya
    SQL.Strings = (
      'select * from DEPO')
    Left = 320
    Top = 368
  end
  object dsDepo: TUniDataSource
    DataSet = qDepo
    Left = 320
    Top = 424
  end
  object saSil: TUniSweetAlert
    Title = 'KART S'#304'L'
    Text = 'Silmek '#304'stedi'#287'inize Emin misiniz ?'
    ConfirmButtonText = 'Tamam'
    CancelButtonText = #304'ptal'
    AlertType = atQuestion
    Padding = 20
    ShowCancelButton = True
    OnConfirm = saSilConfirm
    Left = 40
    Top = 160
  end
end
