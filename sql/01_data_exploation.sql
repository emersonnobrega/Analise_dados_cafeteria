-- Analisando o Dasaset e entendo as colunas 

-- Verificando dados da tabela
SELECT * FROM coffee_sales LIMIT 10;

-- Verificando os dados da tabela filtrando pelos 10 ultimos registros
SELECT
	*
FROM coffee_sales
ORDER BY `Date` DESC LIMIT 10;

-- Tipos de café
SELECT 
	DISTINCT coffee_name AS Tipos_de_cafe 
FROM coffee_sales;

-- Total de vendas
SELECT 
	COUNT(*) AS total_vendas 
FROM coffee_sales;

-- Verificando primeiro e ultimos registro da tabela
SELECT 
	MIN(Date), MAX(Date) 
FROM coffee_sales;
