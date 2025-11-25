-- Criação do banco de dados
-- 
DROP DATABASE IF EXISTS TechMaricá;
CREATE DATABASE IF NOT EXISTS TechMaricá;
USE TechMaricá;

-- DDL - Data Definition Language - Linguagem de Definição de Dados 
-- CRIAÇÃO DAS TABELAS

-- Tabela de Produtos
CREATE TABLE Produtos (
	id_produto INT AUTO_INCREMENT PRIMARY KEY,
	codigo_interno VARCHAR(20) UNIQUE NOT NULL,
	nome_comercial VARCHAR(100) NOT NULL,
	responsavel_tecnico VARCHAR(100) NOT NULL,
	custo_producao DECIMAL(10,2) NOT NULL,
    data_criacao DATE DEFAULT (CURRENT_DATE),
	status ENUM('inativo', 'ativo') NOT NULL DEFAULT 'ativo'
);

-- Tabela de Funcionários
CREATE TABLE Funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL,
    email VARCHAR(100),
    area_atuacao VARCHAR(50) NOT NULL,
    data_admissao DATE NOT NULL,
    status ENUM('inativo', 'ativo') NOT NULL DEFAULT 'ativo'
);

-- Tabela de Máquinas
CREATE TABLE Maquinas (
    id_maquina INT AUTO_INCREMENT PRIMARY KEY,
    codigo_maquina VARCHAR(20) UNIQUE NOT NULL,
    tipo_maquina VARCHAR(50) NOT NULL,
    localizacao VARCHAR(100),
	data_aquisicao DATE,
	status ENUM('inativo', 'ativo') NOT NULL DEFAULT 'ativo'
);

-- Tabela de Ordens de Produção
-- DROP TABLE OrdensProducao; (DEBUG)
CREATE TABLE OrdensProducao (
    id_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    id_maquina INT NOT NULL,
    id_funcionario_autorizou INT NOT NULL,
    data_inicio DATE DEFAULT (CURRENT_DATE),
    data_conclusao DATE NULL,
    status VARCHAR(50) DEFAULT 'EM PRODUÇÃO',
    quantidade_produzida INT DEFAULT 0,
    custo_real DECIMAL(10,2),
    FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    FOREIGN KEY (id_maquina) REFERENCES Maquinas(id_maquina),
    FOREIGN KEY (id_funcionario_autorizou) REFERENCES Funcionarios(id_funcionario)
);

-- DML - INSERÇÃO DE DADOS

-- Inserindo Produtos
INSERT INTO Produtos (codigo_interno, nome_comercial, responsavel_tecnico, custo_producao, data_criacao) VALUES
('SENS-TIOT', 'Sensor de Temperatura IoT', 'Dr. Carlos Silva', 45.50, '2023-01-15'),
('PLC-V2.0', 'Placa Controladora V2.0', 'Eng. Maria Santos', 120.75, '2023-02-20'),
('MOD-WIFI', 'Módulo Inteligente WiFi', 'Dra. Ana Oliveira', 89.90, '2023-03-10'),
('SENS-PD', 'Sensor de Pressão Digital', 'Dr. Carlos Silva', 67.25, '2023-01-30'),
('FNT-500W', 'Fonte de Potência 500W', 'Eng. Roberto Lima', 155.00, default);

-- Inserindo Funcionários
INSERT INTO Funcionarios (nome, cpf, email, area_atuacao, data_admissao, status) VALUES
('João Pereira', '123.456.789-01', 'joao.pereira@techmarica.com', 'Produção', '2022-01-15', 'ativo'),
('Maria Santos', '234.567.890-12', 'maria.santos@techmarica.com', 'Engenharia', '2021-03-20', 'ativo'),
('Carlos Silva', '345.678.901-23', 'carlos.silva@techmarica.com', 'Qualidade', '2020-06-10', 'ativo'),
('Ana Oliveira', '456.789.012-34', 'ana.oliveira@techmarica.com', 'P&D', '2022-08-05', 'inativo'),
('Roberto Lima', '567.890.123-45', 'roberto.lima@techmarica.com', 'Produção', '2023-01-10', 'ativo');

-- Inserindo Máquinas
INSERT INTO Maquinas (codigo_maquina, tipo_maquina, localizacao, data_aquisicao) VALUES
('MAQ-001', 'Montadora', 'Setor A', '2022-01-10'),
('MAQ-002', 'Forno', 'Setor A', '2022-01-15'),
('MAQ-003', 'Teste Automatizado', 'Setor B', '2022-02-01');

-- Inserindo Ordens de Produção
INSERT INTO OrdensProducao (id_produto, id_maquina, id_funcionario_autorizou, data_inicio, data_conclusao, status, quantidade_produzida, custo_real) VALUES
(1, 1, 1, '2024-01-10', '2025-10-31', 'FINALIZADA', 100, 4550.00),
(2, 2, 2, '2024-01-15', NULL, 'EM PRODUÇÃO', 50, NULL),
(3, 1, 3, '2024-01-20', '2024-01-22', 'FINALIZADA', 200, 17980.00),
(4, 3, 1, '2024-02-01', NULL, 'EM PRODUÇÃO', 75, NULL),
(1, 2, 2, '2024-02-05', '2024-02-07', 'FINALIZADA', 150, 6825.00);

-- CONSULTAS SQL AVANÇADAS

-- Consulta 1: Listagem completa das ordens de produção com seus detalhes
SELECT 
op.id_ordem,
p.codigo_interno,
p.nome_comercial,
m.codigo_maquina,
m.tipo_maquina,
f.nome,
op.data_inicio,
op.data_conclusao,
op.status AS 'Status Ordem',
op.quantidade_produzida AS 'Quantidade'
FROM OrdensProducao op
INNER JOIN Produtos p ON op.id_produto = p.id_produto
INNER JOIN Maquinas m ON op.id_maquina = m.id_maquina
INNER JOIN Funcionarios f ON op.id_funcionario_autorizou = f.id_funcionario
ORDER BY op.data_inicio DESC;

-- OBS ao invés de só dar um SELECT, fiz assim para ter os nomes das coisas bonitinho e não os IDs. Mas se quiser, tá aqui em baixo:
SELECT * FROM OrdensProducao;

-- Consulta 2: Filtragem de funcionários inativos
SELECT 
    nome,
    cpf,
    email,
    area_atuacao,
    data_admissao
FROM Funcionarios
WHERE status = 'inativo';

-- Consulta 3: Contagem total de produtos por responsável técnico
SELECT 
    responsavel_tecnico,
    COUNT(*) AS 'Total de Produtos',
    SUM(custo_producao) AS 'Custo Total Estimado',
    AVG(custo_producao) AS 'Custo Médio'
FROM Produtos
WHERE status = 'ativo'
GROUP BY responsavel_tecnico
ORDER BY COUNT(*) DESC;

-- Consulta 4: Seleção de produtos cujo nome começa com 'Sensor'
SELECT 
    codigo_interno,
    nome_comercial,
    responsavel_tecnico,
    custo_producao,
    data_criacao
FROM Produtos
WHERE nome_comercial LIKE 'Sensor%' AND status = 'ativo';

-- Consulta 5: Cálculo da idade do produto (em anos) desde sua criação
SELECT 
    nome_comercial,
    data_criacao,
    TIMESTAMPDIFF(YEAR, data_criacao, CURDATE()) AS 'Idade (Anos)',
    TIMESTAMPDIFF(MONTH, data_criacao, CURDATE()) AS 'Idade (Meses)'
FROM Produtos
WHERE status = 'ativo' 
ORDER BY data_criacao;

-- Consulta 6: Ordens finalizadas no último mês com custo total
SELECT 
    p.nome_comercial AS Produto,
    COUNT(*) AS 'Ordens Finalizadas',
    SUM(op.quantidade_produzida) AS 'Total Produzido',
    SUM(op.custo_real) AS 'Custo Total Real'
FROM
    OrdensProducao op
INNER JOIN
    Produtos p ON op.id_produto = p.id_produto
WHERE
    op.status = 'FINALIZADA' AND op.data_conclusao >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
GROUP BY p.nome_comercial;

-- Consulta 7: Eficiência por máquina
SELECT 
    m.codigo_maquina,
    m.tipo_maquina,
    COUNT(op.id_ordem) AS 'Total Ordens',
    SUM(op.quantidade_produzida) AS 'Total Produzido',
    AVG(op.quantidade_produzida) AS 'Média por Ordem'
FROM Maquinas m
LEFT JOIN OrdensProducao op ON m.id_maquina = op.id_maquina
WHERE m.status = 'ativo'
GROUP BY m.codigo_maquina, m.tipo_maquina
ORDER BY COUNT(op.id_ordem) DESC;


-- VIEW - VISÃO CONSOLIDADA DA PRODUÇÃO

CREATE VIEW View_Producao_Consolidada AS
SELECT 
    op.id_ordem AS 'Número_Ordem',
    p.codigo_interno AS 'Codigo_Produto',
    p.nome_comercial AS 'Produto',
    p.responsavel_tecnico AS 'Responsavel_Tecnico',
    m.codigo_maquina AS 'Maquina',
    m.tipo_maquina AS 'Tipo_Maquina',
    f.nome AS 'Autorizado_Por',
    f.area_atuacao AS 'Area_Funcionario',
    op.data_inicio AS 'Data_Inicio',
    op.data_conclusao AS 'Data_Conclusao',
    op.status AS 'Status_Ordem',
    op.quantidade_produzida AS 'Quantidade',
    op.custo_real AS 'Custo_Real',
    CASE 
        WHEN op.data_conclusao IS NOT NULL THEN 
            CONCAT(TIMESTAMPDIFF(DAY, op.data_inicio, op.data_conclusao), ' dias')
        ELSE 
            CONCAT(TIMESTAMPDIFF(DAY, op.data_inicio, CURDATE()), ' dias (em andamento)')
    END AS 'Tempo_Producao'
FROM OrdensProducao op
INNER JOIN Produtos p ON op.id_produto = p.id_produto
INNER JOIN Maquinas m ON op.id_maquina = m.id_maquina
INNER JOIN Funcionarios f ON op.id_funcionario_autorizou = f.id_funcionario
WHERE f.status = 'ativo' AND m.status = 'ativo' AND p.status = 'ativo';

-- Consulta usando a View
SELECT * FROM View_Producao_Consolidada
ORDER BY Data_Inicio DESC;

-- STORED PROCEDURE - NOVA ORDEM DE PRODUÇÃO

-- DROP PROCEDURE IF EXISTS sp_NovaOrdemProducao2; (DEBUG)


DELIMITER //


CREATE PROCEDURE sp_NovaOrdemProducao(
    IN p_id_produto INT,
    IN p_id_funcionario INT,
    IN p_id_maquina INT,
    OUT p_mensagem VARCHAR(255)
)
BEGIN
    INSERT INTO OrdensProducao (id_produto, id_maquina, id_funcionario_autorizou, status)
    VALUES (p_id_produto, p_id_maquina, p_id_funcionario, 'EM PRODUÇÃO');
    
    SET p_mensagem = CONCAT('SUCESSO: Ordem criada com ID ', LAST_INSERT_ID());
END //

DELIMITER ;

-- Teste da procedure
CALL sp_NovaOrdemProducao(1, 1, 1, @msg);
SELECT @msg;

-- TRIGGER - ATUALIZAÇÃO AUTOMÁTICA DE STATUS

DELIMITER //

CREATE TRIGGER tr_AtualizaStatusOrdem
BEFORE UPDATE ON OrdensProducao
FOR EACH ROW
BEGIN
IF NEW.data_conclusao IS NOT NULL AND OLD.data_conclusao IS NULL AND NEW.status = 'EM PRODUÇÃO' THEN
SET NEW.status = 'FINALIZADA';
END IF;

IF NEW.data_conclusao IS NULL AND OLD.data_conclusao IS NOT NULL THEN
SET NEW.status = 'EM PRODUÇÃO';
END IF;
END //

DELIMITER ;

-- Demonstração do trigger
-- Primeiro, vamos ver uma ordem em produção
SELECT id_ordem, status, data_conclusao 
FROM OrdensProducao 
WHERE id_ordem = 3;

-- Atualizar a data de conclusão (o trigger deve mudar o status automaticamente)
UPDATE OrdensProducao 
SET data_conclusao = CURDATE() 
WHERE id_ordem = 2;

-- Verificar o resultado
SELECT id_ordem, status, data_conclusao 
FROM OrdensProducao 
WHERE id_ordem = 2;


-- CONSULTAS ADICIONAIS PARA DEMONSTRAÇÃO

-- Produtos com custo acima da média
SELECT 
nome_comercial AS 'Produto',
custo_producao,
(SELECT AVG(custo_producao) FROM Produtos WHERE status = 'ativo') AS 'Custo Médio'
FROM Produtos
WHERE custo_producao > (SELECT AVG(custo_producao) FROM Produtos WHERE status = 'ativo')
AND status = 'ativo'
ORDER BY custo_producao DESC;

-- Funcionários e total de ordens autorizadas
SELECT 
f.nome AS 'Funcionário',
f.area_atuacao,
COUNT(op.id_ordem) AS 'Total Ordens Autorizadas',
SUM(op.quantidade_produzida) AS 'Total Produzido'
FROM Funcionarios f
LEFT JOIN OrdensProducao op ON f.id_funcionario = op.id_funcionario_autorizou
WHERE f.status = 'ativo'
GROUP BY f.id_funcionario, f.nome, f.area_atuacao
ORDER BY COUNT(op.id_ordem) DESC;

-- Estatísticas mensais de produção
SELECT 
    YEAR(data_inicio) AS 'Ano',
    MONTH(data_inicio) AS 'Mês',
    COUNT(*) AS 'Total Ordens',
    SUM(quantidade_produzida) AS 'Total Produzido',
    AVG(quantidade_produzida) AS 'Média por Ordem'
FROM OrdensProducao
WHERE status = 'FINALIZADA'
GROUP BY YEAR(data_inicio), MONTH(data_inicio)
ORDER BY YEAR(data_inicio) DESC, MONTH(data_inicio) DESC;

-- CONSULTA COM SUBQUERY: Produtos que nunca tiveram uma ordem de produção
SELECT 
    p.codigo_interno AS 'Código Interno',
    p.nome_comercial AS 'Produto',
    p.responsavel_tecnico AS 'Responsável Técnico',
    p.custo_producao AS 'Custo Produção'
FROM Produtos p
WHERE p.id_produto NOT IN (
    SELECT DISTINCT id_produto 
    FROM OrdensProducao 
    WHERE id_produto IS NOT NULL
)
AND p.status = 'ativo';