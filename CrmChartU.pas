unit CrmChartU;

{ Chart.js — cache / files / CDN fallback (UniURLFrame iframe uyumlu). }

interface

function CrmChartKaynakDosya: string;
function CrmChartJsCacheAdi: string;
function CrmChartJsDosyaVar: Boolean;
function CrmChartJsCacheKopyala(const ACachePath: string): Boolean;
function CrmChartJsScriptTag: string;
function CrmChartJsLoaderScript(const ACacheJsUrl: string): string;

implementation

uses
  SysUtils, Classes, System.IOUtils;

const
  CrmChartAdayYollari: array[0..3] of string = (
    'files\js\chart.umd.min.js',
    'files\js\chart.umd.min',
    'chart.umd.min.js',
    'chart.umd.min');
  CrmChartCdnUrl = 'https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js';

function CrmChartKaynakDosya: string;
var
  Base, P: string;
  I: Integer;
begin
  Base := ExtractFilePath(ParamStr(0));
  for I := 0 to High(CrmChartAdayYollari) do
  begin
    P := TPath.Combine(Base, CrmChartAdayYollari[I]);
    if FileExists(P) then
      Exit(P);
  end;
  Result := TPath.Combine(Base, CrmChartAdayYollari[0]);
end;

function CrmChartJsCacheAdi: string;
begin
  Result := 'crm_chart.umd.min.js';
end;

function CrmChartJsDosyaVar: Boolean;
begin
  Result := FileExists(CrmChartKaynakDosya);
end;

function CrmChartJsCacheKopyala(const ACachePath: string): Boolean;
var
  Src, Dst: string;
begin
  Src := CrmChartKaynakDosya;
  Result := FileExists(Src);
  if not Result then
    Exit;
  ForceDirectories(ACachePath);
  Dst := TPath.Combine(ACachePath, CrmChartJsCacheAdi);
  if (not FileExists(Dst)) or (FileAge(Src) > FileAge(Dst)) then
    TFile.Copy(Src, Dst, True);
end;

function CrmChartJsScriptTag: string;
begin
  Result := '<script src="' + CrmChartCdnUrl + '"></script>';
end;

function CrmChartJsLoaderScript(const ACacheJsUrl: string): string;
var
  U1, U2, U3: string;
begin
  U1 := StringReplace(Trim(ACacheJsUrl), '\', '/', [rfReplaceAll]);
  U2 := '/files/js/chart.umd.min.js';
  U3 := CrmChartCdnUrl;
  Result :=
    '<script>' +
    'window.crmLoadChart=function(done){' +
    'var urls=["' + U1 + '","' + U2 + '","' + U3 + '"],i=0;' +
    'function next(){if(i>=urls.length){done(false);return;}' +
    'var s=document.createElement("script");s.src=urls[i++];' +
    's.onload=function(){done(typeof Chart!=="undefined");};' +
    's.onerror=next;document.head.appendChild(s);}' +
    'next();};' +
    '</script>';
end;

end.
