unit WebModuleUnit1;

interface

uses
  System.SysUtils, System.Classes, System.StrUtils,
  Web.HTTPApp,
  DataModuleUnit1;

type
  TWebModule1 = class(TWebModule)
    procedure WebModuleCreate(Sender: TObject);
    procedure WebModuleDestroy(Sender: TObject);
  private
    DM: TDataModule1;
    FBase: string;
    procedure InitBase(Request: TWebRequest);
    function HTMLEncode(const S: string): string;
    function PageHeader(const Title: string): string;
    function PageFooter: string;
    procedure SendHTML(Response: TWebResponse; const HTML: string);
    procedure ActionDispatch(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure DoHome(Request: TWebRequest; Response: TWebResponse);
    procedure DoProduct(Request: TWebRequest; Response: TWebResponse);
    procedure DoAdd(Request: TWebRequest; Response: TWebResponse);
    procedure DoEdit(Request: TWebRequest; Response: TWebResponse);
    procedure DoDelete(Request: TWebRequest; Response: TWebResponse);
  public
  end;

var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{$R *.dfm}

uses
  Data.DB, Data.Win.ADODB;

{ -------------------------------------------------------------------------
  Создание модуля: поднимаем подключение к БД и регистрируем единственный
  маршрут — всё остальное разбирается внутри по параметру action.
  ------------------------------------------------------------------------- }
procedure TWebModule1.WebModuleCreate(Sender: TObject);
var
  A: TWebActionItem;
begin
  DM := TDataModule1.Create(nil);

  A := Actions.Add;
  A.PathInfo := '/';
  A.Default := True;
  A.OnAction := ActionDispatch;
end;

procedure TWebModule1.WebModuleDestroy(Sender: TObject);
begin
  DM.Free;
end;


procedure TWebModule1.ActionDispatch(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Action: string;
begin
  InitBase(Request);
  Action := LowerCase(Trim(Request.QueryFields.Values['action']));

  if Action = 'product' then
    DoProduct(Request, Response)
  else if Action = 'add' then
    DoAdd(Request, Response)
  else if Action = 'edit' then
    DoEdit(Request, Response)
  else if Action = 'delete' then
    DoDelete(Request, Response)
  else
    DoHome(Request, Response);

  Handled := True;
end;


procedure TWebModule1.InitBase(Request: TWebRequest);
const

  APP_BASE = '/catalog';
begin
  FBase := APP_BASE;
end;

function TWebModule1.HTMLEncode(const S: string): string;
begin
  Result := S;
  Result := StringReplace(Result, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

procedure TWebModule1.SendHTML(Response: TWebResponse; const HTML: string);
var
  Bytes: TBytes;
  Stream: TBytesStream;
begin
  Bytes := TEncoding.UTF8.GetBytes(HTML);
  Stream := TBytesStream.Create(Bytes);
  Response.ContentType := 'text/html; charset=utf-8';
  Response.ContentStream := Stream;
  Response.FreeContentStream := True;
end;

function TWebModule1.PageHeader(const Title: string): string;
begin
  Result :=
    '<!DOCTYPE html>' +
    '<html lang="ru"><head><meta charset="utf-8">' +
    '<title>' + HTMLEncode(Title) + '</title>' +
    '<style>' +
    'body{font-family:Segoe UI,Arial,sans-serif;background:#f4f6f8;margin:0;color:#222}' +
    'header{background:#2c3e50;color:#fff;padding:16px 24px}' +
    'header a{color:#fff;text-decoration:none;font-size:20px;font-weight:600}' +
    '.container{max-width:960px;margin:24px auto;background:#fff;padding:24px;' +
    'border-radius:8px;box-shadow:0 1px 4px rgba(0,0,0,.1)}' +
    'table{width:100%;border-collapse:collapse;margin-top:12px}' +
    'th,td{padding:10px;border-bottom:1px solid #e0e0e0;text-align:left}' +
    'th{background:#f0f2f5}' +
    '.btn{display:inline-block;padding:8px 14px;border-radius:5px;background:#2c80ff;' +
    'color:#fff;text-decoration:none;font-size:14px;border:none;cursor:pointer}' +
    '.btn.danger{background:#e74c3c}' +
    '.btn.secondary{background:#7f8c8d}' +
    'form label{display:block;margin-top:12px;font-weight:600}' +
    'form input,form select,form textarea{width:100%;padding:8px;margin-top:4px;' +
    'border:1px solid #ccc;border-radius:4px;box-sizing:border-box}' +
    '.toolbar{display:flex;justify-content:space-between;align-items:center;margin-bottom:8px}' +
    '.price{color:#27ae60;font-weight:700}' +
    '</style></head><body>' +
    '<header><a href="' + FBase + '/">Каталог товаров</a></header>' +
    '<div class="container">';
end;

function TWebModule1.PageFooter: string;
begin
  Result := '</div></body></html>';
end;

{ -------------------------------------------------------------------------
  action= (пусто) — главная страница: список товаров, поиск, фильтр
  ------------------------------------------------------------------------- }
procedure TWebModule1.DoHome(Request: TWebRequest; Response: TWebResponse);
var
  HTML, Search: string;
  CategoryID: Integer;
  Q, Cats: TADOQuery;
begin
  Search := Trim(Request.QueryFields.Values['q']);
  CategoryID := StrToIntDef(Request.QueryFields.Values['cat'], 0);

  HTML := PageHeader('Каталог товаров');

  HTML := HTML +
    '<div class="toolbar">' +
    '<form method="GET" action="' + FBase + '/" style="display:flex;gap:8px;flex:1">' +
    '<input type="text" name="q" placeholder="Поиск по названию" value="' +
    HTMLEncode(Search) + '">';

  Cats := DM.GetCategories;
  try
    HTML := HTML + '<select name="cat"><option value="0">Все категории</option>';
    while not Cats.Eof do
    begin
      HTML := HTML + Format('<option value="%d"%s>%s</option>',
        [Cats.FieldByName('CategoryID').AsInteger,
         IfThen(Cats.FieldByName('CategoryID').AsInteger = CategoryID, ' selected', ''),
         HTMLEncode(Cats.FieldByName('CategoryName').AsString)]);
      Cats.Next;
    end;
    HTML := HTML + '</select>';
  finally
    Cats.Free;
  end;

  HTML := HTML +
    '<button class="btn" type="submit">Найти</button>' +
    '</form>' +
    '<a class="btn" href="' + FBase + '/?action=add">+ Добавить товар</a>' +
    '</div>';

  Q := DM.GetProducts(CategoryID, Search);
  try
    HTML := HTML + '<table><tr><th>#</th><th>Название</th><th>Категория</th>' +
      '<th>Цена</th><th>Кол-во</th><th></th></tr>';
    while not Q.Eof do
    begin
      HTML := HTML + Format(
        '<tr><td>%d</td><td><a href="%s/?action=product&amp;id=%d">%s</a></td><td>%s</td>' +
        '<td class="price">%.2f &#8381;</td><td>%d</td>' +
        '<td><a class="btn secondary" href="%s/?action=edit&amp;id=%d">Изм.</a> ' +
        '<a class="btn danger" href="%s/?action=delete&amp;id=%d" onclick="return confirm(''Удалить товар?'')">Удал.</a></td></tr>',
        [Q.FieldByName('ProductID').AsInteger,
         FBase,
         Q.FieldByName('ProductID').AsInteger,
         HTMLEncode(Q.FieldByName('ProductName').AsString),
         HTMLEncode(Q.FieldByName('CategoryName').AsString),
         Q.FieldByName('Price').AsFloat,
         Q.FieldByName('Quantity').AsInteger,
         FBase,
         Q.FieldByName('ProductID').AsInteger,
         FBase,
         Q.FieldByName('ProductID').AsInteger]);
      Q.Next;
    end;
    HTML := HTML + '</table>';
    if Q.RecordCount = 0 then
      HTML := HTML + '<p>Ничего не найдено.</p>';
  finally
    Q.Free;
  end;

  HTML := HTML + PageFooter;
  SendHTML(Response, HTML);
end;


procedure TWebModule1.DoProduct(Request: TWebRequest; Response: TWebResponse);
var
  HTML: string;
  ID: Integer;
  Q: TADOQuery;
begin
  ID := StrToIntDef(Request.QueryFields.Values['id'], 0);
  Q := DM.GetProductByID(ID);
  try
    HTML := PageHeader('Товар');
    if Q.IsEmpty then
      HTML := HTML + '<p>Товар не найден.</p><a class="btn secondary" href="' +
        FBase + '/">К списку</a>'
    else
      HTML := HTML + Format(
        '<h2>%s</h2>' +
        '<p><b>Категория:</b> %s</p>' +
        '<p><b>Цена:</b> <span class="price">%.2f &#8381;</span></p>' +
        '<p><b>Количество на складе:</b> %d</p>' +
        '<p><b>Добавлен:</b> %s</p>' +
        '<p>%s</p>' +
        '<a class="btn" href="%s/?action=edit&amp;id=%d">Редактировать</a> ' +
        '<a class="btn secondary" href="%s/">К списку</a>',
        [HTMLEncode(Q.FieldByName('ProductName').AsString),
         HTMLEncode(Q.FieldByName('CategoryName').AsString),
         Q.FieldByName('Price').AsFloat,
         Q.FieldByName('Quantity').AsInteger,
         FormatDateTime('dd.mm.yyyy hh:nn', Q.FieldByName('DateAdded').AsDateTime),
         HTMLEncode(Q.FieldByName('Description').AsString),
         FBase, ID,
         FBase]);
    HTML := HTML + PageFooter;
  finally
    Q.Free;
  end;
  SendHTML(Response, HTML);
end;


procedure TWebModule1.DoAdd(Request: TWebRequest; Response: TWebResponse);
var
  HTML, ErrorMsg, AName, ADesc: string;
  Cats: TADOQuery;
  Price: Double;
  Qty, CatID: Integer;
begin
  ErrorMsg := '';

  if SameText(Request.Method, 'POST') then
  begin
    AName := Trim(Request.ContentFields.Values['name']);
    ADesc := Trim(Request.ContentFields.Values['description']);
    CatID := StrToIntDef(Request.ContentFields.Values['category'], 0);

    if AName = '' then
      ErrorMsg := 'Укажите название товара.'
    else if not TryStrToFloat(
              StringReplace(Request.ContentFields.Values['price'], '.',
                FormatSettings.DecimalSeparator, [rfReplaceAll]), Price) then
      ErrorMsg := 'Цена указана неверно.'
    else if not TryStrToInt(Request.ContentFields.Values['quantity'], Qty) then
      ErrorMsg := 'Количество указано неверно.'
    else if CatID = 0 then
      ErrorMsg := 'Выберите категорию.';

    if ErrorMsg = '' then
    begin
      DM.AddProduct(AName, CatID, Price, Qty, ADesc);
      Response.SendRedirect(FBase + '/');
      Exit;
    end;
  end;

  HTML := PageHeader('Добавление товара') + '<h2>Новый товар</h2>';
  if ErrorMsg <> '' then
    HTML := HTML + '<p style="color:#e74c3c">' + HTMLEncode(ErrorMsg) + '</p>';

  HTML := HTML + '<form method="POST" action="' + FBase + '/?action=add">' +
    '<label>Название</label><input name="name" required>' +
    '<label>Категория</label><select name="category">';

  Cats := DM.GetCategories;
  try
    while not Cats.Eof do
    begin
      HTML := HTML + Format('<option value="%d">%s</option>',
        [Cats.FieldByName('CategoryID').AsInteger,
         HTMLEncode(Cats.FieldByName('CategoryName').AsString)]);
      Cats.Next;
    end;
  finally
    Cats.Free;
  end;

  HTML := HTML + '</select>' +
    '<label>Цена</label><input name="price" type="text" placeholder="0.00">' +
    '<label>Количество</label><input name="quantity" type="number" value="0">' +
    '<label>Описание</label><textarea name="description" rows="4"></textarea>' +
    '<p><button class="btn" type="submit">Сохранить</button> ' +
    '<a class="btn secondary" href="' + FBase + '/">Отмена</a></p>' +
    '</form>' + PageFooter;

  SendHTML(Response, HTML);
end;


procedure TWebModule1.DoEdit(Request: TWebRequest; Response: TWebResponse);
var
  HTML, ErrorMsg, AName, ADesc: string;
  Cats, Prod: TADOQuery;
  Price: Double;
  Qty, CatID, ID: Integer;
begin
  ID := StrToIntDef(Request.QueryFields.Values['id'], 0);
  ErrorMsg := '';

  if SameText(Request.Method, 'POST') then
  begin
    AName := Trim(Request.ContentFields.Values['name']);
    ADesc := Trim(Request.ContentFields.Values['description']);
    CatID := StrToIntDef(Request.ContentFields.Values['category'], 0);

    if AName = '' then
      ErrorMsg := 'Укажите название товара.'
    else if not TryStrToFloat(
              StringReplace(Request.ContentFields.Values['price'], '.',
                FormatSettings.DecimalSeparator, [rfReplaceAll]), Price) then
      ErrorMsg := 'Цена указана неверно.'
    else if not TryStrToInt(Request.ContentFields.Values['quantity'], Qty) then
      ErrorMsg := 'Количество указано неверно.'
    else if CatID = 0 then
      ErrorMsg := 'Выберите категорию.';

    if ErrorMsg = '' then
    begin
      DM.UpdateProduct(ID, AName, CatID, Price, Qty, ADesc);
      Response.SendRedirect(FBase + '/?action=product&id=' + IntToStr(ID));
      Exit;
    end;
  end;

  Prod := DM.GetProductByID(ID);
  try
    if Prod.IsEmpty then
    begin
      SendHTML(Response, PageHeader('Ошибка') + '<p>Товар не найден.</p>' + PageFooter);
      Exit;
    end;

    if ErrorMsg = '' then
    begin
      AName := Prod.FieldByName('ProductName').AsString;
      ADesc := Prod.FieldByName('Description').AsString;
      CatID := Prod.FieldByName('CategoryID').AsInteger;
      Price := Prod.FieldByName('Price').AsFloat;
      Qty := Prod.FieldByName('Quantity').AsInteger;
    end;

    HTML := PageHeader('Редактирование товара') + '<h2>Редактирование товара</h2>';
    if ErrorMsg <> '' then
      HTML := HTML + '<p style="color:#e74c3c">' + HTMLEncode(ErrorMsg) + '</p>';

    HTML := HTML + Format('<form method="POST" action="%s/?action=edit&amp;id=%d">', [FBase, ID]) +
      '<label>Название</label><input name="name" value="' + HTMLEncode(AName) + '" required>' +
      '<label>Категория</label><select name="category">';

    Cats := DM.GetCategories;
    try
      while not Cats.Eof do
      begin
        HTML := HTML + Format('<option value="%d"%s>%s</option>',
          [Cats.FieldByName('CategoryID').AsInteger,
           IfThen(Cats.FieldByName('CategoryID').AsInteger = CatID, ' selected', ''),
           HTMLEncode(Cats.FieldByName('CategoryName').AsString)]);
        Cats.Next;
      end;
    finally
      Cats.Free;
    end;

    HTML := HTML + '</select>' +
      '<label>Цена</label><input name="price" value="' + FormatFloat('0.00', Price) + '">' +
      '<label>Количество</label><input name="quantity" type="number" value="' + IntToStr(Qty) + '">' +
      '<label>Описание</label><textarea name="description" rows="4">' + HTMLEncode(ADesc) + '</textarea>' +
      '<p><button class="btn" type="submit">Сохранить</button> ' +
      Format('<a class="btn secondary" href="%s/?action=product&amp;id=%d">Отмена</a></p>', [FBase, ID]) +
      '</form>' + PageFooter;
  finally
    Prod.Free;
  end;

  SendHTML(Response, HTML);
end;


procedure TWebModule1.DoDelete(Request: TWebRequest; Response: TWebResponse);
var
  ID: Integer;
begin
  ID := StrToIntDef(Request.QueryFields.Values['id'], 0);
  if ID > 0 then
    DM.DeleteProduct(ID);
  Response.SendRedirect(FBase + '/');
end;

end.
