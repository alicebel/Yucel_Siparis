unit SiparisDMU;

interface

uses
  SysUtils, Classes, Data.DB, DBAccess, Uni, MemDS, frxClass, frxDBSet, System.Math,
  frxExportBaseDialog, frxExportPDF, uniGUIBaseClasses, uniGUIClasses,
  uniSweetAlert, frCoreClasses;

type
  TfrmSiparisDM = class(TDataModule)
    qFisBaslik: TUniQuery;
    qFisDetay: TUniQuery;
    qFisDetaycKdvTutar: TFloatField;
    qFisDetaycBrutToplam: TFloatField;
    qFisDetaycIskToplam: TFloatField;
    qFisDetaycNetToplam: TFloatField;
    qFisDetaycNetBirimFiyat: TFloatField;
    qFisDetaycKdvBirimFiyat: TFloatField;
    qFisDetaycCariBirimFiyat: TFloatField;
    qFisDetaycCariToplam: TFloatField;
    qFisDetaycOtvToplam: TFloatField;
    qFisDetaycOivToplam: TFloatField;
    qFisDetayFisDetayID: TIntegerField;
    qFisDetayDepoID: TIntegerField;
    qFisDetayBirimFiyat: TFloatField;
    qFisDetayNetBirimFiyat: TFloatField;
    qFisDetayKdvBirimFiyat: TFloatField;
    qFisDetayMiktar: TFloatField;
    qFisDetayGercekMiktar: TFloatField;
    qFisDetayKdv: TFloatField;
    qFisDetayKdvTutar: TFloatField;
    qFisDetayIskYuzde_1: TFloatField;
    qFisDetayIskTutar: TFloatField;
    qFisDetayIskToplam: TFloatField;
    qFisDetayBrutToplam: TFloatField;
    qFisDetayNetToplam: TFloatField;
    qFisDetaySiraNo: TIntegerField;
    qFisDetayOtvToplam: TFloatField;
    qFisDetayOtvDeger: TFloatField;
    qFisDetayOivYuzde: TFloatField;
    qFisDetayGiren: TFloatField;
    qFisDetayCikan: TFloatField;
    qFisDetayCariBirimFiyat: TFloatField;
    qFisDetayCariToplam: TFloatField;
    qFisDetaySatisKur: TFloatField;
    qFisDetayCariKur: TFloatField;
    qFisDetayCarpan: TFloatField;
    qFisDetayStokTip: TShortintField;
    qFisDetayAlisMaliyet: TFloatField;
    qFisDetaycKdvTevkifat: TFloatField;
    qFisDetayTevkifatKdv: TFloatField;
    qFisDetayFisNo: TStringField;
    qFisDetayIskYuzde_2: TFloatField;
    qFisDetayIskYuzde_3: TFloatField;
    qFisDetayStokAciklama: TStringField;
    qFisDetayStokKod: TStringField;
    qFisDetayParaBirimi: TStringField;
    qFisDetayStokDurum: TByteField;
    qFisDetayStokBirim: TStringField;
    qFisDetayOtvKod: TStringField;
    qFisDetayOtvOranTutar: TStringField;
    qFisDetayCariParaBirimi: TStringField;
    qFisDetaySatisKurBirimi: TStringField;
    qFisDetayStokGercekBirim: TStringField;
    qFisDetayKdvDahil: TStringField;
    qFisDetaySonMaliyetFiyat: TFloatField;
    qFisDetaySonMaliyetTarih: TDateTimeField;
    qFisDetaySonAlisFiyat: TFloatField;
    qFisDetaySonAlisTarih: TDateTimeField;
    qFisDetayDovizAdi: TStringField;
    qFisDetaycDovizFiyat: TFloatField;
    qFisDetayc_BrutFiyat: TFloatField;
    qFisDetayc_NetFiyat: TFloatField;
    qFisDetayKontrolFiyat: TFloatField;
    dsFisDetay: TUniDataSource;
    dsFisBaslik: TUniDataSource;
    qStokSec: TUniQuery;
    spStokMaliyetBul: TUniStoredProc;
    qNetsisSubeParametre: TUniQuery;
    qDoviz: TUniQuery;
    dDoviz: TUniDataSource;
    qEk: TUniQuery;
    dEk: TUniDataSource;
    db_FisBaslik: TfrxDBDataset;
    db_FisDetay: TfrxDBDataset;
    db_Ek: TfrxDBDataset;
    db_DovizKur: TfrxDBDataset;
    qCariDizayn: TUniQuery;
    db_CariDizayn: TfrxDBDataset;
    frxSiparis: TfrxReport;
    frxPDFExport1: TfrxPDFExport;
    qFisDetayOzel1: TStringField;
    qFisDetayOzel2: TStringField;
    qFisDetayLDoviz: TStringField;
    qCariEkDizayn: TUniQuery;
    frxDBDataset1: TfrxDBDataset;
    qCaRisk: TUniQuery;
    frxDBDataset2: TfrxDBDataset;
    qFisDetaySatirEK1: TStringField;
    qFisDetaySatirEK2: TStringField;
    qFisBaslik2: TUniQuery;
    dFisBaslik2: TUniDataSource;
    qFisDetaycNetDovizBirimFiyat: TFloatField;
    qFisDetaycIskTutar1: TFloatField;
    procedure qFisBaslikBeforePost(DataSet: TDataSet);
    procedure qFisDetayBeforePost(DataSet: TDataSet);
    procedure qFisDetayCalcFields(DataSet: TDataSet);
    procedure qEkBeforePost(DataSet: TDataSet);
  private
    { Private declarations }
  public
    { Public declarations }
  Procedure YeniFatura;
//  Procedure SiparisSatirEkle(Stok:String; Miktar:Double; MiktarCarpan : Double; StokBirim : String);
//  Procedure SiparisSatirEkle(Stok:String; Miktar:Double; MiktarCarpan:Double; StokBirim:String; Miktar2:Double;Birim2:String);
//  Procedure SiparisSatirEkle(Stok:String; Miktar:Double; MiktarCarpan:Double; StokBirim:String; Miktar2:Double;Birim2,GelenDoviz:String;Ozel1,Ozel2:SmallInt);
  Procedure SiparisSatirEkle(Stok:String; Miktar:Double; MiktarCarpan:Double; StokBirim:String; Miktar2:Double;Birim2,GelenDoviz:String;Ozel1,Ozel2:SmallInt;SatirEK1,SatirEK2:String);

//  procedure StokEkle(GelenStok : String; Birim : String; GelenMiktar : Real;Doviz:String);
//  procedure StokEkle(GelenStok : String; Birim : String; GelenMiktar : Real; Doviz:String; Ozel1,Ozel2:SmallInt);
  procedure StokEkle(GelenStok : String; Birim : String; GelenMiktar : Real; Doviz:String; Ozel1,Ozel2:SmallInt;SatirEK1,SatirEK2:String);

  Procedure KosulGuncelle(Fis,Kosul:String);

  end;

function frmSiparisDM: TfrmSiparisDM;

implementation

{$R *.dfm}

uses
  UniGUIVars, uniGUIMainModule, MainModule, Genel, DMU, SiparisU, TmpU;

function frmSiparisDM: TfrmSiparisDM;
begin
  Result := TfrmSiparisDM(UniMainModule.GetModuleInstance(TfrmSiparisDM));
end;


Procedure TfrmSiparisDM.KosulGuncelle(Fis: string; Kosul: string);
Var
    Cari, StokParabirimi, DovizAdi:String;
    q, q1 ,qFisBas, qFisDet:Tuniquery;
    BirimFiyat, TLFiyat, Kur, YeniMiktar : Real;
    Satir : integer;
begin

    begin

      q := Tuniquery.Create(nil);
      q.Connection := frmDM.conNetsis;

      q1 := Tuniquery.Create(nil);
      q1.Connection := frmDM.conNetsis;

      qFisDet := Tuniquery.Create(nil);
      qFisDet.Connection := frmDM.conAsya;

      qFisBas := Tuniquery.Create(nil);
      qFisBas.Connection := frmDM.conAsya;

      // Siparis Baslik Hat�rla
      qFisBas.Close;
      qFisBas.SQL.Clear;
      qFisBas.SQL.Add(' SELECT FisNo, OzelKod5,CariKod FROM SIPARIS_BASLIK WHERE (FisNo =:Fis) ');
      qFisBas.ParamByName('Fis').AsString := Fis;
      qFisBas.Open;

      // Siparis Detay Hat�rla
      qFisDet.Close;
      qFisDet.SQL.Clear;
      qFisDet.SQL.Add(' SELECT * FROM SIPARIS_DETAY WHERE (FisNo =:Fis) ');
      qFisDet.ParamByName('Fis').AsString := Fis;
      qFisDet.Open;

      // Ko�ul detay�n� hat�rla
      q1.Close;
      q1.SQL.Clear;
      q1.SQL.Add(' SELECT KOSUL_KOD, ACIKLAMA, BASLANGICTAR, LISTEFIATI, VADEGUNU FROM TBLKOSGENEL WHERE KOSUL_KOD =:Kos ');
      q1.ParamByName('Kos').AsString := Kosul;
      q1.Open;

      // Sipari� Sat�rlar�nda d�nerek de�i�iklik yap...
      qFisDetay.First;
      while not qFisDetay.Eof do
        begin

          q.Close;
          q.SQL.Clear;
          q.SQL.Add(' SELECT TOP 1 * FROM TBLSTOKFIAT ');
    //      q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU =:Car ');  //(SELECT FIYATGRUBU FROM TBLCASABIT WHERE CARI_KOD = '12035578')
          q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU = (SELECT FIYATGRUBU FROM TBLCASABIT WHERE CARI_KOD =:Car) ');  //
          q.SQL.Add(' AND BASTAR <= GETDATE() AND A_S = ''S''');
          q.SQL.Add(' ORDER BY INCKEYNO DESC ');
          q.ParamByName('Stk').AsString := qFisDetay.FieldByName('StokKod').AsString;
          q.ParamByName('Car').AsString := qFisBaslik.FieldByName('CariKod').AsString;
          q.Open;
          if q.RecordCount = 1 then
            begin
               // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
              if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
              if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
              if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
              if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

    //          BirimFiyat := q.FieldByName('FIYAT1').AsFloat;

              StokParabirimi := q.FieldByName('FIYATDOVIZTIPI').Asstring;

    //          if GelenDoviz = 'TL' then StokParabirimi := '0';

                if (StokParaBirimi = '0') then
                  begin

                     // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                    if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

    //                BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                    Kur := 1;
                    DovizAdi := 'TL';
                  end;

            end else
            begin
              // GENEL Fiyat grubundan bak�larak fiyat bulunacak.
              q.Close;
              q.SQL.Clear;
              q.SQL.Add(' SELECT TOP 1 * FROM TBLSTOKFIAT ');
              q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU = ''GENEL'' ');  //
              q.SQL.Add(' AND BASTAR <= GETDATE() AND A_S = ''S''');
              q.SQL.Add(' ORDER BY INCKEYNO DESC ');
              q.ParamByName('Stk').AsString := qFisDetay.FieldByName('StokKod').AsString;;
              q.Open;

                if q.RecordCount = 1 then
                  begin

                    UniMainModule.saFiyat.Title:='F�YAT BUL';
                    UniMainModule.saFiyat.Show('Sat�� Fiyat� GENEL grubundan bulunmu�tur.');
                    UniMainModule.saFiyat.Show();

                     // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                    if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                    if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

          //          BirimFiyat := q.FieldByName('FIYAT1').AsFloat;

                    StokParabirimi := q.FieldByName('FIYATDOVIZTIPI').Asstring;

    //                if GelenDoviz = 'TL' then StokParabirimi := '0';

                      if (StokParaBirimi = '0') then
                        begin

                           // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                          if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                          if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                          if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                          if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

          //                BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                          Kur := 1;
                          DovizAdi := 'TL';
                        end;

                  end else
                  begin
                    q.Close;
                    q.SQL.Clear;
                    q.SQL.Add(' SELECT SUBE_KODU, STOK_KODU, STOK_ADI, DOV_SATIS_FIAT, SAT_DOV_TIP, SATIS_FIAT1 FROM TBLSTSABIT WHERE STOK_KODU =:Stk ');

                    q.ParamByName('Stk').AsString := qFisDetay.FieldByName('StokKod').AsString;
                    q.Open;
                    BirimFiyat := q.FieldByName('DOV_SATIS_FIAT').AsFloat;
                    StokParabirimi := q.FieldByName('SAT_DOV_TIP').Asstring;

                    if qFisDet.FieldByName('DovizAdi').AsString = 'TL' then StokParabirimi := '0'; // Fi� Sat�r�ndaki D�viz Tipi, Asl�nda STSABIT teki dir...

                      if (StokParaBirimi = '0') then
                        begin
                          BirimFiyat := q.FieldByName('SATIS_FIAT1').AsFloat;

                          Kur := 1;
                          DovizAdi := 'TL';
                        end;
                  end;


            end;

          qFisDetay.Edit;
            qFisDetay.FieldByName('BirimFiyat').AsFloat := BirimFiyat;
          qFisDetay.Post;

          if qFisBaslik.State IN [dsEdit,dsInsert] then qFisBaslik.Post;

          if qFisDetay.State IN [dsEdit,dsInsert] then qFisDetay.Post;
              qFisDetay.ApplyUpdates;

          if qEk.State IN [dsEdit,dsInsert] then qEk.Post;
              qEk.ApplyUpdates;


//          frmSiparisDM.qFisDetay.Edit;
//            frmSiparisDM.qFisDetay.FieldByName('Miktar').AsFloat := txtMiktar.Value;
//            frmSiparisDM.qFisDetay.FieldByName('BirimFiyat').AsFloat := txtBirimFiyat.Value;
//            frmSiparisDM.qFisDetay.FieldByName('ParaBirimi').AsString := IntToStr(dovizCombo.KeyValue);
//            frmSiparisDM.qFisDetay.FieldByName('DovizAdi').AsString := Trim(dovizCombo.Text);
//
//            frmSiparisDM.qFisDetay.FieldByName('StokGercekBirim').AsString := Birim2;
//            frmSiparisDM.qFisDetay.FieldByName('GercekMiktar').AsFloat := Miktar2;
//
//            frmSiparisDM.qFisDetay.FieldByName('IskYuzde_1').AsFloat := iskOran;
//
//
//          frmSiparisDM.qFisDetay.Post;
//
//          if frmSiparisDM.qFisBaslik.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisBaslik.Post;
//
//          if frmSiparisDM.qFisDetay.State IN [dsEdit,dsInsert] then frmSiparisDM.qFisDetay.Post;
//              frmSiparisDM.qFisDetay.ApplyUpdates;
//
//          if frmSiparisDM.qEk.State IN [dsEdit,dsInsert] then frmSiparisDM.qEk.Post;
//              frmSiparisDM.qEk.ApplyUpdates;



          qFisDetay.Next;
        end;


    end;



end;

Procedure TfrmSiparisDM.SiparisSatirEkle(Stok:String; Miktar:Double; MiktarCarpan:Double; StokBirim:String; Miktar2:Double;Birim2,GelenDoviz:String;Ozel1,Ozel2:SmallInt;SatirEK1,SatirEK2:String);
Var
    Cari, StokParabirimi, DovizAdi:String;
    q,q1:Tuniquery;
    BirimFiyat, TLFiyat, Kur, YeniMiktar : Real;
begin

  qStokSec.Close;
  qStokSec.ParamByName('StokKod').AsString:=Stok;
  qStokSec.Open;

  // i�eride girilmi� stok var m�

  if qFisDetay.Locate('StokKod',Stok,[]) = True then
    begin
      qFisDetay.Edit;
      YeniMiktar := qFisDetay.FieldByName('Miktar').AsFloat + Miktar;
        qFisDetay.FieldByName('Miktar').AsFloat := YeniMiktar;
      qFisDetay.Post;
      Exit;
    end;

  Cari := qFisBaslik.FieldByName('CariKod').AsString;


    begin

      q := Tuniquery.Create(nil);
      q.Connection := frmDM.conNetsis;

      q1 := Tuniquery.Create(nil);
      q1.Connection := frmDM.conNetsis;

//      q.Close;
//      q.SQL.Clear;
//      q.SQL.Add(' SELECT SUBE_KODU, STOK_KODU, STOK_ADI, DOV_SATIS_FIAT, SAT_DOV_TIP, SATIS_FIAT1 FROM TBLSTSABIT WHERE STOK_KODU =:Stk ');
//      q.ParamByName('Stk').AsString := Stok;
//      q.Open;

      // Ko�ul detay�n� hat�rla
      q1.Close;
      q1.SQL.Clear;
      q1.SQL.Add(' SELECT KOSUL_KOD, ACIKLAMA, BASLANGICTAR, LISTEFIATI, VADEGUNU FROM TBLKOSGENEL WHERE KOSUL_KOD =:Kos ');
      q1.ParamByName('Kos').AsString := qFisBaslik.FieldByName('OzelKod5').AsString;
      q1.Open;

      q.Close;
      q.SQL.Clear;
      q.SQL.Add(' SELECT TOP 1 * FROM TBLSTOKFIAT ');
//      q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU =:Car ');  //(SELECT FIYATGRUBU FROM TBLCASABIT WHERE CARI_KOD = '12035578')
      q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU = (SELECT FIYATGRUBU FROM TBLCASABIT WHERE CARI_KOD =:Car) ');  //
      q.SQL.Add(' AND BASTAR <= GETDATE() AND A_S = ''S''');
      q.SQL.Add(' ORDER BY INCKEYNO DESC ');
      q.ParamByName('Stk').AsString := Stok;
      q.ParamByName('Car').AsString := Cari;
      q.Open;
      if q.RecordCount = 1 then
        begin
           // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
          if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
          if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
          if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
          if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

//          BirimFiyat := q.FieldByName('FIYAT1').AsFloat;

          StokParabirimi := q.FieldByName('FIYATDOVIZTIPI').Asstring;

//          if GelenDoviz = 'TL' then StokParabirimi := '0';

            if (StokParaBirimi = '0') then
              begin

                 // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

//                BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                Kur := 1;
                DovizAdi := 'TL';
              end;

        end else
        begin
          // GENEL Fiyat grubundan bak�larak fiyat bulunacak.
          q.Close;
          q.SQL.Clear;
          q.SQL.Add(' SELECT TOP 1 * FROM TBLSTOKFIAT ');
          q.SQL.Add(' WHERE STOKKODU =:Stk AND FIYATGRUBU = ''GENEL'' ');  //
          q.SQL.Add(' AND BASTAR <= GETDATE() AND A_S = ''S''');
          q.SQL.Add(' ORDER BY INCKEYNO DESC ');
          q.ParamByName('Stk').AsString := Stok;
          q.Open;

            if q.RecordCount = 1 then
              begin

                UniMainModule.saFiyat.Title:='F�YAT BUL';
                UniMainModule.saFiyat.Show('Sat�� Fiyat� GENEL grubundan bulunmu�tur.');
                UniMainModule.saFiyat.Show();

                 // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

      //          BirimFiyat := q.FieldByName('FIYAT1').AsFloat;

                StokParabirimi := q.FieldByName('FIYATDOVIZTIPI').Asstring;

//                if GelenDoviz = 'TL' then StokParabirimi := '0';

                  if (StokParaBirimi = '0') then
                    begin

                       // KOSGENEL TABLOSUNDA HANG� F�YAT OLDU�U YAZIYOR BURAYA BAKILACAK.
                      if q1.FieldByName('LISTEFIATI').AsInteger = 1 then BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                      if q1.FieldByName('LISTEFIATI').AsInteger = 2 then BirimFiyat := q.FieldByName('FIYAT2').AsFloat;
                      if q1.FieldByName('LISTEFIATI').AsInteger = 3 then BirimFiyat := q.FieldByName('FIYAT3').AsFloat;
                      if q1.FieldByName('LISTEFIATI').AsInteger = 4 then BirimFiyat := q.FieldByName('FIYAT4').AsFloat;

      //                BirimFiyat := q.FieldByName('FIYAT1').AsFloat;
                      Kur := 1;
                      DovizAdi := 'TL';
                    end;

              end else
              begin
                q.Close;
                q.SQL.Clear;
                q.SQL.Add(' SELECT SUBE_KODU, STOK_KODU, STOK_ADI, DOV_SATIS_FIAT, SAT_DOV_TIP, SATIS_FIAT1 FROM TBLSTSABIT WHERE STOK_KODU =:Stk ');

                q.ParamByName('Stk').AsString := Stok;
                q.Open;
                BirimFiyat := q.FieldByName('DOV_SATIS_FIAT').AsFloat;
                StokParabirimi := q.FieldByName('SAT_DOV_TIP').Asstring;

                if GelenDoviz = 'TL' then StokParabirimi := '0';

                  if (StokParaBirimi = '0') then
                    begin
                      BirimFiyat := q.FieldByName('SATIS_FIAT1').AsFloat;

                      Kur := 1;
                      DovizAdi := 'TL';
                    end;
              end;


        end;



        if qDoviz.Locate('SIRA',StokParabirimi,[]) = True then
          begin

            if Tmp.xDovizTakip = 1 then
              begin
                Kur := qDoviz.FieldByName('DOV_SATIS').AsFloat;
              end else if tmp.xDovizTakip = 2 then
                       begin
                        Kur := qDoviz.FieldByName('EFF_SATIS').AsFloat;
                       end;

          end else
          begin
            Kur := 1;
          end;


    end;

  spStokMaliyetBul.Close;
  spStokMaliyetBul.Prepare;
  spStokMaliyetBul.ParamByName('STOK').AsString := Stok;
  spStokMaliyetBul.ExecProc;



  if qStokSec.RecordCount=1 then begin

    if qFisDetay.State IN [dsBrowse] then qFisDetay.Append;
//    if qFisDetay.State IN [dsBrowse] then qFisDetay.Insert;
    qFisDetay.FieldByName('StokKod').AsString:=Stok;

    if qFisBaslik.FieldByName('OzelKod2').AsString = 'H' then
      begin
        qFisDetay.FieldByName('Kdv').AsFloat:= 0;
      end else
      begin
        qFisDetay.FieldByName('Kdv').AsFloat:=qStokSec.FieldByName('KDV_ORANI').AsFloat;
      end;


    qFisDetay.FieldByName('Miktar').AsFloat:=Miktar;
    qFisDetay.FieldByName('StokAciklama').AsString:=qStokSec.FieldByName('STOK_ADI').AsString;
    qFisDetay.FieldByName('ParaBirimi').AsString:=StokParaBirimi;
//    qFisDetay.FieldByName('KdvDahil').AsString:='Hari�';
    qFisDetay.FieldByName('DepoID').AsInteger:=Tmp.xKullaniciDepo;
    qFisDetay.FieldByName('CariParaBirimi').AsString:=Tmp.xParaBirimi;
    qFisDetay.FieldByName('ParaBirimi').AsString:=StokParaBirimi; //qStokSec.FieldByName('ParaBirimi').AsString;
    qFisDetay.FieldByName('StokBirim').AsString:=StokBirim;  //qStokSec.FieldByName('OLCU_BR1').AsString;//qStokSec.FieldByName('OLCU_BR1').AsString;
    qFisDetay.FieldByName('StokGercekBirim').AsString:=Birim2;
    qFisDetay.FieldByName('SatisKurBirimi').AsString:=StokParaBirimi;
    qFisDetay.FieldByName('DovizAdi').AsString := DovizAdi;

    qFisDetay.FieldByName('IskYuzde_1').AsFloat := 0; // default de�erdir. Sat�r g�ncelle de istenilen de�er gelecektir.

    // Kuru Bulma rutini. Asya tablolar�ndan
    if (Tmp.xParaBirimi <> StokParaBirimi) then begin
      // D�viz Fiyat� al
//      q.Close;
//      q.SQL.Clear;
//      q.SQL.Add(' SELECT * FROM NETSIS.DBO.DOVIZ WHERE TARIH =:Tar AND SIRA =:Dov  ');
//      q.ParamByName('Tar').AsDate := qFisBaslik.FieldByName('DovizTarih').AsDateTime;
//      q.ParamByName('Dov').AsInteger := StrToInt(StokParaBirimi);
//      q.Open;
//      qFisDetay.FieldByName('SatisKur').AsFloat:=q.FieldByName('DOV_SATIS').AsFloat;
////


      // Son olarak eklenen
      if qDoviz.Locate('SIRA',StokParabirimi,[]) = True then
        begin
          if Tmp.xDovizTakip = 1 then
            begin
              Kur := qDoviz.FieldByName('DOV_SATIS').AsFloat;
            end else if tmp.xDovizTakip = 2 then
                     begin
                      Kur := qDoviz.FieldByName('EFF_SATIS').AsFloat;
                     end;

        end else
        begin
          Kur := 1;
        end;

      q.Close;
      q.SQL.Clear;
      q.SQL.Add(' SELECT * FROM NETSIS.DBO.KUR WHERE SIRA =:Dov  ');
      q.ParamByName('Dov').AsInteger := StrToInt(StokParaBirimi);
      q.Open;
      DovizAdi := q.FieldByName('ISIM').AsString;
      qFisDetay.FieldByName('DovizAdi').AsString := DovizAdi;

      // Doviz kurunun ekrandaki edit alnlardan al�nmas�...
      if (DovizAdi = 'USD') then
        begin
          qFisDetay.FieldByName('SatisKur').AsFloat:=1; //txtUsd.Value;
        end else if (DovizAdi = 'GBP') then
                  begin
                    qFisDetay.FieldByName('SatisKur').AsFloat:=1; //txtGbp.Value;
                  end else if ((DovizAdi = 'EUR') OR (DovizAdi = 'EURO')) then
                           begin
                            qFisDetay.FieldByName('SatisKur').AsFloat:=1; //txtEur.Value;
                           end;

      qFisDetay.FieldByName('SatisKur').AsFloat:=Kur;

    end else
    begin
      // = 1
      qFisDetay.FieldByName('SatisKur').AsFloat:=1;
      DovizAdi := 'TL'; // Sat�� Fiyat 1 den rakam al�nd���nda bu �ekilde...
      qFisDetay.FieldByName('DovizAdi').AsString := DovizAdi;
    end;

    qFisDetay.FieldByName('CariKur').AsFloat:=1;
    qFisDetay.FieldByName('Carpan').AsFloat:=MiktarCarpan;

//    if(qFisDetay.FieldByName('StokGercekBirim').AsString <> qFisDetay.FieldByName('StokBirim').AsString) and (qFisDetay.FieldByName('Carpan').AsFloat <> 0) then
//     qFisDetay.FieldByName('GercekMiktar').AsFloat:=qFisDetay.FieldByName('Miktar').AsFloat / qFisDetay.FieldByName('Carpan').AsFloat
//     else begin
//       qFisDetay.FieldByName('GercekMiktar').AsFloat:=qFisDetay.FieldByName('Miktar').AsFloat;
//     end;

    // 11.05 g�ncellemesinde procedure de�i�tirildi. De�er d��ar�da hesaplanarak getiriliyor.
    qFisDetay.FieldByName('GercekMiktar').AsFloat:=Miktar2;

    qFisDetay.FieldByName('OivYuzde').AsString:='0';
    qFisDetay.FieldByName('StokTip').AsString:='0';

        //Fatura Tipleri
    if (qFisBaslik.FieldByName('FisTipID').AsInteger=60) then begin //Sat��
        qFisDetay.FieldByName('BirimFiyat').AsFloat:=BirimFiyat;
        qFisDetay.FieldByName('AlisMaliyet').AsFloat:=0;
    end;

    // Netsis i�in Stok Son Maliyet Bilgileri
    qFisDetay.FieldByName('SonMaliyetFiyat').AsFloat := spStokMaliyetBul.FieldByName('SON_MALIYET_FIYAT').AsFloat;
    qFisDetay.FieldByName('SonMaliyetTarih').AsDateTime := spStokMaliyetBul.FieldByName('SON_MALIYET_TARIH').AsDateTime;
    qFisDetay.FieldByName('SonAlisFiyat').AsFloat := spStokMaliyetBul.FieldByName('SON_ALIS_FIYAT').AsFloat;
    qFisDetay.FieldByName('SonAlisTarih').AsDateTime := spStokMaliyetBul.FieldByName('SON_ALIS_TARIH').AsDateTime;
    qFisDetay.FieldByName('KontrolFiyat').AsFloat := spStokMaliyetBul.FieldByName('KONTROL_FIYAT').AsFloat;

  end;

  if Ozel1 = 1 then qFisDetay.FieldByName('Ozel1').AsString := 'OZEL';
  if Ozel2 = 1 then qFisDetay.FieldByName('Ozel2').AsString := 'OZEL';

  qFisDetay.FieldByName('SatirEK1').AsString := SatirEK1;
  qFisDetay.FieldByName('SatirEK2').AsString := SatirEK2;

  qFisDetay.FieldByName('DovizAdi').AsString := DovizAdi;
  if qFisDetay.FieldByName('SatisKur').AsFloat = 1 then qFisDetay.FieldByName('DovizAdi').AsString := 'TL'; // tembellikten yap�ld�...

  q.Close;
  q1.Close;
  FreeAndNil(q);
  FreeAndNil(q1);
  spStokMaliyetBul.Close;
  qFisDetay.Post;

end;

procedure TfrmSiparisDM.qEkBeforePost(DataSet: TDataSet);
begin
  qEk.FieldByName('SUBEKODU').Value := Tmp.xSubeKodu;
  qEk.FieldByName('TIP').Value := '6';
end;

procedure TfrmSiparisDM.qFisBaslikBeforePost(DataSet: TDataSet);
var
  FisNo:String;
  q:TUniQuery;
begin
  //Fatura Tipleri
  if (qFisBaslik.FieldByName('FisTipID').AsInteger=60)  then begin
    qFisBaslik.FieldByName('Borc').AsFloat:=qFisBaslik.FieldByName('GenelToplam').AsFloat;
  end;
//  if (qFisBaslik.FieldByName('FisTipID').AsInteger=11) or (qFisBaslik.FieldByName('FisTipID').AsInteger=12) then begin
//    qFisBaslik.FieldByName('Alacak').AsFloat:=qFisBaslik.FieldByName('GenelToplam').AsFloat;
//  end;

//  FisNo := qFisBaslik.FieldByName('FisNo').AsString;
//  q:=TUniQuery.Create(nil);
//  q.Connection := frmDM.conAsya;
//  q.Close;
//  q.SQL.Clear;
//  q.SQL.Add('Select StokKod From SIPARIS_DETAY Where FisNo =:Fis');
//  q.ParamByName('Fis').AsString := FisNo;
//  q.Open;
//  if q.RecordCount = 0 then
//    begin
//      UniMainModule.saHata.Show('Sat�r YOK. Konrol ediniz...');
//      Abort;
//
//    end else if q.RecordCount > 0 then
//             begin
//               q.First;
//               while not q.Eof do
//                begin
//
//                  q.Next;
//                end;
//             end;



  xLogDegistir(qFisBaslik);

end;

procedure TfrmSiparisDM.StokEkle(GelenStok : String; Birim : String; GelenMiktar : Real; Doviz:String; Ozel1,Ozel2:SmallInt;SatirEK1,SatirEK2:String);
var
  q:TUniQuery;
  SatisFiyat, DovizFiyat, Cevrim, Miktar, Miktar2 :Real;
  DovizTipi : Integer;
  StokKod, StokAd, Birim2, GlnDoviz : String;
begin

  GlnDoviz := Doviz;
  q := TUniQuery.Create(Self);
  q.Connection := frmDM.conNetsis;

  q.Close;
  q.SQL.Clear;
  q.SQL.Add('SELECT STOK_KODU, STOK_ADI, BARKOD1, BARKOD2, BARKOD3, OLCU_BR1, PAY_1, PAYDA_1, OLCU_BR2, PAY2, PAYDA2, OLCU_BR3  FROM TBLSTSABIT WHERE STOK_KODU =:Stk');
  q.ParamByName('Stk').AsString := GelenStok;
  q.Open;

  StokKod := q.FieldByName('STOK_KODU').AsString;
  StokAd := q.FieldByName('STOK_ADI').AsString;

  if Birim=q.FieldByName('OLCU_BR1').AsString then begin
    Miktar:=GelenMiktar;
    Cevrim := 0;
    Miktar2 := RoundTo((GelenMiktar * ((q.FieldByName('PAY_1').AsFloat / q.FieldByName('PAYDA_1').AsFloat))),-4);
    Birim2 := q.FieldByName('OLCU_BR2').AsString;
  end;

  if Birim=q.FieldByName('OLCU_BR2').AsString then begin
    Miktar:=GelenMiktar * ((q.FieldByName('PAY_1').AsFloat * q.FieldByName('PAYDA_1').AsFloat));
    Cevrim := (q.FieldByName('PAY_1').AsFloat * q.FieldByName('PAYDA_1').AsFloat);
    Miktar2 := GelenMiktar;
    Birim2 := q.FieldByName('OLCU_BR2').AsString;
    Birim := q.FieldByName('OLCU_BR1').AsString; // Gelen birim 2.Birimdi. Ancak sat�r a giderken birinci birim olarak gitmeli.
  end;

  if Birim=q.FieldByName('OLCU_BR3').AsString then
  begin
    Miktar:=GelenMiktar * ((q.FieldByName('PAY2').AsFloat * q.FieldByName('PAYDA2').AsFloat));
    Cevrim := (q.FieldByName('PAY2').AsFloat * q.FieldByName('PAYDA2').AsFloat);
    Miktar2 := GelenMiktar;
    Birim2 := q.FieldByName('OLCU_BR3').AsString;
    Birim := q.FieldByName('OLCU_BR1').AsString; // Gelen birim 2.Birimdi. Ancak sat�r a giderken birinci birim olarak gitmeli.
  end;

  q.Close;
  FreeAndNil(q);

  frmSiparisDM.SiparisSatirEkle(StokKod,Miktar,Cevrim,Birim,Miktar2,Birim2,GlnDoviz,Ozel1,Ozel2,SatirEK1,SatirEK2);


end;


procedure TfrmSiparisDM.qFisDetayBeforePost(DataSet: TDataSet);
begin

  if xKayitSorNetsis('SELECT Stok_KodU from TBLSTSABIT where Stok_Kodu= '''+qFisDetay.FieldByName('StokKod').AsString + '''')=false then begin
    Abort;
  end;

  qFisDetay.FieldByName('KdvTutar').AsFloat:=qFisDetay.FieldByName('cKdvTutar').AsFloat;
  qFisDetay.FieldByName('BrutToplam').AsFloat:=qFisDetay.FieldByName('cBrutToplam').AsFloat;
  qFisDetay.FieldByName('NetToplam').AsFloat:=qFisDetay.FieldByName('cNetToplam').AsFloat;
  qFisDetay.FieldByName('NetBirimFiyat').AsFloat:= RoundTo(qFisDetay.FieldByName('cNetBirimFiyat').AsFloat,-2);
  qFisDetay.FieldByName('KdvBirimFiyat').AsFloat:=qFisDetay.FieldByName('cKdvBirimFiyat').AsFloat;
  qFisDetay.FieldByName('IskToplam').AsFloat:=qFisDetay.FieldByName('cIskToplam').AsFloat;
  qFisDetay.FieldByName('CariBirimFiyat').AsFloat:=qFisDetay.FieldByName('cCariBirimFiyat').AsFloat;
  qFisDetay.FieldByName('CariToplam').AsFloat:=qFisDetay.FieldByName('cCariToplam').AsFloat;
  qFisDetay.FieldByName('TevkifatKdv').AsFloat:=qFisDetay.FieldByName('cKdvTevkifat').AsFloat;
                    //Fatura Tipleri
  if (qFisBaslik.FieldByName('FisTipID').AsInteger=60) then    //Satis
    qFisDetay.FieldByName('Cikan').AsFloat:=qFisDetay.FieldByName('GercekMiktar').AsFloat;

end;



Procedure TfrmSiparisDM.YeniFatura;
begin
  try
    qFisBaslik.Open;
    qFisBaslik.Insert;
    qFisBaslik.FieldByName('ParaBirimi').AsString:=Tmp.xParaBirimi;
    qFisBaslik.FieldByName('FisTipID').AsInteger:=60; // Sat�� Sipari�i

    qFisBaslik.FieldByName('tarih').Text:=datetostr(now);
    qFisBaslik.FieldByName('DovizTarih').Text:=datetostr(now);
    qFisBaslik.FieldByName('saat').Text:=timetostr(now);
    qFisBaslik.FieldByName('Vade').text:=datetostr(now);
    qFisBaslik.FieldByName('SevkTarihi').text:=datetostr(now);

//    qFisBaslik.FieldByName('FisNo').AsString:=xFisNoAl('FisBaslik');
    qFisBaslik.FieldByName('Durum').AsInteger:=0;
    qFisBaslik.FieldByName('Tevkifat').AsInteger:=0;
    qFisBaslik.FieldByName('PersonelKodu').Value := Tmp.xKullaniciId;
    xLogKaydet(qFisBaslik);

  except
    On E:Exception do
      begin
        //LogMemo.Lines.Add('Hata Olu�tu (YeniFatura). Hata A��klama : ' + E.Message);
      end;

  end;

end;

procedure TfrmSiparisDM.qFisDetayCalcFields(DataSet: TDataSet);
  Var
    IskToplam :Double;
    EskiBirimFiyat, YeniBirimFiyat, EskiNetBirimFiyat, YeniNetBirimFiyat, BrutToplam, NetToplam, CariBirimFiyat : Real;
    _BrutToplam, _IskToplam, _NetToplam : Real;
begin

              // Cari Birim Fiyat belirleme
      if qFisDetay.FieldByName('CariKur').AsFloat > 0 then begin
          qFisDetay.FieldByName('cCariBirimFiyat').AsFloat :=
            RoundTo(((qFisDetay.FieldByName('SatisKur').AsFloat * qFisDetay.FieldByName('BirimFiyat').AsFloat) /
              qFisDetay.FieldByName('CariKur').AsFloat),-2);
        end else
        begin
          qFisDetay.FieldByName('cCariBirimFiyat').AsFloat :=
            RoundTo((qFisDetay.FieldByName('SatisKur').AsFloat * qFisDetay.FieldByName('BirimFiyat').AsFloat),-2);
        end;



      CariBirimFiyat := qFisDetay.FieldByName('cCariBirimFiyat').AsFloat;

//      _BrutToplam := xYuvarla((qFisDetay.FieldByName('Miktar').AsFloat * qFisDetay.FieldByName('cCariBirimFiyat').AsFloat),5); //--- buray� 2 den 4 e ald�m
      BrutToplam := xYuvarla((qFisDetay.FieldByName('Miktar').AsFloat * qFisDetay.FieldByName('cCariBirimFiyat').AsFloat),5); //

//      _IskToplam :=  ((_BrutToplam * qFisDetay.FieldByName('IskYuzde_1').AsFloat) / 100) ;
//      _IskToplam :=  (((_BrutToplam * qFisDetay.FieldByName('IskYuzde_3').AsFloat) / 100) + IskToplam);
//      _IskToplam := xYuvarla((iskToplam + qFisDetay.FieldByName('IskTutar').AsFloat),5);

      IskToplam :=  ((BrutToplam * qFisDetay.FieldByName('IskYuzde_1').AsFloat) / 100) ;
      IskToplam :=  (((BrutToplam * qFisDetay.FieldByName('IskYuzde_3').AsFloat) / 100) + IskToplam);
      IskToplam := xYuvarla((iskToplam + qFisDetay.FieldByName('IskTutar').AsFloat),5);

      qFisDetay.FieldByName('cIskToplam').AsFloat := IskToplam;

//      _NetToplam := (_BrutToplam - _IskToplam);
      NetToplam := (BrutToplam - IskToplam);

      qFisDetay.FieldByName('cIskTutar1').AsFloat := IskToplam;

//      qFisDetay.FieldByName('cKdvTutar').AsFloat:= (NetToplam * qFisDetay.FieldByName('Kdv').AsFloat / 100 ) ;  // 06.10.2022 - Musan�n talebii ile test ediliyor.
      qFisDetay.FieldByName('cKdvTutar').AsFloat:= RoundTo((NetToplam * qFisDetay.FieldByName('Kdv').AsFloat / 100 ),-2) ;

      if qFisDetay.FieldByName('Miktar').AsFloat > 0 then
        begin
          if qFisDetay.FieldByName('GercekMiktar').IsNull then
            begin
              qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := NetToplam / qFisDetay.FieldByName('Miktar').AsFloat;
//              qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := _NetToplam / qFisDetay.FieldByName('Miktar').AsFloat;
            end else
            begin
              qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := NetToplam / qFisDetay.FieldByName('Miktar').AsFloat;
    //          qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := NetToplam / qFisDetay.FieldByName('GercekMiktar').AsFloat;
              qFisDetay.FieldByName('cKdvBirimFiyat').AsFloat := (qFisDetay.FieldByName('cKdvTutar').AsFloat / qFisDetay.FieldByName('Miktar').AsFloat) + NetToplam;

//              qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := _NetToplam / qFisDetay.FieldByName('Miktar').AsFloat;
//    //          qFisDetay.FieldByName('cNetBirimFiyat').AsFloat := NetToplam / qFisDetay.FieldByName('GercekMiktar').AsFloat;
//              qFisDetay.FieldByName('cKdvBirimFiyat').AsFloat := (qFisDetay.FieldByName('cKdvTutar').AsFloat / qFisDetay.FieldByName('Miktar').AsFloat) + NetToplam;

            end;
        end;

      //cNetDovizBirimFiyat

      if (qFisDetay.FieldByName('cNetBirimFiyat').AsFloat > 0) AND (qFisDetay.FieldByName('SatisKur').AsFloat > 0) then
        begin
          qFisDetay.FieldByName('cNetDovizBirimFiyat').AsFloat := (qFisDetay.FieldByName('cNetBirimFiyat').AsFloat / qFisDetay.FieldByName('SatisKur').AsFloat);
        end;

      qFisDetay.FieldByName('cBrutToplam').AsFloat :=  xYuvarla(BrutToplam,2);
//      qFisDetay.FieldByName('cNetToplam').AsFloat :=  xYuvarla(NetToplam,2);
      qFisDetay.FieldByName('cNetToplam').AsFloat :=  xYuvarla(NetToplam,2);



end;

initialization
  RegisterModuleClass(TfrmSiparisDM);

end.
