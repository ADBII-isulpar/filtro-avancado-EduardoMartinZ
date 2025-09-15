-- Criar banco de dados
CREATE DATABASE IF NOT EXISTS eduardo_m_db;
USE eduardo_m_db;

-- Criar tabela de departamentos
CREATE TABLE departamento (
    id_dep INT AUTO_INCREMENT PRIMARY KEY,
    nome_dep VARCHAR(100) NOT NULL
);

-- Criar tabela de funcionários
CREATE TABLE funcionario (
    id_func INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    salario DECIMAL(10,2) NOT NULL,
    id_dep INT,
    id_gerente INT NULL,
    FOREIGN KEY (id_dep) REFERENCES departamento(id_dep),
    FOREIGN KEY (id_gerente) REFERENCES funcionario(id_func)
);

-- Criar tabela de projetos
CREATE TABLE projeto (
    id_proj INT AUTO_INCREMENT PRIMARY KEY,
    nome_proj VARCHAR(100) NOT NULL,
    id_dep INT,
    FOREIGN KEY (id_dep) REFERENCES departamento(id_dep)
);

-- Criar tabela de relação N:N (funcionário <-> projeto)
CREATE TABLE funcionario_projeto (
    id_func INT,
    id_proj INT,
    PRIMARY KEY (id_func, id_proj),
    FOREIGN KEY (id_func) REFERENCES funcionario(id_func),
    FOREIGN KEY (id_proj) REFERENCES projeto(id_proj)
);

-- Inserir dados de exemplo
INSERT INTO departamento (nome_dep) VALUES 
('Vendas'), 
('RH'), 
('TI');

INSERT INTO funcionario (nome, salario, id_dep, id_gerente) VALUES
('Ana', 3000.00, 1, NULL),
('Bruno', 4500.00, 1, 1),
('Carlos', 6000.00, 2, NULL),
('Daniela', 5500.00, 2, 3),
('Eduardo', 7000.00, 3, NULL),
('Fernanda', 7200.00, 3, 5),
('Gabriel', 2000.00, 1, 1);

INSERT INTO projeto (nome_proj, id_dep) VALUES
('Projeto Alfa', 1),
('Projeto Beta', 2),
('Projeto Gama', 3),
('Projeto Delta', 1);

INSERT INTO funcionario_projeto VALUES
(1, 1),
(1, 4),
(2, 1),
(3, 2),
(4, 2),
(5, 3),
(6, 3),
(7, 4);

-- =======================
-- CONSULTAS SOLICITADAS
-- =======================

-- 1. Funcionários do departamento de Vendas com salário acima de 2500
SELECT f.nome AS funcionario,
       d.nome_dep AS departamento,
       p.nome_proj AS projeto
FROM funcionario f
JOIN departamento d ON f.id_dep = d.id_dep
JOIN funcionario_projeto fp ON f.id_func = fp.id_func
JOIN projeto p ON fp.id_proj = p.id_proj
WHERE d.nome_dep = 'Vendas'
  AND f.salario > 2500;

-- 2. Salário médio de cada departamento
SELECT d.nome_dep AS departamento,
       AVG(f.salario) AS salario_medio
FROM funcionario f
JOIN departamento d ON f.id_dep = d.id_dep
GROUP BY d.nome_dep;

-- 3. Departamentos com salário médio maior que 5000
SELECT d.nome_dep AS departamento,
       AVG(f.salario) AS salario_medio
FROM funcionario f
JOIN departamento d ON f.id_dep = d.id_dep
GROUP BY d.nome_dep
HAVING AVG(f.salario) > 5000;

-- 4. Quantidade de funcionários em cada projeto
SELECT p.nome_proj AS projeto,
       COUNT(fp.id_func) AS qtd_funcionarios
FROM projeto p
LEFT JOIN funcionario_projeto fp ON p.id_proj = fp.id_proj
GROUP BY p.nome_proj;

-- 5. Funcionários com seus gerentes
SELECT f.nome AS funcionario,
       g.nome AS gerente,
       d.nome_dep AS departamento
FROM funcionario f
LEFT JOIN funcionario g ON f.id_gerente = g.id_func
JOIN departamento d ON f.id_dep = d.id_dep;

-- 6. Funcionários que participam de mais de um projeto
SELECT f.nome AS funcionario,
       GROUP_CONCAT(p.nome_proj SEPARATOR ', ') AS projetos
FROM funcionario f
JOIN funcionario_projeto fp ON f.id_func = fp.id_func
JOIN projeto p ON fp.id_proj = p.id_proj
GROUP BY f.id_func, f.nome
HAVING COUNT(p.id_proj) > 1;

-- 7. Projetos sem nenhum funcionário atribuído
SELECT p.nome_proj AS projeto
FROM projeto p
LEFT JOIN funcionario_projeto fp ON p.id_proj = fp.id_proj
WHERE fp.id_func IS NULL;

-- 8. Total de salários pagos por departamento
SELECT d.nome_dep AS departamento,
       SUM(f.salario) AS total_salarios
FROM funcionario f
JOIN departamento d ON f.id_dep = d.id_dep
GROUP BY d.nome_dep;

-- 9. Funcionários e quantidade de projetos alocados
SELECT f.nome AS funcionario,
       COUNT(fp.id_proj) AS qtd_projetos
FROM funcionario f
LEFT JOIN funcionario_projeto fp ON f.id_func = fp.id_func
GROUP BY f.id_func, f.nome;
