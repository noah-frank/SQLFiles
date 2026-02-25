
DROP PROCEDURE IF EXISTS
sp_Get_TopN_Resellers
GO

CREATE PROCEDURE sp_Get_TopN_Resellers
	@TopN INT = 1000,
	@SortRow varchar(100) = 'OrderDate',
	@Direction varchar(100) = 'DESC'
AS 
BEGIN 
	SET NOCOUNT ON;

	IF @TopN <= 0
	BEGIN 
		RAISERROR('TopN mut be greater than 0', 16, 1)
	END

	IF NOT EXISTS
	(
		SELECT 1 
		FROM sys.columns
		WHERE name = @SortRow
		AND object_id = OBJECT_ID('dbo.FactResellerSales')
	)
	BEGIN 
		RAISERROR('Column does not exist in the table: %s', 16, 1, @SortRow)
	END

	IF UPPER(@Direction) NOT IN ('ASC', 'DESC')
	BEGIN 
		RAISERROR('Invalid sort direction.', 16, 1)
	END

	DECLARE @SQL NVARCHAR(max);

	SET @SQL = N'
	SELECT TOP (@TopN) * 
	FROM dbo.FactResellerSales
	ORDER BY ' + QUOTENAME(@SortRow) + ' ' + @Direction + ';'

	EXEC sp_executesql
		@SQL,
		N'@TopN int',
		@TopN = @TopN;

END;
GO

EXEC sp_Get_TopN_Resellers @TopN = 5000, @SortRow = 'CustomerPONumber', @Direction = 'ASC';

