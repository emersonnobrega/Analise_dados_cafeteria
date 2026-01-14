SELECT * FROM coffee_sales LIMIT 5;

-- 1. DIRETORIA - VISÃO GERAL DE DESEMPENHO
-- Qual foi o faturamento total no período analisado?
SELECT
	ROUND(SUM(money),2) AS receita_total
FROM coffee_sales;

-- Quantas transações foram realizadas no total?
SELECT 
	COUNT(*) AS total_transacoes
FROM coffee_sales;

-- Qual o ticket médio por transação?
SELECT
	ROUND(AVG(money),2) AS ticket_medio_por_transacao
FROM coffee_sales;

-- Qual foi o mês com maior faturamento?
SELECT Month_name, Monthsort, ROUND(SUM(money), 2) AS receita_mes
FROM coffee_sales
GROUP BY Month_name, Monthsort
ORDER BY receita_mes DESC
LIMIT 1;

-- Como o faturamento se distribui entre manhã, tarde e noite?
SELECT
  Time_of_Day,
  ROUND(SUM(money), 2) AS Valor_total,
  COUNT(*) AS Quantidade_transacoes
FROM coffee_sales
GROUP BY Time_of_Day
ORDER BY Valor_Total DESC;

-- 2. MARKETING - COMPORTAMENTO DO CLIENTE
-- Quais são os tipos de café mais vendidos em quantidade de transações?
SELECT
	coffee_name,
    COUNT(*) AS Total_Vendas
FROM coffee_sales
GROUP BY coffee_name
ORDER BY Total_Vendas DESC;

-- Quais tipos de café geram maior valor total de vendas?
SELECT
	coffee_name,
	ROUND(SUM(money),2) AS Total_Valor_Venda,
    COUNT(*) AS Total_Transacoes
FROM coffee_sales
GROUP BY coffee_name
ORDER BY Total_Valor_Venda DESC;

-- Qual é o ticket médio por tipo de café?
SELECT
  coffee_name,
  ROUND(SUM(money), 2) AS receita_total,
  COUNT(*) AS total_transacoes,
  ROUND(SUM(money) / COUNT(*), 2) AS ticket_medio
FROM coffee_sales
GROUP BY coffee_name
ORDER BY ticket_medio DESC;

-- Em quais dias da semana as vendas são mais altas?
SELECT
	Weekday AS Dias,
    COUNT(*) AS Transações,
    ROUND(SUM(money),2) AS Total_Vendas
FROM coffee_sales
GROUP BY Weekday
ORDER BY Total_Vendas DESC;

-- Em quais meses as vendas são mais fortes?
SELECT
	Month_name AS Meses,
    COUNT(*) AS Transações,
ROUND(SUM(money),2) AS Total_Vendas
FROM coffee_sales
GROUP BY Meses
ORDER BY Total_Vendas DESC;

-- 3. OPERAÇÕES - EFICIÊNCIA E ROTINA DA LOJA
-- Em quais horas do dia ocorrem os picos de vendas?
SELECT
	hour_of_day AS Horario,
    ROUND(SUM(money),2) AS receita,
    COUNT(*) AS Transações
FROM coffee_sales
GROUP BY Horario
ORDER BY receita DESC;

-- Quais períodos do dia têm menor movimento e poderiam receber promoções?
SELECT
  Time_of_Day,
  ROUND(SUM(money), 2) AS receita,
  COUNT(*) AS transacoes,
  ROUND(AVG(SUM(money)) OVER (), 2) AS media_periodos,
  CASE WHEN SUM(money) < AVG(SUM(money)) OVER () THEN 'Abaixo da média (candidato a promoção)'
       ELSE 'Acima da média'
  END AS situacao
FROM coffee_sales
GROUP BY Time_of_Day
ORDER BY receita ASC;

-- Existe algum dia da semana com movimento abaixo da média?
WITH receita_por_dia AS (
  SELECT Weekday, Weekdaysort, SUM(money) AS total_receita
  FROM coffee_sales
  GROUP BY Weekday, Weekdaysort
),
media AS (
  SELECT AVG(total_receita) AS media_receita FROM receita_por_dia
)
SELECT r.Weekday, r.total_receita, ROUND(m.media_receita, 2) AS media_geral,
       CASE WHEN r.total_receita < m.media_receita THEN 'Abaixo da média' ELSE 'Acima da média' END AS situacao
FROM receita_por_dia r CROSS JOIN media m
ORDER BY r.Weekdaysort;

-- Qual é o valor médio gasto por hora do dia (ex.: os clientes gastam mais à tarde ou à noite?)
SELECT hour_of_day, ROUND(AVG(money), 2) AS gasto_medio_por_hora, COUNT(*) AS transacoes
FROM coffee_sales
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- Quais 3 tipos de café concentram o maior faturamento total?
SELECT coffee_name, ROUND(SUM(money), 2) AS receita_total
FROM coffee_sales
GROUP BY coffee_name
ORDER BY receita_total DESC
LIMIT 3;

-- 4. Financeiro — Métodos de pagamento
-- Quais são os métodos de pagamento mais utilizados?
SELECT 
	cash_type,
    COUNT(*) AS Total_Transacoes
FROM coffee_sales
GROUP BY cash_type
ORDER BY Total_transacoes DESC;

-- Qual o valor total de vendas por método de pagamento?
SELECT 
	cash_type, ROUND(SUM(money), 2) AS receita_total, 
    COUNT(*) AS total_transacoes
FROM coffee_sales
GROUP BY cash_type
ORDER BY receita_total DESC;

-- Qual o ticket médio por método de pagamento?
SELECT 
	cash_type, ROUND(SUM(money)/COUNT(*), 2) AS ticket_medio, 
    COUNT(*) AS transacoes
FROM coffee_sales
GROUP BY cash_type
ORDER BY ticket_medio DESC;

-- Qual método de pagamento representa a maior fatia do faturamento total?
SELECT
  cash_type,
  ROUND(SUM(money), 2) AS receita_total,
  ROUND(100.0 * SUM(money) / (SELECT SUM(money) FROM coffee_sales), 2) AS pct_faturamento
FROM coffee_sales
GROUP BY cash_type
ORDER BY receita_total DESC;

-- Existe algum padrão entre método de pagamento e horário ?
SELECT Time_of_Day, cash_type, COUNT(*) AS transacoes, ROUND(SUM(money), 2) AS receita
FROM coffee_sales
GROUP BY Time_of_Day, cash_type
ORDER BY Time_of_Day, receita DESC;


-- 5. Análises estratégicas — Padrões e oportunidades
-- Quais tipos de café são mais vendidos em cada período do dia ?
SELECT Time_of_Day, coffee_name, total_transacoes
FROM (
  SELECT
    Time_of_Day,
    coffee_name,
    COUNT(*) AS total_transacoes,
    ROW_NUMBER() OVER (PARTITION BY Time_of_Day ORDER BY COUNT(*) DESC) AS rn
  FROM coffee_sales
  GROUP BY Time_of_Day, coffee_name
) t
WHERE rn <= 3
ORDER BY Time_of_Day, total_transacoes DESC;

-- Há diferença no valor médio gasto entre manhã, tarde e noite?
SELECT
  Time_of_Day,
  ROUND(AVG(money), 2) AS gasto_medio,
  COUNT(*) AS transacoes
FROM coffee_sales
GROUP BY Time_of_Day
ORDER BY gasto_medio DESC;

-- Qual dia da semana apresenta o maior ticket médio?
SELECT Weekday, Weekdaysort, ROUND(AVG(money), 2) AS ticket_medio
FROM coffee_sales
GROUP BY Weekday, Weekdaysort
ORDER BY ticket_medio DESC
LIMIT 1;

-- Qual mês apresenta o menor faturamento total — e merece atenção?
SELECT Month_name, Monthsort, ROUND(SUM(money), 2) AS receita_mes
FROM coffee_sales
GROUP BY Month_name, Monthsort
ORDER BY receita_mes ASC
LIMIT 1;

-- Existe algum tipo de café com volume alto mas faturamento baixo (ou vice-versa)?
SELECT
  coffee_name,
  COUNT(*) AS total_transacoes,
  ROUND(SUM(money), 2) AS receita_total,
  ROUND(SUM(money) / COUNT(*), 2) AS ticket_medio
FROM coffee_sales
GROUP BY coffee_name
ORDER BY total_transacoes DESC;
