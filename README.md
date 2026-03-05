# 🛒 Projeto LojaBancoDados2

![SQL](https://img.shields.io/badge/SQL-Database-blue?style=for-the-badge&logo=mysql&logoColor=white)
![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento-green?style=for-the-badge)

Este repositório contém a implementação completa do banco de dados **LojaBancoDados2**, abrangendo desde a modelagem relacional até a automação avançada com Triggers, Procedures e manipulação de dados em formato JSON.

---

## 📋 Escopo do Projeto

O desenvolvimento deste banco de dados seguiu rigorosamente as seguintes etapas:

### 🛠️ Parte 1: Estrutura e Modelagem
1. **Criar um database com o nome:** LojaBancoDados2
2. **Criar as tabelas:**
    * **Produto** (CodigoProduto, nome, descriacao, qtde_estoque)
    * **Cliente** (CodigoCliente, nome, email, cpf)
    * **Pedido** (CodigoPedido, dataPedido, status)
    * **ItemPedido** (CodigoPedido, CodigoProduto, PrecoVenda, Qtde)
    * **Funcionario** (CodigoFuncionario, nome, funcao, cidade)
3. **Criar a tabela Auditoria** (DataModificao, nometabela, historico)

### ⚙️ Parte 2: Automação e Regras de Negócio
4. **Criar as triggers:** Insert, Update, Delete para as tabelas (Produto, Cliente, Pedido, ItemPedido, Vendedor)
5. **Criar uma procedure para cada tabela** para inserir os dados, exceto para Pedido e ItemPedido.

### 📦 Parte 3: JSON e Lógica Avançada
6. **Criar a JSON Carrinho** (CodigoProduto, CodigoCliente, CodigoVendedor, Qtde). Aplicar JSON extract.
7. **Criar um procedure para inserir Pedido e ItemPedido** precisa ter: Transação, Cursor e validações.

### 📊 Parte 4: Análise de Dados
8. **Criar uma View** para visualizar os Produtos mais vendidos.

---

## 🚀 Tecnologias Utilizadas

* **Linguagem:** SQL
* **Banco de Dados:** MySQL / MariaDB (ou similar)
* **Recursos Avançados:** Stored Procedures, Triggers, Views, JSON Functions, Cursors e ACID Transactions.

---

## 📂 Como utilizar este repositório

1.  Clone o repositório:
    ```bash
    git clone [https://github.com/seu-usuario/LojaBancoDados2.git](https://github.com/seu-usuario/LojaBancoDados2.git)
    ```
2.  Abra o arquivo `.sql` no seu gerenciador de banco de dados (MySQL Workbench, DBeaver, etc).
3.  Execute os scripts seguindo a ordem numérica das etapas para garantir a integridade das chaves estrangeiras.

---
⭐ *Desenvolvido para fins de estudo em Banco de Dados Relacionais.*
