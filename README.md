# 🛒 Sistema de Gerenciamento LojaBancoDados2

![SQL](https://img.shields.io/badge/SQL-PostgreSQL%20%2F%20MySQL-blue?style=for-the-badge&logo=postgresql)
![Database](https://img.shields.io/badge/Database-Relational-orange?style=for-the-badge)

Este projeto consiste na implementação completa de um banco de dados relacional para gerenciamento de vendas, incluindo regras de negócio automatizadas através de triggers, procedures de transações complexas e integração com dados semiestruturados (JSON).

## 📊 Estrutura do Banco de Dados

O banco de dados **LojaBancoDados2** é composto pelas seguintes entidades:

* **Produto:** Registro de itens, descrições e controle de estoque.
* **Cliente:** Cadastro de consumidores com validação de dados.
* **Pedido / ItemPedido:** Gestão de vendas e itens vinculados.
* **Funcionario:** Registro de colaboradores e suas respectivas funções.
* **Auditoria:** Tabela de log para rastreabilidade de alterações (Data, Tabela, Histórico).

---

## 🛠️ Funcionalidades Implementadas

### 1. Automação e Auditoria (Triggers)
Foram desenvolvidas **Triggers** de `INSERT`, `UPDATE` e `DELETE` para as tabelas principais. 
> Sempre que um dado é alterado, a tabela de **Auditoria** é populada automaticamente, garantindo total controle sobre o histórico do banco.

### 2. Manipulação de Dados (Procedures)
* **Inserção Simples:** Procedures otimizadas para inserção de dados em `Produto`, `Cliente` e `Funcionario`.
* **Transações Complexas:** Procedure especial para `Pedido` e `ItemPedido` que utiliza:
    * **Transactions:** Garante a atomicidade (ou grava tudo, ou não grava nada).
    * **Cursors:** Para processamento linha a linha dos itens.
    * **Validations:** Verificação de estoque e integridade antes da finalização.

### 3. Integração JSON
Implementação da tabela **Carrinho** utilizando o tipo de dado `JSON`. 
* Uso de `JSON_EXTRACT` para transformar dados semiestruturados em informações relacionais, permitindo flexibilidade na montagem do carrinho antes da conversão em pedido formal.

### 4. Inteligência de Dados (Views)
* **View_Produtos_Mais_Vendidos:** Uma visão simplificada que consolida dados de vendas para identificar rapidamente o desempenho do inventário.

---

## 🚀 Como Executar

1.  Certifique-se de ter um ambiente SQL (MySQL 8.0+ ou PostgreSQL) instalado.
2.  Execute o script de criação do banco:
    ```sql
    CREATE DATABASE LojaBancoDados2;
    ```
3.  Siga a ordem lógica de criação:
    * Tabelas → Triggers → Procedures → Views.

---

## 📝 Requisitos do Desafio
- [x] Modelagem das 6 tabelas principais.
- [x] Sistema de log na tabela Auditoria.
- [x] Triggers de monitoramento.
- [x] Extração de dados via JSON.
- [x] Procedure com controle de transação e cursor.
