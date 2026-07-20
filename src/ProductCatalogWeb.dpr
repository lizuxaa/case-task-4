library ProductCatalogWeb;

{ ============================================================================
  ВНИМАНИЕ: этот файл создаётся автоматически мастером Delphi:
    File -> New -> Other -> Delphi Projects -> Web Server Application
    -> Web Server Application Type = ISAPI
  Здесь приведён ожидаемый вид файла — для справки и для проверки,
  что у вас получилось то же самое. Если мастер вашей версии Delphi
  сгенерировал uses-список с другими именами модулей — ничего не меняйте,
  оставьте как сгенерировано, просто подключите к проекту файлы
  WebModuleUnit1.pas и DataModuleUnit1.pas из папки src.
  ============================================================================ }

uses
  Web.WebBroker,
  Web.Win.ISAPIApp,
  Web.Win.ISAPIHTTP,
  WebModuleUnit1 in 'WebModuleUnit1.pas' {WebModule1: TWebModule},
  DataModuleUnit1 in 'DataModuleUnit1.pas';

exports
  GetExtensionVersion,
  HttpExtensionProc,
  TerminateExtension;

{$R *.res}

begin
  Application.Initialize;
  Application.WebModuleClass := WebModuleClass;
  Application.Run;
end.
