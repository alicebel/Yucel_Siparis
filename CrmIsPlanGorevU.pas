unit CrmIsPlanGorevU;

{ Is/Gorev planlama yardimcilari: kapasite bazli zaman slotu hesabi + gorev iptal.
  Rota zamanlamasindan farklari:
  - Yol suresi yok (telefon aramasi).
  - Personelin MEVCUT acik gorevleri dolu zaman sayilir (cakisma engellenir).
  - Hafta sonu (Cumartesi/Pazar) atlanir.
  - Mola araligi (or. 12:30-13:30) bos birakilir. }

interface

uses
  SysUtils, Classes, DBAccess, Uni;

type
  TIsPlanAyar = record
    AramaSureDk: Integer;
    MesaiBas: string;   // 'HH:MM'
    MesaiBit: string;
    MolaBas: string;    // bos birakilabilir
    MolaBit: string;
  end;

  TIsPlanSlot = record
    Sira: Integer;
    BasZaman: TDateTime;
    BitZaman: TDateTime;
  end;

function CrmIsPlanAyarVarsayilan: TIsPlanAyar;

{ Is planina bagli gorev kartinda kullanilacak soru seti. }
function CrmIsPlanSoruSetIdOku(AConn: TUniConnection; AIsPlanId: Int64): Int64;

{ AKullaniciId personeli icin APlanTarihi'nden itibaren AAdet arama slotu hesaplar.
  AHaricIsPlanId > 0 ise o plana ait mevcut gorevler dolu sayilmaz (yeniden hesap). }
function CrmIsPlanZamanSlotlariHesapla(AConn: TUniConnection; AKullaniciId: Integer;
  APlanTarihi: TDateTime; AAdet: Integer; const AAyar: TIsPlanAyar;
  AHaricIsPlanId: Int64): TArray<TIsPlanSlot>;

procedure CrmIsPlanGorevleriniIptal(AQ: TUniQuery; AIsPlanId: Int64; AClearDetayLink: Boolean);

implementation

uses
  DateUtils, System.Math, CrmRotaGorevU;

type
  TMesgulAralik = record
    Bas, Bit: TDateTime;
  end;
  TMesgulAralikArr = array of TMesgulAralik;

function CrmIsPlanAyarVarsayilan: TIsPlanAyar;
begin
  Result.AramaSureDk := 15;
  Result.MesaiBas := '09:00';
  Result.MesaiBit := '18:00';
  Result.MolaBas := '12:30';
  Result.MolaBit := '13:30';
end;

function CrmIsPlanSoruSetIdOku(AConn: TUniConnection; AIsPlanId: Int64): Int64;
var
  Q: TUniQuery;
begin
  Result := 0;
  if (AConn = nil) or not AConn.Connected or (AIsPlanId <= 0) then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT SORU_SET_ID FROM dbo.CRM_IS_PLAN WITH(NOLOCK) WHERE IS_PLAN_ID = :P';
    Q.ParamByName('P').AsLargeInt := AIsPlanId;
    Q.Open;
    if not Q.IsEmpty and not Q.Fields[0].IsNull then
      Result := Q.Fields[0].AsLargeInt;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function IsGunuMu(ATarih: TDateTime): Boolean;
begin
  { DayOfTheWeek: 1=Pazartesi .. 7=Pazar }
  Result := DayOfTheWeek(ATarih) <= 5;
end;

function SaatToTime(const ASaat: string; ADefSa, ADefDk: Integer): TDateTime;
var
  Sa, Dk: Integer;
begin
  if Trim(ASaat) = '' then
  begin
    Sa := ADefSa;
    Dk := ADefDk;
  end
  else
    CrmSaatDakikaParse(ASaat, Sa, Dk);
  Result := EncodeTime(Sa, Dk, 0, 0);
end;

{ Personelin acik gorevlerinin zaman araliklarini okur (ufuk: ABas..ABit). }
function MevcutGorevleriOku(AConn: TUniConnection; AKullaniciId: Integer;
  ABas, ABit: TDateTime; AHaricIsPlanId: Int64): TMesgulAralikArr;
var
  Q: TUniQuery;
  N: Integer;
  Bas, Bit: TDateTime;
  IsPlanKolonVar: Boolean;
  Sql: string;
begin
  SetLength(Result, 0);
  if (AConn = nil) or not AConn.Connected or (AKullaniciId <= 0) then
    Exit;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''IS_PLAN_ID'') IS NULL THEN 0 ELSE 1 END AS C';
    Q.Open;
    IsPlanKolonVar := Q.Fields[0].AsInteger = 1;
    Q.Close;

    Sql :=
      'SELECT A.AKTIVITE_TARIHI, A.AKTIVITE_BITIS_TARIHI, G.BITIS_TARIHI ' +
      'FROM dbo.CRM_GOREV G WITH(NOLOCK) ' +
      'INNER JOIN dbo.CRM_AKTIVITE A ON A.AKTIVITE_ID = G.AKTIVITE_ID ' +
      'LEFT JOIN dbo.CRM_AKTIVITE_DURUM D ON D.DURUM_ID = A.AKTIVITE_DURUM_ID ' +
      'WHERE G.ATANAN_KULLANICI_ID = :KUL AND G.TAMAMLANDI = 0 ' +
      'AND ISNULL(D.KAPANIS_MI, 0) = 0 AND ISNULL(A.DURUM, '''') <> ''IPTAL'' ' +
      'AND A.AKTIVITE_TARIHI >= :BAS AND A.AKTIVITE_TARIHI < :BIT';
    if IsPlanKolonVar and (AHaricIsPlanId > 0) then
      Sql := Sql + ' AND ISNULL(A.IS_PLAN_ID, 0) <> :HARIC';
    Q.SQL.Text := Sql + ' ORDER BY A.AKTIVITE_TARIHI';
    Q.ParamByName('KUL').AsInteger := AKullaniciId;
    Q.ParamByName('BAS').AsDateTime := ABas;
    Q.ParamByName('BIT').AsDateTime := ABit;
    if IsPlanKolonVar and (AHaricIsPlanId > 0) then
      Q.ParamByName('HARIC').AsLargeInt := AHaricIsPlanId;
    Q.Open;
    N := 0;
    while not Q.Eof do
    begin
      Bas := Q.FieldByName('AKTIVITE_TARIHI').AsDateTime;
      if not Q.FieldByName('AKTIVITE_BITIS_TARIHI').IsNull then
        Bit := Q.FieldByName('AKTIVITE_BITIS_TARIHI').AsDateTime
      else if not Q.FieldByName('BITIS_TARIHI').IsNull and
        (Q.FieldByName('BITIS_TARIHI').AsDateTime > Bas) and
        (DateOf(Q.FieldByName('BITIS_TARIHI').AsDateTime) = DateOf(Bas)) then
        Bit := Q.FieldByName('BITIS_TARIHI').AsDateTime
      else
        Bit := IncMinute(Bas, 30);
      if Bit > Bas then
      begin
        SetLength(Result, N + 1);
        Result[N].Bas := Bas;
        Result[N].Bit := Bit;
        Inc(N);
      end;
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmIsPlanZamanSlotlariHesapla(AConn: TUniConnection; AKullaniciId: Integer;
  APlanTarihi: TDateTime; AAdet: Integer; const AAyar: TIsPlanAyar;
  AHaricIsPlanId: Int64): TArray<TIsPlanSlot>;
const
  MAKS_GUN = 365;
var
  Mesguller: TMesgulAralikArr;
  MesaiBasT, MesaiBitT, MolaBasT, MolaBitT: TDateTime;
  Gun, Cursor, GunBit, SlotBit: TDateTime;
  I, J, SureDk, GunSayac: Integer;
  MolaVar, Cakisti: Boolean;

  procedure SonrakiIsGunu;
  begin
    repeat
      Gun := Gun + 1;
      Inc(GunSayac);
    until IsGunuMu(Gun) or (GunSayac > MAKS_GUN);
    Cursor := Gun + MesaiBasT;
    GunBit := Gun + MesaiBitT;
  end;

begin
  SetLength(Result, AAdet);
  if AAdet <= 0 then
    Exit;

  SureDk := AAyar.AramaSureDk;
  if SureDk <= 0 then
    SureDk := 15;
  MesaiBasT := SaatToTime(AAyar.MesaiBas, 9, 0);
  MesaiBitT := SaatToTime(AAyar.MesaiBit, 18, 0);
  if MesaiBitT <= MesaiBasT then
    MesaiBitT := EncodeTime(18, 0, 0, 0);
  MolaVar := (Trim(AAyar.MolaBas) <> '') and (Trim(AAyar.MolaBit) <> '');
  MolaBasT := SaatToTime(AAyar.MolaBas, 12, 30);
  MolaBitT := SaatToTime(AAyar.MolaBit, 13, 30);
  if MolaBitT <= MolaBasT then
    MolaVar := False;

  { Ufuk: kabaca AAdet aramanin sigacagi sure + tampon }
  Mesguller := MevcutGorevleriOku(AConn, AKullaniciId, DateOf(APlanTarihi),
    DateOf(APlanTarihi) + Max(30, (AAdet * SureDk div 240) + 14), AHaricIsPlanId);

  GunSayac := 0;
  Gun := DateOf(APlanTarihi);
  if not IsGunuMu(Gun) then
  begin
    SonrakiIsGunu;
  end
  else
  begin
    Cursor := Gun + MesaiBasT;
    GunBit := Gun + MesaiBitT;
  end;

  for I := 0 to AAdet - 1 do
  begin
    repeat
      Cakisti := False;
      SlotBit := IncMinute(Cursor, SureDk);
      { Mesai bitisini asarsa sonraki is gunu }
      if SlotBit > GunBit then
      begin
        if GunSayac > MAKS_GUN then
          Break;
        SonrakiIsGunu;
        Cakisti := True;
        Continue;
      end;
      { Mola ile cakisirsa mola bitisine atla }
      if MolaVar and (Cursor < Gun + MolaBitT) and (SlotBit > Gun + MolaBasT) then
      begin
        Cursor := Gun + MolaBitT;
        Cakisti := True;
        Continue;
      end;
      { Mevcut gorevlerle cakisirsa gorev bitisine atla }
      for J := 0 to High(Mesguller) do
        if (Cursor < Mesguller[J].Bit) and (SlotBit > Mesguller[J].Bas) then
        begin
          Cursor := Mesguller[J].Bit;
          Cakisti := True;
          Break;
        end;
    until not Cakisti;

    Result[I].Sira := I + 1;
    Result[I].BasZaman := Cursor;
    Result[I].BitZaman := IncMinute(Cursor, SureDk);
    Cursor := Result[I].BitZaman;
  end;
end;

procedure CrmIsPlanGorevleriniIptal(AQ: TUniQuery; AIsPlanId: Int64; AClearDetayLink: Boolean);
var
  Gid: Int64;
begin
  if (AQ = nil) or (AIsPlanId <= 0) then
    Exit;
  AQ.Close;
  AQ.SQL.Text :=
    'SELECT GOREV_ID FROM dbo.CRM_IS_PLAN_DETAY WHERE IS_PLAN_ID = :P AND GOREV_ID IS NOT NULL';
  AQ.ParamByName('P').AsLargeInt := AIsPlanId;
  AQ.Open;
  while not AQ.Eof do
  begin
    Gid := AQ.FieldByName('GOREV_ID').AsLargeInt;
    AQ.Next;
    CrmGorevIptalById(AQ, Gid);
  end;
  AQ.Close;
  if AClearDetayLink then
  begin
    AQ.SQL.Text := 'UPDATE dbo.CRM_IS_PLAN_DETAY SET GOREV_ID = NULL, AKTIVITE_ID = NULL WHERE IS_PLAN_ID = :P';
    AQ.ParamByName('P').AsLargeInt := AIsPlanId;
    AQ.Execute;
  end;
end;

end.
