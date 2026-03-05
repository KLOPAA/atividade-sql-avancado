CREATE DATABASE LojaBancoDados2;
USE LojaBancoDados2;

CREATE TABLE Produto (
    CodigoProduto INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    qtde_estoque INT DEFAULT 0
);

CREATE TABLE Cliente (
    CodigoCliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    cpf VARCHAR(14) UNIQUE
);

CREATE TABLE Pedido (
    CodigoPedido INT PRIMARY KEY AUTO_INCREMENT,
    dataPedido DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'Pendente'
);

CREATE TABLE ItemPedido (
    CodigoPedido INT,
    CodigoProduto INT,
    PrecoVenda DECIMAL(10,2),
    Qtde INT,
    PRIMARY KEY (CodigoPedido, CodigoProduto),
    FOREIGN KEY (CodigoPedido) REFERENCES Pedido(CodigoPedido),
    FOREIGN KEY (CodigoProduto) REFERENCES Produto(CodigoProduto)
);

CREATE TABLE Funcionario (
    CodigoFuncionario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    funcao VARCHAR(50),
    cidade VARCHAR(50)
);

CREATE TABLE Auditoria (
    DataModificacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    nometabela VARCHAR(50),
    historico TEXT
);

DELIMITER $$

CREATE TRIGGER produto_insert AFTER INSERT ON Produto
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Produto', CONCAT('Novo produto: ', NEW.nome));
END$$

CREATE TRIGGER produto_update AFTER UPDATE ON Produto
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Produto', CONCAT('Produto alterado: ', NEW.nome));
END$$

CREATE TRIGGER produto_delete AFTER DELETE ON Produto
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Produto', CONCAT('Produto removido: ', OLD.nome));
END$$

CREATE TRIGGER cliente_insert AFTER INSERT ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Cliente', CONCAT('Cliente cadastrado: ', NEW.nome));
END$$

CREATE TRIGGER cliente_update AFTER UPDATE ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Cliente', CONCAT('Cliente atualizado: ', NEW.nome));
END$$

CREATE TRIGGER cliente_delete AFTER DELETE ON Cliente
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Cliente', CONCAT('Cliente excluido: ', OLD.nome));
END$$

CREATE TRIGGER pedido_insert AFTER INSERT ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Pedido', CONCAT('Pedido criado: ', NEW.CodigoPedido));
END$$

CREATE TRIGGER pedido_update AFTER UPDATE ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Pedido', CONCAT('Status alterado para: ', NEW.status));
END$$

CREATE TRIGGER pedido_delete AFTER DELETE ON Pedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Pedido', CONCAT('Pedido cancelado: ', OLD.CodigoPedido));
END$$

CREATE TRIGGER item_insert AFTER INSERT ON ItemPedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('ItemPedido', CONCAT('Item adicionado ao pedido ', NEW.CodigoPedido));
END$$

CREATE TRIGGER item_update AFTER UPDATE ON ItemPedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('ItemPedido', CONCAT('Item modificado no pedido ', NEW.CodigoPedido));
END$$

CREATE TRIGGER item_delete AFTER DELETE ON ItemPedido
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('ItemPedido', CONCAT('Item removido do pedido ', OLD.CodigoPedido));
END$$

CREATE TRIGGER funcionario_insert AFTER INSERT ON Funcionario
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Funcionario', CONCAT('Funcionario contratado: ', NEW.nome));
END$$

CREATE TRIGGER funcionario_update AFTER UPDATE ON Funcionario
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Funcionario', CONCAT('Dados do funcionario alterados: ', NEW.nome));
END$$

CREATE TRIGGER funcionario_delete AFTER DELETE ON Funcionario
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria (nometabela, historico) 
    VALUES ('Funcionario', CONCAT('Funcionario demitido: ', OLD.nome));
END$$

CREATE PROCEDURE cadastrar_produto(
    IN nome_produto VARCHAR(100),
    IN desc_produto TEXT,
    IN estoque INT
)
BEGIN
    INSERT INTO Produto (nome, descricao, qtde_estoque) 
    VALUES (nome_produto, desc_produto, estoque);
END$$

CREATE PROCEDURE cadastrar_cliente(
    IN nome_cliente VARCHAR(100),
    IN email_cliente VARCHAR(100),
    IN cpf_cliente VARCHAR(14)
)
BEGIN
    INSERT INTO Cliente (nome, email, cpf) 
    VALUES (nome_cliente, email_cliente, cpf_cliente);
END$$

CREATE PROCEDURE cadastrar_funcionario(
    IN nome_func VARCHAR(100),
    IN cargo VARCHAR(50),
    IN cidade_func VARCHAR(50)
)
BEGIN
    INSERT INTO Funcionario (nome, funcao, cidade) 
    VALUES (nome_func, cargo, cidade_func);
END$$

CREATE TABLE Carrinho (
    id INT PRIMARY KEY AUTO_INCREMENT,
    carrinho_json JSON
);

CREATE PROCEDURE ver_carrinho(IN dados_json JSON)
BEGIN
    SELECT 
        JSON_EXTRACT(dados_json, '$.CodigoProduto') as produto,
        JSON_EXTRACT(dados_json, '$.CodigoCliente') as cliente,
        JSON_EXTRACT(dados_json, '$.CodigoVendedor') as vendedor,
        JSON_EXTRACT(dados_json, '$.Qtde') as quantidade;
END$$

CREATE PROCEDURE fazer_pedido(
    IN data_pedido DATE,
    IN dados_carrinho JSON
)
BEGIN
    DECLARE num_pedido INT;
    DECLARE cod_produto INT;
    DECLARE qtd INT;
    DECLARE preco DECIMAL(10,2);
    DECLARE estoque_atual INT;
    DECLARE terminou INT DEFAULT FALSE;
    
    DECLARE cursor_produtos CURSOR FOR
        SELECT 
            JSON_EXTRACT(dados_carrinho, '$.CodigoProduto'),
            JSON_EXTRACT(dados_carrinho, '$.Qtde');
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET terminou = TRUE;
    
    START TRANSACTION;
    
    INSERT INTO Pedido (dataPedido, status) VALUES (data_pedido, 'Em andamento');
    SET num_pedido = LAST_INSERT_ID();
    
    SET cod_produto = JSON_EXTRACT(dados_carrinho, '$.CodigoProduto');
    SET qtd = JSON_EXTRACT(dados_carrinho, '$.Qtde');
    
    SELECT qtde_estoque INTO estoque_atual FROM Produto WHERE CodigoProduto = cod_produto;
    
    IF estoque_atual < qtd THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nao tem estoque suficiente';
    END IF;
    
    SET preco = 15.50;
    
    INSERT INTO ItemPedido (CodigoPedido, CodigoProduto, PrecoVenda, Qtde) 
    VALUES (num_pedido, cod_produto, preco, qtd);
    
    UPDATE Produto SET qtde_estoque = qtde_estoque - qtd 
    WHERE CodigoProduto = cod_produto;
    
    UPDATE Pedido SET status = 'Concluido' WHERE CodigoPedido = num_pedido;
    
    COMMIT;
    
    SELECT num_pedido as PedidoNumero;
END$$

CREATE VIEW produtos_mais_vendidos AS
SELECT 
    p.CodigoProduto as codigo,
    p.nome as produto,
    SUM(ip.Qtde) as total_vendas
FROM Produto p
JOIN ItemPedido ip ON p.CodigoProduto = ip.CodigoProduto
GROUP BY p.CodigoProduto, p.nome
ORDER BY total_vendas DESC$$

DELIMITER ;

INSERT INTO Carrinho (carrinho_json) VALUES 
('{"CodigoProduto": 1, "CodigoCliente": 1, "CodigoVendedor": 1, "Qtde": 3}');