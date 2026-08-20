unit CrmSchemaU;

{ CRM semasi: ASYA_ENTEGRE uzerinde surumlu DDL.
  Yeni surum: CRM_SCHEMA_TARGET_VERSION artirin ve CrmSchemaApplyMigration icine case ekleyin. }

interface

uses
  DBAccess, Uni;

const
  CRM_SCHEMA_TARGET_VERSION = 47;

procedure CrmEnsureDatabase(AConn: TUniConnection);

implementation

uses
  SysUtils, Classes;

function CrmScalarInt(AConn: TUniConnection; const ASQL: string): Integer;
var
  Q: TUniQuery;
begin
  Result := 0;
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text := ASQL;
    Q.Open;
    if not Q.Fields[0].IsNull then
      Result := Q.Fields[0].AsInteger;
    Q.Close;
  finally
    Q.Free;
  end;
end;

function CrmSchemaGetVersion(AConn: TUniConnection): Integer;
{ SQL Server CASE kisa devre garanti etmez; ELSE icindeki FROM dbo.CRM_SCHEMA_GECMIS tablo yokken
  baglama asamasinda hata uretebilir. Once yalnizca OBJECT_ID; tablo varsa ayri SELECT ile MAX. }
begin
  Result := 0;
  if (AConn = nil) or not AConn.Connected then
    Exit;
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_SCHEMA_GECMIS'',''U'') IS NULL THEN 0 ELSE 1 END') = 0 then
    Exit;
  Result := CrmScalarInt(AConn,
    'SELECT ISNULL(MAX(SURUM_NO), 0) FROM dbo.CRM_SCHEMA_GECMIS');
end;

procedure CrmExec(AConn: TUniConnection; const ASQL: string);
var
  Q: TUniQuery;
begin
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text := ASQL;
    Q.Execute;
  finally
    Q.Free;
  end;
end;

procedure CrmSchemaApplyMigration1(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_SCHEMA_GECMIS'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_SCHEMA_GECMIS (' +
    'SURUM_NO INT NOT NULL CONSTRAINT PK_CRM_SCHEMA_GECMIS PRIMARY KEY, ' +
    'UYGULANMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_SCH_UTC DEFAULT (SYSUTCDATETIME()), ' +
    'ACIKLAMA VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE (' +
    'AKTIVITE_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE PRIMARY KEY, ' +
    'TIP VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'KONU VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ACIKLAMA VARCHAR(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'AKTIVITE_TARIHI DATETIME2(3) NOT NULL, ' +
    'DURUM VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_AKT_DURUM DEFAULT (''ACIK''), ' +
    'OLUSTURAN_KULLANICI_ID INT NULL, ' +
    'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_AKT_OLUSTR DEFAULT (SYSUTCDATETIME()), ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL, ' +
    'CONSTRAINT CK_CRM_AKT_TIP CHECK (TIP IN (''CALL'', ''MEETING'', ''EMAIL'', ''TASK'', ''NOTE'', ''OTHER'')), ' +
    'CONSTRAINT CK_CRM_AKT_DURUM CHECK (DURUM IN (''ACIK'', ''TAMAMLANDI'', ''IPTAL'')) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKT_CARI'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')) ' +
    'CREATE INDEX IX_CRM_AKT_CARI ON dbo.CRM_AKTIVITE (CARI_KOD)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKT_TAR'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')) ' +
    'CREATE INDEX IX_CRM_AKT_TAR ON dbo.CRM_AKTIVITE (AKTIVITE_TARIHI)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKT_TIP_DURUM'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')) ' +
    'CREATE INDEX IX_CRM_AKT_TIP_DURUM ON dbo.CRM_AKTIVITE (TIP, DURUM)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_GOREV'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_GOREV (' +
    'GOREV_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_GOREV PRIMARY KEY, ' +
    'AKTIVITE_ID BIGINT NOT NULL, ' +
    'ATANAN_KULLANICI_ID INT NULL, ' +
    'BITIS_TARIHI DATETIME2(3) NULL, ' +
    'ONCELIK VARCHAR(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_GRV_ONCELIK DEFAULT (''NORMAL''), ' +
    'TAMAMLANDI BIT NOT NULL CONSTRAINT DF_CRM_GRV_TAM DEFAULT (0), ' +
    'TAMAMLANMA_UTC DATETIME2(3) NULL, ' +
    'CONSTRAINT UQ_CRM_GOREV_AKT UNIQUE (AKTIVITE_ID), ' +
    'CONSTRAINT FK_CRM_GOREV_AKT FOREIGN KEY (AKTIVITE_ID) REFERENCES dbo.CRM_AKTIVITE (AKTIVITE_ID) ON DELETE CASCADE, ' +
    'CONSTRAINT CK_CRM_GRV_ONCELIK CHECK (ONCELIK IN (''DUSUK'', ''NORMAL'', ''YUKSEK'', ''ACIL'')) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_GRV_ATANAN'' AND object_id = OBJECT_ID(''dbo.CRM_GOREV'')) ' +
    'CREATE INDEX IX_CRM_GRV_ATANAN ON dbo.CRM_GOREV (ATANAN_KULLANICI_ID, TAMAMLANDI)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_GRV_BITIS'' AND object_id = OBJECT_ID(''dbo.CRM_GOREV'')) ' +
    'CREATE INDEX IX_CRM_GRV_BITIS ON dbo.CRM_GOREV (BITIS_TARIHI)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmYeniAktivite'', ''CRM - Yeni Aktivite''), (''CrmYeniGorev'', ''CRM - Yeni Gorev'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmYeniAktivite'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmYeniAktivite'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmYeniGorev'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmYeniGorev'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 1) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (1, ''CRM ilk tablolar (aktivite, gorev, sema gecmisi)'')');
end;

procedure CrmSchemaApplyMigration2(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmAktiviteListesi'', ''CRM - Aktivite Listesi''), (''CrmGorevListesi'', ''CRM - Gorev Listesi'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmAktiviteListesi'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmAktiviteListesi'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmGorevListesi'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmGorevListesi'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 2) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (2, ''CRM liste formlari (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration3(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_TIP'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_TIP (' +
    'TIP_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE_TIP PRIMARY KEY, ' +
    'KOD VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ACIKLAMA VARCHAR(150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'UST_TIP_ID BIGINT NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_TIP_AKTIF DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_TIP_SIRA DEFAULT (0), ' +
    'CONSTRAINT UQ_CRM_AKTIVITE_TIP_KOD UNIQUE (KOD), ' +
    'CONSTRAINT FK_CRM_TIP_UST FOREIGN KEY (UST_TIP_ID) REFERENCES dbo.CRM_AKTIVITE_TIP (TIP_ID) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TIP_UST'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_TIP'')) ' +
    'CREATE INDEX IX_CRM_TIP_UST ON dbo.CRM_AKTIVITE_TIP (UST_TIP_ID)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TIP_AKT_SIRA'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_TIP'')) ' +
    'CREATE INDEX IX_CRM_TIP_AKT_SIRA ON dbo.CRM_AKTIVITE_TIP (AKTIF, SIRA)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_DURUM'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_DURUM (' +
    'DURUM_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE_DURUM PRIMARY KEY, ' +
    'KOD VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ACIKLAMA VARCHAR(150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_DUR_AKTIF DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_DUR_SIRA DEFAULT (0), ' +
    'CONSTRAINT UQ_CRM_AKTIVITE_DURUM_KOD UNIQUE (KOD) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_DUR_AKT_SIRA'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_DURUM'')) ' +
    'CREATE INDEX IX_CRM_DUR_AKT_SIRA ON dbo.CRM_AKTIVITE_DURUM (AKTIF, SIRA)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''CALL'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''CALL'', ''Arama'', NULL, 1, 10)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''MEETING'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''MEETING'', ''Toplanti'', NULL, 1, 20)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''EMAIL'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''EMAIL'', ''E-posta'', NULL, 1, 30)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''NOTE'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''NOTE'', ''Not'', NULL, 1, 40)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''OTHER'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''OTHER'', ''Diger'', NULL, 1, 50)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''TASK'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_TIP (KOD, ACIKLAMA, UST_TIP_ID, AKTIF, SIRA) VALUES (''TASK'', ''Gorev (sistem)'', NULL, 1, 90)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''ACIK'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''ACIK'', ''Acik'', 1, 10)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''TAMAMLANDI'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''TAMAMLANDI'', ''Tamamlandi'', 1, 20)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''IPTAL'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''IPTAL'', ''Iptal'', 1, 30)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''PLANLANDI'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''PLANLANDI'', ''Planlandi'', 1, 40)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''GERCEKLESTI'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''GERCEKLESTI'', ''Gerceklesti'', 1, 50)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''BEKLIYOR'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''BEKLIYOR'', ''Bekliyor'', 1, 60)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''BITTI'') ' +
    'INSERT INTO dbo.CRM_AKTIVITE_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''BITTI'', ''Bitti'', 1, 70)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''AKTIVITE_TIP_ID''') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD AKTIVITE_TIP_ID BIGINT NULL');
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''AKTIVITE_DURUM_ID''') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD AKTIVITE_DURUM_ID BIGINT NULL');

  CrmExec(AConn,
    'UPDATE a SET a.AKTIVITE_TIP_ID = t.TIP_ID FROM dbo.CRM_AKTIVITE a ' +
    'INNER JOIN dbo.CRM_AKTIVITE_TIP t ON t.KOD = a.TIP WHERE a.AKTIVITE_TIP_ID IS NULL');
  CrmExec(AConn,
    'UPDATE a SET a.AKTIVITE_DURUM_ID = d.DURUM_ID FROM dbo.CRM_AKTIVITE a ' +
    'INNER JOIN dbo.CRM_AKTIVITE_DURUM d ON d.KOD = a.DURUM WHERE a.AKTIVITE_DURUM_ID IS NULL');

  CrmExec(AConn,
    'UPDATE dbo.CRM_AKTIVITE SET AKTIVITE_TIP_ID = (SELECT TOP 1 TIP_ID FROM dbo.CRM_AKTIVITE_TIP WHERE KOD = ''OTHER'') ' +
    'WHERE AKTIVITE_TIP_ID IS NULL');
  CrmExec(AConn,
    'UPDATE dbo.CRM_AKTIVITE SET AKTIVITE_DURUM_ID = (SELECT TOP 1 DURUM_ID FROM dbo.CRM_AKTIVITE_DURUM WHERE KOD = ''ACIK'') ' +
    'WHERE AKTIVITE_DURUM_ID IS NULL');

  CrmExec(AConn,
    'IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''CK_CRM_AKT_TIP'') ' +
    'ALTER TABLE dbo.CRM_AKTIVITE DROP CONSTRAINT CK_CRM_AKT_TIP');
  CrmExec(AConn,
    'IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''CK_CRM_AKT_DURUM'') ' +
    'ALTER TABLE dbo.CRM_AKTIVITE DROP CONSTRAINT CK_CRM_AKT_DURUM');

  CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ALTER COLUMN AKTIVITE_TIP_ID BIGINT NOT NULL');
  CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ALTER COLUMN AKTIVITE_DURUM_ID BIGINT NOT NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_AKTIVITE_TIP'' AND parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_AKTIVITE ADD CONSTRAINT FK_CRM_AKTIVITE_TIP FOREIGN KEY (AKTIVITE_TIP_ID) ' +
      'REFERENCES dbo.CRM_AKTIVITE_TIP (TIP_ID)');
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_AKTIVITE_DURUM'' AND parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_AKTIVITE ADD CONSTRAINT FK_CRM_AKTIVITE_DURUM FOREIGN KEY (AKTIVITE_DURUM_ID) ' +
      'REFERENCES dbo.CRM_AKTIVITE_DURUM (DURUM_ID)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmParamAktiviteTip'', ''CRM - Aktivite Tipleri''), (''CrmParamAktiviteDurum'', ''CRM - Aktivite Durumlari'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
    CrmExec(AConn,
      'UPDATE dbo.FormName SET FormCaption = N''CRM - Aktivite Durumlar'' + NCHAR(305) WHERE FormName = ''CrmParamAktiviteDurum''');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamAktiviteTip'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamAktiviteTip'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamAktiviteDurum'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamAktiviteDurum'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 3) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (3, ''CRM parametre: aktivite tip/durum kartlari, FK'')');
end;

procedure CrmSchemaApplyMigration4(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_TEKLIF'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_TEKLIF (' +
    'TEKLIF_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_TEKLIF PRIMARY KEY, ' +
    'CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BASLIK VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'TEKLIF_TARIHI DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_TKL_TAR DEFAULT (SYSUTCDATETIME()), ' +
    'GECERLILIK_TARIHI DATETIME2(3) NULL, ' +
    'DURUM VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_TKL_DUR DEFAULT (''TASLAK''), ' +
    'ACIKLAMA VARCHAR(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'TOPLAM_NET DECIMAL(18,4) NOT NULL CONSTRAINT DF_CRM_TKL_TOP DEFAULT (0), ' +
    'OLUSTURAN_KULLANICI_ID INT NULL, ' +
    'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_TKL_OLU DEFAULT (SYSUTCDATETIME()), ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TKL_CARI'' AND object_id = OBJECT_ID(''dbo.CRM_TEKLIF'')) ' +
    'CREATE INDEX IX_CRM_TKL_CARI ON dbo.CRM_TEKLIF (CARI_KOD)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TKL_TAR'' AND object_id = OBJECT_ID(''dbo.CRM_TEKLIF'')) ' +
    'CREATE INDEX IX_CRM_TKL_TAR ON dbo.CRM_TEKLIF (TEKLIF_TARIHI)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_TEKLIF_SATIR'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_TEKLIF_SATIR (' +
    'SATIR_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_TEKLIF_SATIR PRIMARY KEY, ' +
    'TEKLIF_ID BIGINT NOT NULL, ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_TKS_SIRA DEFAULT (0), ' +
    'STOK_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'STOK_ADI VARCHAR(200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MIKTAR DECIMAL(18,4) NOT NULL, ' +
    'BIRIM VARCHAR(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BIRIM_FIYAT DECIMAL(18,4) NOT NULL, ' +
    'TUTAR DECIMAL(18,4) NOT NULL, ' +
    'CONSTRAINT FK_CRM_TKS_TKL FOREIGN KEY (TEKLIF_ID) REFERENCES dbo.CRM_TEKLIF (TEKLIF_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TKS_TKL'' AND object_id = OBJECT_ID(''dbo.CRM_TEKLIF_SATIR'')) ' +
    'CREATE INDEX IX_CRM_TKS_TKL ON dbo.CRM_TEKLIF_SATIR (TEKLIF_ID, SIRA)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmYeniTeklif'', ''CRM - Teklif''), (''CrmTeklifListesi'', ''CRM - Teklif Listesi'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmYeniTeklif'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmYeniTeklif'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmTeklifListesi'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmTeklifListesi'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 4) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (4, ''CRM teklif baslik ve urun satirlari'')');
end;

procedure CrmSchemaApplyMigration5(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_TEKLIF_DURUM'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_TEKLIF_DURUM (' +
    'TEKLIF_DURUM_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_TEKLIF_DURUM PRIMARY KEY, ' +
    'KOD VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ACIKLAMA VARCHAR(150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_TKDUR_AKTIF DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_TKDUR_SIRA DEFAULT (0), ' +
    'CONSTRAINT UQ_CRM_TEKLIF_DURUM_KOD UNIQUE (KOD) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TKDUR_AKT_SIRA'' AND object_id = OBJECT_ID(''dbo.CRM_TEKLIF_DURUM'')) ' +
    'CREATE INDEX IX_CRM_TKDUR_AKT_SIRA ON dbo.CRM_TEKLIF_DURUM (AKTIF, SIRA)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''TASLAK'') ' +
    'INSERT INTO dbo.CRM_TEKLIF_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''TASLAK'', ''Taslak'', 1, 10)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''GONDERILDI'') ' +
    'INSERT INTO dbo.CRM_TEKLIF_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''GONDERILDI'', ''Gonderildi'', 1, 20)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''KABUL'') ' +
    'INSERT INTO dbo.CRM_TEKLIF_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''KABUL'', ''Kabul'', 1, 30)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''RED'') ' +
    'INSERT INTO dbo.CRM_TEKLIF_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''RED'', ''Red'', 1, 40)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''IPTAL'') ' +
    'INSERT INTO dbo.CRM_TEKLIF_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''IPTAL'', ''Iptal'', 1, 50)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_TEKLIF'') AND name = ''TEKLIF_DURUM_ID''') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_TEKLIF ADD TEKLIF_DURUM_ID BIGINT NULL');

  CrmExec(AConn,
    'UPDATE t SET t.TEKLIF_DURUM_ID = d.TEKLIF_DURUM_ID FROM dbo.CRM_TEKLIF t ' +
    'INNER JOIN dbo.CRM_TEKLIF_DURUM d ON d.KOD = t.DURUM WHERE t.TEKLIF_DURUM_ID IS NULL');

  CrmExec(AConn,
    'UPDATE t SET t.TEKLIF_DURUM_ID = (SELECT TOP 1 TEKLIF_DURUM_ID FROM dbo.CRM_TEKLIF_DURUM WHERE KOD = ''TASLAK'') ' +
    'FROM dbo.CRM_TEKLIF t WHERE t.TEKLIF_DURUM_ID IS NULL');

  CrmExec(AConn, 'ALTER TABLE dbo.CRM_TEKLIF ALTER COLUMN TEKLIF_DURUM_ID BIGINT NOT NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_TEKLIF_TEKLIF_DURUM'' AND parent_object_id = OBJECT_ID(''dbo.CRM_TEKLIF'')') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_TEKLIF ADD CONSTRAINT FK_CRM_TEKLIF_TEKLIF_DURUM FOREIGN KEY (TEKLIF_DURUM_ID) ' +
      'REFERENCES dbo.CRM_TEKLIF_DURUM (TEKLIF_DURUM_ID)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmParamTeklifDurum'', ''CRM - Teklif Durumlari'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
    CrmExec(AConn,
      'UPDATE dbo.FormName SET FormCaption = N''CRM - Teklif Durumlar'' + NCHAR(305) WHERE FormName = ''CrmParamTeklifDurum''');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamTeklifDurum'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamTeklifDurum'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 5) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (5, ''CRM teklif durum parametre tablosu ve FK'')');
end;

procedure CrmSchemaApplyMigration6(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmCariOzet'', ''CRM - Cari Ozeti'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
    CrmExec(AConn,
      'UPDATE dbo.FormName SET FormCaption = N''CRM - Cari '' + NCHAR(214) + N''zeti'' WHERE FormName = ''CrmCariOzet''');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmCariOzet'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmCariOzet'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 6) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (6, ''CRM cari bazli aktivite ve teklif ozet ekrani (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration7(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_TEKLIF'') AND name = ''TEKLIF_NO''') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_TEKLIF ADD TEKLIF_NO VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL');

  CrmExec(AConn,
    'UPDATE dbo.CRM_TEKLIF SET TEKLIF_NO = ''TKL-'' + CONVERT(VARCHAR(4), YEAR(TEKLIF_TARIHI)) + ''-'' + CONVERT(VARCHAR(20), TEKLIF_ID) ' +
    'WHERE TEKLIF_NO IS NULL OR LTRIM(RTRIM(TEKLIF_NO)) = ''''');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.indexes WHERE name = ''UQ_CRM_TEKLIF_NO'' AND object_id = OBJECT_ID(''dbo.CRM_TEKLIF'')') = 0 then
    CrmExec(AConn,
      'CREATE UNIQUE INDEX UQ_CRM_TEKLIF_NO ON dbo.CRM_TEKLIF (TEKLIF_NO) ' +
      'WHERE TEKLIF_NO IS NOT NULL');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 7) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (7, ''CRM teklif gorunur belge numarasi TEKLIF_NO'')');
end;

procedure CrmSchemaApplyMigration8(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''TEKLIF_ID''') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD TEKLIF_ID BIGINT NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_AKT_TEKLIF'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
    CrmExec(AConn,
      'CREATE INDEX IX_CRM_AKT_TEKLIF ON dbo.CRM_AKTIVITE (TEKLIF_ID)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_AKTIVITE_TEKLIF'' AND parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_AKTIVITE ADD CONSTRAINT FK_CRM_AKTIVITE_TEKLIF FOREIGN KEY (TEKLIF_ID) ' +
      'REFERENCES dbo.CRM_TEKLIF (TEKLIF_ID) ON DELETE SET NULL');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 8) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (8, ''CRM aktivite istege bagli TEKLIF_ID baglantisi'')');
end;

procedure CrmSchemaApplyMigration9(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_TEKLIF'') AND name = ''SIPARIS_NO''') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_TEKLIF ADD SIPARIS_NO VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 9) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (9, ''CRM teklif ERP siparis referansi SIPARIS_NO'')');
end;

procedure CrmSchemaApplyMigration10(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'') AND name = ''SIPARIS_NO''') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_AKTIVITE ADD SIPARIS_NO VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_AKT_SIPARIS'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
    CrmExec(AConn,
      'CREATE INDEX IX_CRM_AKT_SIPARIS ON dbo.CRM_AKTIVITE (SIPARIS_NO)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 10) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (10, ''CRM aktivite ERP siparis referansi SIPARIS_NO'')');
end;

procedure CrmSchemaApplyMigration11(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_POTANSIYEL_DURUM'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_POTANSIYEL_DURUM (' +
    'POTANSIYEL_DURUM_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_POTANSIYEL_DURUM PRIMARY KEY, ' +
    'KOD VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ACIKLAMA VARCHAR(150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_POTDUR_AKTIF DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_POTDUR_SIRA DEFAULT (0), ' +
    'CONSTRAINT UQ_CRM_POTANSIYEL_DURUM_KOD UNIQUE (KOD) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_POTDUR_AKT_SIRA'' AND object_id = OBJECT_ID(''dbo.CRM_POTANSIYEL_DURUM'')) ' +
    'CREATE INDEX IX_CRM_POTDUR_AKT_SIRA ON dbo.CRM_POTANSIYEL_DURUM (AKTIF, SIRA)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''YENI'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''YENI'', ''Yeni / Ilk kontak'', 1, 10)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''ILETISIM'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''ILETISIM'', ''Iletisim suruyor'', 1, 20)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''TEKLIF_ASAMASI'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''TEKLIF_ASAMASI'', ''Teklif asamasinda'', 1, 30)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''MUZAKERE'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''MUZAKERE'', ''Muzakere / pazarlik'', 1, 40)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''KAZANILDI'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''KAZANILDI'', ''Kazanildi (satis otesi: Netsis bagla)'', 1, 50)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''KAYBEDILDI'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''KAYBEDILDI'', ''Kaybedildi / uygun degil'', 1, 60)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''NETSIS_BAGLI'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''NETSIS_BAGLI'', ''Netsis cari ile baglandi'', 1, 70)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_POTANSIYEL_DURUM WHERE KOD = ''PASIF'') ' +
    'INSERT INTO dbo.CRM_POTANSIYEL_DURUM (KOD, ACIKLAMA, AKTIF, SIRA) VALUES (''PASIF'', ''Pasif / takip disi'', 1, 90)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_POTANSIYEL_MUSTERI (' +
    'POTANSIYEL_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_POTANSIYEL_MUSTERI PRIMARY KEY, ' +
    'FIRMA_UNVAN VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'KISA_AD VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MUSTERI_TIPI VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_POT_TIP DEFAULT (''KURUMSAL''), ' +
    'VERGI_DAIRESI VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'VERGI_NO VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'TC_KIMLIK_NO VARCHAR(11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MERSIS_NO VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'NETSIS_CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'NETSIS_BAGLANTI_UTC DATETIME2(3) NULL, ' +
    'ULKE VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'IL VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ILCE VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'POSTA_KODU VARCHAR(15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ADRES VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'TELEFON_SABIT VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'TELEFON_CEPTEL VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'TELEFON2 VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'FAKS VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'EPOSTA VARCHAR(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'WEB VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'YETKILI_AD_SOYAD VARCHAR(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'YETKILI_UNVAN VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'YETKILI_EPOSTA VARCHAR(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'YETKILI_TEL VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MUHASEBE_YETKILI_AD VARCHAR(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MUHASEBE_TEL VARCHAR(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'MUHASEBE_EPOSTA VARCHAR(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'SEKTOR VARCHAR(150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'FAALIYET_KONUSU VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'CALISAN_SAYISI INT NULL, ' +
    'TAHMINI_YILLIK_CIRO DECIMAL(18,2) NULL, ' +
    'PARA_BIRIMI VARCHAR(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_POT_PB DEFAULT (''TRY''), ' +
    'KAYNAK VARCHAR(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'POTANSIYEL_DURUM_ID BIGINT NOT NULL, ' +
    'ILK_ILETISIM_TARIHI DATE NULL, ' +
    'SON_TAKIP_TARIHI DATE NULL, ' +
    'SONRAKI_AKSYON_TARIHI DATE NULL, ' +
    'NOTLAR VARCHAR(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'OLUSTURAN_KULLANICI_ID INT NULL, ' +
    'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_POT_OLU DEFAULT (SYSUTCDATETIME()), ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL, ' +
    'CONSTRAINT FK_CRM_POT_POTDUR FOREIGN KEY (POTANSIYEL_DURUM_ID) REFERENCES dbo.CRM_POTANSIYEL_DURUM (POTANSIYEL_DURUM_ID), ' +
    'CONSTRAINT CK_CRM_POT_MUSTIP CHECK (MUSTERI_TIPI IN (''KURUMSAL'', ''BIREYSEL'')) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_POT_NETSIS'' AND object_id = OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'')) ' +
    'CREATE INDEX IX_CRM_POT_NETSIS ON dbo.CRM_POTANSIYEL_MUSTERI (NETSIS_CARI_KOD)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_POT_DURUM'' AND object_id = OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'')) ' +
    'CREATE INDEX IX_CRM_POT_DURUM ON dbo.CRM_POTANSIYEL_MUSTERI (POTANSIYEL_DURUM_ID)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_POT_UNVAN'' AND object_id = OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'')) ' +
    'CREATE INDEX IX_CRM_POT_UNVAN ON dbo.CRM_POTANSIYEL_MUSTERI (FIRMA_UNVAN)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmYeniPotansiyel'', ''CRM - Potansiyel Musteri''), (''CrmPotansiyelListesi'', ''CRM - Potansiyel Musteri Listesi''), ' +
      '(''CrmParamPotansiyelDurum'', ''CRM - Potansiyel Durumlari'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
    CrmExec(AConn,
      'UPDATE dbo.FormName SET FormCaption = N''CRM - Potansiyel Durumlar'' + NCHAR(305) ' +
      'WHERE FormName = ''CrmParamPotansiyelDurum''');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmYeniPotansiyel'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmYeniPotansiyel'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmPotansiyelListesi'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmPotansiyelListesi'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamPotansiyelDurum'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamPotansiyelDurum'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 11) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (11, ''CRM potansiyel musteri ve Netsis cari baglanti'')');
end;

procedure CrmSchemaApplyMigration12(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'') AND name = ''GPS_ENLEM''') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_POTANSIYEL_MUSTERI ADD GPS_ENLEM DECIMAL(10,7) NULL, ' +
      'GPS_BOYLAM DECIMAL(10,7) NULL, ' +
      'HARITA_FORMATLI_ADRES VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_CARI_LOKASYON'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_CARI_LOKASYON (' +
    'CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT PK_CRM_CARI_LOK PRIMARY KEY, ' +
    'GPS_ENLEM DECIMAL(10,7) NULL, ' +
    'GPS_BOYLAM DECIMAL(10,7) NULL, ' +
    'HARITA_FORMATLI_ADRES VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'IL VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ILCE VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_ROTA_PLAN (' +
    'ROTA_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_ROTA_PLAN PRIMARY KEY, ' +
    'BASLIK VARCHAR(200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'DETAY VARCHAR(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BASLANGIC_ENLEM DECIMAL(10,7) NULL, ' +
    'BASLANGIC_BOYLAM DECIMAL(10,7) NULL, ' +
    'BASLANGIC_ADRES VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BITIS_ENLEM DECIMAL(10,7) NULL, ' +
    'BITIS_BOYLAM DECIMAL(10,7) NULL, ' +
    'BITIS_ADRES VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ESIK_KM INT NOT NULL CONSTRAINT DF_CRM_ROTA_ESIK DEFAULT (80), ' +
    'PLANLAMA_TARIHI DATE NULL, ' +
    'DURUM VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_ROTA_DUR DEFAULT (''TASLAK''), ' +
    'OLUSTURAN_KULLANICI_ID INT NULL, ' +
    'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_ROTA_OLU DEFAULT (SYSUTCDATETIME()), ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL, ' +
    'CONSTRAINT CK_CRM_ROTA_DURUM CHECK (DURUM IN (''TASLAK'', ''ONAYLI'', ''IPTAL'')) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ROTA_PLAN_TAR'' AND object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN'')) ' +
    'CREATE INDEX IX_CRM_ROTA_PLAN_TAR ON dbo.CRM_ROTA_PLAN (PLANLAMA_TARIHI)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_ROTA_PLAN_DURAK (' +
    'DURAK_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_ROTA_DURAK PRIMARY KEY, ' +
    'ROTA_ID BIGINT NOT NULL, ' +
    'SIRA INT NOT NULL, ' +
    'DURAK_TIP CHAR(1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'NETSIS_CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'POTANSIYEL_ID BIGINT NULL, ' +
    'UNVAN_SNAPSHOT VARCHAR(250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'IL_SNAPSHOT VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ILCE_SNAPSHOT VARCHAR(80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ADRES_SNAPSHOT VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'GPS_ENLEM DECIMAL(10,7) NULL, ' +
    'GPS_BOYLAM DECIMAL(10,7) NULL, ' +
    'UYARI_METNI VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'CONSTRAINT FK_CRM_ROTA_DURAK_ROTA FOREIGN KEY (ROTA_ID) REFERENCES dbo.CRM_ROTA_PLAN (ROTA_ID) ON DELETE CASCADE, ' +
    'CONSTRAINT CK_CRM_ROTA_DURAK_TIP CHECK (DURAK_TIP IN (''C'', ''P'')), ' +
    'CONSTRAINT CK_CRM_ROTA_DURAK_REF CHECK ( ' +
    '(DURAK_TIP = ''C'' AND NETSIS_CARI_KOD IS NOT NULL AND POTANSIYEL_ID IS NULL) OR ' +
    '(DURAK_TIP = ''P'' AND POTANSIYEL_ID IS NOT NULL AND NETSIS_CARI_KOD IS NULL) ) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ROTA_DURAK_ROTA'' AND object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'')) ' +
    'CREATE INDEX IX_CRM_ROTA_DURAK_ROTA ON dbo.CRM_ROTA_PLAN_DURAK (ROTA_ID, SIRA)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmRotaListesi'', ''CRM - Rota planlama listesi''), (''CrmRotaPlan'', ''CRM - Rota plani''), ' +
      '(''CrmHaritaSec'', ''CRM - Haritadan konum sec''), (''CrmRotaHarita'', ''CRM - Rota haritasi'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaListesi'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaListesi'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaPlan'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaPlan'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmHaritaSec'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmHaritaSec'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaHarita'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaHarita'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 12) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (12, ''CRM rota planlama, cari lokasyon, potansiyel GPS'')');
end;

procedure CrmSchemaApplyMigration13(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmCariGpsListe'', ''CRM - Netsis Cari GPS Listesi''), ' +
      '(''CrmCariGps'', ''CRM - Netsis Cari GPS'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmCariGpsListe'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmCariGpsListe'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmCariGps'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmCariGps'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 13) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (13, ''CRM Netsis cari GPS (TBLCASABITEK KULL1N/KULL2N)'')');
end;

procedure CrmSchemaApplyMigration14(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''NETSIS_CARI_SABLON'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD NETSIS_CARI_SABLON NVARCHAR(35) NULL');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET NETSIS_CARI_SABLON = N''120#####'' ' +
      'WHERE NETSIS_CARI_SABLON IS NULL OR LTRIM(RTRIM(NETSIS_CARI_SABLON)) = N''''');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 14) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (14, ''PARAMETRE.NETSIS_CARI_SABLON (Netsis cari kod sablonu)'')');
end;

procedure CrmSchemaApplyMigration15(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''GPSX'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD GPSX DECIMAL(18,8) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''GPSY'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD GPSY DECIMAL(18,8) NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GPSX'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GPSX DECIMAL(18,8) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GPSY'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GPSY DECIMAL(18,8) NULL');
    CrmExec(AConn,
      'UPDATE dbo.CRM_ROTA_PLAN SET GPSX = BASLANGIC_ENLEM, GPSY = BASLANGIC_BOYLAM ' +
      'WHERE GPSX IS NULL AND BASLANGIC_ENLEM IS NOT NULL');
    CrmExec(AConn,
      'UPDATE dbo.CRM_ROTA_PLAN SET GPSY = BASLANGIC_BOYLAM ' +
      'WHERE GPSY IS NULL AND BASLANGIC_BOYLAM IS NOT NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''GOREV_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD GOREV_ID BIGINT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''GPSX'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD GPSX DECIMAL(18,8) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''GPSY'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD GPSY DECIMAL(18,8) NULL');
    CrmExec(AConn,
      'UPDATE dbo.CRM_ROTA_PLAN_DURAK SET GPSX = GPS_ENLEM, GPSY = GPS_BOYLAM ' +
      'WHERE GPSX IS NULL AND GPS_ENLEM IS NOT NULL');
    CrmExec(AConn,
      'UPDATE dbo.CRM_ROTA_PLAN_DURAK SET GPSY = GPS_BOYLAM ' +
      'WHERE GPSY IS NULL AND GPS_BOYLAM IS NOT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_GOREV'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    begin
      if CrmScalarInt(AConn,
        'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_ROTA_DURAK_GOREV'' ' +
        'AND parent_object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'')') = 0 then
        CrmExec(AConn,
          'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK WITH CHECK ADD CONSTRAINT FK_CRM_ROTA_DURAK_GOREV ' +
          'FOREIGN KEY (GOREV_ID) REFERENCES dbo.CRM_GOREV (GOREV_ID) ON DELETE SET NULL');
    end;
    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_ROTA_DURAK_GOREV'' ' +
      'AND object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'')') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_CRM_ROTA_DURAK_GOREV ON dbo.CRM_ROTA_PLAN_DURAK (GOREV_ID) WHERE GOREV_ID IS NOT NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''ROTA_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD ROTA_ID BIGINT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''ROTA_DURAK_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD ROTA_DURAK_ID BIGINT NULL');
    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_AKT_ROTA'' ' +
      'AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_CRM_AKT_ROTA ON dbo.CRM_AKTIVITE (ROTA_ID, ROTA_DURAK_ID) WHERE ROTA_ID IS NOT NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 15) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (15, ''Rota GPSX/GPSY, durak GOREV_ID, aktivite rota referansi'')');
end;

procedure CrmSchemaApplyMigration16(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''ONCELIK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.CRM_AKTIVITE ADD ONCELIK VARCHAR(10) COLLATE SQL_Latin1_General_CP1_CI_AS ' +
        'NOT NULL CONSTRAINT DF_CRM_AKT_ONCELIK DEFAULT (''ORTA'')');

    CrmExec(AConn,
      'UPDATE dbo.CRM_AKTIVITE SET ONCELIK = ''ORTA'' ' +
      'WHERE ONCELIK IS NULL OR ONCELIK NOT IN (''DUSUK'', ''ORTA'', ''YUKSEK'')');

    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.check_constraints WHERE name = ''CK_CRM_AKT_ONCELIK'' ' +
      'AND parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.CRM_AKTIVITE ADD CONSTRAINT CK_CRM_AKT_ONCELIK ' +
        'CHECK (ONCELIK IN (''DUSUK'', ''ORTA'', ''YUKSEK''))');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 16) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (16, ''CRM aktivite oncelik (ONCELIK)'')');
end;

procedure CrmSchemaApplyMigration17(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_EK'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_EK (' +
    'EK_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE_EK PRIMARY KEY, ' +
    'AKTIVITE_ID BIGINT NOT NULL, ' +
    'DOSYA_ADI NVARCHAR(260) NOT NULL, ' +
    'UZANTI VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BOYUT BIGINT NULL, ' +
    'ICERIK VARBINARY(MAX) NOT NULL, ' +
    'YUKLEYEN_KULLANICI_ID INT NULL, ' +
    'YUKLEME_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_AKT_EK_UTC DEFAULT (SYSUTCDATETIME()), ' +
    'CONSTRAINT FK_CRM_AKT_EK_AKT FOREIGN KEY (AKTIVITE_ID) ' +
    'REFERENCES dbo.CRM_AKTIVITE (AKTIVITE_ID) ON DELETE CASCADE)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKT_EK_AKT'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_EK'')) ' +
    'CREATE INDEX IX_CRM_AKT_EK_AKT ON dbo.CRM_AKTIVITE_EK (AKTIVITE_ID)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 17) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (17, ''CRM aktivite ekleri (CRM_AKTIVITE_EK, VARBINARY)'')');
end;

procedure CrmSchemaApplyMigration18(AConn: TUniConnection);
begin
  { Aktivite durumlarina "kapanis mi" isareti: zorunlu kontrol listesi denetimi
    aktivite bu durumlardan birine getirilmeye calisilirken yapilir. }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE_DURUM'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE_DURUM'', ''KAPANIS_MI'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.CRM_AKTIVITE_DURUM ADD KAPANIS_MI BIT NOT NULL ' +
        'CONSTRAINT DF_CRM_DUR_KAPANIS DEFAULT (0)');
    CrmExec(AConn,
      'UPDATE dbo.CRM_AKTIVITE_DURUM SET KAPANIS_MI = 1 ' +
      'WHERE KOD IN (''TAMAMLANDI'', ''BITTI'', ''GERCEKLESTI'')');
  end;

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_SORU_SETI'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_SORU_SETI (' +
    'SET_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_SORU_SETI PRIMARY KEY, ' +
    'KOD VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'BASLIK NVARCHAR(200) NOT NULL, ' +
    'ACIKLAMA NVARCHAR(500) NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_SSET_AKTIF DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_SSET_SIRA DEFAULT (0), ' +
    'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_SSET_OLU DEFAULT (SYSUTCDATETIME()), ' +
    'GUNCELLEME_UTC DATETIME2(3) NULL )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''UQ_CRM_SORU_SETI_KOD'' AND object_id = OBJECT_ID(''dbo.CRM_SORU_SETI'')) ' +
    'CREATE UNIQUE INDEX UQ_CRM_SORU_SETI_KOD ON dbo.CRM_SORU_SETI (KOD) WHERE KOD IS NOT NULL');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_SORU'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_SORU (' +
    'SORU_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_SORU PRIMARY KEY, ' +
    'SET_ID BIGINT NOT NULL, ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_SORU_SIRA DEFAULT (0), ' +
    'SORU_METNI NVARCHAR(500) NOT NULL, ' +
    'CEVAP_TIPI VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_SORU_CT DEFAULT (''METIN''), ' +
    'ZORUNLU BIT NOT NULL CONSTRAINT DF_CRM_SORU_ZOR DEFAULT (0), ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_SORU_AKTIF DEFAULT (1), ' +
    'CONSTRAINT FK_CRM_SORU_SET FOREIGN KEY (SET_ID) REFERENCES dbo.CRM_SORU_SETI (SET_ID) ON DELETE CASCADE, ' +
    'CONSTRAINT CK_CRM_SORU_CT CHECK (CEVAP_TIPI IN ' +
    '(''EVET_HAYIR'', ''TEK_SECIM'', ''COK_SECIM'', ''METIN'', ''SAYI'', ''TARIH'', ''PUAN'')) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_SORU_SET'' AND object_id = OBJECT_ID(''dbo.CRM_SORU'')) ' +
    'CREATE INDEX IX_CRM_SORU_SET ON dbo.CRM_SORU (SET_ID, SIRA)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_SORU_SECENEK'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_SORU_SECENEK (' +
    'SECENEK_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_SORU_SECENEK PRIMARY KEY, ' +
    'SORU_ID BIGINT NOT NULL, ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_SSEC_SIRA DEFAULT (0), ' +
    'METIN NVARCHAR(300) NOT NULL, ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_SSEC_AKTIF DEFAULT (1), ' +
    'CONSTRAINT FK_CRM_SSEC_SORU FOREIGN KEY (SORU_ID) REFERENCES dbo.CRM_SORU (SORU_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_SSEC_SORU'' AND object_id = OBJECT_ID(''dbo.CRM_SORU_SECENEK'')) ' +
    'CREATE INDEX IX_CRM_SSEC_SORU ON dbo.CRM_SORU_SECENEK (SORU_ID, SIRA)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_TIP_SORU_SETI'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_TIP_SORU_SETI (' +
    'ATAMA_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_TIP_SORU_SETI PRIMARY KEY, ' +
    'AKTIVITE_TIP_ID BIGINT NOT NULL, ' +
    'SET_ID BIGINT NOT NULL, ' +
    'ZORUNLU_MU BIT NOT NULL CONSTRAINT DF_CRM_TSS_ZOR DEFAULT (1), ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_TSS_AKTIF DEFAULT (1), ' +
    'CONSTRAINT UQ_CRM_TIP_SORU_SETI UNIQUE (AKTIVITE_TIP_ID, SET_ID), ' +
    'CONSTRAINT FK_CRM_TSS_TIP FOREIGN KEY (AKTIVITE_TIP_ID) REFERENCES dbo.CRM_AKTIVITE_TIP (TIP_ID), ' +
    'CONSTRAINT FK_CRM_TSS_SET FOREIGN KEY (SET_ID) REFERENCES dbo.CRM_SORU_SETI (SET_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_TSS_TIP'' AND object_id = OBJECT_ID(''dbo.CRM_TIP_SORU_SETI'')) ' +
    'CREATE INDEX IX_CRM_TSS_TIP ON dbo.CRM_TIP_SORU_SETI (AKTIVITE_TIP_ID, AKTIF)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_CEVAP'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_CEVAP (' +
    'CEVAP_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE_CEVAP PRIMARY KEY, ' +
    'AKTIVITE_ID BIGINT NOT NULL, ' +
    'SET_ID BIGINT NULL, ' +
    'SORU_ID BIGINT NOT NULL, ' +
    'SORU_METNI_KOPYA NVARCHAR(500) NULL, ' +
    'CEVAP_TIPI VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'CEVAP_METIN NVARCHAR(MAX) NULL, ' +
    'CEVAP_SAYI DECIMAL(18,4) NULL, ' +
    'CEVAP_TARIH DATETIME2(3) NULL, ' +
    'CEVAP_BIT BIT NULL, ' +
    'CEVAPLAYAN_KULLANICI_ID INT NULL, ' +
    'CEVAP_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_ACEV_UTC DEFAULT (SYSUTCDATETIME()), ' +
    'CONSTRAINT UQ_CRM_AKT_CEVAP UNIQUE (AKTIVITE_ID, SORU_ID), ' +
    'CONSTRAINT FK_CRM_ACEV_AKT FOREIGN KEY (AKTIVITE_ID) REFERENCES dbo.CRM_AKTIVITE (AKTIVITE_ID) ON DELETE CASCADE, ' +
    'CONSTRAINT FK_CRM_ACEV_SORU FOREIGN KEY (SORU_ID) REFERENCES dbo.CRM_SORU (SORU_ID) )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ACEV_AKT'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_CEVAP'')) ' +
    'CREATE INDEX IX_CRM_ACEV_AKT ON dbo.CRM_AKTIVITE_CEVAP (AKTIVITE_ID)');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ACEV_SORU'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_CEVAP'')) ' +
    'CREATE INDEX IX_CRM_ACEV_SORU ON dbo.CRM_AKTIVITE_CEVAP (SORU_ID)');

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_CEVAP_SECENEK'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_CEVAP_SECENEK (' +
    'ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKT_CEVAP_SEC PRIMARY KEY, ' +
    'CEVAP_ID BIGINT NOT NULL, ' +
    'SECENEK_ID BIGINT NULL, ' +
    'SECENEK_METNI_KOPYA NVARCHAR(300) NULL, ' +
    'CONSTRAINT FK_CRM_ACEVSEC_CEVAP FOREIGN KEY (CEVAP_ID) REFERENCES dbo.CRM_AKTIVITE_CEVAP (CEVAP_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ACEVSEC_CEVAP'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_CEVAP_SECENEK'')) ' +
    'CREATE INDEX IX_CRM_ACEVSEC_CEVAP ON dbo.CRM_AKTIVITE_CEVAP_SECENEK (CEVAP_ID)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmSoruSeti'', ''CRM - Kontrol Listesi (Soru Setleri)''), ' +
      '(''CrmKontrolRapor'', ''CRM - Kontrol Listesi Raporu'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmSoruSeti'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmSoruSeti'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmKontrolRapor'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmKontrolRapor'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 18) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (18, ''CRM aktivite kontrol listesi: soru setleri, sorular, secenekler, tip atama, cevaplar, durum KAPANIS_MI'')');
end;

procedure CrmSchemaApplyMigration19(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmTakvim'', ''CRM - Takvim'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmTakvim'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmTakvim'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 19) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (19, ''CRM aktivite/gorev takvim ekrani (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration20(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_AKTIVITE_LOG'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_AKTIVITE_LOG (' +
    'LOG_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_AKTIVITE_LOG PRIMARY KEY, ' +
    'AKTIVITE_ID BIGINT NOT NULL, ' +
    'KAYNAK VARCHAR(10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ISLEM VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'ALAN_ADI VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ESKI_DEGER VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'YENI_DEGER VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'ACIKLAMA VARCHAR(500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
    'KULLANICI_ID INT NULL, ' +
    'ISLEM_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_AKTLOG_UTC DEFAULT (SYSUTCDATETIME()), ' +
    'CONSTRAINT FK_CRM_AKTLOG_AKT FOREIGN KEY (AKTIVITE_ID) REFERENCES dbo.CRM_AKTIVITE (AKTIVITE_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKTLOG_AKT'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_LOG'')) ' +
    'CREATE INDEX IX_CRM_AKTLOG_AKT ON dbo.CRM_AKTIVITE_LOG (AKTIVITE_ID, ISLEM_UTC DESC)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmAktiviteRapor'', ''CRM - Aktivite Durum Raporu''), ' +
      '(''CrmAktiviteTarihce'', ''CRM - Aktivite/Gorev Tarihcesi'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, v.FN, 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'CROSS JOIN (VALUES (''CrmAktiviteRapor''), (''CrmAktiviteTarihce'')) AS v(FN) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = v.FN)');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 20) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (20, ''CRM aktivite log/tarihce tablosu, durum raporu (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration21(AConn: TUniConnection);
begin
  { Mevcut aktivite/gorev kayitlari icin OLUSTUR log satiri (tarihce raporu bos kalmasin). }
  CrmExec(AConn,
    'INSERT INTO dbo.CRM_AKTIVITE_LOG (AKTIVITE_ID, KAYNAK, ISLEM, ALAN_ADI, ESKI_DEGER, YENI_DEGER, ACIKLAMA, KULLANICI_ID, ISLEM_UTC) ' +
    'SELECT A.AKTIVITE_ID, CASE WHEN A.TIP = ''TASK'' THEN ''GOREV'' ELSE ''AKTIVITE'' END, ''OLUSTUR'', ''Konu'', '''', ' +
    'LEFT(A.KONU, 500), ''Mevcut kayit (ilk yukleme)'', A.OLUSTURAN_KULLANICI_ID, A.OLUSTURMA_UTC ' +
    'FROM dbo.CRM_AKTIVITE A ' +
    'WHERE NOT EXISTS (SELECT 1 FROM dbo.CRM_AKTIVITE_LOG L WHERE L.AKTIVITE_ID = A.AKTIVITE_ID AND L.ISLEM = ''OLUSTUR'')');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 21) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (21, ''CRM_AKTIVITE_LOG: mevcut aktivite/gorev kayitlari icin OLUSTUR geri yukleme'')');
end;

procedure CrmSchemaApplyMigration22(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''TOPLAM_YOL_KM'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD TOPLAM_YOL_KM DECIMAL(10,2) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''MESAFE_HESAP_UTC'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD MESAFE_HESAP_UTC DATETIME2(3) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GPS_EKSIK_MOD'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GPS_EKSIK_MOD INT NOT NULL CONSTRAINT DF_CRM_ROTA_GPSMOD DEFAULT (0)');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''BACAK_KM'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD BACAK_KM DECIMAL(10,2) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''GPS_EKSIK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD GPS_EKSIK BIT NOT NULL CONSTRAINT DF_CRM_ROTA_DGPS DEFAULT (0)');
  end;

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_ROTA_PLAN_PERSONEL'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_ROTA_PLAN_PERSONEL (' +
    'ROTA_ID BIGINT NOT NULL, ' +
    'KULLANICI_ID INT NOT NULL, ' +
    'CONSTRAINT PK_CRM_ROTA_PLAN_PERS PRIMARY KEY (ROTA_ID, KULLANICI_ID), ' +
    'CONSTRAINT FK_CRM_ROTA_PERS_ROTA FOREIGN KEY (ROTA_ID) REFERENCES dbo.CRM_ROTA_PLAN (ROTA_ID) ON DELETE CASCADE )');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ROTA_PERS_KUL'' AND object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN_PERSONEL'')) ' +
    'CREATE INDEX IX_CRM_ROTA_PERS_KUL ON dbo.CRM_ROTA_PLAN_PERSONEL (KULLANICI_ID, ROTA_ID)');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmRotaKmRapor'', ''CRM - Rota Km Raporu'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaKmRapor'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaKmRapor'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 22) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (22, ''Rota yol km, personel atama, km raporu (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration23(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''POTANSIYEL_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD POTANSIYEL_ID BIGINT NULL');
    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_AKT_POT''') = 0 then
      if CrmScalarInt(AConn,
        'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_POTANSIYEL_MUSTERI'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
        CrmExec(AConn,
          'ALTER TABLE dbo.CRM_AKTIVITE ADD CONSTRAINT FK_CRM_AKT_POT FOREIGN KEY (POTANSIYEL_ID) ' +
          'REFERENCES dbo.CRM_POTANSIYEL_MUSTERI (POTANSIYEL_ID)');
    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_AKT_POT'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
      CrmExec(AConn, 'CREATE INDEX IX_CRM_AKT_POT ON dbo.CRM_AKTIVITE (POTANSIYEL_ID)');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 23) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (23, ''CRM_AKTIVITE.POTANSIYEL_ID (potansiyel musteri baglantisi)'')');
end;

procedure CrmSchemaApplyMigration24(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_BAGLANTI_DURUM_KURAL'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_BAGLANTI_DURUM_KURAL (' +
    'KURAL_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_BAGLANTI_DURUM_KURAL PRIMARY KEY, ' +
    'KAYNAK_TIP VARCHAR(30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
    'HEDEF_DURUM_ID BIGINT NOT NULL, ' +
    'PROMPT_KULLANICI BIT NOT NULL CONSTRAINT DF_CRM_BAGL_DUR_PR DEFAULT (1), ' +
    'SESSIZ_UYGULA BIT NOT NULL CONSTRAINT DF_CRM_BAGL_DUR_SE DEFAULT (0), ' +
    'AKTIF BIT NOT NULL CONSTRAINT DF_CRM_BAGL_DUR_AK DEFAULT (1), ' +
    'SIRA INT NOT NULL CONSTRAINT DF_CRM_BAGL_DUR_SR DEFAULT (0), ' +
    'CONSTRAINT UQ_CRM_BAGL_DUR_KAYNAK UNIQUE (KAYNAK_TIP), ' +
    'CONSTRAINT FK_CRM_BAGL_DUR_DUR FOREIGN KEY (HEDEF_DURUM_ID) REFERENCES dbo.CRM_AKTIVITE_DURUM (DURUM_ID) )');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmParamBaglantiDurum'', ''CRM - Baglanti Durum Kurallari'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamBaglantiDurum'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamBaglantiDurum'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 24) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (24, ''Baglanti durum kurallari, Netsis siparis secimi (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration25(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmRotaDurakSec'', ''CRM - Rota durak secimi (bolge)'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaDurakSec'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaDurakSec'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 25) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (25, ''Rota bolge durak secimi, gorev iptal, parametre GPS UI (FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration26(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_ONAYDA_GOREV_OTO'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_ONAYDA_GOREV_OTO INT NOT NULL CONSTRAINT DF_PARAM_ROTA_GOREV_OTO DEFAULT (1)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_ZAMAN_MOD'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_ZAMAN_MOD INT NOT NULL CONSTRAINT DF_PARAM_ROTA_GOREV_ZM DEFAULT (0)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_BAS_SAAT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_BAS_SAAT VARCHAR(5) NULL CONSTRAINT DF_PARAM_ROTA_GOREV_BS DEFAULT (''09:00'')');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_DURAK_DK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_DURAK_DK INT NOT NULL CONSTRAINT DF_PARAM_ROTA_GOREV_DK DEFAULT (45)');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET ROTA_GOREV_BAS_SAAT = ''09:00'' ' +
      'WHERE ROTA_GOREV_BAS_SAAT IS NULL OR LTRIM(RTRIM(ROTA_GOREV_BAS_SAAT)) = ''''');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 26) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (26, ''PARAMETRE rota onay gorev otomasyon ve zaman plani'')');
end;

procedure CrmSchemaApplyMigration27(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GOREV_SORU_SET_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GOREV_SORU_SET_ID BIGINT NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_BITIS_ENLEM'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD ROTA_BITIS_ENLEM DECIMAL(18,8) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_BITIS_BOYLAM'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD ROTA_BITIS_BOYLAM DECIMAL(18,8) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_MESAI_DK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_MESAI_DK INT NOT NULL CONSTRAINT DF_PARAM_ROTA_GOREV_MESAI DEFAULT (480)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_HIZ_KMH'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_HIZ_KMH INT NOT NULL CONSTRAINT DF_PARAM_ROTA_GOREV_HIZ DEFAULT (50)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_SORU_SET_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_SORU_SET_ID BIGINT NULL');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET ROTA_BITIS_ENLEM = 38.6249, ROTA_BITIS_BOYLAM = 27.4294 ' +
      'WHERE ROTA_BITIS_ENLEM IS NULL OR ROTA_BITIS_BOYLAM IS NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 27) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (27, ''Rota gorev soru seti, bitis GPS, AI zamanlama parametreleri'')');
end;

procedure CrmSchemaApplyMigration28(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''AKTIVITE_BITIS_TARIHI'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD AKTIVITE_BITIS_TARIHI DATETIME2(3) NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 28) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (28, ''CRM_AKTIVITE aktivite bitis tarihi (tarih/saat)'')');
end;

procedure CrmSchemaApplyMigration29(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''TEKLIF_FISNO'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.CRM_AKTIVITE ADD TEKLIF_FISNO VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL');
    if CrmScalarInt(AConn,
      'SELECT COUNT(*) FROM sys.indexes WHERE name = ''IX_CRM_AKT_TEKLIF_FISNO'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_CRM_AKT_TEKLIF_FISNO ON dbo.CRM_AKTIVITE (TEKLIF_FISNO) WHERE TEKLIF_FISNO IS NOT NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 29) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (29, ''CRM_AKTIVITE SIPARIS_BASLIK teklif fis no (TEKLIF_FISNO)'')');
end;

procedure CrmSchemaApplyMigration30(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.SIPARIS_BASLIK'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.SIPARIS_BASLIK'', ''AcikKapaliTarih'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.SIPARIS_BASLIK ADD AcikKapaliTarih DATETIME NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 30) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (30, ''SIPARIS_BASLIK acik/kapali kapanis tarihi (AcikKapaliTarih)'')');
end;

procedure CrmSchemaApplyMigration31(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmParamRotaGps'', ''CRM - Rota GPS tanimlari'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmParamRotaGps'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmParamRotaGps'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 31) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (31, ''Rota GPS sube tanimi ekrani (CrmParamRotaGps, FormName, YETKI)'')');
end;

procedure CrmSchemaApplyMigration32(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GOREV_ZIYARET_DK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GOREV_ZIYARET_DK INT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GOREV_MESAI_BAS_SAAT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GOREV_MESAI_BAS_SAAT VARCHAR(5) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GOREV_MESAI_BIT_SAAT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GOREV_MESAI_BIT_SAAT VARCHAR(5) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''GOREV_HIZ_KMH'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD GOREV_HIZ_KMH INT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''ZAMAN_PLAN_UTC'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD ZAMAN_PLAN_UTC DATETIME2(3) NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN_DURAK'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''PLAN_BAS_ZAMAN'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD PLAN_BAS_ZAMAN DATETIME2(3) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''PLAN_BIT_ZAMAN'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD PLAN_BIT_ZAMAN DATETIME2(3) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN_DURAK'', ''PLAN_YOL_DK'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN_DURAK ADD PLAN_YOL_DK INT NULL');
  end;

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_GOREV_BIT_SAAT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD ROTA_GOREV_BIT_SAAT VARCHAR(5) NULL CONSTRAINT DF_PARAM_ROTA_GOREV_BS2 DEFAULT (''18:00'')');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET ROTA_GOREV_BIT_SAAT = ''18:00'' ' +
      'WHERE ROTA_GOREV_BIT_SAAT IS NULL OR LTRIM(RTRIM(ROTA_GOREV_BIT_SAAT)) = ''''');
  end;

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmRotaZamanPlan'', ''CRM - Rota zaman plani onizleme'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmRotaZamanPlan'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmRotaZamanPlan'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 32) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (32, ''Rota zaman plani kolonlari ve onizleme formu (CrmRotaZamanPlan)'')');
end;

procedure CrmSchemaApplyMigration33(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmPersonelPerformansRapor'', ''CRM - Personel Performans Raporu'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');
  end;

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmPersonelPerformansRapor'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmPersonelPerformansRapor'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 33) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (33, ''Personel performans raporu (CrmPersonelPerformansRapor, FormName, YETKI)'')');
end;

function CrmAuditSqlColType(const ATypeName: string; AMaxLen, APrec, AScale: Integer): string;
begin
  if SameText(ATypeName, 'nvarchar') and (AMaxLen < 0) then
    Result := 'NVARCHAR(MAX)'
  else if SameText(ATypeName, 'varchar') and (AMaxLen < 0) then
    Result := 'VARCHAR(MAX)'
  else if SameText(ATypeName, 'varbinary') and (AMaxLen < 0) then
    Result := 'VARBINARY(MAX)'
  else if SameText(ATypeName, 'nvarchar') then
    Result := 'NVARCHAR(' + IntToStr(AMaxLen div 2) + ')'
  else if SameText(ATypeName, 'nchar') then
    Result := 'NCHAR(' + IntToStr(AMaxLen div 2) + ')'
  else if SameText(ATypeName, 'varchar') then
    Result := 'VARCHAR(' + IntToStr(AMaxLen) + ')'
  else if SameText(ATypeName, 'char') then
    Result := 'CHAR(' + IntToStr(AMaxLen) + ')'
  else if SameText(ATypeName, 'varbinary') then
    Result := 'VARBINARY(' + IntToStr(AMaxLen) + ')'
  else if SameText(ATypeName, 'binary') then
    Result := 'BINARY(' + IntToStr(AMaxLen) + ')'
  else if SameText(ATypeName, 'decimal') or SameText(ATypeName, 'numeric') then
    Result := UpperCase(ATypeName) + '(' + IntToStr(APrec) + ',' + IntToStr(AScale) + ')'
  else if SameText(ATypeName, 'datetime2') then
    Result := 'DATETIME2(' + IntToStr(AScale) + ')'
  else if SameText(ATypeName, 'datetimeoffset') then
    Result := 'DATETIMEOFFSET(' + IntToStr(AScale) + ')'
  else if SameText(ATypeName, 'time') then
    Result := 'TIME(' + IntToStr(AScale) + ')'
  else
    Result := UpperCase(ATypeName);
end;

procedure CrmSchemaEnsureAuditForTable(AConn: TUniConnection; const ATable: string);
var
  Q: TUniQuery;
  LogTbl, TrgName, Sql, ColDefs, InsCols, SelCols, Cn: string;
begin
  if (ATable = '') or SameText(ATable, 'CRM_SCHEMA_GECMIS') then
    Exit;
  LogTbl := ATable + '_Log';
  TrgName := 'TR_' + ATable + '_Log_UD';
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.' + LogTbl + ''',''U'') IS NULL THEN 0 ELSE 1 END') = 0 then
  begin
    ColDefs := '';
    InsCols := '';
    SelCols := '';
    Q := TUniQuery.Create(nil);
    try
      Q.Connection := AConn;
      Q.SQL.Text :=
        'SELECT c.name, t.name AS type_name, c.max_length, c.precision, c.scale ' +
        'FROM sys.columns c INNER JOIN sys.types t ON c.user_type_id = t.user_type_id ' +
        'WHERE c.object_id = OBJECT_ID(''dbo.' + ATable + ''') ORDER BY c.column_id';
      Q.Open;
      while not Q.Eof do
      begin
        Cn := Q.FieldByName('name').AsString;
        if ColDefs <> '' then
        begin
          ColDefs := ColDefs + ', ';
          InsCols := InsCols + ', ';
          SelCols := SelCols + ', ';
        end;
        ColDefs := ColDefs + '[' + Cn + '] ' +
          CrmAuditSqlColType(Q.FieldByName('type_name').AsString,
            Q.FieldByName('max_length').AsInteger, Q.FieldByName('precision').AsInteger,
            Q.FieldByName('scale').AsInteger) + ' NULL';
        InsCols := InsCols + '[' + Cn + ']';
        SelCols := SelCols + 'd.[' + Cn + ']';
        Q.Next;
      end;
      Q.Close;
    finally
      Q.Free;
    end;
    if ColDefs = '' then
      Exit;
    { PK/DF adlari tablo adindan turetilmez: SQL Server case-insensitive oldugundan
      PK_CRM_AKTIVITE_Log ile PK_CRM_AKTIVITE_LOG (DEGISIM_LOG tablosu) cakisir. }
    Sql :=
      'CREATE TABLE dbo.' + LogTbl + ' (' +
      'LOG_ROW_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AUD_' + ATable + ' PRIMARY KEY, ' +
      'LOG_ACTION CHAR(1) NOT NULL, ' +
      'LOG_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_AUD_' + ATable + '_UTC DEFAULT (SYSUTCDATETIME()), ' +
      'LOG_DB_USER SYSNAME NULL, LOG_APP_USER INT NULL, ' + ColDefs + ')';
    CrmExec(AConn, Sql);
  end;

  CrmExec(AConn, 'IF OBJECT_ID(''dbo.' + TrgName + ''',''TR'') IS NOT NULL DROP TRIGGER dbo.' + TrgName);
  InsCols := '';
  SelCols := '';
  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT c.name FROM sys.columns c ' +
      'WHERE c.object_id = OBJECT_ID(''dbo.' + ATable + ''') ORDER BY c.column_id';
    Q.Open;
    while not Q.Eof do
    begin
      Cn := Q.FieldByName('name').AsString;
      if InsCols <> '' then
      begin
        InsCols := InsCols + ', ';
        SelCols := SelCols + ', ';
      end;
      InsCols := InsCols + '[' + Cn + ']';
      SelCols := SelCols + 'd.[' + Cn + ']';
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;
  if InsCols = '' then
    Exit;
  Sql :=
    'CREATE TRIGGER dbo.' + TrgName + ' ON dbo.' + ATable + ' AFTER UPDATE, DELETE AS ' +
    'BEGIN SET NOCOUNT ON; IF TRIGGER_NESTLEVEL() > 1 RETURN; ' +
    'INSERT INTO dbo.' + LogTbl + ' (LOG_ACTION, LOG_DB_USER, LOG_APP_USER, ' + InsCols + ') ' +
    'SELECT CASE WHEN EXISTS(SELECT 1 FROM inserted) THEN ''U'' ELSE ''D'' END, ' +
    'SUSER_SNAME(), TRY_CAST(SESSION_CONTEXT(N''CRM_APP_USER'') AS INT), ' + SelCols +
    ' FROM deleted d; END';
  CrmExec(AConn, Sql);
end;

procedure CrmSchemaFixAktiviteDegisimLogNames(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE_LOG'',''U'') IS NOT NULL ' +
    'AND OBJECT_ID(''dbo.CRM_AKTIVITE_DEGISIM_LOG'',''U'') IS NULL THEN 1 ELSE 0 END') = 1 then
    CrmExec(AConn, 'EXEC sp_rename ''dbo.CRM_AKTIVITE_LOG'', ''CRM_AKTIVITE_DEGISIM_LOG''');
  CrmExec(AConn,
    'IF EXISTS (SELECT 1 FROM sys.key_constraints k WHERE k.name = ''PK_CRM_AKTIVITE_LOG'' ' +
    'AND k.parent_object_id = OBJECT_ID(''dbo.CRM_AKTIVITE_DEGISIM_LOG'')) ' +
    'EXEC sp_rename ''PK_CRM_AKTIVITE_LOG'', ''PK_CRM_AKTIVITE_DEGISIM_LOG'', ''OBJECT''');
end;

procedure CrmSchemaApplyMigration34(AConn: TUniConnection);
var
  Q: TUniQuery;
  Tbl: string;
begin
  CrmSchemaFixAktiviteDegisimLogNames(AConn);

  Q := TUniQuery.Create(nil);
  try
    Q.Connection := AConn;
    Q.SQL.Text :=
      'SELECT t.name FROM sys.tables t WHERE t.schema_id = SCHEMA_ID(''dbo'') ' +
      'AND t.name LIKE ''CRM[_]%'' ESCAPE ''\'' ' +
      'AND t.name NOT LIKE ''%[_]Log'' ESCAPE ''\'' ' +
      'AND t.name NOT LIKE ''%[_]DEGISIM_LOG'' ESCAPE ''\'' ' +
      'AND t.name <> ''CRM_SCHEMA_GECMIS'' ORDER BY t.name';
    Q.Open;
    while not Q.Eof do
    begin
      Tbl := Q.FieldByName('name').AsString;
      CrmSchemaEnsureAuditForTable(AConn, Tbl);
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 34) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (34, ''CRM tablo audit: DEGISIM_LOG rename + CRM_*_Log trigger'')');
end;

procedure CrmSchemaApplyMigration35(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.Kullanici'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.Kullanici'', ''EPOSTA'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.Kullanici ADD EPOSTA NVARCHAR(255) NULL');

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_AKTIF'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_AKTIF INT NOT NULL CONSTRAINT DF_PARAM_CRM_MAIL_AKTIF DEFAULT (0)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_SMTP_HOST'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_SMTP_HOST NVARCHAR(200) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_SMTP_PORT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_SMTP_PORT INT NOT NULL CONSTRAINT DF_PARAM_CRM_MAIL_PORT DEFAULT (587)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_KULLANICI'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_KULLANICI NVARCHAR(200) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_SIFRE'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_SIFRE NVARCHAR(500) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_GONDEREN_AD'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_GONDEREN_AD NVARCHAR(200) NULL');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET CRM_MAIL_SMTP_HOST = ''smtp.office365.com'' ' +
      'WHERE CRM_MAIL_SMTP_HOST IS NULL OR LTRIM(RTRIM(CRM_MAIL_SMTP_HOST)) = ''''');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET CRM_MAIL_SMTP_PORT = 587 WHERE CRM_MAIL_SMTP_PORT IS NULL OR CRM_MAIL_SMTP_PORT <= 0');
  end;

  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.CRM_MAIL_LOG'',''U'') IS NULL ' +
    'CREATE TABLE dbo.CRM_MAIL_LOG (' +
    'LOG_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_MAIL_LOG PRIMARY KEY, ' +
    'GOREV_ID BIGINT NULL, AKTIVITE_ID BIGINT NULL, ALICI_EPOSTA NVARCHAR(255) NULL, ' +
    'KONU NVARCHAR(500) NULL, DURUM VARCHAR(20) NOT NULL, HATA_MESAJI NVARCHAR(1000) NULL, ' +
    'GONDERIM_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_MAIL_LOG_UTC DEFAULT (SYSUTCDATETIME()))');
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_MAIL_LOG_GOREV'' ' +
    'AND object_id = OBJECT_ID(''dbo.CRM_MAIL_LOG'')) ' +
    'CREATE INDEX IX_CRM_MAIL_LOG_GOREV ON dbo.CRM_MAIL_LOG (GOREV_ID, GONDERIM_UTC DESC)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 35) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (35, ''CRM gorev mail: Kullanici.EPOSTA, PARAMETRE mail, CRM_MAIL_LOG'')');
end;

procedure CrmSchemaApplyMigration36(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.Kullanici'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.Kullanici'', ''EPOSTA'') IS NULL THEN 0 ELSE 1 END') > 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.Kullanici ALTER COLUMN EPOSTA VARCHAR(255) NULL');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 36) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (36, ''Kullanici.EPOSTA VARCHAR tip duzeltmesi'')');
end;

procedure CrmSchemaApplyMigration37(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_MAIL_USE_TLS'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_MAIL_USE_TLS INT NOT NULL CONSTRAINT DF_PARAM_CRM_MAIL_TLS DEFAULT (1)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 37) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (37, ''PARAMETRE.CRM_MAIL_USE_TLS (ic SMTP TLS secimi)'')');
end;

procedure CrmSchemaApplyMigration38(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_TEKLIF'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_TEKLIF'', ''IPTAL_NEDEN'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_TEKLIF ADD IPTAL_NEDEN NVARCHAR(500) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_TEKLIF'', ''IPTAL_TARIHI'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_TEKLIF ADD IPTAL_TARIHI DATETIME2(3) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_TEKLIF'', ''IPTAL_KULLANICI_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_TEKLIF ADD IPTAL_KULLANICI_ID INT NULL');
  end;
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''IPTAL_NEDEN'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD IPTAL_NEDEN NVARCHAR(500) NULL');
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.SIPARIS_BASLIK'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.SIPARIS_BASLIK'', ''IPTAL_NEDEN'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.SIPARIS_BASLIK ADD IPTAL_NEDEN NVARCHAR(500) NULL');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 38) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (38, ''Teklif/siparis iptal nedeni ve CRM aktivite IPTAL_NEDEN'')');
end;

procedure CrmSchemaApplyMigration39(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''ROTA_ONAY_EPOSTA'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.PARAMETRE ADD ROTA_ONAY_EPOSTA NVARCHAR(500) NULL');

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_ROTA_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_ROTA_PLAN'', ''ONAY_TALEP_UTC'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN ADD ONAY_TALEP_UTC DATETIME2(3) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(''dbo.CRM_ROTA_PLAN'') AND name = ''CK_CRM_ROTA_DURUM'') THEN 1 ELSE 0 END') > 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_ROTA_PLAN DROP CONSTRAINT CK_CRM_ROTA_DURUM');
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_ROTA_PLAN ADD CONSTRAINT CK_CRM_ROTA_DURUM CHECK (DURUM IN (''TASLAK'', ''ONAY_BEKLIYOR'', ''ONAYLI'', ''IPTAL''))');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 39) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (39, ''Rota ONAY_BEKLIYOR, ONAY_TALEP_UTC, ROTA_ONAY_EPOSTA'')');
end;

procedure CrmSchemaApplyMigration40(AConn: TUniConnection);
begin
  CrmExec(AConn,
    'IF OBJECT_ID(''dbo.TRK'',''FN'') IS NULL ' +
    'EXEC(''CREATE FUNCTION dbo.TRK(@S NVARCHAR(MAX)) RETURNS NVARCHAR(MAX) AS BEGIN RETURN @S END'')');

  CrmExec(AConn,
    'ALTER FUNCTION dbo.TRK(@S NVARCHAR(MAX)) RETURNS NVARCHAR(MAX) AS BEGIN ' +
    'DECLARE @R NVARCHAR(MAX); ' +
    'SET @R = ISNULL(@S, ''''); ' +
    'SET @R = UPPER(@R); ' +
    'SET @R = REPLACE(@R, N''İ'', N''I''); ' +
    'SET @R = REPLACE(@R, N''I'', N''I''); ' +
    'SET @R = REPLACE(@R, N''Ş'', N''S''); ' +
    'SET @R = REPLACE(@R, N''Ğ'', N''G''); ' +
    'SET @R = REPLACE(@R, N''Ü'', N''U''); ' +
    'SET @R = REPLACE(@R, N''Ö'', N''O''); ' +
    'SET @R = REPLACE(@R, N''Ç'', N''C''); ' +
    'RETURN @R; END');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 40) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (40, ''dbo.TRK normalize fonksiyonu eklendi'')');
end;

procedure CrmSchemaApplyMigration41(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.PARAMETRE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_MAIL_AKTIF'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_OZET_MAIL_AKTIF INT NOT NULL CONSTRAINT DF_PARAM_CRM_OZET_AKTIF DEFAULT (0)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_MAIL_SAAT'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_OZET_MAIL_SAAT VARCHAR(5) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_MAIL_ALICILAR'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_OZET_MAIL_ALICILAR NVARCHAR(500) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_APP_BASE_URL'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_APP_BASE_URL NVARCHAR(300) NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.PARAMETRE'', ''CRM_OZET_SON_GONDERIM_TARIH'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn,
        'ALTER TABLE dbo.PARAMETRE ADD CRM_OZET_SON_GONDERIM_TARIH DATE NULL');
    CrmExec(AConn,
      'UPDATE dbo.PARAMETRE SET CRM_OZET_MAIL_SAAT = ''18:00'' ' +
      'WHERE CRM_OZET_MAIL_SAAT IS NULL OR LTRIM(RTRIM(CRM_OZET_MAIL_SAAT)) = ''''');
  end;

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmGunlukOzet'', ''CRM - Gunluk Ozet'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmGunlukOzet'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmGunlukOzet'')');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 41) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (41, ''Gunluk ozet dashboard + 18:00 ozet mail parametreleri'')');
end;

procedure CrmSchemaApplyMigration42(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_IPTAL_LOG'',''U'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn,
      'CREATE TABLE dbo.CRM_IPTAL_LOG (' +
      'LOG_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_IPTAL_LOG PRIMARY KEY, ' +
      'KAYNAK_TUR VARCHAR(20) NOT NULL, KAYNAK_ID BIGINT NULL, KAYNAK_REF NVARCHAR(50) NULL, ' +
      'IPTAL_NEDEN NVARCHAR(500) NOT NULL, KULLANICI_ID INT NULL, ' +
      'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_IPTAL_LOG_T DEFAULT (SYSUTCDATETIME()))');
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_IPTAL_LOG'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_IPTAL_LOG_TUR'' AND object_id = OBJECT_ID(''dbo.CRM_IPTAL_LOG'')) THEN 1 ELSE 0 END') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_CRM_IPTAL_LOG_TUR ON dbo.CRM_IPTAL_LOG (KAYNAK_TUR, OLUSTURMA_UTC DESC)');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_IPTAL_LOG_REF'' AND object_id = OBJECT_ID(''dbo.CRM_IPTAL_LOG'')) THEN 1 ELSE 0 END') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_CRM_IPTAL_LOG_REF ON dbo.CRM_IPTAL_LOG (KAYNAK_REF)');
  end;
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 42) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (42, ''CRM_IPTAL_LOG ortak iptal log tablosu'')');
end;

procedure CrmSchemaApplyMigration43(AConn: TUniConnection);
begin
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.Kullanici'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.Kullanici'', ''UST_YONETICI_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.Kullanici ADD UST_YONETICI_ID INT NULL');
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_Kullanici_UST_YONETICI'' AND object_id = OBJECT_ID(''dbo.Kullanici'')) THEN 1 ELSE 0 END') = 0 then
      CrmExec(AConn,
        'CREATE INDEX IX_Kullanici_UST_YONETICI ON dbo.Kullanici (UST_YONETICI_ID) WHERE UST_YONETICI_ID IS NOT NULL');
  end;
  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 43) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (43, ''Kullanici.UST_YONETICI_ID hiyerarşi'')');
end;

procedure CrmSchemaApplyMigration44(AConn: TUniConnection);
begin
  { Is/Gorev planlama (haritasiz rota benzeri): telefon aramasi gorev plani }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_IS_PLAN'',''U'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn,
      'CREATE TABLE dbo.CRM_IS_PLAN (' +
      'IS_PLAN_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_IS_PLAN PRIMARY KEY, ' +
      'BASLIK NVARCHAR(150) NOT NULL, ' +
      'PLAN_TARIHI DATE NOT NULL, ' +
      'DURUM VARCHAR(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT DF_CRM_ISP_DURUM DEFAULT (''TASLAK''), ' +
      'ATANAN_KULLANICI_ID INT NULL, ' +
      'SORU_SET_ID BIGINT NULL, ' +
      'ARAMA_SURE_DK INT NOT NULL CONSTRAINT DF_CRM_ISP_SURE DEFAULT (15), ' +
      'MESAI_BAS VARCHAR(5) NULL, ' +
      'MESAI_BIT VARCHAR(5) NULL, ' +
      'MOLA_BAS VARCHAR(5) NULL, ' +
      'MOLA_BIT VARCHAR(5) NULL, ' +
      'ACIKLAMA NVARCHAR(500) NULL, ' +
      'OLUSTURAN_KULLANICI_ID INT NULL, ' +
      'OLUSTURMA_UTC DATETIME2(3) NOT NULL CONSTRAINT DF_CRM_ISP_OLUS DEFAULT (SYSUTCDATETIME()), ' +
      'GUNCELLEME_UTC DATETIME2(3) NULL, ' +
      'ONAY_TALEP_UTC DATETIME2(3) NULL, ' +
      'ONAY_UTC DATETIME2(3) NULL, ' +
      'ONAYLAYAN_KULLANICI_ID INT NULL, ' +
      'CONSTRAINT CK_CRM_ISP_DURUM CHECK (DURUM IN (''TASLAK'', ''ONAY_BEKLIYOR'', ''ONAYLI'', ''IPTAL'')), ' +
      'CONSTRAINT FK_CRM_ISP_SORUSET FOREIGN KEY (SORU_SET_ID) REFERENCES dbo.CRM_SORU_SETI (SET_ID))');

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_IS_PLAN_DETAY'',''U'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn,
      'CREATE TABLE dbo.CRM_IS_PLAN_DETAY (' +
      'DETAY_ID BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CRM_IS_PLAN_DETAY PRIMARY KEY, ' +
      'IS_PLAN_ID BIGINT NOT NULL, ' +
      'SIRA INT NOT NULL CONSTRAINT DF_CRM_ISPD_SIRA DEFAULT (0), ' +
      'KAYNAK_TIP CHAR(1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL, ' +
      'NETSIS_CARI_KOD VARCHAR(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL, ' +
      'POTANSIYEL_ID BIGINT NULL, ' +
      'UNVAN NVARCHAR(200) NULL, ' +
      'TELEFON NVARCHAR(50) NULL, ' +
      'PLAN_BAS DATETIME2(3) NULL, ' +
      'PLAN_BIT DATETIME2(3) NULL, ' +
      'AKTIVITE_ID BIGINT NULL, ' +
      'GOREV_ID BIGINT NULL, ' +
      'HATA NVARCHAR(500) NULL, ' +
      'CONSTRAINT FK_CRM_ISPD_PLAN FOREIGN KEY (IS_PLAN_ID) REFERENCES dbo.CRM_IS_PLAN (IS_PLAN_ID) ON DELETE CASCADE, ' +
      'CONSTRAINT FK_CRM_ISPD_POT FOREIGN KEY (POTANSIYEL_ID) REFERENCES dbo.CRM_POTANSIYEL_MUSTERI (POTANSIYEL_ID), ' +
      'CONSTRAINT CK_CRM_ISPD_KAYNAK CHECK ( ' +
      '(KAYNAK_TIP = ''C'' AND NETSIS_CARI_KOD IS NOT NULL AND POTANSIYEL_ID IS NULL) OR ' +
      '(KAYNAK_TIP = ''P'' AND POTANSIYEL_ID IS NOT NULL AND NETSIS_CARI_KOD IS NULL) ) )');

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_ISPD_PLAN'' AND object_id = OBJECT_ID(''dbo.CRM_IS_PLAN_DETAY'')) THEN 1 ELSE 0 END') = 0 then
    CrmExec(AConn,
      'CREATE INDEX IX_CRM_ISPD_PLAN ON dbo.CRM_IS_PLAN_DETAY (IS_PLAN_ID, SIRA)');

  if CrmScalarInt(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''IS_PLAN_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD IS_PLAN_ID BIGINT NULL');
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''IS_PLAN_DETAY_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD IS_PLAN_DETAY_ID BIGINT NULL');
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN EXISTS (SELECT 1 FROM sys.indexes WHERE name = ''IX_CRM_AKT_ISPLAN'' AND object_id = OBJECT_ID(''dbo.CRM_AKTIVITE'')) THEN 1 ELSE 0 END') = 0 then
    CrmExec(AConn,
      'CREATE INDEX IX_CRM_AKT_ISPLAN ON dbo.CRM_AKTIVITE (IS_PLAN_ID) WHERE IS_PLAN_ID IS NOT NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''FormName'' AND schema_id = SCHEMA_ID(''dbo'')') > 0 then
    CrmExec(AConn,
      'INSERT INTO dbo.FormName (FormName, FormCaption) SELECT v.FN, v.FC FROM (VALUES ' +
      '(''CrmIsPlan'', ''CRM - Is/Gorev Plani''), ' +
      '(''CrmIsPlanListe'', ''CRM - Is Plani Listesi'')) AS v(FN, FC) ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.FormName f WHERE f.FormName = v.FN)');

  if (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''YETKI'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) and
     (CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.tables WHERE name = ''KULLANICIGRUP'' AND schema_id = SCHEMA_ID(''dbo'')') > 0) then
  begin
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmIsPlan'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmIsPlan'')');
    CrmExec(AConn,
      'INSERT INTO dbo.YETKI (KullaniciGrupID, FormName, Gor, Sil, Degistir, Kaydet) ' +
      'SELECT g.KullaniciGrupID, ''CrmIsPlanListe'', 1, 1, 1, 1 FROM dbo.KULLANICIGRUP g ' +
      'WHERE NOT EXISTS (SELECT 1 FROM dbo.YETKI y WHERE y.KullaniciGrupID = g.KullaniciGrupID AND y.FormName = ''CrmIsPlanListe'')');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 44) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (44, ''Is/Gorev planlama (CRM_IS_PLAN, CRM_IS_PLAN_DETAY, aktivite is plani ref)'')');
end;

procedure CrmSchemaApplyMigration45(AConn: TUniConnection);
begin
  { Is/Gorev planinda uretilecek gorevin aktivite tipi secilebilsin.
    Gorev kaydi task semantigi icin CRM_AKTIVITE.TIP = 'TASK' kalir; secilen tip
    plan basliginda saklanir, konu etiketi ve soru seti filtresi icin kullanilir. }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_IS_PLAN'', ''AKTIVITE_TIP_ID'') IS NULL THEN 0 ELSE 1 END') = 0 then
    CrmExec(AConn, 'ALTER TABLE dbo.CRM_IS_PLAN ADD AKTIVITE_TIP_ID BIGINT NULL');

  if CrmScalarInt(AConn,
    'SELECT COUNT(*) FROM sys.foreign_keys WHERE name = ''FK_CRM_ISP_AKTTIP'' AND parent_object_id = OBJECT_ID(''dbo.CRM_IS_PLAN'')') = 0 then
    CrmExec(AConn,
      'ALTER TABLE dbo.CRM_IS_PLAN ADD CONSTRAINT FK_CRM_ISP_AKTTIP FOREIGN KEY (AKTIVITE_TIP_ID) ' +
      'REFERENCES dbo.CRM_AKTIVITE_TIP (TIP_ID)');

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 45) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (45, ''Is plani: secilebilir aktivite tipi (CRM_IS_PLAN.AKTIVITE_TIP_ID)'')');
end;

procedure CrmSchemaApplyMigration46(AConn: TUniConnection);
begin
  { Tamamlandi/Iptal icin ayri kapanis aciklamasi (genel ACIKLAMA alani ayni kalir). }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''KAPANIS_ACIKLAMA'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD KAPANIS_ACIKLAMA NVARCHAR(MAX) NULL');

    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''IPTAL_NEDEN'') IS NULL THEN 0 ELSE 1 END') > 0 then
      CrmExec(AConn,
        'UPDATE dbo.CRM_AKTIVITE SET KAPANIS_ACIKLAMA = IPTAL_NEDEN ' +
        'WHERE (KAPANIS_ACIKLAMA IS NULL OR LTRIM(RTRIM(KAPANIS_ACIKLAMA)) = N'''') ' +
        'AND IPTAL_NEDEN IS NOT NULL AND LTRIM(RTRIM(IPTAL_NEDEN)) <> N''''');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 46) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (46, ''CRM_AKTIVITE.KAPANIS_ACIKLAMA (Tamamlandi/Iptal zorunlu not)'')');
end;

procedure CrmSchemaApplyMigration47(AConn: TUniConnection);
begin
  { Guvenlik agi: 46 gecmis kaydi olup kolon eksik kaldiysa (DDL yetkisi / yarim kosu) tamamla. }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
  begin
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''KAPANIS_ACIKLAMA'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD KAPANIS_ACIKLAMA NVARCHAR(MAX) NULL');
  end;

  CrmExec(AConn,
    'IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 47) ' +
    'INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA) VALUES (47, ''CRM_AKTIVITE.KAPANIS_ACIKLAMA kolon guvence (idempotent)'')');
end;

procedure CrmSchemaApplyMigration(const AConn: TUniConnection; AVersion: Integer);
begin
  case AVersion of
    1: CrmSchemaApplyMigration1(AConn);
    2: CrmSchemaApplyMigration2(AConn);
    3: CrmSchemaApplyMigration3(AConn);
    4: CrmSchemaApplyMigration4(AConn);
    5: CrmSchemaApplyMigration5(AConn);
    6: CrmSchemaApplyMigration6(AConn);
    7: CrmSchemaApplyMigration7(AConn);
    8: CrmSchemaApplyMigration8(AConn);
    9: CrmSchemaApplyMigration9(AConn);
    10: CrmSchemaApplyMigration10(AConn);
    11: CrmSchemaApplyMigration11(AConn);
    12: CrmSchemaApplyMigration12(AConn);
    13: CrmSchemaApplyMigration13(AConn);
    14: CrmSchemaApplyMigration14(AConn);
    15: CrmSchemaApplyMigration15(AConn);
    16: CrmSchemaApplyMigration16(AConn);
    17: CrmSchemaApplyMigration17(AConn);
    18: CrmSchemaApplyMigration18(AConn);
    19: CrmSchemaApplyMigration19(AConn);
    20: CrmSchemaApplyMigration20(AConn);
    21: CrmSchemaApplyMigration21(AConn);
    22: CrmSchemaApplyMigration22(AConn);
    23: CrmSchemaApplyMigration23(AConn);
    24: CrmSchemaApplyMigration24(AConn);
    25: CrmSchemaApplyMigration25(AConn);
    26: CrmSchemaApplyMigration26(AConn);
    27: CrmSchemaApplyMigration27(AConn);
    28: CrmSchemaApplyMigration28(AConn);
    29: CrmSchemaApplyMigration29(AConn);
    30: CrmSchemaApplyMigration30(AConn);
    31: CrmSchemaApplyMigration31(AConn);
    32: CrmSchemaApplyMigration32(AConn);
    33: CrmSchemaApplyMigration33(AConn);
    34: CrmSchemaApplyMigration34(AConn);
    35: CrmSchemaApplyMigration35(AConn);
    36: CrmSchemaApplyMigration36(AConn);
    37: CrmSchemaApplyMigration37(AConn);
    38: CrmSchemaApplyMigration38(AConn);
    39: CrmSchemaApplyMigration39(AConn);
    40: CrmSchemaApplyMigration40(AConn);
    41: CrmSchemaApplyMigration41(AConn);
    42: CrmSchemaApplyMigration42(AConn);
    43: CrmSchemaApplyMigration43(AConn);
    44: CrmSchemaApplyMigration44(AConn);
    45: CrmSchemaApplyMigration45(AConn);
    46: CrmSchemaApplyMigration46(AConn);
    47: CrmSchemaApplyMigration47(AConn);
  else
    raise Exception.CreateFmt('CRM sema: bilinmeyen migrasyon surumu %d', [AVersion]);
  end;
end;

procedure CrmEnsureDatabase(AConn: TUniConnection);
var
  V, Target: Integer;
begin
  if (AConn = nil) or not AConn.Connected then
    Exit;
  Target := CRM_SCHEMA_TARGET_VERSION;
  V := CrmSchemaGetVersion(AConn);
  while V < Target do
  begin
    Inc(V);
    CrmSchemaApplyMigration(AConn, V);
  end;

  { Surum yakalanmis olsa bile kolon yoksa ekle (canli DDL yarim kalma guvencesi). }
  if CrmScalarInt(AConn,
    'SELECT CASE WHEN OBJECT_ID(''dbo.CRM_AKTIVITE'',''U'') IS NULL THEN 0 ELSE 1 END') > 0 then
    if CrmScalarInt(AConn,
      'SELECT CASE WHEN COL_LENGTH(''dbo.CRM_AKTIVITE'', ''KAPANIS_ACIKLAMA'') IS NULL THEN 0 ELSE 1 END') = 0 then
      CrmExec(AConn, 'ALTER TABLE dbo.CRM_AKTIVITE ADD KAPANIS_ACIKLAMA NVARCHAR(MAX) NULL');
end;

end.
