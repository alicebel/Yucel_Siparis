/* 045 - Is/Gorev planinda uretilecek gorevin aktivite tipi secilebilir olsun.
   Gorev kaydi task semantigi icin CRM_AKTIVITE.TIP = 'TASK' olarak kalir;
   secilen aktivite tipi plan basliginda saklanir, konu etiketi ve
   soru seti (CRM_TIP_SORU_SETI) filtresi icin kullanilir. */

IF COL_LENGTH('dbo.CRM_IS_PLAN', 'AKTIVITE_TIP_ID') IS NULL
    ALTER TABLE dbo.CRM_IS_PLAN ADD AKTIVITE_TIP_ID BIGINT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys
               WHERE name = 'FK_CRM_ISP_AKTTIP'
                 AND parent_object_id = OBJECT_ID('dbo.CRM_IS_PLAN'))
    ALTER TABLE dbo.CRM_IS_PLAN ADD CONSTRAINT FK_CRM_ISP_AKTTIP
        FOREIGN KEY (AKTIVITE_TIP_ID) REFERENCES dbo.CRM_AKTIVITE_TIP (TIP_ID);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.CRM_SCHEMA_GECMIS WHERE SURUM_NO = 45)
    INSERT INTO dbo.CRM_SCHEMA_GECMIS (SURUM_NO, ACIKLAMA)
    VALUES (45, 'Is plani: secilebilir aktivite tipi (CRM_IS_PLAN.AKTIVITE_TIP_ID)');
GO
