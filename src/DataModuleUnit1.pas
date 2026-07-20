unit DataModuleUnit1;

interface

uses
  System.SysUtils, System.Classes,
  Data.DB, Data.Win.ADODB;

type
  TDataModule1 = class(TDataModule)
  private
    FConn: TADOConnection;
    function NewQuery: TADOQuery;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function GetCategories: TADOQuery;
    function GetProducts(CategoryID: Integer; const Search: string): TADOQuery;
    function GetProductByID(ID: Integer): TADOQuery;

    procedure AddProduct(const AName: string; ACategoryID: Integer;
      APrice: Double; AQty: Integer; const ADescription: string);
    procedure UpdateProduct(AID: Integer; const AName: string; ACategoryID: Integer;
      APrice: Double; AQty: Integer; const ADescription: string);
    procedure DeleteProduct(AID: Integer);
  end;

implementation

const
  DB_SERVER = 'localhost\SQLEXPRESS';
  DB_NAME   = 'ProductCatalogDB';

  CONN_STRING = 'Provider=SQLOLEDB;Data Source=' + DB_SERVER +
  ';Initial Catalog=' + DB_NAME + ';Integrated Security=SSPI;';

constructor TDataModule1.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  FConn := TADOConnection.Create(nil);
  FConn.ConnectionString := CONN_STRING;
  FConn.LoginPrompt := False;
  //FConn.Connected := True;
end;

destructor TDataModule1.Destroy;
begin
  FConn.Free;
  inherited;
end;

function TDataModule1.NewQuery: TADOQuery;
begin
  Result := TADOQuery.Create(nil);
  Result.Connection := FConn;
end;

function TDataModule1.GetCategories: TADOQuery;
begin
  Result := NewQuery;
  Result.SQL.Text := 'SELECT CategoryID, CategoryName FROM Categories ORDER BY CategoryName';
  Result.Open;
end;

function TDataModule1.GetProducts(CategoryID: Integer; const Search: string): TADOQuery;
var
  SQL: string;
begin
  Result := NewQuery;

  SQL :=
    'SELECT p.ProductID, p.ProductName, p.Price, p.Quantity, c.CategoryName ' +
    'FROM Products p JOIN Categories c ON c.CategoryID = p.CategoryID ' +
    'WHERE 1=1 ';

  if CategoryID <> 0 then
    SQL := SQL + ' AND p.CategoryID = :CategoryID ';

  if Trim(Search) <> '' then
    SQL := SQL + ' AND p.ProductName LIKE ''%'' + :Search + ''%'' ';

  SQL := SQL + ' ORDER BY p.ProductName';

  Result.SQL.Text := SQL;

  if CategoryID <> 0 then
    Result.Parameters.ParamByName('CategoryID').Value := CategoryID;
  if Trim(Search) <> '' then
    Result.Parameters.ParamByName('Search').Value := Trim(Search);

  Result.Open;
end;

function TDataModule1.GetProductByID(ID: Integer): TADOQuery;
begin
  Result := NewQuery;
  Result.SQL.Text :=
    'SELECT p.*, c.CategoryName FROM Products p ' +
    'JOIN Categories c ON c.CategoryID = p.CategoryID ' +
    'WHERE p.ProductID = :ID';
  Result.Parameters.ParamByName('ID').Value := ID;
  Result.Open;
end;

procedure TDataModule1.AddProduct(const AName: string; ACategoryID: Integer;
  APrice: Double; AQty: Integer; const ADescription: string);
var
  Q: TADOQuery;
begin
  Q := NewQuery;
  try
    Q.SQL.Text :=
      'INSERT INTO Products (ProductName, CategoryID, Price, Quantity, Description, DateAdded) ' +
      'VALUES (:Name, :CategoryID, :Price, :Quantity, :Description, GETDATE())';
    Q.Parameters.ParamByName('Name').Value := AName;
    Q.Parameters.ParamByName('CategoryID').Value := ACategoryID;
    Q.Parameters.ParamByName('Price').Value := APrice;
    Q.Parameters.ParamByName('Quantity').Value := AQty;
    Q.Parameters.ParamByName('Description').Value := ADescription;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TDataModule1.UpdateProduct(AID: Integer; const AName: string; ACategoryID: Integer;
  APrice: Double; AQty: Integer; const ADescription: string);
var
  Q: TADOQuery;
begin
  Q := NewQuery;
  try
    Q.SQL.Text :=
      'UPDATE Products SET ProductName = :Name, CategoryID = :CategoryID, ' +
      '  Price = :Price, Quantity = :Quantity, Description = :Description ' +
      'WHERE ProductID = :ID';
    Q.Parameters.ParamByName('Name').Value := AName;
    Q.Parameters.ParamByName('CategoryID').Value := ACategoryID;
    Q.Parameters.ParamByName('Price').Value := APrice;
    Q.Parameters.ParamByName('Quantity').Value := AQty;
    Q.Parameters.ParamByName('Description').Value := ADescription;
    Q.Parameters.ParamByName('ID').Value := AID;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TDataModule1.DeleteProduct(AID: Integer);
var
  Q: TADOQuery;
begin
  Q := NewQuery;
  try
    Q.SQL.Text := 'DELETE FROM Products WHERE ProductID = :ID';
    Q.Parameters.ParamByName('ID').Value := AID;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

end.
