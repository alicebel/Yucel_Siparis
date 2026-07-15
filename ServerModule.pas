unit ServerModule;

interface

uses
  Classes, SysUtils, ExtCtrls, uniGUIServer, uniGUIMainModule, uniGUIApplication,
  uIdCustomHTTPServer, uniGUITypes, DBAccess, Uni, SQLServerUniProvider;

type
  TUniServerModule = class(TUniGUIServerModule)
  private
    FOzetTimer: TTimer;
    FOzetBusy: Boolean;
    procedure OzetTimerTick(Sender: TObject);
    procedure GunlukOzetKontrol;
    function SaatGectiMi(const ASaat: string): Boolean;
  protected
    procedure FirstInit; override;
  public
    destructor Destroy; override;
  end;

function UniServerModule: TUniServerModule;

implementation

{$R *.dfm}

uses
  UniGUIVars, CrmMailU;

function UniServerModule: TUniServerModule;
begin
  Result := TUniServerModule(UniGUIServerInstance);
end;

destructor TUniServerModule.Destroy;
begin
  if FOzetTimer <> nil then
  begin
    FOzetTimer.Enabled := False;
    FreeAndNil(FOzetTimer);
  end;
  inherited;
end;

procedure TUniServerModule.FirstInit;
begin
  InitServerModule(Self);
  FOzetBusy := False;
  FOzetTimer := TTimer.Create(Self);
  FOzetTimer.Interval := 60000;
  FOzetTimer.OnTimer := OzetTimerTick;
  FOzetTimer.Enabled := True;
end;

function TUniServerModule.SaatGectiMi(const ASaat: string): Boolean;
var
  S: string;
  H, M, P: Integer;
  Hedef: TDateTime;
begin
  Result := False;
  S := Trim(ASaat);
  if S = '' then
    S := '18:00';
  P := Pos(':', S);
  if P <= 0 then
    Exit;
  H := StrToIntDef(Copy(S, 1, P - 1), -1);
  M := StrToIntDef(Copy(S, P + 1, 2), -1);
  if (H < 0) or (H > 23) or (M < 0) or (M > 59) then
    Exit;
  Hedef := Trunc(Date) + EncodeTime(H, M, 0, 0);
  Result := Now >= Hedef;
end;

procedure TUniServerModule.OzetTimerTick(Sender: TObject);
begin
  if FOzetBusy then
    Exit;
  FOzetBusy := True;
  try
    try
      GunlukOzetKontrol;
    except
    end;
  finally
    FOzetBusy := False;
  end;
end;

procedure TUniServerModule.GunlukOzetKontrol;
var
  Conn: TUniConnection;
  Q: TUniQuery;
  Sube: Integer;
  Saat, Dummy: string;
begin
  Conn := TUniConnection.Create(nil);
  try
    Conn.ProviderName := 'SQL Server';
    Conn.Server := '192.168.29.16';
    Conn.Username := 'egehayat';
    Conn.Password := 'Eh2210?!';
    Conn.Database := 'ASYA_ENTEGRE';
    Conn.LoginPrompt := False;
    Conn.SpecificOptions.Values['SQL Server.AutoTranslate'] := 'False';
    try
      Conn.Connect;
    except
      Exit;
    end;
    if not Conn.Connected then
      Exit;

    Q := TUniQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text :=
        'SELECT SUBE_KODU, ISNULL(CRM_OZET_MAIL_SAAT, ''18:00'') AS SAAT ' +
        'FROM dbo.PARAMETRE WITH(NOLOCK) ' +
        'WHERE ISNULL(CRM_OZET_MAIL_AKTIF, 0) = 1 ' +
        'AND (CRM_OZET_SON_GONDERIM_TARIH IS NULL OR CRM_OZET_SON_GONDERIM_TARIH < CAST(GETDATE() AS date))';
      try
        Q.Open;
      except
        Exit;
      end;
      while not Q.Eof do
      begin
        Sube := Q.FieldByName('SUBE_KODU').AsInteger;
        Saat := Trim(Q.FieldByName('SAAT').AsString);
        if SaatGectiMi(Saat) then
          CrmGunlukOzetMailGonder(Conn, Sube, False, Dummy);
        Q.Next;
      end;
      Q.Close;
    finally
      Q.Free;
    end;
  finally
    Conn.Free;
  end;
end;

initialization
  RegisterServerModuleClass(TUniServerModule);

end.
